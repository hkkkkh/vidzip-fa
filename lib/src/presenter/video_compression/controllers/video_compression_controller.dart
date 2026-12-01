import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../../l10n/strings.dart';
import '../../../shared/services/settings_service.dart';
import '../../../shared/services/video_picker_service.dart';
import '../models/compressed_video_model.dart';
import '../services/video_compression_service.dart';

/// States mirroring the original's VideoCompression* states.
enum CompressionStatus { initial, configuring, loading, completed, error }

/// Controller for the compression flow (pick → configure → compress).
/// Uses a ChangeNotifier; the original used its own small bloc.
class VideoCompressionController extends ChangeNotifier {
  final VideoCompressionService _service = VideoCompressionService();
  final VideoPickerService _picker = VideoPickerService();
  final SettingsService settings;

  VideoCompressionController(this.settings);

  CompressionStatus status = CompressionStatus.initial;
  List<VideoInfo> videos = [];
  int currentIndex = 0;
  double progress = 0;
  String? errorMessage;
  CompressedVideoModel? lastResult;
  bool get isCompressing => status == CompressionStatus.loading;

  CompressionJob job = const CompressionJob(mode: CompressionMode.quick);

  VideoInfo? get currentVideo =>
      videos.isEmpty ? null : videos[currentIndex];

  int get estimatedSize {
    final v = currentVideo;
    if (v == null) return 0;
    return _service.estimateSize(v, job);
  }

  void setJob(CompressionJob next) {
    job = next;
    notifyListeners();
  }

  /// Switch the batch strip's active video.
  void selectVideo(int index) {
    if (index < 0 || index >= videos.length) return;
    currentIndex = index;
    notifyListeners();
  }

  Future<bool> pickVideos({bool allowMultiple = true}) async {
    final paths = await _picker.pickVideos(allowMultiple: allowMultiple);
    if (paths.isEmpty) return false;
    videos = [];
    status = CompressionStatus.configuring;
    for (final p in paths) {
      final info = await _service.probe(p);
      if (info != null) videos.add(info);
    }
    if (videos.isEmpty) {
      status = CompressionStatus.error;
      errorMessage = S.couldNotOpenVideo;
      notifyListeners();
      return false;
    }
    currentIndex = 0;
    status = CompressionStatus.configuring;
    notifyListeners();
    return true;
  }

  Future<void> startCompression() async {
    if (videos.isEmpty) return;
    status = CompressionStatus.loading;
    progress = 0;
    errorMessage = null;
    lastResult = null;
    _cancelRequested = false;
    notifyListeners();

    final dir = await _service.getCompressedVideosDirectory();
    var cancelled = false;

    for (var i = 0; i < videos.length; i++) {
      currentIndex = i;
      final info = videos[i];
      final outName = _service.outputFileName();
      final outPath = '${dir.path}/$outName';
      progress = 0;
      notifyListeners();
      final ok = await _service.compress(
        info: info,
        job: job,
        outputPath: outPath,
        onProgress: (p) {
          progress = p;
          notifyListeners();
        },
      );
      if (!ok) {
        // Distinguish cancel (output file missing/partial) from error
        // by checking whether the session was cancelled: treat any
        // failure here as cancelled if the user pressed cancel.
        if (_cancelRequested) {
          cancelled = true;
          try {
            await File(outPath).delete();
          } catch (_) {}
          break;
        }
        status = CompressionStatus.error;
        errorMessage = S.unknownError;
        notifyListeners();
        return;
      }
      final outFile = File(outPath);
      final outSize = await outFile.length();
      final model = CompressedVideoModel(
        id: '${DateTime.now().millisecondsSinceEpoch}_$i',
        name: outName,
        path: outPath,
        originalPath: info.path,
        originalSize: info.size,
        compressedSize: outSize,
        durationMs: info.duration.inMilliseconds,
        width: info.width,
        height: info.height,
        createdAt: DateTime.now(),
      );
      await settings.addToHistory(model);
      lastResult = model;
      progress = 1;
      notifyListeners();
    }

    if (cancelled) {
      status = CompressionStatus.configuring;
      progress = 0;
      notifyListeners();
      return;
    }
    status = CompressionStatus.completed;
    progress = 1;
    notifyListeners();
  }

  bool _cancelRequested = false;

  Future<void> cancelCompression() async {
    _cancelRequested = true;
    await _service.cancel();
  }

  void reset() {
    videos = [];
    currentIndex = 0;
    progress = 0;
    errorMessage = null;
    lastResult = null;
    status = CompressionStatus.initial;
    _cancelRequested = false;
    job = const CompressionJob(mode: CompressionMode.quick);
    notifyListeners();
  }

  void backToConfiguring() {
    status = CompressionStatus.configuring;
    progress = 0;
    _cancelRequested = false;
    notifyListeners();
  }
}
