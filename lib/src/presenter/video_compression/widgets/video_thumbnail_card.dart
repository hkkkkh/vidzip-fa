import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

import '../../../util/format.dart';

/// Small video thumbnail (original's VideoThumbnailCard), with an
/// optional duration badge. Thumbnail is cached next to the video.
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
      final dir = Directory(widget.videoPath).parent.path;
      final path = await VideoThumbnail.thumbnailFile(
        video: widget.videoPath,
        thumbnailPath: dir,
        imageFormat: ImageFormat.JPEG,
        maxWidth: 640,
        quality: 75,
      );
      if (mounted) setState(() => _thumbPath = path);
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
