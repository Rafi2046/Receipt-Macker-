import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:signature/signature.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_document_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/display/icon_badge.dart';
import '../../../../core/widgets/feedback/app_snackbar.dart';
import 'signature_canvas.dart';

/// Bottom sheet with a drawing pad. Resolves to PNG bytes (transparent
/// background, dark ink) or null when cancelled.
class SignaturePadSheet extends StatefulWidget {
  const SignaturePadSheet({super.key});

  static Future<Uint8List?> show(BuildContext context) =>
      showModalBottomSheet<Uint8List>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        backgroundColor: context.appColors.background,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheet),
        builder: (_) => const SignaturePadSheet(),
      );

  @override
  State<SignaturePadSheet> createState() => _SignaturePadSheetState();
}

class _SignaturePadSheetState extends State<SignaturePadSheet> {
  final _controller = SignatureController(
    penStrokeWidth: AppSizes.signatureStroke,
    penColor: AppDocumentColors.ink,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_controller.isEmpty) {
      AppSnackbar.show(
        context,
        context.l10n.signatureEmpty,
        tone: AppSnackbarTone.error,
      );
      return;
    }
    final bytes = await _controller.toPngBytes();
    if (mounted) Navigator.of(context).pop(bytes);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding,
          0,
          AppSpacing.pagePadding,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Header(),
            const SizedBox(height: AppSpacing.xl),
            SignatureCanvas(controller: _controller),
            const SizedBox(height: AppSpacing.xxl),
            Row(
              spacing: AppSpacing.md,
              children: [
                Expanded(
                  child: AppButton(
                    label: l10n.cancel,
                    variant: AppButtonVariant.secondary,
                    expand: true,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                Expanded(
                  child: AppButton(
                    label: l10n.save,
                    icon: AppIcons.check,
                    expand: true,
                    onPressed: _save,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = context.l10n;
    return Row(
      spacing: AppSpacing.md,
      children: [
        IconBadge(icon: AppIcons.signature, color: colors.primary),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xxs,
            children: [
              Text(
                l10n.signaturePadTitle,
                style: context.textStyles.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                l10n.signatureHint,
                style: context.textStyles.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
