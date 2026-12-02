import 'dart:async';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:video_compress/video_compress.dart';

/// Video information probed with VideoCompress (MediaCodec).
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
    this.level = CompressionLevel.high,
    this.outHeight = 1080,
    this.targetBytes = 25 * 1024 * 1024,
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

/// Compression engine (video_compress / Android MediaCodec), exactly
/// like the original app — no FFmpeg native libraries, which is why
/// the original APK is ~25 MB and ours was 112 MB. All processing
/// is on-device.
class VideoCompressionService {
  Future<VideoInfo?> probe(String path) async {
    final file = File(path);
    if (!await file.exists()) return null;
    final size = await file.length();
    try {
      final info = await VideoCompress.getMediaInfo(path);
      return VideoInfo(
        path: path,
        size: size,
        duration: Duration(milliseconds: (info.duration ?? 0).round()),
        width: info.width ?? 0,
        height: info.height ?? 0,
      );
    } catch (_) {
      return null;
    }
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
        // Evidenced by the original on the user's phone:
        // Low ≈ 0.70× (Play screenshot 20.7 MB → ~14.5 MB),
        // Medium = 0.50× (user screenshot 154.9 KB → ~77.5 KB).
        // High is an estimate.
        final factor = switch (job.level) {
          CompressionLevel.low => 0.70,
          CompressionLevel.medium => 0.50,
          CompressionLevel.high => 0.25,
        };
        return (info.size * factor).round();
      case CompressionMode.resolution:
        final scale = _scaleFactor(info.height, job.outHeight);
        return (info.size * scale * 0.55).round();
    }
  }

  /// Measures the real output size of a short sample of the video
  /// with the job's quality (first [sampleMs] milliseconds, same
  /// engine). The caller extrapolates to the full duration, so the
  /// shown size is measured from the actual encoder and the actual
  /// video — not a fixed factor. Returns null on any failure; the
  /// caller then falls back to [estimateSize].
  Future<int?> probeSampleBytes({
    required VideoInfo info,
    required CompressionJob job,
    int sampleMs = 3000,
  }) async {
    final quality = _qualitiesFor(job).first;
    try {
      final result = await VideoCompress.compressVideo(
        info.path,
        quality: quality,
        deleteOrigin: false,
        includeAudio: true,
        startTime: 0,
        duration: sampleMs,
      );
      if (result == null || result.isCancel == true) return null;
      final src = result.path;
      if (src == null || src.isEmpty) return null;
      final srcFile = File(src);
      if (!await srcFile.exists()) return null;
      final size = await srcFile.length();
      try {
        await srcFile.delete();
      } catch (_) {}
      return size;
    } catch (_) {
      return null;
    }
  }

  double _scaleFactor(int originalHeight, int outHeight) {
    if (originalHeight <= 0 || outHeight >= originalHeight) return 1.0;
    final r = outHeight / originalHeight;
    return (r * r * 0.7 + 0.3).clamp(0.12, 1.0);
  }

  /// Runs the compression. Returns true on success, false on
  /// failure/cancel. [onProgress] receives 0.0–1.0.
  /// VideoCompress writes its output into its own cache folder, so
  /// each attempt is moved aside and the smallest result wins;
  /// target-size mode steps down the quality ladder (Highest, then
  /// Medium, then Low) until the output fits, like the original.
  Future<bool> compress({
    required VideoInfo info,
    required CompressionJob job,
    required String outputPath,
    required void Function(double progress) onProgress,
  }) async {
    final qualities = _qualitiesFor(job);
    final bestPath = '$outputPath.best';
    final attemptPath = '$outputPath.attempt';
    int? bestSize;
    try {
      for (var i = 0; i < qualities.length; i++) {
        final size = await _runOnce(
          info: info,
          quality: qualities[i],
          destPath: attemptPath,
          onProgress: (p) =>
              onProgress(((i + p) / qualities.length).clamp(0.0, 1.0)),
        );
        if (size == null) return false; // cancelled or failed
        if (bestSize == null || size < bestSize) {
          try {
            await File(bestPath).delete();
          } catch (_) {}
          await File(attemptPath).rename(bestPath);
          bestSize = size;
        } else {
          try {
            await File(attemptPath).delete();
          } catch (_) {}
        }
        if (job.mode != CompressionMode.fileSize ||
            size <= job.targetBytes) {
          break;
        }
      }
      if (bestSize == null) return false;
      await File(bestPath).rename(outputPath);
      return true;
    } catch (_) {
      return false;
    } finally {
      for (final p in [bestPath, attemptPath]) {
        try {
          await File(p).delete();
        } catch (_) {}
      }
    }
  }

  /// Quality ladder for a job. Quick and Resolution map to exactly
  /// one quality; target file size tries Highest, then Medium,
  /// then Low until the output fits.
  List<VideoQuality> _qualitiesFor(CompressionJob job) {
    switch (job.mode) {
      case CompressionMode.quick:
        return [
          switch (job.level) {
            CompressionLevel.low => VideoQuality.LowQuality,
            CompressionLevel.medium => VideoQuality.MediumQuality,
            CompressionLevel.high => VideoQuality.HighestQuality,
          },
        ];
      case CompressionMode.resolution:
        return [_qualityForHeight(job.outHeight)];
      case CompressionMode.fileSize:
        return [
          VideoQuality.HighestQuality,
          VideoQuality.MediumQuality,
          VideoQuality.LowQuality,
        ];
    }
  }

  /// Resolution choices map to the matching Res* quality; heights
  /// below 480 fall back to LowQuality (same as the original).
  VideoQuality _qualityForHeight(int outHeight) {
    if (outHeight >= 1080) return VideoQuality.Res1920x1080Quality;
    if (outHeight >= 720) return VideoQuality.Res1280x720Quality;
    if (outHeight >= 540) return VideoQuality.Res960x540Quality;
    if (outHeight >= 480) return VideoQuality.Res640x480Quality;
    return VideoQuality.LowQuality;
  }

  /// One VideoCompress pass. Returns the compressed size, or null
  /// on cancel/failure. The result is moved to [destPath].
  Future<int?> _runOnce({
    required VideoInfo info,
    required VideoQuality quality,
    required String destPath,
    required void Function(double progress) onProgress,
  }) async {
    final sub = VideoCompress.compressProgress$.subscribe(
      (p) => onProgress((p / 100.0).clamp(0.0, 1.0)),
    );
    try {
      final result = await VideoCompress.compressVideo(
        info.path,
        quality: quality,
        deleteOrigin: false,
        includeAudio: true,
      );
      if (result == null || result.isCancel == true) return null;
      final src = result.path;
      if (src == null || src.isEmpty) return null;
      final srcFile = File(src);
      if (!await srcFile.exists()) return null;
      try {
        await File(destPath).delete();
      } catch (_) {}
      await srcFile.copy(destPath);
      try {
        await srcFile.delete();
      } catch (_) {}
      return await File(destPath).length();
    } catch (_) {
      return null;
    } finally {
      sub.unsubscribe();
    }
  }

  Future<void> cancel() async {
    await VideoCompress.cancelCompression();
  }
}
