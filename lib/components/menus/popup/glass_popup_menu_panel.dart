
import 'package:flutter/material.dart';

import 'package:universal_glass/components/surface/glass_surface_container.dart';
import 'package:universal_glass/enums/glass_enums.dart';

import '../core/glass_menu_config.dart';
import '../core/glass_menu_item.dart';
import '../core/glass_menu_resolver.dart';
import '../widgets/glass_menu_item_widget.dart';

/// ============================================================================
/// GLASS POPUP MENU PANEL
/// ============================================================================
///
/// Panneau visuel utilisé comme contenu d'un menu popup Glass.
///
/// Responsabilités :
/// - résoudre l'apparence du panneau à partir de [GlassMenuConfig] ;
/// - appliquer le fond, le dégradé, l'opacité et les bordures ;
/// - gérer les contraintes de largeur et de hauteur ;
/// - afficher les éléments visibles et les séparateurs ;
/// - déléguer le rendu des actions à [GlassMenuItemWidget].
///
/// La fermeture de la route popup reste sous la responsabilité du parent.
class GlassPopupMenuPanel extends StatelessWidget {
  const GlassPopupMenuPanel({
    super.key,
    required this.items,
    this.config = const GlassMenuConfig(),
    this.onItemSelected,
  });

  /// Éléments proposés dans le menu.
  final List<GlassMenuItem> items;

  /// Configuration visuelle et comportementale.
  final GlassMenuConfig config;

  /// Callback exécuté lorsqu'un élément activable est sélectionné.
  ///
  /// Ce widget ne ferme pas directement la route du popup.
  final ValueChanged<GlassMenuItem>? onItemSelected;

  @override
  Widget build(BuildContext context) {
    final ResolvedGlassMenuStyle style = GlassMenuResolver.resolve(
      context,
      config,
    );

    final List<GlassMenuItem> visibleItems = items
        .where((GlassMenuItem item) => item.visible)
        .toList(growable: false);

    final BorderRadius borderRadius = BorderRadius.circular(
      style.borderRadius,
    );

    final BoxConstraints constraints = BoxConstraints(
      minWidth: style.minWidth,
      maxWidth: style.maxWidth,
      maxHeight: style.maxHeight ?? double.infinity,
    );

    final Widget content = _buildContent(
      items: visibleItems,
      config: config,
      style: style,
    );

    final Widget constrainedContent = ConstrainedBox(
      constraints: constraints,
      child: SizedBox(
        width: style.width,
        child: content,
      ),
    );

    final Widget panel = _buildPanel(
      style: style,
      borderRadius: borderRadius,
      constraints: constraints,
      content: constrainedContent,
    );

    return Material(
      type: MaterialType.transparency,
      child: ClipRRect(
        borderRadius: borderRadius,
        child: panel,
      ),
    );
  }

  /// Construit la surface extérieure du panneau.
  ///
  /// Le moteur Glass est utilisé lorsqu'un style Glass est défini sans
  /// dégradé personnalisé. Dans les autres cas, une décoration Flutter
  /// classique préserve les couleurs, les dégradés et les bordures.
  Widget _buildPanel({
    required ResolvedGlassMenuStyle style,
    required BorderRadius borderRadius,
    required BoxConstraints constraints,
    required Widget content,
  }) {
    if (style.glassStyle != null && style.gradient == null) {
      return GlassSurfaceContainer(
        style: style.glassStyle!,
        role: GlassSurfaceRole.menu,
        width: style.width,
        constraints: constraints,
        padding: EdgeInsets.zero,
        borderRadius: borderRadius,
        liftOnHover: false,
        disableShadow: style.disableShadow,
        disableBackdropEffects: style.disableBackdropEffects,
        backgroundColor: style.backgroundColor,
        backgroundOpacity: style.backgroundOpacity,
        child: Padding(
          padding: style.padding,
          child: content,
        ),
      );
    }

    final BoxDecoration decoration = BoxDecoration(
      color: style.gradient == null
          ? style.backgroundColor.withValues(
              alpha: style.backgroundOpacity,
            )
          : null,
      gradient: style.gradient,
      borderRadius: borderRadius,
      border: style.borderWidth > 0
          ? Border.all(
              color: style.borderColor,
              width: style.borderWidth,
            )
          : null,
      boxShadow: _resolveBoxShadow(style),
    );

    return DecoratedBox(
      decoration: decoration,
      child: Padding(
        padding: style.padding,
        child: content,
      ),
    );
  }

  /// Calcule l'ombre du panneau.
  List<BoxShadow>? _resolveBoxShadow(
    ResolvedGlassMenuStyle style,
  ) {
    if (style.disableShadow || style.elevation <= 0) {
      return null;
    }

    return [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.18),
        blurRadius: style.elevation * 2,
        offset: Offset(0, style.elevation / 2),
      ),
    ];
  }

  /// Construit les éléments visibles du menu.
  Widget _buildContent({
    required List<GlassMenuItem> items,
    required GlassMenuConfig config,
    required ResolvedGlassMenuStyle style,
  }) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    return SingleChildScrollView(
      padding: EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int index = 0; index < items.length; index++) ...[
            if (index > 0 && style.showDividers)
              Divider(
                height: 1,
                thickness: 1,
                color: style.borderColor.withValues(alpha: 0.5),
              ),
            if (index > 0 &&
                !style.showDividers &&
                style.itemSpacing > 0)
              SizedBox(height: style.itemSpacing),
            GlassMenuItemWidget(
              item: items[index],
              config: config,
              onSelected: items[index].isEnabled
                  ? () => onItemSelected?.call(items[index])
                  : null,
            ),
          ],
        ],
      ),
    );
  }
}

