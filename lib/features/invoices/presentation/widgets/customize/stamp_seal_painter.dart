import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Draws the round status seal the way the PDF does (see `StatusStampSvg`):
/// two rings, a dashed band, the word around the top and bottom, and the
/// word large in the middle, tilted. Used to move the seal without waiting
/// for a new PDF.
class StampSealPainter extends CustomPainter {
  const StampSealPainter({
    required this.label,
    required this.color,
    required this.textStyle,
    this.backing,
  });

  final String label;
  final Color color;

  /// White disc behind the seal on dark-page designs, as the PDF draws it.
  final Color? backing;

  /// The app's bold title style; only its family is used, sizes come from
  /// the seal.
  final TextStyle textStyle;

  /// The SVG is drawn on a 200-unit square; everything scales from it.
  static const double _units = 200;
  static const double _tilt = -18 * math.pi / 180;
  static const double _opacity = 0.82;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.shortestSide / _units;
    final ink = color.withValues(alpha: color.a * _opacity);
    final text = label.trim().toUpperCase();
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..rotate(_tilt);
    if (backing case final paper?) {
      canvas.drawCircle(
        Offset.zero,
        99 * u,
        Paint()..color = paper.withValues(alpha: paper.a * _opacity),
      );
    }
    _rings(canvas, u, ink);
    final arcSize = (text.characters.length > 10 ? 9 : 11) * u;
    _arc(canvas, text, 64 * u, arcSize, ink, top: true);
    _arc(canvas, text, 64 * u, arcSize, ink, top: false);
    final n = text.characters.length;
    final centre = (n > 10 ? 22 : (n > 6 ? 28 : 36)) * u;
    final p = _layout(text, centre, ink);
    p.paint(canvas, Offset(-p.width / 2, 12 * u - p.alphabeticBaseline()));
    canvas.restore();
  }

  void _rings(Canvas canvas, double u, Color ink) {
    Paint stroke(double w) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * u
      ..color = ink;
    canvas
      ..drawCircle(Offset.zero, 92 * u, stroke(3))
      ..drawCircle(Offset.zero, 84 * u, stroke(1.5));
    // Dashed band: 8 on, 5 off along r = 78.
    const r = 78.0;
    const step = (8 + 5) / r;
    const dash = 8 / r;
    final band = stroke(6);
    final rect = Rect.fromCircle(center: Offset.zero, radius: r * u);
    for (var a = 0.0; a < 2 * math.pi; a += step) {
      canvas.drawArc(rect, a, dash, false, band);
    }
  }

  /// The word centred on the top arc (reading left to right) or the bottom
  /// arc (upside down, as `textPath` draws it).
  void _arc(
    Canvas canvas,
    String text,
    double radius,
    double fontSize,
    Color ink, {
    required bool top,
  }) {
    final glyphs = [for (final c in text.characters) _layout(c, fontSize, ink)];
    final spacing = 1.5 * fontSize / 11;
    final total = glyphs.fold<double>(0, (w, g) => w + g.width + spacing);
    final span = total / radius;
    var angle = (top ? -math.pi / 2 : math.pi / 2) - span / 2;
    for (final g in glyphs) {
      final mid = angle + (g.width / 2) / radius;
      canvas
        ..save()
        ..translate(radius * math.cos(mid), radius * math.sin(mid))
        ..rotate(mid + math.pi / 2);
      g.paint(canvas, Offset(-g.width / 2, -g.alphabeticBaseline()));
      canvas.restore();
      angle += (g.width + spacing) / radius;
    }
  }

  TextPainter _layout(String text, double size, Color ink) => TextPainter(
    text: TextSpan(
      text: text,
      style: textStyle.copyWith(
        color: ink,
        fontSize: size,
        fontWeight: FontWeight.w700,
        height: 1,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  @override
  bool shouldRepaint(StampSealPainter old) =>
      old.label != label ||
      old.color != color ||
      old.backing != backing ||
      old.textStyle != textStyle;
}

extension on TextPainter {
  double alphabeticBaseline() =>
      computeDistanceToActualBaseline(TextBaseline.alphabetic);
}
