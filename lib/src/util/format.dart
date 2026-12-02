import '../l10n/strings.dart';

/// Persian digits and full unit words (بایت/کیلوبایت/مگابایت/گیگابایت).
/// In the English locale digits and units stay Latin.
String faDigits(String input) {
  if (S.locale != 'fa') return input;
  const en = '0123456789.';
  const fa = '۰۱۲۳۴۵۶۷۸۹٫';
  final out = StringBuffer();
  for (final ch in input.split('')) {
    final i = en.indexOf(ch);
    out.write(i >= 0 ? fa[i] : ch);
  }
  return out.toString();
}

String formatBytes(int bytes, {bool persianDigits = true}) {
  String text;
  if (bytes < 1024) {
    text = '$bytes ${S.byte}';
  } else if (bytes < 1024 * 1024) {
    text = '${(bytes / 1024).toStringAsFixed(1)} ${S.kiloByte}';
  } else if (bytes < 1024 * 1024 * 1024) {
    text = '${(bytes / (1024 * 1024)).toStringAsFixed(1)} ${S.megaByte}';
  } else {
    text =
        '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} ${S.gigaByte}';
  }
  return persianDigits ? faDigits(text) : text;
}

/// Short size label like the original's badges ("20.7 MB") —
/// in full Persian words with Persian digits, per the brief
/// (بایت/کیلوبایت/مگابایت/گیگابایت).
String formatBytesShort(int bytes) => formatBytes(bytes);

String formatDuration(Duration d) {
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  final h = d.inHours;
  final text = h > 0 ? '$h:$m:$s' : '$m:$s';
  return faDigits(text);
}

String faNumber(num n) => faDigits(n.toString());
