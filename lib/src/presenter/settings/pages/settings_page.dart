import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../l10n/strings.dart';
import '../../../shared/services/settings_service.dart';
import '../../../util/app_theme.dart';
import '../../../util/format.dart';

/// Settings page, replicating the original's Settings screen
/// (user's screenshot): header with back arrow, then the sections
/// Appearance (Theme), Language (Language), About (Privacy Policy,
/// Rate App). The green PREMIUM VERSION card is omitted — the clone
/// has no paid tier. Theme, Language (Persian only), Privacy Policy
/// and Rate App rows keep the original's style.
class SettingsPage extends StatelessWidget {
  final SettingsService settings;
  const SettingsPage({super.key, required this.settings});

  static const _playUrl =
      'https://play.google.com/store/apps/details?id=app.videocompressor.fa';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(S.settings),
      ),
      body: AnimatedBuilder(
        animation: settings,
        builder: (context, _) {
          final themeLabel = switch (settings.themeMode) {
            ThemeMode.light => S.light,
            ThemeMode.dark => S.dark,
            ThemeMode.system => S.system,
          };
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              _SectionHeader(S.appearance),
              _Row(
                icon: const _BadgeAIcon(),
                title: S.theme,
                subtitle: themeLabel,
                onTap: () => _pickTheme(context),
              ),
              const _SectionDivider(),
              _SectionHeader(S.language),
              _Row(
                icon: const Icon(Icons.language, size: 26),
                title: S.language,
                subtitle: S.persian,
                onTap: () => _pickLanguage(context),
              ),
              const _SectionDivider(),
              _SectionHeader(S.about),
              _Row(
                icon: const Icon(Icons.privacy_tip_outlined, size: 26),
                title: S.privacyPolicy,
                onTap: () => _showPrivacyPolicy(context),
                showChevron: true,
              ),
              const Divider(height: 1),
              _Row(
                icon: const Icon(Icons.star_border, size: 26),
                title: S.rateApp,
                onTap: () => _openPlayPage(context),
                showChevron: true,
              ),
              const Divider(height: 1),
              _Row(
                icon: const Icon(Icons.share, size: 26),
                title: S.shareApp,
                onTap: () {
                  SharePlus.instance.share(
                    ShareParams(text: '${S.appName}\n$_playUrl'),
                  );
                },
                showChevron: true,
              ),
              const Divider(height: 1),
              _Row(
                icon: const Icon(Icons.info_outline, size: 26),
                title: S.version,
                subtitle: faDigits('1.0.0'),
              ),
              const Divider(height: 1),
              _Row(
                icon: const Icon(Icons.restart_alt, size: 26),
                title: S.resetSettings,
                onTap: () => _confirmReset(context),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _pickTheme(BuildContext context) async {
    final mode = await showDialog<ThemeMode>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(S.selectTheme,
              style: const TextStyle(fontFamily: 'Vazirmatn')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // The original's dialog options are the full sentences
              // ("Follow system theme" / "Always use dark/light theme").
              for (final e in [
                (ThemeMode.system, S.followSystemTheme),
                (ThemeMode.light, S.alwaysUseLightTheme),
                (ThemeMode.dark, S.alwaysUseDarkTheme),
              ])
                RadioListTile<ThemeMode>(
                  title: Text(e.$2,
                      style:
                          const TextStyle(fontFamily: 'Vazirmatn')),
                  value: e.$1,
                  groupValue: settings.themeMode,
                  onChanged: (v) => Navigator.of(context).pop(v),
                ),
            ],
          ),
        );
      },
    );
    if (mode != null) await settings.setThemeMode(mode);
  }

  Future<void> _pickLanguage(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(S.selectLanguage,
              style: const TextStyle(fontFamily: 'Vazirmatn')),
          content: RadioListTile<String>(
            title: Text(S.persian,
                style: const TextStyle(fontFamily: 'Vazirmatn')),
            value: 'fa',
            groupValue: 'fa',
            onChanged: (_) => Navigator.of(context).pop(),
          ),
        );
      },
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(S.privacyPolicy,
              style: const TextStyle(fontFamily: 'Vazirmatn')),
          content: Text(
            S.privacyPolicyText,
            style: const TextStyle(fontFamily: 'Vazirmatn', height: 1.8),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(S.ok,
                  style: const TextStyle(fontFamily: 'Vazirmatn')),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openPlayPage(BuildContext context) async {
    final uri = Uri.parse(_playUrl);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(S.unknownError)),
        );
      }
    }
  }

  Future<void> _confirmReset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(S.resetSettings,
              style: const TextStyle(fontFamily: 'Vazirmatn')),
          content: Text(S.resetSettingsQ,
              style: const TextStyle(fontFamily: 'Vazirmatn')),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(S.cancel,
                  style: const TextStyle(fontFamily: 'Vazirmatn')),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(S.ok,
                  style: const TextStyle(fontFamily: 'Vazirmatn')),
            ),
          ],
        );
      },
    );
    if (ok == true) await settings.resetSettings();
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: isDark ? AppColors.accentLight : AppColors.brand,
        ),
      ),
    );
  }
}

class _SectionDivider extends StatelessWidget {
  const _SectionDivider();

  @override
  Widget build(BuildContext context) {
    return const Divider(height: 24);
  }
}

class _Row extends StatelessWidget {
  final Widget icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool showChevron;

  const _Row({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.showChevron = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = isDark ? Colors.white70 : Colors.black54;
    final titleColor = isDark ? Colors.white : Colors.black87;
    final subColor = isDark ? Colors.white54 : Colors.black54;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            SizedBox(
              width: 40,
              child: Center(
                child: IconTheme(
                  data: IconThemeData(color: iconColor, size: 26),
                  child: icon,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 16,
                      color: titleColor,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontFamily: 'Vazirmatn',
                        fontSize: 13,
                        color: subColor,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (showChevron)
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: isDark
                    ? Colors.white.withOpacity(0.6)
                    : Colors.black45,
              ),
          ],
        ),
      ),
    );
  }
}

/// The original's Theme row icon: a badge/rosette with the letter "A".
class _BadgeAIcon extends StatelessWidget {
  const _BadgeAIcon();

  @override
  Widget build(BuildContext context) {
    final color =
        IconTheme.of(context).color ?? Colors.white70;
    return Stack(
      alignment: Alignment.center,
      children: [
        Icon(Icons.settings_outlined, size: 30, color: color),
        Text(
          'A',
          style: TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: color.withOpacity(0.85),
          ),
        ),
      ],
    );
  }
}
