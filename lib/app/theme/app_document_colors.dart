import 'package:flutter/painting.dart';

/// Colors of things that stand for paper (signature pad, image previews,
/// later the PDF preview). They stay the same in light and dark mode because
/// the printed invoice is always dark ink on white.
abstract final class AppDocumentColors {
  static const Color paper = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF111418);

  /// Signing baseline and its cross mark on the pad.
  static const Color guide = Color(0xFFC3C8CF);

  /// Faint "Sign here" hint on the empty pad.
  static const Color hint = Color(0xFFA0A7B0);

  /// Round tool buttons (undo, clear) sitting on the paper.
  static const Color toolSurface = Color(0xFFF1F3F5);
}
