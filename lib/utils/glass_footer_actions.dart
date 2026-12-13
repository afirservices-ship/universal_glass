import 'package:flutter/material.dart';
import 'package:universal_glass/components/grids/glass_grid_item_width.dart';
import 'package:universal_glass/components/grids/glass_responsive_grid.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';

/// Zone d'actions responsive générique pour [GlassFooter].
/// Utilise [GlassResponsiveGrid] pour rester cohérent avec le reste du système.
///
/// - Adapte les colonnes au nombre d'actions (évite le stack vertical mobile)
/// - [itemWidth] + [expandItems] contrôlent la contrainte des enfants
class GlassFooterActions extends StatelessWidget {
  final List<Widget> children;
  final double spacing;
  final double runSpacing;
  final EdgeInsetsGeometry padding;
  final GlassGridItemWidth itemWidth;
  final bool expandItems;
  final AlignmentGeometry alignment;
  final int? mobileColumns;
  final int? tabletColumns;
  final int? desktopColumns;

  const GlassFooterActions({
    super.key,
    required this.children,
    this.spacing = 10,
    this.runSpacing = 8,
    this.padding = EdgeInsets.zero,
    this.itemWidth = GlassGridItemWidth.content,
    this.expandItems = true,
    this.alignment = Alignment.centerRight,
    this.mobileColumns,
    this.tabletColumns,
    this.desktopColumns,
  });

  @override
  Widget build(BuildContext context) {
    final GlassLayoutContext glass = GlassLayoutScope.of(context);
    final int count = children.length;

    if (count == 0) {
      return const SizedBox.shrink();
    }

    // Colonnes dynamiques : évite 1 action = 1 ligne sur mobile
    final int mColumns = mobileColumns ?? count.clamp(1, 2);
    final int tColumns = tabletColumns ?? count.clamp(1, 2);
    final int dColumns = desktopColumns ?? count.clamp(1, 4);

    return Padding(
      padding: padding,
      child: Align(
        alignment: alignment,
        child: GlassResponsiveGrid(
          spacing: glass.spacing(spacing),
          runSpacing: glass.spacing(runSpacing),
          mobileColumns: mColumns,
          tabletColumns: tColumns,
          desktopColumns: dColumns,
          itemWidth: itemWidth,
          expandItems: expandItems,
          children: children,
        ),
      ),
    );
  }
}
