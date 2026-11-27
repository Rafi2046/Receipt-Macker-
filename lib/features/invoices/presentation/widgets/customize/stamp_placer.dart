import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../core/constants/app_opacity.dart';
import '../../../../../core/constants/app_sizes.dart';
import '../../../../../core/constants/app_spacing.dart';
import '../../../../../core/utils/extensions/l10n_extension.dart';

/// Page 1 of the PDF, whole, with a ring where the stamp sits. Tap or drag
/// anywhere on the page to move it; [onPlaced] gets the new centre as a
/// fraction of the page (0–1).
class StampPlacer extends StatefulWidget {
  const StampPlacer({
    required this.page,
    required this.paperMm,
    required this.x,
    required this.y,
    required this.sizeMm,
    required this.onPlaced,
    super.key,
  });

  final Uint8List page;
  final (double, double) paperMm;
  final double x;
  final double y;
  final double sizeMm;
  final void Function(double x, double y) onPlaced;

  @override
  State<StampPlacer> createState() => _StampPlacerState();
}

class _StampPlacerState extends State<StampPlacer> {
  /// Where the finger put the stamp, shown until the PDF catches up.
  Offset? _pending;

  @override
  void didUpdateWidget(StampPlacer old) {
    super.didUpdateWidget(old);
    if (old.x != widget.x || old.y != widget.y) _pending = null;
  }

  Offset _fraction(Offset local, Size size) => Offset(
    (local.dx / size.width).clamp(0, 1),
    (local.dy / size.height).clamp(0, 1),
  );

  void _move(Offset local, Size size) =>
      setState(() => _pending = _fraction(local, size));

  void _commit() {
    final at = _pending;
    if (at != null) widget.onPlaced(at.dx, at.dy);
  }

  @override
  Widget build(BuildContext context) {
    final (w, h) = widget.paperMm;
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Center(
        child: AspectRatio(
          aspectRatio: w / h,
          child: LayoutBuilder(
            builder: (context, box) {
              final size = box.biggest;
              final at = _pending ?? Offset(widget.x, widget.y);
              final d = size.width * widget.sizeMm / w;
              return Semantics(
                label: context.l10n.stampHint,
                child: GestureDetector(
                  onTapDown: (e) => _move(e.localPosition, size),
                  onTapUp: (_) => _commit(),
                  onPanStart: (e) => _move(e.localPosition, size),
                  onPanUpdate: (e) => _move(e.localPosition, size),
                  onPanEnd: (_) => _commit(),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border.all(color: colors.border),
                          ),
                          child: Image.memory(widget.page, fit: BoxFit.fill),
                        ),
                      ),
                      Positioned(
                        left: at.dx * size.width - d / 2,
                        top: at.dy * size.height - d / 2,
                        width: d,
                        height: d,
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colors.primary.withValues(
                                alpha: AppOpacity.tint,
                              ),
                              border: Border.all(
                                color: colors.primary,
                                width: AppSizes.selectedBorderWidth,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
