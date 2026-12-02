import 'package:flutter/material.dart';

import '../../../l10n/strings.dart';
import '../../../shared/services/settings_service.dart';
import '../../../util/app_theme.dart';
import '../../../util/format.dart';

/// Settings page, replicating the original's Settings screen
/// (user's screenshot): header with back arrow, then the sections
/// Appearance (Theme), Language (Language), About (Version only —
/// the user asked Privacy Policy / Rate App / Share App removed).
/// The green PREMIUM VERSION card is omitted — the clone has no
/// paid tier. Theme, Language (Persian only) and Version rows keep
/// the original's style.
class SettingsPage extends StatelessWidget {
  final SettingsService settings;
  const SettingsPage({super.key, required this.settings});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(S.settings),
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
                subtitle: settings.language == 'en' ? 'English' : 'فارسی',
                onTap: () => _pickLanguage(context),
              ),
              const _SectionDivider(),
              _SectionHeader(S.about),
              _Row(
                icon: const Icon(Icons.info_outline, size: 26),
                title: S.version,
                subtitle: faDigits('1.0.0'),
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
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Language names are shown in their own language.
              for (final e in [('fa', 'فارسی'), ('en', 'English')])
                RadioListTile<String>(
                  title: Text(e.$2,
                      style:
                          const TextStyle(fontFamily: 'Vazirmatn')),
                  value: e.$1,
                  groupValue: settings.language,
                  onChanged: (v) async {
                    if (v != null) await settings.setLanguage(v);
                    if (context.mounted) Navigator.of(context).pop();
                  },
                ),
            ],
          ),
        );
      },
    );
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
