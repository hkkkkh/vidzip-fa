import 'dart:io';

import 'package:ffmpeg_kit_flutter_full_gpl/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_full_gpl/return_code.dart';
import 'package:flutter/material.dart';

import '../../../util/format.dart';

/// Small video thumbnail (original's VideoThumbnailCard), with an
/// optional duration badge. Thumbnail is cached next to the video.
/// Generated with FFmpeg (1s in, 640px wide JPEG) instead of the
/// video_thumbnail plugin, whose Android build uses jcenter(),
/// removed in Gradle 9.
class VideoThumbnailCard extends StatefulWidget {
  final String videoPath;
  final Duration? duration;
  final double? width;
  final double? height;

  const VideoThumbnailCard({
    super.key,
    required this.videoPath,
    this.duration,
    this.width,
    this.height,
  });

  @override
  State<VideoThumbnailCard> createState() => _VideoThumbnailCardState();
}

class _VideoThumbnailCardState extends State<VideoThumbnailCard> {
  String? _thumbPath;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant VideoThumbnailCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoPath != widget.videoPath) _load();
  }

  Future<void> _load() async {
    try {
      final videoFile = File(widget.videoPath);
      final dir = videoFile.parent.path;
      final base = videoFile.uri.pathSegments.last.split('.').first;
      final thumbPath = '$dir/${base}_thumb.jpg';
      if (!File(thumbPath).existsSync()) {
        final session = await FFmpegKit.execute(
          '-y -ss 1 -i "${widget.videoPath}" -vframes 1 '
          '-vf scale=640:-2 -q:v 5 "$thumbPath"',
        );
        final rc = await session.getReturnCode();
        if (!ReturnCode.isSuccess(rc)) return;
      }
      if (mounted) setState(() => _thumbPath = thumbPath);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_thumbPath != null)
            Image.file(File(_thumbPath!), fit: BoxFit.cover)
          else
            const Center(
              child: Icon(Icons.videocam, size: 40, color: Colors.white38),
            ),
          if (widget.duration != null)
            Positioned(
              right: 6,
              bottom: 6,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  formatDuration(widget.duration!),
                  style: const TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 11,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
