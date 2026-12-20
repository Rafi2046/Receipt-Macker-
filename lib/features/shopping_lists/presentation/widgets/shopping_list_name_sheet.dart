import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/inputs/app_text_field.dart';

/// Asks for a list name. Returns the trimmed name, or null if cancelled.
class ShoppingListNameSheet extends StatefulWidget {
  const ShoppingListNameSheet({
    required this.title,
    required this.initialName,
    super.key,
  });

  final String title;
  final String initialName;

  static Future<String?> show(
    BuildContext context, {
    required String title,
    required String initialName,
  }) => showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) =>
        ShoppingListNameSheet(title: title, initialName: initialName),
  );

  @override
  State<ShoppingListNameSheet> createState() => _ShoppingListNameSheetState();
}

class _ShoppingListNameSheetState extends State<ShoppingListNameSheet> {
  late final _controller = TextEditingController(text: widget.initialName)
    ..selection = TextSelection(
      baseOffset: 0,
      extentOffset: widget.initialName.length,
    );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.pagePadding,
        right: AppSpacing.pagePadding,
        top: AppSpacing.lg,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text(
            widget.title,
            style: context.textStyles.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          ValueListenableBuilder(
            valueListenable: _controller,
            builder: (context, value, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.lg,
              children: [
                AppTextField(
                  label: l10n.shoppingListNameLabel,
                  controller: _controller,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                ),
                AppButton(
                  label: l10n.save,
                  expand: true,
                  onPressed: value.text.trim().isEmpty ? null : _save,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
