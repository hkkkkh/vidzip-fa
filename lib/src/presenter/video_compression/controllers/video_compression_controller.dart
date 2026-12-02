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

  /// Measured estimate from a real sample compression when available;
  /// otherwise the factor estimate from the service.
  int? _measuredEstimate;

  /// Generation counter for the background sample probe; a newer job
  /// or video invalidates any in-flight probe.
  int _probeGen = 0;
  Future<void>? _probeTask;

  int get estimatedSize {
    final v = currentVideo;
    if (v == null) return 0;
    return _measuredEstimate ?? _service.estimateSize(v, job);
  }

  void setJob(CompressionJob next) {
    job = next;
    _measuredEstimate = null;
    notifyListeners();
    _scheduleProbe();
  }

  /// Runs a background sample probe (first 3 s through the real
  /// encoder) and replaces the factor estimate with the measured
  /// one. Never blocks the UI and never affects compression: any
  /// failure simply keeps the factor estimate, and starting a real
  /// compression cancels the probe first.
  void _scheduleProbe() {
    final video = currentVideo;
    if (video == null || status == CompressionStatus.loading) return;
    final gen = ++_probeGen;
    final previous = _probeTask;
    _probeTask = () async {
      if (previous != null) {
        try {
          await _service.cancel();
        } catch (_) {}
        try {
          await previous.timeout(const Duration(seconds: 5));
        } catch (_) {}
      }
      await Future<void>.delayed(const Duration(milliseconds: 300));
      if (gen != _probeGen || status == CompressionStatus.loading) return;
      final totalMs = video.duration.inMilliseconds;
      if (totalMs <= 0) return;
      final sampleMs = totalMs <= 3000 ? totalMs : 3000;
      final sampleBytes = await _service.probeSampleBytes(
        info: video,
        job: job,
        sampleMs: sampleMs,
      );
      if (gen != _probeGen || status == CompressionStatus.loading) return;
      if (sampleBytes == null || sampleBytes <= 0) return;
      _measuredEstimate =
          (sampleBytes * totalMs / sampleMs).round();
      notifyListeners();
    }();
  }

  /// Switch the batch strip's active video.
  void selectVideo(int index) {
    if (index < 0 || index >= videos.length) return;
    currentIndex = index;
    _measuredEstimate = null;
    notifyListeners();
    _scheduleProbe();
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
    _measuredEstimate = null;
    notifyListeners();
    _scheduleProbe();
    return true;
  }

  Future<void> startCompression() async {
    if (videos.isEmpty) return;
    // Stop any in-flight sample probe first: the plugin runs one
    // transcode at a time, so the probe must finish (cancelled) before
    // the real compression starts.
    _probeGen++;
    _measuredEstimate = null;
    try {
      await _service.cancel();
    } catch (_) {}
    if (_probeTask != null) {
      try {
        await _probeTask!.timeout(const Duration(seconds: 5));
      } catch (_) {}
    }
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
    _measuredEstimate = null;
    _probeGen++;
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
