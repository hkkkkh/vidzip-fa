import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';

import '../../../l10n/strings.dart';
import '../../../util/app_theme.dart';
import '../../../util/format.dart';
import '../controllers/video_compression_controller.dart';
import '../services/video_compression_service.dart';
import '../widgets/compression_level_selector.dart';
import '../widgets/file_size_selector.dart';
import '../widgets/resolution_selector.dart';
import '../widgets/video_preview.dart';
import '../widgets/video_thumbnail_card.dart';
import 'video_history_page.dart';
import 'video_player_page.dart';

/// The compression page, replicating the original's VideoCompressionPage
/// (Play screenshots): app bar with back arrow + "Compress Video",
/// video preview card with the size badge, the three mode tabs
/// (Quick compress / File size / Resolution), the selectors, and the
/// light-green "Save" pill at the bottom. Batch videos appear as a
/// thumbnail strip above the preview.
class VideoCompressionPage extends StatefulWidget {
  final VideoCompressionController controller;
  const VideoCompressionPage({super.key, required this.controller});

  @override
  State<VideoCompressionPage> createState() => _VideoCompressionPageState();
}

class _VideoCompressionPageState extends State<VideoCompressionPage> {
  bool _progressShown = false;
  bool _resultShown = false;

  VideoCompressionController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    c.addListener(_onControllerChanged);
  }

  
  void _onControllerChanged() {
    if (c.status == CompressionStatus.loading && !_progressShown) {
      _progressShown = true;
      _resultShown = false;
      _showProgressDialog();
    }
    if (c.status == CompressionStatus.completed && !_resultShown) {
      _resultShown = true;
      if (_progressShown) {
        Navigator.of(context, rootNavigator: true).pop();
        _progressShown = false;
      }
      _showResultDialog();
    }
    if (c.status == CompressionStatus.error && _progressShown) {
      Navigator.of(context, rootNavigator: true).pop();
      _progressShown = false;
      if (c.errorMessage != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(c.errorMessage!)),
        );
      }
    }
  }

  @override
  void dispose() {
    c.removeListener(_onControllerChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final video = c.currentVideo;
        if (video == null) {
          return Scaffold(
            appBar: AppBar(title: Text(S.appName)),
            body: Center(
              child: Text(S.couldNotOpenVideo,
                  style: const TextStyle(fontFamily: 'Vazirmatn')),
            ),
          );
        }
        return Scaffold(
          appBar: AppBar(title: Text(S.appName)),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (c.videos.length > 1) ...[
                  _BatchStrip(controller: c),
                  const SizedBox(height: 12),
                ],
                VideoPreview(
                  info: video,
                  estimatedSize: c.estimatedSize,
                  onPlay: () => _openPlayer(video.path),
                ),
                const SizedBox(height: 16),
                _ModeTabs(
                  mode: c.job.mode,
                  onChanged: (m) => c.setJob(c.job.copyWith(mode: m)),
                ),
                const SizedBox(height: 16),
                _buildTabContent(),
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding:
                  const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Center(
                child: SizedBox(
                  width: 160,
                  child: ElevatedButton.icon(
                    onPressed:
                        c.isCompressing ? null : () => c.startCompression(),
                    icon: const Icon(Icons.save, size: 20),
                    label: Text(S.save),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTabContent() {
    final job = c.job;
    return switch (job.mode) {
      CompressionMode.quick => CompressionLevelSelector(
          level: job.level,
          onChanged: (l) => c.setJob(job.copyWith(level: l)),
        ),
      CompressionMode.fileSize => FileSizeSelector(
          targetBytes: job.targetBytes,
          onChanged: (b) => c.setJob(job.copyWith(targetBytes: b)),
          onCustom: () async {
            final bytes = await showDialog<int>(
              context: context,
              builder: (_) => CustomSizeDialog(
                initialMb: (job.targetBytes / (1024 * 1024)).round(),
              ),
            );
            if (bytes != null) {
              c.setJob(job.copyWith(targetBytes: bytes));
            }
          },
        ),
      CompressionMode.resolution => ResolutionSelector(
          height: job.outHeight,
          onChanged: (h) => c.setJob(job.copyWith(outHeight: h)),
        ),
    };
  }

  void _openPlayer(String path) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => VideoPlayerPage(path: path)),
    );
  }

  void _showProgressDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AnimatedBuilder(
          animation: c,
          builder: (context, _) {
            final total = c.videos.length;
            final current = c.currentIndex + 1;
            final pct = (c.progress * 100).round();
            return AlertDialog(
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 8),
                  SizedBox(
                    width: 56,
                    height: 56,
                    child: CircularProgressIndicator(
                      value: c.progress <= 0 ? null : c.progress,
                      strokeWidth: 4,
                      color: AppColors.brightGreen,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${S.compressing} ${faDigits('$current/$total')}...',
                    style: const TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${faDigits('$pct')}٪',
                    style: const TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brightGreen,
                    ),
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: c.progress,
                    color: AppColors.brightGreen,
                    minHeight: 5,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await c.cancelCompression();
                      if (context.mounted) {
                        Navigator.of(context, rootNavigator: true).pop();
                        _progressShown = false;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(S.compressionCancelled,
                                style: const TextStyle(
                                    fontFamily: 'Vazirmatn')),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.close, size: 18),
                    label: Text(S.cancel),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showResultDialog() {
    final result = c.lastResult;
    if (result == null) return;
    final savedPct = result.originalSize > 0
        ? ((result.originalSize - result.compressedSize) /
                result.originalSize *
                100)
            .round()
        : 0;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle,
                size: 56,
                color: AppColors.brightGreen,
              ),
              const SizedBox(height: 12),
              Text(
                S.videoCompressed,
                style: const TextStyle(
                  fontFamily: 'Vazirmatn',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '${formatBytes(result.originalSize)} → ${formatBytes(result.compressedSize)}',
                style: const TextStyle(
                  fontFamily: 'Vazirmatn',
                  fontSize: 14,
                  color: AppColors.accentLight,
                ),
              ),
              Text(
                '${faDigits('$savedPct')}٪ کمتر',
                style: TextStyle(
                  fontFamily: 'Vazirmatn',
                  fontSize: 13,
                  color: Colors.white.withOpacity(0.6),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _saveToGallery(result.path),
                  icon: const Icon(Icons.file_download, size: 18),
                  label: Text(S.saveToGallery),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    SharePlus.instance.share(
                      ShareParams(files: [XFile(result.path)]),
                    );
                  },
                  icon: const Icon(Icons.share, size: 18),
                  label: Text(S.share),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _openPlayer(result.path);
                  },
                  icon: const Icon(Icons.play_arrow, size: 18),
                  label: Text(S.play),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => VideoHistoryPage(
                        settings: c.settings,
                      ),
                    ),
                  );
                },
                child: Text(S.viewInHistory,
                    style: const TextStyle(fontFamily: 'Vazirmatn')),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveToGallery(String path) async {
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
      await Gal.putVideo(path);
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
}

/// Horizontal strip of the batch queue (selected video highlighted).
class _BatchStrip extends StatelessWidget {
  final VideoCompressionController controller;
  const _BatchStrip({required this.controller});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: controller.videos.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final v = controller.videos[i];
          final selected = i == controller.currentIndex;
          return GestureDetector(
            onTap: () => controller.selectVideo(i),
            child: Container(
              width: 96,
              decoration: BoxDecoration(
                border: Border.all(
                  color: selected
                      ? AppColors.brightGreen
                      : Colors.transparent,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: VideoThumbnailCard(
                  videoPath: v.path,
                  duration: v.duration,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The three mode tabs (Quick / File size / Resolution), same look as the
/// original's TabBar: labels in a row, selected one green with a green
/// underline. Plain tap row on purpose — no animation controller — so the
/// options can never fail to draw.
class _ModeTabs extends StatelessWidget {
  final CompressionMode mode;
  final ValueChanged<CompressionMode> onChanged;
  const _ModeTabs({required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final labels = {
      CompressionMode.quick: S.quickCompress,
      CompressionMode.fileSize: S.fileSizeTab,
      CompressionMode.resolution: S.resolutionTab,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: CompressionMode.values.map((m) {
            final selected = m == mode;
            return Expanded(
              child: InkWell(
                onTap: () => onChanged(m),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    labels[m]!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 15,
                      fontWeight:
                          selected ? FontWeight.bold : FontWeight.normal,
                      color: selected
                          ? AppColors.brand
                          : Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        Row(
          children: CompressionMode.values.map((m) {
            return Expanded(
              child: Container(
                height: 2,
                color: m == mode
                    ? AppColors.brand
                    : Theme.of(context).dividerColor,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
