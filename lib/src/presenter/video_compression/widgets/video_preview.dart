import 'package:flutter/material.dart';

import '../../../l10n/strings.dart';
import '../../../util/format.dart';
import '../services/video_compression_service.dart';
import 'video_thumbnail_card.dart';

/// The preview card of the original's compression page: 16:9 thumbnail,
/// "Preview" label, centre play button and the "20.7 MB → ~ 14.5 MB"
/// size badge at the bottom corner.
class VideoPreview extends StatelessWidget {
  final VideoInfo info;
  final int estimatedSize;
  final VoidCallback onPlay;

  const VideoPreview({
    super.key,
    required this.info,
    required this.estimatedSize,
    required this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            VideoThumbnailCard(
              videoPath: info.path,
              duration: info.duration,
            ),
            Positioned(
              top: 8,
              left: 8,
              child: Row(
                children: [
                  const Icon(
                    Icons.play_circle_outline,
                    size: 16,
                    color: Colors.white70,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    S.preview,
                    style: const TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            Center(
              child: InkWell(
                onTap: onPlay,
                customBorder: const CircleBorder(),
                // Bare white triangle, as on the original's preview.
                child: const Icon(
                  Icons.play_arrow,
                  color: Colors.white,
                  size: 56,
                ),
              ),
            ),
            Positioned(
              right: 8,
              bottom: 8,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${formatBytesShort(info.size)} → ~ ${formatBytesShort(estimatedSize)}',
                  style: const TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 12,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
