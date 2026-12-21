import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_durations.dart';

/// Wraps the whole app so a theme change can play a circular reveal: the
/// old look is frozen as a picture, the new theme is applied underneath,
/// and a circle grows from where the finger last touched the screen until
/// the picture is gone. Skipped when the system asks for reduced motion.
class ThemeReveal extends StatefulWidget {
  const ThemeReveal({required this.child, super.key});

  final Widget child;

  /// Runs [change] (which switches the theme) behind the reveal. Without a
  /// [ThemeReveal] above [context], or with animations turned off, it just
  /// runs [change].
  static Future<void> run(
    BuildContext context,
    Future<void> Function() change,
  ) {
    final state = context.findAncestorStateOfType<_ThemeRevealState>();
    if (state == null || MediaQuery.disableAnimationsOf(context)) {
      return change();
    }
    return state._run(change);
  }

  @override
  State<ThemeReveal> createState() => _ThemeRevealState();
}

class _ThemeRevealState extends State<ThemeReveal>
    with SingleTickerProviderStateMixin {
  final _boundary = GlobalKey();
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.themeReveal,
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOutQuart,
  );
  ui.Image? _snapshot;
  Offset _center = Offset.zero;

  Future<void> _run(Future<void> Function() change) async {
    if (_snapshot != null) return change();
    // Let a closing picker sheet slide away first, so it is not frozen
    // into the picture.
    await Future<void>.delayed(AppDurations.medium);
    final image = await _capture();
    if (image == null) return change();
    setState(() => _snapshot = image);
    await change();
    // The new theme rebuilds the whole app in one heavy frame. Let that
    // frame finish behind the picture, so the circle starts on a quiet
    // frame instead of stuttering at the start.
    await WidgetsBinding.instance.endOfFrame;
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return image.dispose();
    await _controller.forward(from: 0);
    if (!mounted) return image.dispose();
    setState(() => _snapshot = null);
    // Free the picture only once nothing paints it any more.
    WidgetsBinding.instance.addPostFrameCallback((_) => image.dispose());
  }

  Future<ui.Image?> _capture() async {
    if (!mounted) return null;
    final boundary = _boundary.currentContext?.findRenderObject();
    if (boundary is! RenderRepaintBoundary) return null;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final image = await boundary.toImage(pixelRatio: ratio);
    if (mounted) return image;
    image.dispose();
    return null;
  }

  @override
  void dispose() {
    _controller.dispose();
    _snapshot?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = _snapshot;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) => _center = event.position,
      child: Stack(
        alignment: Alignment.topLeft,
        children: [
          RepaintBoundary(key: _boundary, child: widget.child),
          if (snapshot != null)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _progress,
                  builder: (context, picture) => ClipPath(
                    clipper: _HoleClipper(_center, _progress.value),
                    child: picture,
                  ),
                  child: RawImage(image: snapshot, fit: BoxFit.fill),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Everything except a circle around [center] that grows with [fraction]
/// until it reaches the farthest corner.
class _HoleClipper extends CustomClipper<Path> {
  _HoleClipper(this.center, this.fraction);

  final Offset center;
  final double fraction;

  @override
  Path getClip(Size size) {
    final corners = [
      Offset.zero,
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ];
    final reach = corners.map((c) => (c - center).distance).reduce(math.max);
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addOval(Rect.fromCircle(center: center, radius: reach * fraction));
  }

  @override
  bool shouldReclip(_HoleClipper old) =>
      old.center != center || old.fraction != fraction;
}
