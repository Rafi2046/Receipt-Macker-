import 'dart:convert';

import 'stamp_placement.dart';

/// Circular rubber-stamp SVG for invoice status (Paid / Unpaid / …).
abstract final class StatusStampSvg {
  static const HtmlEscape _escape = HtmlEscape();

  /// Full overlay markup + placement class when [label] is non-empty
  /// and [placement] shows a seal.
  ///
  /// With [StampPlacement.custom], [x] and [y] put the seal's centre at that
  /// fraction of the [paperMm] sheet. Templates set `--qb-page-left` and
  /// `--qb-page-top` to their first-page margins, which the body starts after.
  static String overlay({
    required String label,
    required StampPlacement placement,
    double x = 0.5,
    double y = 0.3,
    double sizeMm = 42,
    (double, double) paperMm = (210, 297),
  }) {
    final text = label.trim();
    // [StampPlacement.auto] is drawn by [inline] beside the totals instead.
    if (text.isEmpty || !placement.showsSeal) return '';
    if (placement == StampPlacement.auto) return '';
    final r = _mm(sizeMm / 2);
    final (w, h) = paperMm;
    final at = switch (placement) {
      StampPlacement.custom =>
        'left: calc(${_mm(x.clamp(0, 1) * w)} - var(--qb-page-left) - $r); '
            'top: calc(${_mm(y.clamp(0, 1) * h)} - var(--qb-page-top) - $r); ',
      StampPlacement.center => 'margin-left: -$r; margin-top: -$r; ',
      _ => '',
    };
    return '<div class="qb-status-stamp qb-stamp-${placement.id}" '
        'style="${at}width: ${_mm(sizeMm)}; height: ${_mm(sizeMm)};" '
        'aria-hidden="true">${svg(text)}</div>';
  }

  /// The largest seal drawn beside the totals, so it never makes the
  /// totals block much taller.
  static const double inlineMaxMm = 36;

  /// The seal as a flex item for the left of a `.totals-wrap` row.
  static String inline({required String label, double sizeMm = 42}) {
    final text = label.trim();
    if (text.isEmpty) return '';
    final size = _mm(sizeMm < inlineMaxMm ? sizeMm : inlineMaxMm);
    return '<div class="qb-stamp-inline" style="width: $size; height: $size;" '
        'aria-hidden="true">${svg(text)}</div>';
  }

  static String _mm(double v) => '${v.toStringAsFixed(2)}mm';

  /// Circular seal tinted with `currentColor` (the stamp ink, set in CSS).
  /// Its white backing disc stays invisible unless a dark-page template
  /// shows it (`.qb-stamp-backing { opacity: 1; }`), so any ink reads.
  static String svg(String label) {
    final t = _escape.convert(label.trim().toUpperCase());
    // Long labels (e.g. Partially paid / Bangla) need a smaller center size.
    final centerSize = label.trim().length > 10
        ? 22
        : (label.trim().length > 6 ? 28 : 36);
    final arcSize = label.trim().length > 10 ? 9 : 11;
    return '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200" width="100%" height="100%">
  <defs>
    <filter id="qb-stamp-distress" x="-5%" y="-5%" width="110%" height="110%">
      <feTurbulence type="fractalNoise" baseFrequency="0.9" numOctaves="2" result="n"/>
      <feDisplacementMap in="SourceGraphic" in2="n" scale="1.4"/>
    </filter>
    <path id="qb-stamp-top" d="M 36,100 A 64,64 0 0 1 164,100" fill="none"/>
    <path id="qb-stamp-bot" d="M 164,100 A 64,64 0 0 1 36,100" fill="none"/>
  </defs>
  <circle class="qb-stamp-backing" cx="100" cy="100" r="99" fill="#FFFFFF" opacity="0"/>
  <g fill="none" stroke="currentColor" filter="url(#qb-stamp-distress)">
    <circle cx="100" cy="100" r="92" stroke-width="3"/>
    <circle cx="100" cy="100" r="84" stroke-width="1.5"/>
    <circle cx="100" cy="100" r="78" stroke-width="6" stroke-dasharray="8 5"/>
  </g>
  <g fill="currentColor" filter="url(#qb-stamp-distress)"
     font-family="'QB Sans','QB Bengali',sans-serif" font-weight="700"
     letter-spacing="1.5">
    <text font-size="$arcSize" text-anchor="middle">
      <textPath href="#qb-stamp-top" xlink:href="#qb-stamp-top" startOffset="50%">$t</textPath>
    </text>
    <text font-size="$arcSize" text-anchor="middle">
      <textPath href="#qb-stamp-bot" xlink:href="#qb-stamp-bot" startOffset="50%">$t</textPath>
    </text>
    <text x="100" y="112" font-size="$centerSize" text-anchor="middle">$t</text>
  </g>
</svg>''';
  }

  /// Placement + shared look for the circular stamp overlay.
  static String css() => '''
.qb-status-stamp { position: absolute; z-index: 50; pointer-events: none;
  width: 42mm; height: 42mm; color: var(--qb-stamp-ink, var(--brand-accent)); opacity: 0.82;
  transform: rotate(-18deg); }
.qb-stamp-center { top: 42%; left: 50%; }
.qb-stamp-topRight { top: 18mm; right: 8mm; left: auto; }
.qb-stamp-bottomRight { bottom: 28mm; top: auto; right: 8mm; left: auto; }
.qb-stamp-inline { flex: none; align-self: center; margin: 0 auto 0 6mm;
  color: var(--qb-stamp-ink, var(--brand-accent)); opacity: 0.82; transform: rotate(-18deg); }
body { position: relative; }
''';
}
