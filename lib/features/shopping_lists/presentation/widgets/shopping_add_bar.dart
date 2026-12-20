import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_opacity.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../view_models/shopping_suggestions_view_model.dart';
import 'shopping_suggestion_chip.dart';

/// Pinned above the keyboard: one-tap suggestion chips and a box to type
/// an item. Done (or the add button) adds it and keeps the keyboard open
/// for the next one. Typing filters the chips.
class ShoppingAddBar extends ConsumerStatefulWidget {
  const ShoppingAddBar({required this.listId, required this.onAdd, super.key});

  final String listId;
  final ValueChanged<String> onAdd;

  @override
  ConsumerState<ShoppingAddBar> createState() => _ShoppingAddBarState();
}

class _ShoppingAddBarState extends ConsumerState<ShoppingAddBar> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  ShoppingAddQuery get _query =>
      ref.read(shoppingAddQueryProvider(widget.listId).notifier);

  void _add(String name) {
    widget.onAdd(name);
    _controller.clear();
    _query.set('');
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      _focus.requestFocus();
      return;
    }
    _add(text);
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final suggestions = ref.watch(
      shoppingSuggestionsProvider(
        widget.listId,
        context.l10n.shoppingCommonItems,
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border)),
        boxShadow: [
          BoxShadow(
            color: colors.shadowOf(AppOpacity.shadow),
            blurRadius: AppSpacing.lg,
            offset: const Offset(0, -AppSpacing.xs),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.md,
            children: [
              if (suggestions.isNotEmpty)
                _Chips(names: suggestions, onTap: _add),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePadding,
                ),
                child: _InputRow(
                  controller: _controller,
                  focus: _focus,
                  onChanged: _query.set,
                  onSubmit: _submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chips extends StatelessWidget {
  const _Chips({required this.names, required this.onTap});

  final List<String> names;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.minTapTarget - AppSpacing.sm,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
        itemCount: names.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (_, i) => ShoppingSuggestionChip(
          label: names[i],
          onTap: () => onTap(names[i]),
        ),
      ),
    );
  }
}

class _InputRow extends StatelessWidget {
  const _InputRow({
    required this.controller,
    required this.focus,
    required this.onChanged,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = context.l10n;
    final pill = OutlineInputBorder(
      borderRadius: AppRadius.chip,
      borderSide: BorderSide(color: colors.border),
    );
    return Row(
      spacing: AppSpacing.sm,
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            focusNode: focus,
            onChanged: onChanged,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => onSubmit(),
            // Keep the keyboard open after Done for the next item.
            onEditingComplete: () {},
            decoration: InputDecoration(
              hintText: l10n.shoppingListQuickAddHint,
              filled: true,
              fillColor: colors.background,
              isDense: true,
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
          ),
        ),
        IconButton.filled(
          onPressed: onSubmit,
          tooltip: l10n.shoppingListAdd,
          constraints: const BoxConstraints.tightFor(
            width: AppSizes.minTapTarget,
            height: AppSizes.minTapTarget,
          ),
          style: IconButton.styleFrom(
            backgroundColor: colors.primary,
            foregroundColor: colors.onPrimary,
          ),
          icon: const Icon(AppIcons.add),
        ),
      ],
    );
  }
}
