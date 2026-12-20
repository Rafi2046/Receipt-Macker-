/// Fixed component sizes: icons, buttons, tap targets, layout widths.
abstract final class AppSizes {
  static const double iconSm = 16, iconMd = 24, iconLg = 32, iconXl = 48;
  static const double iconRow = 20;
  static const double buttonHeight = 48;
  static const double navBarHeight = 80;

  /// Floating tab dock: compact circles inside a padded rim.
  static const double navDockHeight = 64;
  static const double navCreateSize = 56;
  static const double navSelectedSize = 46;

  /// Compact switch, about 68% of the Material one (52 x 32).
  static const double switchWidth = 36;
  static const double switchHeight = 22;
  static const double switchThumb = 16;
  static const double navItemSize = 36;
  static const double navIconSize = 22;
  static const double topBarHeight = 56;
  static const double topBarButton = 40;
  static const double minTapTarget = 48;
  static const double avatarSm = 32, avatarMd = 40, avatarLg = 56;
  static const double logoMd = 64;

  /// Small dashed logo picker on the business profile screen.
  static const double logoPicker = 64;
  static const double pageShadowBlur = 6;

  /// Small gold crown beside a Pro design's name (free users only).
  static const double premiumBadge = 18;
  static const double premiumBadgeIcon = 11;

  /// Fade at the end of a horizontal chip row that scrolls.
  static const double chipRowFade = 32;
  static const double progressSm = 20;
  static const double progressStroke = 2.5;

  /// Thin progress bar (shopping list cards).
  static const double progressBar = 4;

  /// Round − / + inside a 48dp tap target.
  static const double stepperButton = 28;
  static const double stepperLabelMax = 64;
  static const double emptyStateMaxWidth = 360;
  static const double emptyIllustration = 160;
  static const double imagePreviewHeight = 96;
  static const double signaturePadHeight = 220;
  static const double signatureStroke = 2.5;

  /// Signature pad: round tool buttons, and the baseline's distance from
  /// the pad's bottom edge.
  static const double signatureTool = 36;
  static const double signatureBaseline = 48;
  static const double languageCardHeight = 60;
  static const double swatch = 56;
  static const double accentDot = 32;
  static const double accentDotBadge = 14;
  static const double colorTrackHeight = 14;
  static const double colorPreviewWidth = 84;
  static const double colorPreviewHeight = 112;
  static const double swatchWidth = 96;
  static const double borderWidth = 1;
  static const double selectedBorderWidth = 2;
  static const double maxContentWidth = 640;

  /// Skeleton bones: line heights and a few widths for loading shapes.
  static const double boneXs = 4, boneSm = 10, boneMd = 14, boneLg = 22;
  static const double boneXl = 28, bonePill = 36;
  static const double boneW1 = 48, boneW2 = 72, boneW3 = 96;
  static const double boneW4 = 140, boneW5 = 190;
  static const double skeletonRecentHeight = 320;

  /// Space under the last list row so the floating button never covers it.
  static const double fabClearance = 88;

  /// Widest an extended floating button's label may get, as a share of
  /// the screen width.
  static const double fabLabelMaxWidthFactor = 0.6;

  /// Onboarding tour: the most of the page height the text may take (it
  /// scrolls past that with very large fonts; the artwork fills the rest),
  /// the soft fade under the artwork, and one segment of the progress line.
  static const double tourTextMaxFraction = 0.45;
  static const double tourImageFade = 120;
  static const double tourProgressSegment = 24;

  /// Onboarding language step: the "অ A" mark (circle and glyph size).
  static const double languageMark = 168;
  static const double languageGlyph = 56;

  /// Onboarding setup: the most of the page the step title may take.
  static const double setupTitleMaxFraction = 0.35;
}
