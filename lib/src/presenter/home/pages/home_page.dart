import 'package:flutter/material.dart';

import '../../../l10n/strings.dart';
import '../../../shared/services/settings_service.dart';
import '../../../util/app_theme.dart';
import '../../../util/format.dart';
import '../../video_compression/controllers/video_compression_controller.dart';
import '../../video_compression/pages/video_compression_page.dart';
import '../../video_compression/pages/video_history_page.dart';
import '../../settings/pages/settings_page.dart';

/// Home page, replicating the original's home screen (user's screenshot):
/// app bar title + gear, big dark-green hero card with the video+gear
/// icon, title, subtitle and the light-green "Compress Videos" pill,
/// then the outlined "History" pill. The stats card (from the Play
/// feature graphic) only appears when there is history to show.
class HomePage extends StatelessWidget {
  final SettingsService settings;
  final VideoCompressionController compression;

  const HomePage({
    super.key,
    required this.settings,
    required this.compression,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(S.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: S.settings,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SettingsPage(settings: settings),
                ),
              );
            },
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: settings,
        builder: (context, _) {
          final hasHistory = settings.totalVideos > 0;
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _HeroCard(
                  onCompress: () => _pickAndOpen(context),
                ),
                if (hasHistory) ...[
                  const SizedBox(height: 16),
                  _StatsCard(settings: settings),
                ],
                const SizedBox(height: 16),
                _HistoryButton(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            VideoHistoryPage(settings: settings),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _pickAndOpen(BuildContext context) async {
    // The original offers the choice (its l10n has both
    // "Select Video" and "Select Multiple").
    final allowMultiple = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(S.compressVideos,
              style: const TextStyle(fontFamily: 'Vazirmatn')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(S.selectVideo,
                    style: const TextStyle(fontFamily: 'Vazirmatn')),
                onTap: () => Navigator.of(context).pop(false),
              ),
              ListTile(
                title: Text(S.selectMultiple,
                    style: const TextStyle(fontFamily: 'Vazirmatn')),
                onTap: () => Navigator.of(context).pop(true),
              ),
            ],
          ),
        );
      },
    );
    if (allowMultiple == null) return;
    final picked = await compression.pickVideos(
      allowMultiple: allowMultiple,
    );
    if (!picked) return;
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VideoCompressionPage(controller: compression),
      ),
    );
  }
}

/// The big dark-green hero card of the original's home screen.
class _HeroCard extends StatelessWidget {
  final VoidCallback onCompress;

  const _HeroCard({required this.onCompress});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 36, 24, 28),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          const _VideoGearIcon(size: 84),
          const SizedBox(height: 24),
          const Text(
            S.appName,
            style: TextStyle(
              fontFamily: 'Vazirmatn',
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            S.homeSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Vazirmatn',
              fontSize: 14,
              color: Colors.white.withOpacity(0.65),
              height: 1.6,
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onCompress,
              icon: const Icon(Icons.compress, size: 20),
              label: Text(S.compressVideos),
            ),
          ),
        ],
      ),
    );
  }
}

/// Video camera outline + gear, as in the original's hero card:
/// a light-green rounded-rectangle outline with a play triangle,
/// and a gear overlapping its bottom corner.
class _VideoGearIcon extends StatelessWidget {
  final double size;
  const _VideoGearIcon({required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _VideoOutlinePainter(),
          ),
          Positioned(
            right: -6,
            bottom: -4,
            child: Icon(
              Icons.settings,
              size: size * 0.42,
              color: AppColors.accentLight,
            ),
          ),
        ],
      ),
    );
  }
}

class _VideoOutlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.accentLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.045
      ..strokeJoin = StrokeJoin.round;
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.06,
        size.height * 0.16,
        size.width * 0.72,
        size.height * 0.60,
      ),
      Radius.circular(size.width * 0.08),
    );
    canvas.drawRRect(body, paint);
    final fill = Paint()
      ..color = AppColors.accentLight
      ..style = PaintingStyle.fill;
    final triangle = Path()
      ..moveTo(size.width * 0.33, size.height * 0.30)
      ..lineTo(size.width * 0.33, size.height * 0.62)
      ..lineTo(size.width * 0.55, size.height * 0.46)
      ..close();
    canvas.drawPath(triangle, fill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Stats card from the Play feature graphic: total videos and
/// total space saved. Shown only when history is non-empty.
class _StatsCard extends StatelessWidget {
  final SettingsService settings;
  const _StatsCard({required this.settings});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: _Stat(
              icon: Icons.video_collection_outlined,
              value: faNumber(settings.totalVideos),
              label: S.totalVideos,
            ),
          ),
          Container(
            width: 1,
            height: 40,
            color: isDark ? Colors.white12 : Colors.black12,
          ),
          Expanded(
            child: _Stat(
              icon: Icons.layers_outlined,
              value: formatBytesShort(settings.totalSpaceSaved),
              label: S.totalSpaceSaved,
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const _Stat({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        Icon(
          icon,
          size: 20,
          color: isDark ? AppColors.accentLight : AppColors.brand,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 12,
            color: isDark ? Colors.white54 : Colors.black54,
          ),
        ),
      ],
    );
  }
}

/// Full-width outlined "History" pill, as on the original's home screen.
class _HistoryButton extends StatelessWidget {
  final VoidCallback onTap;
  const _HistoryButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: const Icon(Icons.history, size: 20),
      label: Text(
        S.history,
        style: TextStyle(
          fontFamily: 'Vazirmatn',
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.accentLight
              : AppColors.brand,
        ),
      ),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 13),
      ),
    );
  }
}
