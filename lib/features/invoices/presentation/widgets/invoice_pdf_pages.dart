import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/feedback/error_view.dart';
import '../../../../core/widgets/feedback/loading_view.dart';
import '../../../../core/widgets/pdf/pdf_page_list.dart';
import '../view_models/invoice_pdf_view_model.dart';

/// The invoice's PDF pages, a "making" state while it renders, or Retry and
/// the system print dialog when it failed.
class InvoicePdfPages extends ConsumerWidget {
  const InvoicePdfPages({required this.invoiceId, super.key});

  final String invoiceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = invoicePdfViewModelProvider(invoiceId);
    final state = ref.watch(provider);
    final vm = ref.read(provider.notifier);
    // Keep the last pages on screen while a new choice re-renders.
    if (state.pages.isNotEmpty && state.renderFailure == null) {
      return Stack(
        children: [
          PdfPageList(pages: state.pages),
          if (state.isRendering)
            const Positioned(
              top: AppSpacing.sm,
              left: 0,
              right: 0,
              child: Center(child: LinearProgressIndicator()),
            ),
        ],
      );
    }
    if (state.isRendering) {
      return LoadingView(message: context.l10n.pdfMaking);
    }
    final failure = state.renderFailure;
    if (failure == null) return PdfPageList(pages: state.pages);
    return Column(
      children: [
        Expanded(child: ErrorView.fromError(failure, onRetry: vm.render)),
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          child: AppButton(
            label: context.l10n.openPrintDialog,
            icon: AppIcons.print,
            variant: AppButtonVariant.secondary,
            onPressed: vm.printWithSystemDialog,
          ),
        ),
      ],
    );
  }
}
