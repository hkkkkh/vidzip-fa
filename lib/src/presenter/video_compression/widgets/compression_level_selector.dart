import 'package:flutter/material.dart';

import '../../../l10n/strings.dart';
import '../services/video_compression_service.dart';
import 'compression_mode_tabs.dart';

/// "Compression amount": Low / Medium / High pills (original's
/// CompressionLevelSelector).
class CompressionLevelSelector extends StatelessWidget {
  final CompressionLevel level;
  final ValueChanged<CompressionLevel> onChanged;

  const CompressionLevelSelector({
    super.key,
    required this.level,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final levels = [
      (CompressionLevel.low, S.low),
      (CompressionLevel.medium, S.medium),
      (CompressionLevel.high, S.high),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.compressionAmount,
          style: TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 14,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white70
                : Colors.black54,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (var i = 0; i < levels.length; i++) ...[
              Expanded(
                child: Center(
                  child: OptionPill(
                    label: levels[i].$2,
                    selected: level == levels[i].$1,
                    onTap: () => onChanged(levels[i].$1),
                  ),
                ),
              ),
              if (i < levels.length - 1) const SizedBox(width: 8),
            ],
          ],
        ),
      ],
    );
  }
}
