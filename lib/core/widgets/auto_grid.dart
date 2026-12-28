// =====================================================================
// auto_grid.dart — grid dengan jumlah kolom otomatis
// Kolom dihitung dari lebar yang tersedia (LayoutBuilder) dan skala teks
// sistem (MediaQuery). Item "yatim" (baris terakhir sendirian) dihindari.
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

class AutoGrid extends StatelessWidget {
  final List<Widget> children;
  final double minItemWidth;
  final double spacing;

  const AutoGrid({
    super.key,
    required this.children,
    required this.minItemWidth,
    this.spacing = AppSpacing.gap,
  });

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();

    // Teks sistem diperbesar -> lebar minimal kartu ikut membesar, sehingga
    // kolom berkurang dan teks tidak terhimpit. Dibatasi 1.0 - 1.6.
    final textScale = (MediaQuery.textScalerOf(context).scale(14) / 14)
        .clamp(1.0, 1.6)
        .toDouble();
    final minWidth = minItemWidth * textScale;

    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        var cols = ((w + spacing) / (minWidth + spacing)).floor();
        cols = cols.clamp(1, children.length).toInt();
        // 3 item + 2 kolom = 1 item yatim -> turunkan kolom
        while (cols > 1 && children.length % cols != 0) {
          cols--;
        }
        final itemWidth = (w - spacing * (cols - 1)) / cols;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final child in children)
              SizedBox(width: itemWidth, child: child),
          ],
        );
      },
    );
  }
}
