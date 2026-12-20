import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_document_colors.dart';
import '../../constants/app_sizes.dart';
import '../../constants/app_spacing.dart';
import '../../utils/png_size.dart';

/// PDF pages (PNG images) as white sheets on the screen background,
/// pinch to zoom. Each page is sized to fit the space whole, so the top
/// and bottom of a page are never hidden; more pages scroll.
/// The PDF itself is always white paper, in either theme.
class PdfPageList extends StatelessWidget {
  const PdfPageList({required this.pages, super.key});

  final List<Uint8List> pages;

  static const double _maxZoom = 4;

  /// A4 portrait, used when a page's size cannot be read.
  static const double _fallbackAspect = 210 / 297;

  static double _aspect(Uint8List png) => switch (PngSize.of(png)) {
    (final w, final h) when w > 0 && h > 0 => w / h,
    _ => _fallbackAspect,
  };

  @override
  Widget build(BuildContext context) {
    final shadow = context.appColors.border;
    return LayoutBuilder(
      builder: (context, constraints) {
        const pad = AppSpacing.pagePadding;
        final maxWidth = constraints.maxWidth - 2 * pad;
        final maxHeight = constraints.maxHeight - 2 * pad;
        return InteractiveViewer(
          maxScale: _maxZoom,
          child: ListView.separated(
            padding: const EdgeInsets.all(pad),
            itemCount: pages.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.lg),
            itemBuilder: (_, i) {
              final aspect = _aspect(pages[i]);
              final width = maxHeight > 0
                  ? (maxHeight * aspect).clamp(0.0, maxWidth)
                  : maxWidth;
              return Center(
                child: SizedBox(
                  width: width,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      // PDF margins are transparent; pages are white paper.
                      color: AppDocumentColors.paper,
                      boxShadow: [
                        BoxShadow(
                          color: shadow,
                          blurRadius: AppSizes.pageShadowBlur,
                        ),
                      ],
                    ),
                    child: Image.memory(
                      pages[i],
                      fit: BoxFit.fitWidth,
                      gaplessPlayback: true,
                      semanticLabel: '${i + 1}',
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
