import 'package:flutter/material.dart';

import 'compression_mode_tabs.dart';

/// Resolution pills, exactly as the original's ResolutionSelector:
/// 144p / 240p / 360p / 480p on the first row, 720p / 1080p on the second.
class ResolutionSelector extends StatelessWidget {
  final int height;
  final ValueChanged<int> onChanged;

  const ResolutionSelector({
    super.key,
    required this.height,
    required this.onChanged,
  });

  static const heights = [144, 240, 360, 480, 720, 1080];

  @override
  Widget build(BuildContext context) {
    Widget row(List<int> items) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            OptionPill(
              label: '${items[i]}p',
              selected: height == items[i],
              onTap: () => onChanged(items[i]),
            ),
            if (i < items.length - 1) const SizedBox(width: 10),
          ],
        ],
      );
    }

    return Column(
      children: [
        row(const [144, 240, 360, 480]),
        const SizedBox(height: 10),
        row(const [720, 1080]),
      ],
    );
  }
}
