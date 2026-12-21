import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_bar_variant.dart';
import '../../../../core/constants/app_durations.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/services/pdf/brand_swatch.dart';
import '../../../../core/services/pdf/canvas/canvas_designs.dart';
import '../../../../core/services/pdf/models/pdf_style.dart';
import '../../../../core/services/pdf/pdf_palette.dart';
import '../../../../core/services/pdf/pdf_template_catalog_entry.dart';
import '../../../../core/services/purchases/purchase_providers.dart';
import '../../../../core/utils/color_from_hex.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/widgets/layout/app_scaffold.dart';
import '../../../../core/widgets/pdf/accent_color_row.dart';
import '../../../../core/widgets/pdf/choose_pdf_template.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../business_profile/business_profile.dart';
import '../../domain/models/invoice_status.dart';
import '../../invoice_stamp_ink.dart';
import '../../invoice_stamp_label.dart';
import '../view_models/invoice_detail_view_model.dart';
import '../view_models/invoice_pdf_view_model.dart';
import '../widgets/customize/customize_logo_tab.dart';
import '../widgets/customize/customize_options_tab.dart';
import '../widgets/customize/customize_signature_tab.dart';
import '../widgets/customize/customize_stamp_tab.dart';
import '../widgets/customize/customize_tab.dart';
import '../widgets/customize/customize_tab_bar.dart';
import '../widgets/customize/customize_templates_tab.dart';
import '../widgets/customize/customize_text_tab.dart';
import '../widgets/customize/stamp_placer.dart';
import '../widgets/invoice_pdf_pages.dart';

/// Change how the invoice looks, with a live preview: template, color,
/// text size, which parts show, logo, signature and the paid stamp.
/// Every change is saved at once and used for later documents too.
class InvoiceCustomizeView extends ConsumerStatefulWidget {
  const InvoiceCustomizeView({required this.invoiceId, super.key});

  final String invoiceId;

  /// Opens over the current page; the preview below shares its state.
  static Future<void> open(BuildContext context, String invoiceId) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => InvoiceCustomizeView(invoiceId: invoiceId),
        ),
      );

  @override
  ConsumerState<InvoiceCustomizeView> createState() =>
      _InvoiceCustomizeViewState();
}

class _InvoiceCustomizeViewState extends ConsumerState<InvoiceCustomizeView> {
  CustomizeTab _tab = CustomizeTab.templates;

  static const double _panelHeight = 200;

  InvoicePdfViewModelProvider get _provider =>
      invoicePdfViewModelProvider(widget.invoiceId);

  /// Changes the layout only; the color stays (the Color tab sets it).
  Future<void> _pick(PdfTemplateCatalogEntry entry) => choosePdfTemplate(
    context,
    ref,
    template: entry.layout,
    setTemplate: ref.read(_provider.notifier).setTemplate,
  );

  InvoiceStatus get _status =>
      ref
          .watch(invoiceDetailViewModelProvider(widget.invoiceId))
          .value
          ?.status ??
      InvoiceStatus.sent;

  /// Paid, Unpaid… in the PDF's language, for the live seal.
  String _stampLabel(String languageCode) =>
      invoiceStampLabel(lookupAppLocalizations(Locale(languageCode)), _status);

  Future<void> _openProfile() async {
    await context.pushNamed(RouteNames.businessProfile);
    // The logo or signature may have changed.
    if (mounted) await ref.read(_provider.notifier).render();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(_provider);
    final vm = ref.read(_provider.notifier);
    return PopScope(
      // Leaving while placing the stamp puts it back into the PDF.
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) vm.setStampEditing(editing: false);
      },
      child: AppScaffold(
        title: l10n.customizeTitle,
        variant: AppBarVariant.pushed,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).maybePop(),
            child: Text(l10n.customizeDone),
          ),
        ],
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: switch ((_tab, state.pages)) {
                // On the stamp tab, page 1 is shown whole so it can be tapped.
                (CustomizeTab.stamp, [final first, ...])
                    when state.style.shows(PdfPart.stamp) &&
                        !state.pagesHaveStamp =>
                  StampPlacer(
                    label: _stampLabel(state.languageCode),
                    color: colorFromHex(
                      invoiceStampInk(state.style.stampColor, _status) ??
                          state.brandAccentColor ??
                          BrandSwatch.coral.hex,
                      fallback: context.appColors.primary,
                    ),
                    backing: CanvasDesigns.isDarkPage(state.template)
                        ? colorFromHex(
                            PdfPalette.paper,
                            fallback: context.appColors.surface,
                          )
                        : null,
                    page: first,
                    paperMm: state.pageSize.paperMm,
                    x: state.style.stampX,
                    y: state.style.stampY,
                    sizeMm: state.style.stampSize.mm,
                    onPlaced: (x, y) =>
                        vm.setStyle(state.style.copyWith(stampX: x, stampY: y)),
                  ),
                _ => InvoicePdfPages(invoiceId: widget.invoiceId),
              },
            ),
            AnimatedSize(
              duration: AppDurations.fast,
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: Container(
                // Lists get a fixed height to scroll in; short tools (color,
                // logo, signature) take only the room they need, so the
                // preview grows.
                height: _tab.scrolls ? _panelHeight : null,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                decoration: BoxDecoration(
                  color: context.appColors.surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppSpacing.xxl),
                  ),
                ),
                child: switch (_tab) {
                  CustomizeTab.templates => CustomizeTemplatesTab(
                    template: state.template,
                    accentHex: state.brandAccentColor,
                    isPro: ref.watch(proStatusProvider),
                    onPick: _pick,
                  ),
                  CustomizeTab.color => Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                    ),
                    child: AccentColorRow(
                      selectedHex: state.brandAccentColor,
                      template: state.template,
                      logoHex: ref.watch(logoAccentHexProvider).value,
                      onSelected: vm.setBrandAccentColor,
                    ),
                  ),
                  CustomizeTab.fontSize => CustomizeTextTab(
                    style: state.style,
                    languageCode: state.languageCode,
                    pageSize: state.pageSize,
                    onStyle: vm.setStyle,
                    onLanguage: vm.setLanguage,
                    onPageSize: vm.setPageSize,
                  ),
                  CustomizeTab.options => CustomizeOptionsTab(
                    style: state.style,
                    onChanged: vm.setStyle,
                  ),
                  CustomizeTab.logo => CustomizeLogoTab(
                    style: state.style,
                    onChanged: vm.setStyle,
                    onEditLogo: _openProfile,
                  ),
                  CustomizeTab.signature => CustomizeSignatureTab(
                    style: state.style,
                    onChanged: vm.setStyle,
                    onEditSignature: _openProfile,
                  ),
                  CustomizeTab.stamp => CustomizeStampTab(
                    style: state.style,
                    autoHex:
                        invoiceStampInk(PdfStampColor.auto, _status) ??
                        BrandSwatch.coral.hex,
                    invoiceHex: state.brandAccentColor ?? BrandSwatch.coral.hex,
                    onChanged: vm.setStyle,
                  ),
                },
              ),
            ),
            CustomizeTabBar(
              selected: _tab,
              onSelected: (tab) {
                setState(() => _tab = tab);
                vm.setStampEditing(editing: tab == CustomizeTab.stamp);
              },
            ),
          ],
        ),
      ),
    );
  }
}
