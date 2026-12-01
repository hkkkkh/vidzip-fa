import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';

import '../../../l10n/strings.dart';
import '../../../shared/services/settings_service.dart';
import '../../../util/format.dart';
import '../models/compressed_video_model.dart';

/// Full-screen video player + detail view for a video.
/// Used both for previewing the picked video and for opening a history
/// entry (the original's history "detail": play, rename, save to
/// gallery, share, delete, with name, sizes and path shown).
class VideoPlayerPage extends StatefulWidget {
  final String path;
  final CompressedVideoModel? model;
  final SettingsService? settings;

  const VideoPlayerPage({
    super.key,
    required this.path,
    this.model,
    this.settings,
  });

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  late final VideoPlayerController _controller;
  bool _initialized = false;
  String? _error;
  CompressedVideoModel? _model;

  @override
  void initState() {
    super.initState();
    _model = widget.model;
    _controller = VideoPlayerController.file(File(widget.path))
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() => _initialized = true);
        _controller.play();
      }).catchError((Object e) {
        if (!mounted) return;
        setState(() => _error = S.couldNotOpenVideo);
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = _model?.name ?? widget.path.split('/').last;
    final sizes = _model == null
        ? null
        : '${formatBytes(_model!.originalSize)} → ${formatBytes(_model!.compressedSize)}';
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          name,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 15),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: _error != null
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Vazirmatn',
                          color: Colors.white70,
                        ),
                      ),
                    )
                  : _initialized
                      ? GestureDetector(
                          onTap: () {
                            setState(() {
                              _controller.value.isPlaying
                                  ? _controller.pause()
                                  : _controller.play();
                            });
                          },
                          child: AspectRatio(
                            aspectRatio: _controller.value.aspectRatio,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                VideoPlayer(_controller),
                                if (!_controller.value.isPlaying)
                                  const Icon(
                                    Icons.play_circle_filled,
                                    size: 64,
                                    color: Colors.white70,
                                  ),
                              ],
                            ),
                          ),
                        )
                      : const CircularProgressIndicator(),
            ),
          ),
          if (_initialized)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: VideoProgressIndicator(
                _controller,
                allowScrubbing: true,
                colors: const VideoProgressColors(
                  playedColor: Color(0xFF6CEB71),
                  backgroundColor: Colors.white24,
                ),
              ),
            ),
          Container(
            color: Theme.of(context).scaffoldBackgroundColor,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (sizes != null)
                  Text(
                    sizes,
                    style: const TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 13,
                    ),
                  ),
                if (_model != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    _model!.path,
                    style: TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 11,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white38
                          : Colors.black38,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _Action(
                      icon: Icons.play_arrow,
                      label: S.play,
                      onTap: () {
                        _controller.seekTo(Duration.zero);
                        _controller.play();
                        setState(() {});
                      },
                    ),
                    if (_model != null)
                      _Action(
                        icon: Icons.edit,
                        label: S.rename,
                        onTap: () => _rename(),
                      ),
                    _Action(
                      icon: Icons.file_download,
                      label: S.saveToGallery,
                      onTap: () => _saveToGallery(),
                    ),
                    _Action(
                      icon: Icons.share,
                      label: S.share,
                      onTap: () => SharePlus.instance.share(
                        ShareParams(files: [XFile(widget.path)]),
                      ),
                    ),
                    if (_model != null)
                      _Action(
                        icon: Icons.delete_outline,
                        label: S.delete,
                        onTap: () => _delete(),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _rename() async {
    final settings = widget.settings;
    final model = _model;
    if (settings == null || model == null) return;
    final controller =
        TextEditingController(text: model.name);
    final newName = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(S.rename,
              style: const TextStyle(fontFamily: 'Vazirmatn')),
          content: TextField(controller: controller),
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
    if (newName == null || newName.isEmpty || newName == model.name) return;
    try {
      final dir = File(model.path).parent;
      final newPath = '${dir.path}/$newName';
      await File(model.path).rename(newPath);
      await settings.renameInHistory(
        model.id,
        newName,
        newPath: newPath,
      );
      if (mounted) {
        setState(() {
          _model = model.copyWith(name: newName, path: newPath);
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(S.errorRenaming,
                style: const TextStyle(fontFamily: 'Vazirmatn')),
          ),
        );
      }
    }
  }

  Future<void> _saveToGallery() async {
    final status = await Permission.videos.request();
    if (!status.isGranted && !status.isLimited) {
      if (mounted) {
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
      await Gal.putVideo(widget.path);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(S.videoSavedToGallery,
                style: const TextStyle(fontFamily: 'Vazirmatn')),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(S.errorSavingToGallery,
                style: const TextStyle(fontFamily: 'Vazirmatn')),
          ),
        );
      }
    }
  }

  Future<void> _delete() async {
    final settings = widget.settings;
    final model = _model;
    if (settings == null || model == null) return;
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
        await File(model.path).delete();
      } catch (_) {}
      await settings.removeFromHistory(model.id);
      if (mounted) Navigator.of(context).pop();
    }
  }
}

class _Action extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _Action({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20),
            const SizedBox(height: 3),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Vazirmatn',
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
