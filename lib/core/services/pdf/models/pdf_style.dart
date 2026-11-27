import 'dart:convert';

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
}

/// How the PDF looks beyond its template and color: text size, logo size,
/// and which parts are printed. Saved once and used for every document.
class PdfStyle {
  const PdfStyle({
    this.fontScale = PdfFontScale.normal,
    this.logoSize = PdfLogoSize.medium,
    this.hidden = const {},
  });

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
        hidden: {
          for (final name in (map['hidden'] as List?) ?? const [])
            ...PdfPart.values.where((p) => p.name == name),
        },
      );
    } on Object {
      return const PdfStyle();
    }
  }

  final PdfFontScale fontScale;
  final PdfLogoSize logoSize;
  final Set<PdfPart> hidden;

  bool shows(PdfPart part) => !hidden.contains(part);

  PdfStyle toggled(PdfPart part, {required bool show}) =>
      copyWith(hidden: show ? ({...hidden}..remove(part)) : {...hidden, part});

  PdfStyle copyWith({
    PdfFontScale? fontScale,
    PdfLogoSize? logoSize,
    Set<PdfPart>? hidden,
  }) => PdfStyle(
    fontScale: fontScale ?? this.fontScale,
    logoSize: logoSize ?? this.logoSize,
    hidden: hidden ?? this.hidden,
  );

  String toJson() => jsonEncode({
    'fontScale': fontScale.name,
    'logoSize': logoSize.name,
    'hidden': [for (final p in hidden) p.name],
  });

  @override
  bool operator ==(Object other) =>
      other is PdfStyle &&
      other.fontScale == fontScale &&
      other.logoSize == logoSize &&
      other.hidden.length == hidden.length &&
      other.hidden.containsAll(hidden);

  @override
  int get hashCode =>
      Object.hash(fontScale, logoSize, Object.hashAllUnordered(hidden));
}
