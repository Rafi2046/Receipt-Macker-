import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../constants/app_spacing.dart';
import '../../utils/extensions/l10n_extension.dart';
import '../buttons/app_button.dart';

/// "Customize" for a receipt or estimate preview: the template, color,
/// language and paper choices in a sheet, so the preview itself stays as
/// clean as the invoice's. [builder] rebuilds as the choices change.
abstract final class PdfOptionsSheet {
  static Future<void> show(
    BuildContext context, {
    required Widget Function(BuildContext context, WidgetRef ref) builder,
  }) => showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.appColors.background,
    builder: (_) => _Body(builder: builder),
  );
}

class _Body extends ConsumerWidget {
  const _Body({required this.builder});

  final Widget Function(BuildContext context, WidgetRef ref) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pagePadding,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.previewCustomize,
                    style: context.textStyles.titleLarge,
                  ),
                ),
                AppButton(
                  label: l10n.done,
                  variant: AppButtonVariant.text,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          builder(context, ref),
        ],
      ),
    );
  }
}
