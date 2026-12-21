import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Paints the dock: a pill whose flat top edge dips into a round notch
/// under the create button, so the button sits in the notch.
///
/// The notch is a circle of [notchRadius] centred on the dock's top edge,
/// joined to the flat edge by small round fillets.
class NotchedDockPainter extends CustomPainter {
  const NotchedDockPainter({
    required this.color,
    required this.borderColor,
    required this.shadowColor,
    required this.notchRadius,
  });

  final Color color;
  final Color borderColor;

  /// Fully transparent skips the shadow (dark mode, where it would glow).
  final Color shadowColor;

  /// Radius of the notch around the create button.
  final double notchRadius;

  /// Radius of the soft curve where the notch meets the flat edge.
  static const double _fillet = 12;

  Path _path(Size size) {
    final w = size.width;
    final h = size.height;
    final r = h / 2;
    final cx = w / 2;
    final big = notchRadius;
    const f = _fillet;
    // The fillet circle touches the flat edge and the notch circle.
    final dx = math.sqrt(math.pow(big + f, 2) - f * f);
    final scale = big / (big + f);
    final left = Offset(cx - dx * scale, f * scale);
    final right = Offset(cx + dx * scale, f * scale);
    return Path()
      ..moveTo(r, 0)
      ..lineTo(cx - dx, 0)
      ..arcToPoint(left, radius: const Radius.circular(f))
      ..arcToPoint(right, radius: Radius.circular(big), clockwise: false)
      ..arcToPoint(Offset(cx + dx, 0), radius: const Radius.circular(f))
      ..lineTo(w - r, 0)
      ..arcToPoint(Offset(w - r, h), radius: Radius.circular(r))
      ..lineTo(r, h)
      ..arcToPoint(Offset(r, 0), radius: Radius.circular(r))
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = _path(size);
    if (shadowColor.a > 0) canvas.drawShadow(path, shadowColor, 10, false);
    canvas
      ..drawPath(path, Paint()..color = color)
      ..drawPath(
        path,
        Paint()
          ..color = borderColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
  }

  @override
  bool shouldRepaint(NotchedDockPainter old) =>
      old.color != color ||
      old.borderColor != borderColor ||
      old.shadowColor != shadowColor ||
      old.notchRadius != notchRadius;
}
