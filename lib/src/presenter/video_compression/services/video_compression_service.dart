import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:ffmpeg_kit_flutter_full_gpl/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_full_gpl/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_full_gpl/return_code.dart';
import 'package:path_provider/path_provider.dart';

/// Video information probed with FFprobe.
class VideoInfo {
  final String path;
  final int size;
  final Duration duration;
  final int width;
  final int height;

  const VideoInfo({
    required this.path,
    required this.size,
    required this.duration,
    required this.width,
    required this.height,
  });
}

enum CompressionMode { quick, fileSize, resolution }

enum CompressionLevel { low, medium, high }

/// One compression job description (mode + parameters).
class CompressionJob {
  final CompressionMode mode;
  final CompressionLevel level;
  final int outHeight;
  final int targetBytes;

  const CompressionJob({
    required this.mode,
    this.level = CompressionLevel.low,
    this.outHeight = 720,
    this.targetBytes = 16 * 1024 * 1024,
  });

  CompressionJob copyWith({
    CompressionMode? mode,
    CompressionLevel? level,
    int? outHeight,
    int? targetBytes,
  }) {
    return CompressionJob(
      mode: mode ?? this.mode,
      level: level ?? this.level,
      outHeight: outHeight ?? this.outHeight,
      targetBytes: targetBytes ?? this.targetBytes,
    );
  }
}

/// Compression engine (ffmpeg / libx264), mirroring the original's
/// VideoCompressionService. All processing is on-device.
class VideoCompressionService {
  static const int audioBitrateKbps = 96;

  Future<VideoInfo?> probe(String path) async {
    final file = File(path);
    if (!await file.exists()) return null;
    final size = await file.length();
    final session = await FFprobeKit.getMediaInformation(path);
    final info = session.getMediaInformation();
    if (info == null) return null;
    final props = info.getAllProperties();
    double seconds = 0;
    int width = 0;
    int height = 0;
    if (props != null) {
      final d = props['duration'];
      if (d is String) seconds = double.tryParse(d) ?? 0;
      if (d is num) seconds = d.toDouble();
      final streams = props['streams'];
      if (streams is List) {
        for (final s in streams) {
          if (s is Map && s['codec_type'] == 'video') {
            width = (s['width'] as num?)?.toInt() ?? 0;
            height = (s['height'] as num?)?.toInt() ?? 0;
            break;
          }
        }
      }
    }
    return VideoInfo(
      path: path,
      size: size,
      duration: Duration(milliseconds: (seconds * 1000).round()),
      width: width,
      height: height,
    );
  }

  Future<Directory> getCompressedVideosDirectory() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/CompressedVideos');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  String outputFileName() {
    final now = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    return 'VID_${now.year}-${two(now.month)}-${two(now.day)} '
        '${two(now.hour)}-${two(now.minute)}-'
        '${now.millisecondsSinceEpoch}.mp4';
  }

  /// Estimated output size (bytes) before compressing.
  /// Quick compress keeps the resolution (only the quality changes),
  /// so no resolution scale applies there — same for target file size.
  /// Only the Resolution tab downscales.
  int estimateSize(VideoInfo info, CompressionJob job) {
    switch (job.mode) {
      case CompressionMode.fileSize:
        return job.targetBytes;
      case CompressionMode.quick:
        // Low ≈ 0.70× is evidenced by the original's Play screenshot
        // (20.7 MB → ~14.5 MB); Medium/High are estimates.
        final factor = switch (job.level) {
          CompressionLevel.low => 0.70,
          CompressionLevel.medium => 0.40,
          CompressionLevel.high => 0.25,
        };
        return (info.size * factor).round();
      case CompressionMode.resolution:
        final scale = _scaleFactor(info.height, job.outHeight);
        return (info.size * scale * 0.55).round();
    }
  }

  double _scaleFactor(int originalHeight, int outHeight) {
    if (originalHeight <= 0 || outHeight >= originalHeight) return 1.0;
    final r = outHeight / originalHeight;
    return (r * r * 0.7 + 0.3).clamp(0.12, 1.0);
  }

  /// Runs the compression. Returns true on success, false on
  /// failure/cancel. [onProgress] receives 0.0–1.0.
  Future<bool> compress({
    required VideoInfo info,
    required CompressionJob job,
    required String outputPath,
    required void Function(double progress) onProgress,
  }) async {
    final durationSec =
        math.max(info.duration.inMilliseconds / 1000.0, 0.1);
    // Only the Resolution tab downscales; Quick compress and target
    // file size keep the original resolution.
    final scaleFilter = job.mode == CompressionMode.resolution &&
            job.outHeight < info.height &&
            info.height > 0
        ? 'scale=-2:${job.outHeight},'
        : '';
    final passLog = '${Directory(outputPath).parent.path}/pass';

    if (job.mode == CompressionMode.fileSize) {
      final totalKbps =
          (job.targetBytes * 8 / durationSec / 1000).round();
      final videoKbps =
          math.max(totalKbps - audioBitrateKbps, 150);
      final maxrate = videoKbps * 2;
      final base =
          '-y -i "${info.path}" -vf ${scaleFilter}format=yuv420p '
          '-c:v libx264 -preset veryfast -b:v ${videoKbps}k '
          '-maxrate ${maxrate}k -bufsize ${maxrate}k -passlogfile "$passLog"';
      final pass1 =
          '$base -pass 1 -an -f null /dev/null';
      final pass2 =
          '$base -pass 2 -c:a aac -b:a ${audioBitrateKbps}k '
          '-movflags +faststart "$outputPath"';
      final ok1 = await _run(pass1, durationSec, (p) => onProgress(p * 0.5));
      if (!ok1) return false;
      final ok2 = await _run(
        pass2,
        durationSec,
        (p) => onProgress(0.5 + p * 0.5),
      );
      await _deletePassLogs(passLog);
      return ok2;
    }

    final crf = switch (job.mode) {
      CompressionMode.quick => switch (job.level) {
          CompressionLevel.low => 24,
          CompressionLevel.medium => 27,
          CompressionLevel.high => 30,
        },
      _ => 26,
    };
    final cmd =
        '-y -i "${info.path}" -vf ${scaleFilter}format=yuv420p '
        '-c:v libx264 -preset veryfast -crf $crf -pix_fmt yuv420p '
        '-c:a aac -b:a ${audioBitrateKbps}k '
        '-movflags +faststart "$outputPath"';
    return _run(cmd, durationSec, onProgress);
  }

  /// executeAsync resolves when the session *starts*; completion is
  /// signalled by the callback, so await a Completer.
  Future<bool> _run(
    String command,
    double durationSec,
    void Function(double progress) onProgress,
  ) async {
    final done = Completer<bool>();
    await FFmpegKit.executeAsync(
      command,
      (session) async {
        final rc = await session.getReturnCode();
        if (!done.isCompleted) done.complete(ReturnCode.isSuccess(rc));
      },
      null,
      (statistics) {
        final ms = statistics.getTime();
        if (ms > 0 && durationSec > 0) {
          onProgress((ms / 1000.0 / durationSec).clamp(0.0, 1.0));
        }
      },
    );
    return done.future;
  }

  Future<void> cancel() async {
    await FFmpegKit.cancel();
  }

  Future<void> _deletePassLogs(String passLog) async {
    for (final suffix in ['-0.log', '-0.log.mbtree']) {
      try {
        await File('$passLog$suffix').delete();
      } catch (_) {}
    }
  }
}
