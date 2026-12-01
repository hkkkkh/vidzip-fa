import 'package:flutter/material.dart';

import '../../../l10n/strings.dart';
import '../services/video_compression_service.dart';

/// The three mode tabs of the original's compression page:
/// Quick compress / File size / Resolution.
class CompressionModeTabs extends StatelessWidget {
  final CompressionMode mode;
  final ValueChanged<CompressionMode> onChanged;

  const CompressionModeTabs({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final modes = [
      (CompressionMode.quick, S.quickCompress),
      (CompressionMode.fileSize, S.fileSizeTab),
      (CompressionMode.resolution, S.resolutionTab),
    ];
    return TabBar(
      onTap: (i) => onChanged(modes[i].$1),
      tabs: modes.map((m) => Tab(text: m.$2)).toList(),
    );
  }
}

/// A selectable pill, as used by all the original's selectors.
class OptionPill extends StatelessWidget {
  final String label;
  final String? subLabel;
  final bool selected;
  final VoidCallback onTap;
  final Widget? leading;

  const OptionPill({
    super.key,
    required this.label,
    this.subLabel,
    required this.selected,
    required this.onTap,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFFA5D498)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected
                ? const Color(0xFFA5D498)
                : (isDark ? Colors.white38 : Colors.black26),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: 5),
            ],
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 14,
                    fontWeight:
                        selected ? FontWeight.w700 : FontWeight.w400,
                    color: selected
                        ? const Color(0xFF10210C)
                        : (isDark ? Colors.white70 : Colors.black87),
                  ),
                ),
                if (subLabel != null)
                  Text(
                    subLabel!,
                    style: TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 11,
                      color: selected
                          ? const Color(0xFF10210C).withOpacity(0.75)
                          : (isDark ? Colors.white54 : Colors.black54),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
