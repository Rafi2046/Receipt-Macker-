import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../core/constants/app_opacity.dart';
import '../../../../../core/constants/app_spacing.dart';
import '../../../../../core/utils/extensions/l10n_extension.dart';
import 'stamp_seal_painter.dart';

/// Page 1 of the PDF (made without the seal), whole, with the seal drawn on
/// top by the app. Tap or drag anywhere on the page and it moves at once;
/// [onPlaced] gets the new centre as a fraction of the page (0–1).
class StampPlacer extends StatefulWidget {
  const StampPlacer({
    required this.page,
    required this.paperMm,
    required this.x,
    required this.y,
    required this.sizeMm,
    required this.label,
    required this.color,
    required this.onPlaced,
    this.backing,
    super.key,
  });

  /// White disc behind the seal on dark-page designs.
  final Color? backing;

  /// Paid, Unpaid…, in the PDF's language.
  final String label;

  /// The PDF's accent, which tints the seal.
  final Color color;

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
  /// Where the finger is while dragging; saved when it lifts.
  Offset? _pending;
  bool _dragging = false;

  @override
  void didUpdateWidget(StampPlacer old) {
    super.didUpdateWidget(old);
    if (!_dragging && (old.x != widget.x || old.y != widget.y)) {
      _pending = null;
    }
  }

  Offset _fraction(Offset local, Size size) => Offset(
    (local.dx / size.width).clamp(0, 1),
    (local.dy / size.height).clamp(0, 1),
  );

  void _move(Offset local, Size size) =>
      setState(() => _pending = _fraction(local, size));

  void _commit() {
    final at = _pending;
    setState(() => _dragging = false);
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
                  onPanStart: (e) {
                    _dragging = true;
                    _move(e.localPosition, size);
                  },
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
                            // A soft halo only while dragging.
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _dragging
                                  ? colors.primary.withValues(
                                      alpha: AppOpacity.tint,
                                    )
                                  : null,
                            ),
                            child: CustomPaint(
                              painter: StampSealPainter(
                                label: widget.label,
                                color: widget.color,
                                backing: widget.backing,
                                textStyle:
                                    context.textStyles.titleSmall ??
                                    const TextStyle(),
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
