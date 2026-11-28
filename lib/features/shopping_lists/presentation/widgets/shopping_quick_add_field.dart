import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';

/// Type an item and press the keyboard's done key to add it. The field clears and
/// keeps focus so a whole list can be typed in one go.
class ShoppingQuickAddField extends StatefulWidget {
  const ShoppingQuickAddField({required this.onAdd, super.key});

  final ValueChanged<String> onAdd;

  @override
  State<ShoppingQuickAddField> createState() => _ShoppingQuickAddFieldState();
}

class _ShoppingQuickAddFieldState extends State<ShoppingQuickAddField> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onAdd(text);
    _controller.clear();
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = context.l10n;
    final pill = OutlineInputBorder(
      borderRadius: AppRadius.chip,
      borderSide: BorderSide(color: colors.border),
    );
    return TextField(
      controller: _controller,
      focusNode: _focus,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _submit(),
      // Keep the keyboard open after Done so the next item can be typed.
      onEditingComplete: () {},
      onTapOutside: (_) => _focus.unfocus(),
      decoration: InputDecoration(
        hintText: l10n.shoppingListQuickAddHint,
        filled: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.md,
        ),
        border: pill,
        enabledBorder: pill,
        focusedBorder: pill.copyWith(
          borderSide: BorderSide(color: colors.primary),
        ),
      ),
    );
  }
}
