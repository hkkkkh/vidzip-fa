import 'dart:io';

import 'package:video_compress/video_compress.dart';
import 'package:flutter/material.dart';

import '../../../util/format.dart';

/// Small video thumbnail (original's VideoThumbnailCard), with an
/// optional duration badge. Thumbnail is cached next to the video.
/// Generated with VideoCompress (the original's engine).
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
        final thumb = await VideoCompress.getFileThumbnail(
          widget.videoPath,
          quality: 80,
          position: 1000,
        );
        await thumb.copy(thumbPath);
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
