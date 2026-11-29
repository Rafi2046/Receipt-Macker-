/// Where the circular status stamp sits on page 1 of an invoice PDF.
enum StampPlacement {
  /// No seal on the PDF.
  none,
  center,
  topRight,
  bottomRight,

  /// Wherever the user put it in Customize (see `PdfDocument.stampX`).
  custom,

  /// Beside the totals, inside the page layout, so it never covers the
  /// items however long the invoice is. Used until the user drags the seal.
  auto;

  static StampPlacement fromId(String? id) => switch (id) {
    'none' => StampPlacement.none,
    'topRight' => StampPlacement.topRight,
    'bottomRight' => StampPlacement.bottomRight,
    'custom' => StampPlacement.custom,
    'auto' => StampPlacement.auto,
    _ => StampPlacement.center,
  };

  String get id => name;

  /// Whether a circular seal should be drawn.
  bool get showsSeal => this != StampPlacement.none;
}
