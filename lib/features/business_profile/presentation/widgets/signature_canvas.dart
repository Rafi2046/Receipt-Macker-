import 'package:material_ui/material_ui.dart';
import 'package:signature/signature.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_document_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_opacity.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';

/// A sheet of paper to sign on: a baseline with a cross mark, a faint
/// "Sign here" hint while empty, and undo / clear tools once drawn on.
class SignatureCanvas extends StatelessWidget {
  const SignatureCanvas({required this.controller, super.key});

  final SignatureController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppDocumentColors.paper,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.lg)),
        border: Border.all(color: colors.border),
        boxShadow: [
          BoxShadow(
            color: colors.shadowOf(AppOpacity.shadow),
            blurRadius: AppSpacing.xl,
            offset: const Offset(0, AppSpacing.xs),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.lg)),
        child: SizedBox(
          height: AppSizes.signaturePadHeight,
          child: ValueListenableBuilder(
            valueListenable: controller,
            builder: (context, points, _) => Stack(
              children: [
                const _Baseline(),
                if (points.isEmpty) const _SignHereHint(),
                Positioned.fill(
                  child: Signature(
                    controller: controller,
                    backgroundColor: Colors.transparent,
                  ),
                ),
                if (points.isNotEmpty) _Tools(controller: controller),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Baseline extends StatelessWidget {
  const _Baseline();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: AppSpacing.xl,
      right: AppSpacing.xl,
      bottom: AppSizes.signatureBaseline,
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          const Icon(
            AppIcons.close,
            size: AppSizes.iconSm,
            color: AppDocumentColors.guide,
          ),
          Expanded(
            child: Container(
              height: AppSizes.borderWidth,
              color: AppDocumentColors.guide,
            ),
          ),
        ],
      ),
    );
  }
}

class _SignHereHint extends StatelessWidget {
  const _SignHereHint();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      bottom: AppSizes.signatureBaseline,
      child: IgnorePointer(
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.sm,
            children: [
              const Icon(
                AppIcons.signature,
                size: AppSizes.iconRow,
                color: AppDocumentColors.hint,
              ),
              Flexible(
                child: Text(
                  context.l10n.signatureSignHere,
                  style: context.textStyles.bodyLarge?.copyWith(
                    color: AppDocumentColors.hint,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tools extends StatelessWidget {
  const _Tools({required this.controller});

  final SignatureController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Positioned(
      top: AppSpacing.xs,
      right: AppSpacing.xs,
      child: Row(
        children: [
          _ToolButton(
            icon: AppIcons.undo,
            label: l10n.signatureUndo,
            onPressed: controller.undo,
          ),
          _ToolButton(
            icon: AppIcons.eraser,
            label: l10n.clear,
            onPressed: controller.clear,
          ),
        ],
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: InkResponse(
          onTap: onPressed,
          radius: AppSizes.minTapTarget / 2,
          child: SizedBox.square(
            dimension: AppSizes.minTapTarget,
            child: Center(
              child: Container(
                width: AppSizes.signatureTool,
                height: AppSizes.signatureTool,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppDocumentColors.toolSurface,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: AppSizes.iconRow,
                  color: AppDocumentColors.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
