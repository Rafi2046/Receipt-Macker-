/// Ink of the paid / unpaid seal. [auto] follows the document's status
/// (see [PdfStampColor.statusInk]), [invoice] uses the invoice color, the
/// rest are fixed inks. Hex values are PDF colors, not app theme colors.
enum PdfStampColor {
  auto(null),
  invoice(null),
  red('#C62828'),
  green('#2E7D32'),
  blue('#1D4ED8'),
  black('#1F2937');

  const PdfStampColor(this.hex);

  /// Fixed ink; null for [auto] and [invoice].
  final String? hex;

  /// Inks [auto] picks from: paid, part paid, still due, draft.
  static const String paidInk = '#2E7D32';
  static const String partialInk = '#D97706';
  static const String dueInk = '#C62828';
  static const String draftInk = '#6B7280';
}
