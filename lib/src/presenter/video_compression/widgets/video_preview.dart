import 'package:flutter/material.dart';

import '../../../l10n/strings.dart';
import '../../../util/format.dart';
import '../services/video_compression_service.dart';
import 'video_thumbnail_card.dart';

/// The preview card of the original's compression page: thumbnail in
/// the VIDEO's own aspect ratio (a portrait video gets a tall preview,
/// exactly like the original — never forced to 16:9), "Preview" label,
/// centre play button and the size badge at the bottom corner:
/// light pill, original size in red, estimated size in dark.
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

  /// The video's own aspect ratio, clamped so extremely tall or wide
  /// videos still lay out sanely.
  double get _aspectRatio {
    if (info.width > 0 && info.height > 0) {
      return (info.width / info.height).clamp(0.4, 2.5);
    }
    return 16 / 9;
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: AspectRatio(
        aspectRatio: _aspectRatio,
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
                  color: Colors.white.withOpacity(0.92),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text.rich(
                  TextSpan(
                    style: const TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 12,
                    ),
                    children: [
                      TextSpan(
                        text: formatBytesShort(info.size),
                        style: const TextStyle(color: Colors.red),
                      ),
                      const TextSpan(
                        text: ' → ~ ',
                        style: TextStyle(color: Colors.black87),
                      ),
                      TextSpan(
                        text: formatBytesShort(estimatedSize),
                        style: const TextStyle(color: Colors.black87),
                      ),
                    ],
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
