import 'package:material_ui/material_ui.dart';

import '../../../../../core/constants/app_icons.dart';
import '../../../../../l10n/gen/app_localizations.dart';

/// The tools in Customize, in tab-bar order.
enum CustomizeTab {
  templates,
  color,
  fontSize,
  options,
  logo,
  signature,
  stamp;

  /// Shows a list that needs a fixed-height panel to scroll in. Templates
  /// scroll only sideways, so the panel takes their height (names included,
  /// at any font size).
  bool get scrolls => switch (this) {
    CustomizeTab.fontSize || CustomizeTab.options || CustomizeTab.stamp => true,
    CustomizeTab.templates ||
    CustomizeTab.color ||
    CustomizeTab.logo ||
    CustomizeTab.signature => false,
  };

  IconData get icon => switch (this) {
    CustomizeTab.templates => AppIcons.template,
    CustomizeTab.color => AppIcons.palette,
    CustomizeTab.fontSize => AppIcons.fontSize,
    CustomizeTab.options => AppIcons.options,
    CustomizeTab.logo => AppIcons.logo,
    CustomizeTab.signature => AppIcons.signature,
    CustomizeTab.stamp => AppIcons.stamp,
  };

  String label(AppLocalizations l10n) => switch (this) {
    CustomizeTab.templates => l10n.editorTemplates,
    CustomizeTab.color => l10n.customizeTabColor,
    CustomizeTab.fontSize => l10n.customizeTabFontSize,
    CustomizeTab.options => l10n.customizeTabOptions,
    CustomizeTab.logo => l10n.partLogo,
    CustomizeTab.signature => l10n.signatureTitle,
    CustomizeTab.stamp => l10n.customizeTabStamp,
  };
}
