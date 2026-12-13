
import 'package:flutter/material.dart';

import 'package:universal_glass/components/menus/menu.dart';
import 'package:universal_glass/core/app_bar/glass_app_bar_menu_action.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/enums/glass_enums.dart';

/// ============================================================================
/// GLASS APP BAR MOBILE MENU
/// ============================================================================
///
/// Menu responsive des actions de l'AppBar.
///
/// Responsabilités :
/// - afficher un bouton circulaire pour ouvrir le menu ;
/// - convertir les actions AppBar en éléments de menu Glass ;
/// - préserver les personnalisations visuelles de chaque action ;
/// - transmettre la configuration des bulles et transformations ;
/// - centraliser la configuration visuelle du popup ;
/// - ouvrir le menu sous le bouton avec une animation descendante ;
/// - conserver la cohérence avec le thème Glass actif.
///
/// Le positionnement et l'animation sont spécifiques à ce menu.
/// Les autres menus popup conservent leur comportement habituel.
class GlassAppBarMobileMenu extends StatelessWidget {
  const GlassAppBarMobileMenu({
    super.key,
    required this.actions,
    required this.layout,
    required this.actionDecoration,
    required this.iconColor,
    this.leadingSpacing = 8.0,
    this.buttonSize = 40.0,
    this.iconSize = 22.0,
    this.menuOffset = const Offset(0, 8),
    this.tooltip = 'Actions',
    this.backgroundColor,
    this.gradient,
    this.backgroundOpacity = 1.0,
    this.borderRadius = 14.0,
    this.elevation = 8.0,
    this.glassStyle,
    this.menuPadding = const EdgeInsets.all(6.0),
    this.minMenuWidth = 180.0,
    this.maxMenuWidth = 280.0,
    this.disableBackdropEffects = false,
    this.disableShadow = false,
  });

  // ==========================================================================
  // ACTIONS ET RESPONSIVE
  // ==========================================================================

  /// Actions disponibles dans le menu.
  final List<GlassAppBarMenuAction> actions;

  /// Contexte de mise en page responsive.
  final GlassLayoutContext layout;

  // ==========================================================================
  // BOUTON D'OUVERTURE
  // ==========================================================================

  /// Décoration du bouton d'ouverture.
  final BoxDecoration actionDecoration;

  /// Couleur de l'icône du bouton.
  final Color iconColor;

  /// Espacement avant le bouton.
  final double leadingSpacing;

  /// Taille du bouton avant adaptation responsive.
  final double buttonSize;

  /// Taille de l'icône avant adaptation responsive.
  final double iconSize;

  /// Décalage du popup par rapport au bouton.
  ///
  /// La valeur verticale représente l'espace entre le bouton et le menu.
  final Offset menuOffset;

  /// Description accessible du bouton.
  final String tooltip;

  // ==========================================================================
  // APPARENCE DU MENU
  // ==========================================================================

  /// Couleur de fond globale du popup.
  final Color? backgroundColor;

  /// Dégradé de fond global du popup.
  final Gradient? gradient;

  /// Opacité du fond global.
  final double backgroundOpacity;

  /// Rayon des coins du popup.
  final double borderRadius;

  /// Élévation du popup.
  final double elevation;

  /// Style Glass global du popup.
  final GlassStyle? glassStyle;

  /// Espacement intérieur du popup.
  final EdgeInsetsGeometry menuPadding;

  // ==========================================================================
  // DIMENSIONS ET EFFETS
  // ==========================================================================

  /// Largeur minimale du popup.
  final double minMenuWidth;

  /// Largeur maximale du popup.
  final double maxMenuWidth;

  /// Désactive les effets d'arrière-plan.
  final bool disableBackdropEffects;

  /// Désactive l'ombre du popup.
  final bool disableShadow;

  // ==========================================================================
  // CONVERSION DES ACTIONS
  // ==========================================================================

