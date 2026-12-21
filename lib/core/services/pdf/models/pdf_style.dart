import 'dart:convert';

import 'pdf_stamp_color.dart';

export 'pdf_stamp_color.dart';

/// Text size of the whole PDF.
enum PdfFontScale {
  small(0.9),
  normal(1),
  large(1.12);

  const PdfFontScale(this.factor);

  final double factor;
}

/// How big the business logo prints.
enum PdfLogoSize {
  small(12, 30),
  medium(18, 45),
  large(24, 60),
  extraLarge(30, 75);

  const PdfLogoSize(this.maxHeightMm, this.maxWidthMm);

  final int maxHeightMm;
  final int maxWidthMm;
}

/// How big the paid / unpaid seal prints.
enum PdfStampSize {
  small(32),
  medium(42),
  large(54);

  const PdfStampSize(this.mm);

  /// Diameter in millimetres.
  final double mm;
}

/// A piece of the PDF the user can show or hide in Customize › Options.
enum PdfPart {
  issueDate,
  dueDate,
  logo,
  businessAddress,
  businessContact,
  businessWebsite,
  businessTaxId,
  billTo,
  clientAddress,
  clientContact,
  itemDescription,
  itemUnit,
  notes,
  terms,
  paymentInstructions,
  signature,
  stamp,
}

/// How the PDF looks beyond its template and color: text size, logo size,
/// and which parts are printed. Saved once and used for every document.
class PdfStyle {
  const PdfStyle({
    this.fontScale = PdfFontScale.normal,
    this.logoSize = PdfLogoSize.medium,
    this.hidden = const {},
    this.stampX = defaultStampX,
    this.stampY = defaultStampY,
    this.stampSize = PdfStampSize.medium,
    this.stampColor = PdfStampColor.auto,
  });

  static const double defaultStampX = 0.5;
  static const double defaultStampY = 0.3;

  /// Reads what [toJson] wrote; anything unknown falls back to defaults.
  factory PdfStyle.fromJson(String? raw) {
    if (raw == null || raw.isEmpty) return const PdfStyle();
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      T pick<T extends Enum>(List<T> values, Object? name, T fallback) =>
          values.where((v) => v.name == name).firstOrNull ?? fallback;
      return PdfStyle(
        fontScale: pick(
          PdfFontScale.values,
          map['fontScale'],
          PdfFontScale.normal,
        ),
        logoSize: pick(PdfLogoSize.values, map['logoSize'], PdfLogoSize.medium),
        stampX: _fraction(map['stampX'], defaultStampX),
        stampY: _fraction(map['stampY'], defaultStampY),
        stampSize: pick(
          PdfStampSize.values,
          map['stampSize'],
          PdfStampSize.medium,
        ),
        stampColor: pick(
          PdfStampColor.values,
          map['stampColor'],
          PdfStampColor.auto,
        ),
        hidden: {
          for (final name in (map['hidden'] as List?) ?? const [])
            ...PdfPart.values.where((p) => p.name == name),
        },
      );
    } on Object {
      return const PdfStyle();
    }
  }

  static double _fraction(Object? v, double fallback) =>
      v is num ? v.toDouble().clamp(0, 1) : fallback;

  final PdfFontScale fontScale;
  final PdfLogoSize logoSize;
  final Set<PdfPart> hidden;

  /// The seal's centre as a fraction of the paper (0–1), on page 1.
  /// True until the user drags the seal somewhere (Reset puts it back).
  bool get stampAtDefault => stampX == defaultStampX && stampY == defaultStampY;

  final double stampX;
  final double stampY;
  final PdfStampSize stampSize;
  final PdfStampColor stampColor;

  bool shows(PdfPart part) => !hidden.contains(part);

  /// Equal apart from the seal (shown, position, size, color).
  bool sameExceptStamp(PdfStyle other) =>
      other.fontScale == fontScale &&
      other.logoSize == logoSize &&
      ({...other.hidden}..remove(PdfPart.stamp)).length ==
          ({...hidden}..remove(PdfPart.stamp)).length &&
      ({...hidden}..remove(PdfPart.stamp)).containsAll(
        {...other.hidden}..remove(PdfPart.stamp),
      );

  PdfStyle toggled(PdfPart part, {required bool show}) =>
      copyWith(hidden: show ? ({...hidden}..remove(part)) : {...hidden, part});

  PdfStyle copyWith({
    PdfFontScale? fontScale,
    PdfLogoSize? logoSize,
    Set<PdfPart>? hidden,
    double? stampX,
    double? stampY,
    PdfStampSize? stampSize,
    PdfStampColor? stampColor,
  }) => PdfStyle(
    fontScale: fontScale ?? this.fontScale,
    logoSize: logoSize ?? this.logoSize,
    hidden: hidden ?? this.hidden,
    stampX: stampX ?? this.stampX,
    stampY: stampY ?? this.stampY,
    stampSize: stampSize ?? this.stampSize,
    stampColor: stampColor ?? this.stampColor,
  );

  String toJson() => jsonEncode({
    'fontScale': fontScale.name,
    'logoSize': logoSize.name,
    'hidden': [for (final p in hidden) p.name],
    'stampX': stampX,
    'stampY': stampY,
    'stampSize': stampSize.name,
    'stampColor': stampColor.name,
  });

  @override
  bool operator ==(Object other) =>
      other is PdfStyle &&
      other.fontScale == fontScale &&
      other.logoSize == logoSize &&
      other.stampX == stampX &&
      other.stampY == stampY &&
      other.stampSize == stampSize &&
      other.stampColor == stampColor &&
      other.hidden.length == hidden.length &&
      other.hidden.containsAll(hidden);

  @override
  int get hashCode => Object.hash(
    fontScale,
    logoSize,
    stampX,
    stampY,
    stampSize,
    stampColor,
    Object.hashAllUnordered(hidden),
  );
}
