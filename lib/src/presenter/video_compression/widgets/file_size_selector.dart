import 'package:flutter/material.dart';

import '../../../l10n/strings.dart';
import '../../../util/format.dart';
import 'compression_mode_tabs.dart';

/// Target file size pills, as the original's FileSizeSelector:
/// 25 mB (Gmail, Yahoo) / 16 mB (WhatsApp) / 10 mB (Outlook) / Custom.
class FileSizeSelector extends StatelessWidget {
  final int targetBytes;
  final ValueChanged<int> onChanged;
  final VoidCallback onCustom;

  const FileSizeSelector({
    super.key,
    required this.targetBytes,
    required this.onChanged,
    required this.onCustom,
  });

  static const int mb25 = 25 * 1024 * 1024;
  static const int mb16 = 16 * 1024 * 1024;
  static const int mb10 = 10 * 1024 * 1024;

  @override
  Widget build(BuildContext context) {
    final presets = [
      (mb25, faDigits('25'), S.gmailYahoo),
      (mb16, faDigits('16'), S.whatsapp),
      (mb10, faDigits('10'), S.outlook),
    ];
    final isCustom =
        targetBytes != mb25 && targetBytes != mb16 && targetBytes != mb10;
    // Wrap: the full Persian labels ("۲۵ مگابایت") are wider than the
    // original's short "25 mB", so the row may need two lines on
    // narrow phones.
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final p in presets)
          OptionPill(
            label: '${p.$2} ${S.megaByte}',
            subLabel: p.$3,
            selected: targetBytes == p.$1,
            onTap: () => onChanged(p.$1),
          ),
        OptionPill(
          label: S.custom,
          selected: isCustom,
          leading: const Icon(Icons.edit, size: 14),
          onTap: onCustom,
        ),
      ],
    );
  }
}

/// Custom target size dialog (original's "Custom" pill opens this).
class CustomSizeDialog extends StatefulWidget {
  final int initialMb;
  const CustomSizeDialog({super.key, required this.initialMb});

  @override
  State<CustomSizeDialog> createState() => _CustomSizeDialogState();
}

class _CustomSizeDialogState extends State<CustomSizeDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        TextEditingController(text: (widget.initialMb).toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(S.customFileSize,
          style: const TextStyle(fontFamily: 'Vazirmatn')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(S.targetSizeHint,
              style: const TextStyle(fontFamily: 'Vazirmatn')),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              suffixText: S.megaByte,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(S.cancel,
              style: const TextStyle(fontFamily: 'Vazirmatn')),
        ),
        ElevatedButton(
          onPressed: () {
            final mb = int.tryParse(_controller.text.trim()) ?? 0;
            if (mb > 0) {
              Navigator.of(context).pop(mb * 1024 * 1024);
            }
          },
          child: Text(S.ok,
              style: const TextStyle(fontFamily: 'Vazirmatn')),
        ),
      ],
    );
  }
}
