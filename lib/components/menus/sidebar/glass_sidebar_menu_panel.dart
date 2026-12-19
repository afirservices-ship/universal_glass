import 'package:flutter/material.dart';

import 'package:universal_glass/components/surface/glass_surface_container.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/enums/glass_enums.dart';

import '../core/glass_menu_config.dart';
import '../core/glass_menu_item.dart';
import '../core/glass_menu_resolver.dart';
import '../core/glass_menu_types.dart';
import '../widgets/glass_menu_item_widget.dart';

/// ============================================================================
/// GLASS SIDEBAR MENU PANEL
/// ============================================================================
///
/// Panneau visuel du menu latéral Universal Glass.
///
/// Responsabilités :
/// - positionner le panneau à gauche ou à droite ;
/// - appliquer les dimensions et le style résolus ;
/// - afficher l'en-tête, le titre, les éléments et le pied de page ;
/// - gérer la fermeture du menu ;
/// - prendre en charge les styles Glass et les dégradés ;
/// - afficher un séparateur lumineux entre deux groupes de navigation.
///
/// La gestion de l'animation et de l'ouverture reste dans
/// [GlassSidebarMenu].
class GlassSidebarMenuPanel extends StatelessWidget {
  const GlassSidebarMenuPanel({
    super.key,
    required this.items,
    this.config = const GlassMenuConfig(),
    this.title,
    this.header,
    this.footer,
    this.onItemSelected,
    this.onClose,

    /// Index du premier élément du second groupe, après filtrage des éléments
    /// invisibles.
    ///
    /// Exemple :
    /// - 0 : séparateur avant le premier élément ;
    /// - 4 : séparateur avant le cinquième élément visible ;
    /// - null : aucun séparateur.
    ///
    /// Pour séparer deux groupes non vides, utiliser un index strictement
    /// supérieur à zéro et inférieur au nombre d'éléments visibles.
    this.separatorBeforeIndex,

    /// Active ou désactive le séparateur lumineux.
    this.showGroupSeparator = true,

    /// Couleur principale du séparateur.
    ///
    /// Si elle n'est pas renseignée, la couleur primaire du thème Flutter
    /// est utilisée.
    this.separatorColor,

    /// Épaisseur du trait lumineux.
    this.separatorThickness = 1.0,

    /// Marge verticale autour du séparateur.
    this.separatorVerticalMargin = 8.0,

    /// Marge horizontale du séparateur.
    this.separatorHorizontalMargin = 16.0,

    /// Intensité de la lueur.
    ///
    /// Une valeur de 0 désactive la lueur tout en conservant le trait.
    this.separatorGlow = 0.65,
  });

  final List<GlassMenuItem> items;
  final GlassMenuConfig config;
  final String? title;
  final Widget? header;
  final Widget? footer;
  final ValueChanged<GlassMenuItem>? onItemSelected;
  final VoidCallback? onClose;

  final int? separatorBeforeIndex;
  final bool showGroupSeparator;
  final Color? separatorColor;
  final double separatorThickness;
  final double separatorVerticalMargin;
  final double separatorHorizontalMargin;
  final double separatorGlow;

  @override
  Widget build(BuildContext context) {
    final style = GlassMenuResolver.resolve(context, config);
    final isLeft = config.side == GlassMenuSide.left;
    final screenWidth = MediaQuery.sizeOf(context).width;

    final maxWidth = style.maxWidth.isFinite ? style.maxWidth : screenWidth;

    final availableWidth = screenWidth.clamp(0.0, maxWidth).toDouble();

    final requestedWidth = style.width ?? maxWidth;

    final panelWidth = requestedWidth.clamp(0.0, availableWidth).toDouble();

    final minWidth = style.minWidth.clamp(0.0, panelWidth).toDouble();

    final effectiveWidth = panelWidth < minWidth ? minWidth : panelWidth;

    final panel = SizedBox(
      width: effectiveWidth,
      height: double.infinity,
      child: _buildPanelContent(context: context, style: style),
    );

    return Align(
      alignment: isLeft ? Alignment.centerLeft : Alignment.centerRight,
      child: panel,
    );
  }

