import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../l10n/strings.dart';
import '../../../shared/services/settings_service.dart';
import '../../../util/format.dart';
import '../models/compressed_video_model.dart';
import '../widgets/video_history_card.dart';
import 'video_player_page.dart';

/// Saved Files page, replicating the original's VideoHistoryPage
/// (Play screenshot): header with the green check + "N File Saved",
/// one card per video (thumbnail, name, sizes, path, five actions),
/// and the bottom bar "Share All / Delete All / Rate App".
class VideoHistoryPage extends StatelessWidget {
  final SettingsService settings;
  const VideoHistoryPage({super.key, required this.settings});

  static const _playUrl =
      'https://play.google.com/store/apps/details?id=app.videocompressor.fa';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(S.savedFiles)),
      body: AnimatedBuilder(
        animation: settings,
        builder: (context, _) {
          final items = settings.history;
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.video_library_outlined,
                      size: 56,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white24
                          : Colors.black26,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      S.noSavedVideos,
                      style: const TextStyle(
                        fontFamily: 'Vazirmatn',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      S.emptyHistoryHint,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Vazirmatn',
                        fontSize: 13,
                        color:
                            Theme.of(context).brightness == Brightness.dark
                                ? Colors.white54
                                : Colors.black54,
                        height: 1.7,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Color(0xFF6CEB71),
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${faNumber(items.length)} ${S.fileSavedCount}',
                      style: const TextStyle(
                        fontFamily: 'Vazirmatn',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6CEB71),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final video = items[i];
                    return VideoHistoryCard(
                      video: video,
                      onPlay: () => _openPlayer(context, video),
                      onRename: () => _rename(context, video),
                      onSaveToGallery: () =>
                          _saveToGallery(context, video),
                      onShare: () => SharePlus.instance.share(
                        ShareParams(files: [XFile(video.path)]),
                      ),
                      onDelete: () => _deleteOne(context, video),
                    );
                  },
                ),
              ),
              const Divider(height: 1),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _BottomAction(
                        icon: Icons.share,
                        label: S.shareAll,
                        onTap: () {
                          SharePlus.instance.share(
                            ShareParams(
                              files: items
                                  .map((v) => XFile(v.path))
                                  .toList(),
                            ),
                          );
                        },
                      ),
                      _BottomAction(
                        icon: Icons.delete_outline,
                        label: S.deleteAll,
                        onTap: () => _deleteAll(context, items),
                      ),
                      _BottomAction(
                        icon: Icons.star_border,
                        label: S.rateApp,
                        onTap: () async {
                          final uri = Uri.parse(_playUrl);
                          await launchUrl(
                            uri,
                            mode: LaunchMode.externalApplication,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openPlayer(BuildContext context, CompressedVideoModel video) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VideoPlayerPage(
          path: video.path,
          model: video,
          settings: settings,
        ),
      ),
    );
  }

  Future<void> _rename(
    BuildContext context,
    CompressedVideoModel video,
  ) async {
    final controller =
        TextEditingController(text: video.name);
    final newName = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(S.rename,
              style: const TextStyle(fontFamily: 'Vazirmatn')),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(S.cancel,
                  style: const TextStyle(fontFamily: 'Vazirmatn')),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.of(context).pop(controller.text.trim()),
              child: Text(S.save,
                  style: const TextStyle(fontFamily: 'Vazirmatn')),
            ),
          ],
        );
      },
    );
    if (newName == null || newName.isEmpty || newName == video.name) {
      return;
    }
    try {
      final dir = File(video.path).parent;
      final newPath = '${dir.path}/$newName';
      await File(video.path).rename(newPath);
      await settings.renameInHistory(
        video.id,
        newName,
        newPath: newPath,
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(S.errorRenaming,
                style: const TextStyle(fontFamily: 'Vazirmatn')),
          ),
        );
      }
    }
  }

  Future<void> _saveToGallery(
    BuildContext context,
    CompressedVideoModel video,
  ) async {
    final status = await Permission.videos.request();
    if (!status.isGranted && !status.isLimited) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(S.galleryPermissionDenied,
                style: const TextStyle(fontFamily: 'Vazirmatn')),
          ),
        );
      }
      return;
    }
    try {
      await Gal.putVideo(video.path);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(S.videoSavedToGallery,
                style: const TextStyle(fontFamily: 'Vazirmatn')),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(S.errorSavingToGallery,
                style: const TextStyle(fontFamily: 'Vazirmatn')),
          ),
        );
      }
    }
  }

  Future<void> _deleteOne(
    BuildContext context,
    CompressedVideoModel video,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(S.deleteVideo,
              style: const TextStyle(fontFamily: 'Vazirmatn')),
          content: Text(S.deleteThisVideoQ,
              style: const TextStyle(fontFamily: 'Vazirmatn')),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(S.cancel,
                  style: const TextStyle(fontFamily: 'Vazirmatn')),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(S.delete,
                  style: const TextStyle(fontFamily: 'Vazirmatn')),
            ),
          ],
        );
      },
    );
    if (ok == true) {
      try {
        await File(video.path).delete();
      } catch (_) {}
      await settings.removeFromHistory(video.id);
    }
  }

  Future<void> _deleteAll(
    BuildContext context,
    List<CompressedVideoModel> items,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(S.deleteAll,
              style: const TextStyle(fontFamily: 'Vazirmatn')),
          content: Text(S.deleteAllQ,
              style: const TextStyle(fontFamily: 'Vazirmatn')),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(S.cancel,
                  style: const TextStyle(fontFamily: 'Vazirmatn')),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(S.delete,
                  style: const TextStyle(fontFamily: 'Vazirmatn')),
            ),
          ],
        );
      },
    );
    if (ok == true) {
      for (final v in items) {
        try {
          await File(v.path).delete();
        } catch (_) {}
      }
      await settings.clearHistory();
    }
  }
}

class _BottomAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _BottomAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).brightness == Brightness.dark
        ? Colors.white70
        : Colors.black54;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Vazirmatn',
                fontSize: 13,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
