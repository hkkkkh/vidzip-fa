import 'package:flutter/material.dart';

/// Redrawn launcher glyph, faithful to the original icon's composition
/// (sampled from its own PNG, not copied): a white rounded-square video
/// camera with a triangular lens on the side and a green double-headed
/// arrow inside. Drawn fresh with canvas paths.
class AppIconPainter extends CustomPainter {
  final Color cameraColor;
  final Color arrowColor;

  const AppIconPainter({
    this.cameraColor = Colors.white,
    this.arrowColor = const Color(0xFF4CAF50),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    // Camera body: rounded square, left ~78% of the width.
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.06, h * 0.22, w * 0.66, h * 0.56),
      Radius.circular(w * 0.09),
    );
    final camPaint = Paint()..color = cameraColor;
    canvas.drawRRect(body, camPaint);
    // Lens: triangle on the right side.
    final lens = Path()
      ..moveTo(w * 0.72, h * 0.36)
      ..lineTo(w * 0.94, h * 0.50)
      ..lineTo(w * 0.72, h * 0.64)
      ..close();
    canvas.drawPath(lens, camPaint);
    // Double-headed arrow inside the body (green).
    final arrowPaint = Paint()
      ..color = arrowColor
      ..style = PaintingStyle.fill;
    final cy = h * 0.50;
    final barH = h * 0.085;
    // Horizontal bar.
    canvas.drawRect(
      Rect.fromLTWH(w * 0.24, cy - barH / 2, w * 0.30, barH),
      arrowPaint,
    );
    // Left arrowhead.
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.24, cy - h * 0.115)
        ..lineTo(w * 0.24, cy + h * 0.115)
        ..lineTo(w * 0.115, cy)
        ..close(),
      arrowPaint,
    );
    // Right arrowhead.
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.54, cy - h * 0.115)
        ..lineTo(w * 0.54, cy + h * 0.115)
        ..lineTo(w * 0.665, cy)
        ..close(),
      arrowPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class AppIconWidget extends StatelessWidget {
  final double size;
  const AppIconWidget({super.key, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: const AppIconPainter()),
    );
  }
}
