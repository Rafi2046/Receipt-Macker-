import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Paints the dock: a pill whose flat top edge rises into a round cradle
/// around the create button, so the button sits in a raised bubble and the
/// page shows on both sides of it.
///
/// The cradle is a circle of [cradleRadius] centred on the dock's top edge,
/// joined to the flat edge by small round fillets. It draws above the
/// painter's box, by up to [cradleRadius].
class CradleDockPainter extends CustomPainter {
  const CradleDockPainter({
    required this.color,
    required this.borderColor,
    required this.shadowColor,
    required this.cradleRadius,
  });

  final Color color;
  final Color borderColor;

  /// Fully transparent skips the shadow (dark mode, where it would glow).
  final Color shadowColor;

  /// Radius of the raised circle around the create button.
  final double cradleRadius;

  /// Radius of the soft curve where the cradle meets the flat edge.
  static const double _fillet = 12;

  Path _path(Size size) {
    final w = size.width;
    final h = size.height;
    final r = h / 2;
    final cx = w / 2;
    final big = cradleRadius;
    const f = _fillet;
    // The fillet circle touches the flat edge and the cradle circle.
    final dx = math.sqrt(math.pow(big + f, 2) - f * f);
    final scale = big / (big + f);
    final left = Offset(cx - dx * scale, -f * scale);
    final right = Offset(cx + dx * scale, -f * scale);
    return Path()
      ..moveTo(r, 0)
      ..lineTo(cx - dx, 0)
      ..arcToPoint(left, radius: const Radius.circular(f), clockwise: false)
      ..arcToPoint(right, radius: Radius.circular(big))
      ..arcToPoint(
        Offset(cx + dx, 0),
        radius: const Radius.circular(f),
        clockwise: false,
      )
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
  bool shouldRepaint(CradleDockPainter old) =>
      old.color != color ||
      old.borderColor != borderColor ||
      old.shadowColor != shadowColor ||
      old.cradleRadius != cradleRadius;
}
