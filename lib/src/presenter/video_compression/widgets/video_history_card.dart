import 'package:flutter/material.dart';

import '../../../l10n/strings.dart';
import '../../../util/format.dart';
import '../models/compressed_video_model.dart';
import 'video_thumbnail_card.dart';

/// One history entry, as the original's VideoHistoryCard:
/// thumbnail, file name, "17.0 MB → 17.0 MB", saved path,
/// and the five actions: play, rename, save to gallery, share, delete.
class VideoHistoryCard extends StatelessWidget {
  final CompressedVideoModel video;
  final VoidCallback onPlay;
  final VoidCallback onRename;
  final VoidCallback onSaveToGallery;
  final VoidCallback onShare;
  final VoidCallback onDelete;

  const VideoHistoryCard({
    super.key,
    required this.video,
    required this.onPlay,
    required this.onRename,
    required this.onSaveToGallery,
    required this.onShare,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: VideoThumbnailCard(
                    videoPath: video.path,
                    duration:
                        Duration(milliseconds: video.durationMs),
                    width: 88,
                    height: 56,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        video.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Vazirmatn',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${formatBytesShort(video.originalSize)} → ${formatBytesShort(video.compressedSize)}',
                        style: TextStyle(
                          fontFamily: 'Vazirmatn',
                          fontSize: 12,
                          color: isDark
                              ? const Color(0xFFA5D498)
                              : const Color(0xFF2E7D32),
                        ),
                      ),
                      Text(
                        video.path,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? Colors.white38 : Colors.black38,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _action(context, Icons.play_arrow, S.play, onPlay),
                _action(context, Icons.edit, S.rename, onRename),
                _action(context, Icons.file_download, S.saveToGallery,
                    onSaveToGallery),
                _action(context, Icons.share, S.share, onShare),
                _action(context, Icons.delete_outline, S.delete, onDelete),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _action(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Tooltip(
          message: label,
          child: Icon(
            icon,
            size: 22,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white70
                : Colors.black54,
          ),
        ),
      ),
    );
  }
}