  /// Construit le panneau en appliquant le style résolu.
  Widget _buildPanelContent({
    required BuildContext context,
    required ResolvedGlassMenuStyle style,
  }) {
    final bool isLeft = config.side == GlassMenuSide.left;

    final Widget content = SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (header != null) header!,
          if (title != null) _buildTitle(context, style),
          Expanded(child: _buildItems(context, style)),
          if (footer != null) footer!,
        ],
      ),
    );

    // -------------------------------------------------------------------------
    // SURFACE UNIVERSAL GLASS
    // -------------------------------------------------------------------------

    if (style.glassStyle != null && style.gradient == null) {
      final GlassLayoutContext glass = GlassLayoutScope.of(context);

      return GlassSurfaceContainer(
        // Style et effets du thème Universal Glass.
        style: style.glassStyle!,
        effects: glass.effects,
        role: GlassSurfaceRole.menu,

        // Dimensions et disposition.
        width: style.width,
        height: double.infinity,
        padding: EdgeInsets.zero,
        borderRadius: BorderRadius.zero,
        shape: GlassShapeType.squareRounded,

        // Apparence.
        backgroundColor: style.backgroundColor,
        backgroundOpacity: style.backgroundOpacity,

        // Effets.
        disableBackdropEffects: config.disableBackdropEffects,
        disableShadow: style.disableShadow,
        liftOnHover: false,

        child: content,
      );
    }

    // -------------------------------------------------------------------------
    // SURFACE PERSONNALISÉE AVEC DÉGRADÉ
    // -------------------------------------------------------------------------

    return DecoratedBox(
      decoration: BoxDecoration(
        color: style.gradient == null
            ? style.backgroundColor.withValues(
                alpha: style.backgroundOpacity.clamp(0.0, 1.0).toDouble(),
              )
            : null,
        gradient: style.gradient,
        border: style.borderWidth > 0
            ? Border(
                left: isLeft
                    ? BorderSide(
                        color: style.borderColor,
                        width: style.borderWidth,
                      )
                    : BorderSide.none,
                right: !isLeft
                    ? BorderSide(
                        color: style.borderColor,
                        width: style.borderWidth,
                      )
                    : BorderSide.none,
              )
            : null,
        boxShadow: style.disableShadow
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.20),
                  blurRadius: style.elevation * 2,
                  offset: Offset(isLeft ? 3 : -3, 0),
                ),
              ],
      ),
      child: Material(type: MaterialType.transparency, child: content),
    );
  }

  /// Construit le titre et le bouton de fermeture.
  Widget _buildTitle(BuildContext context, ResolvedGlassMenuStyle style) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(color: style.foregroundColor),
            ),
          ),
          IconButton(
            tooltip: 'Fermer le menu',
            onPressed: onClose,
            icon: Icon(Icons.close, color: style.foregroundColor),
          ),
        ],
      ),
    );
  }

  /// Affiche les éléments visibles et le séparateur entre les groupes.
  ///
  /// IMPORTANT :
  /// `ListView.separated` utilise deux indexations différentes :
  ///
  /// - itemBuilder reçoit uniquement les index des éléments ;
  /// - separatorBuilder reçoit les index des séparateurs entre éléments.
  ///
  /// Le séparateur situé avant l'élément N est donc le séparateur N - 1.
  /// Il ne doit pas être traité comme un élément métier supplémentaire
  /// dans itemBuilder.
  Widget _buildItems(BuildContext context, ResolvedGlassMenuStyle style) {
    final visibleItems = items
        .where((item) => item.visible)
        .toList(growable: false);

    final int? requestedIndex = separatorBeforeIndex;

    final bool shouldShowSeparator =
        showGroupSeparator &&
        requestedIndex != null &&
        requestedIndex > 0 &&
        requestedIndex < visibleItems.length;

    // ListView.separated crée les séparateurs entre les éléments.
    // Le séparateur lumineux remplace uniquement l'espacement normal
    // à l'emplacement choisi.
    return ListView.separated(
      padding: style.padding,
      itemCount: visibleItems.length,

      separatorBuilder: (context, index) {
        // Le séparateur avant l'élément d'index requestedIndex correspond
        // au séparateur d'index requestedIndex - 1.
        if (shouldShowSeparator && index == requestedIndex - 1) {
          return _buildGroupSeparator(context);
        }

        // Les autres séparateurs conservent l'espacement normal.
        return SizedBox(height: style.itemSpacing);
      },

      itemBuilder: (context, index) {
        // Aucun décalage n'est nécessaire ici :
        // itemBuilder reçoit directement l'index réel de l'élément.
        final GlassMenuItem item = visibleItems[index];

        return GlassMenuItemWidget(
          item: item,
          config: config,
          onSelected: item.isEnabled
              ? () {
                  // Exécuter le callback de navigation de l'élément.
                  item.onPressed?.call();

                  // Notifier le menu parent si nécessaire.
                  onItemSelected?.call(item);

                  // Fermer le menu après la sélection.
                  if (config.closeOnItemTap) {
                    onClose?.call();
                  }
                }
              : null,
        );
      },
    );
  }

  /// Construit un séparateur lumineux discret, cohérent avec le thème actif.
  Widget _buildGroupSeparator(BuildContext context) {
    final Color color = separatorColor ?? Theme.of(context).colorScheme.primary;

    final double glow = separatorGlow.clamp(0.0, 1.0).toDouble();

    final double thickness = separatorThickness.clamp(0.5, 4.0).toDouble();

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: separatorHorizontalMargin,
        vertical: separatorVerticalMargin,
      ),
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: Container(
            height: thickness,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(thickness),
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  color.withValues(alpha: 0.0),
                  color.withValues(alpha: 0.45 + glow * 0.45),
                  color.withValues(alpha: 0.45 + glow * 0.45),
                  color.withValues(alpha: 0.0),
                ],
                stops: const [0.0, 0.25, 0.75, 1.0],
              ),
              boxShadow: glow > 0
                  ? [
                      BoxShadow(
                        color: color.withValues(alpha: glow * 0.35),
                        blurRadius: 8.0 * glow,
                        spreadRadius: glow,
                      ),
                    ]
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