  /// Convertit les actions de l'AppBar en éléments de menu Glass.
  ///
  /// Les propriétés individuelles sont conservées :
  /// - contenu, état et callback ;
  /// - couleurs, dégradés et style Glass ;
  /// - forme, dimensions et couleurs de la bulle ;
  /// - bordure et espacement intérieur de la bulle ;
  /// - transformation visuelle de la bulle.
  ///
  /// Les actions désactivées restent visibles, mais ne sont pas interactives.
  List<GlassMenuItem> _buildMenuItems() {
    return actions.map((GlassAppBarMenuAction action) {
      return GlassMenuItem(
        // --------------------------------------------------------------------
        // CONTENU ET COMPORTEMENT
        // --------------------------------------------------------------------
        label: action.label,
        icon: action.icon,
        enabled: action.enabled,
        onPressed: action.onPressed,

        // --------------------------------------------------------------------
        // APPARENCE DE L'ACTION
        // --------------------------------------------------------------------
        backgroundColor: action.backgroundColor,
        foregroundColor: action.color,
        iconColor: action.iconColor,
        gradient: action.gradient,
        glassStyle: action.glassStyle,

        // --------------------------------------------------------------------
        // CONFIGURATION DE LA BULLE
        // --------------------------------------------------------------------
        iconBubble: action.iconBubble,
        iconBubbleCircle: action.iconBubbleCircle,
        iconBubbleSize: action.iconBubbleSize,
        iconBubbleRadius: action.iconBubbleRadius,
        iconBubbleColor: action.iconBubbleColor,
        iconBubbleBorderColor: action.iconBubbleBorderColor,
        iconBubbleIconColor: action.iconBubbleIconColor,
        iconBubbleBorderWidth: action.iconBubbleBorderWidth,
        iconBubblePadding: action.iconBubblePadding,

        // --------------------------------------------------------------------
        // TRANSFORMATION VISUELLE DE LA BULLE
        // --------------------------------------------------------------------
        transform: action.transform,
      );
    }).toList(growable: false);
  }

  // ==========================================================================
  // CONFIGURATION DU MENU
  // ==========================================================================

  /// Construit la configuration du popup.
  ///
  /// Le menu s'ouvre sous le déclencheur et s'aligne sur son bord droit.
  /// L'animation descendante est réservée au menu mobile de l'AppBar.
  GlassMenuConfig _buildMenuConfig({
    required double effectiveBorderRadius,
    required double effectiveMinWidth,
    required double effectiveMaxWidth,
  }) {
    return GlassMenuConfig(
      type: GlassMenuType.popup,

      // Apparence globale.
      backgroundColor: backgroundColor,
      backgroundOpacity: backgroundOpacity.clamp(0.0, 1.0).toDouble(),
      gradient: gradient,
      borderRadius: effectiveBorderRadius,
      elevation: disableShadow ? 0.0 : elevation,
      glassStyle: glassStyle,

      // Espacement et dimensions.
      padding: menuPadding,
      minWidth: effectiveMinWidth,
      maxWidth: effectiveMaxWidth,

      // Positionnement.
      side: GlassMenuSide.right,
      alignment: GlassMenuAlignment.end,
      offset: menuOffset,

      // Comportement spécifique à l'AppBar mobile.
      openBelowTrigger: true,
      slideDownAnimation: true,

      // Comportement général.
      closeOnItemTap: true,
      closeOnOutsideTap: true,
      enableAnimation: true,

      // Effets.
      disableBackdropEffects: disableBackdropEffects,
      disableShadow: disableShadow,
    );
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final double effectiveButtonSize = layout
        .size(buttonSize)
        .clamp(36.0, 44.0)
        .toDouble();

    final double effectiveIconSize = layout
        .size(iconSize)
        .clamp(18.0, 24.0)
        .toDouble();

    final double effectiveBorderRadius =
        borderRadius.clamp(0.0, double.infinity).toDouble();

    final double effectiveMinWidth =
        minMenuWidth.clamp(0.0, double.infinity).toDouble();

    final double effectiveMaxWidth = maxMenuWidth
        .clamp(effectiveMinWidth, double.infinity)
        .toDouble();

    final List<GlassMenuItem> menuItems = _buildMenuItems();

    final GlassMenuConfig menuConfig = _buildMenuConfig(
      effectiveBorderRadius: effectiveBorderRadius,
      effectiveMinWidth: effectiveMinWidth,
      effectiveMaxWidth: effectiveMaxWidth,
    );

    return Padding(
      padding: EdgeInsets.only(
        left: layout.spacing(leadingSpacing),
      ),
      child: GlassPopupMenuButton(
        items: menuItems,
        config: menuConfig,
        tooltip: tooltip,
        child: Container(
          width: effectiveButtonSize,
          height: effectiveButtonSize,
          decoration: actionDecoration.copyWith(
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.more_vert,
            size: effectiveIconSize,
            color: iconColor,
          ),
        ),
      ),
    );
  }
}

