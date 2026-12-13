
import 'package:flutter/material.dart';

import 'package:universal_glass/components/surface/glass_surface_container.dart';
import 'package:universal_glass/enums/glass_enums.dart';

/// ============================================================================
/// GLASS APP BAR MOBILE MENU POPUP
/// ============================================================================
///
/// Conteneur visuel global du menu déroulant mobile de l'AppBar.
///
/// Responsabilités :
/// - gérer le fond global du menu ;
/// - permettre un fond uni ou un dégradé personnalisé ;
/// - appliquer un style Glass facultatif ;
/// - gérer les bordures, l'espacement et l'ombre ;
/// - contrôler le découpage des coins arrondis ;
/// - afficher les actions fournies par le composant parent.
///
/// Le style global du menu reste indépendant du style de chaque action.
class GlassAppBarMobileMenuPopup extends StatelessWidget {
  const GlassAppBarMobileMenuPopup({
    super.key,
    required this.child,
    this.glassStyle,
    this.backgroundColor,
    this.gradient,
    this.backgroundOpacity = 1.0,
    this.borderRadius = 14.0,
    this.padding = const EdgeInsets.all(6.0),
    this.elevation = 8.0,
    this.width,
    this.minWidth = 180.0,
    this.maxWidth = 280.0,
    this.disableBackdropEffects = false,
    this.disableShadow = false,
  });

  // ==========================================================================
  // CONTENU
  // ==========================================================================

  /// Contenu du menu, généralement une liste d'actions.
  final Widget child;

  // ==========================================================================
  // APPARENCE GLASS
  // ==========================================================================

  /// Style Glass facultatif du conteneur.
  ///
  /// Lorsqu'il est renseigné et qu'aucun dégradé n'est fourni,
  /// le rendu est délégué à [GlassSurfaceContainer].
  final GlassStyle? glassStyle;

  /// Couleur de fond unie.
  ///
  /// Utilisée lorsque [gradient] n'est pas fourni.
  final Color? backgroundColor;

  /// Dégradé du fond global.
  ///
  /// Prioritaire sur [backgroundColor] lorsqu'il est fourni.
  final Gradient? gradient;

  /// Opacité du fond comprise entre 0.0 et 1.0.
  final double backgroundOpacity;

  /// Rayon des coins du menu.
  ///
  /// Une valeur de 0 produit des coins carrés.
  /// Une valeur positive arrondit les quatre coins.
  final double borderRadius;

  /// Espacement intérieur du conteneur.
  final EdgeInsetsGeometry padding;

  /// Élévation utilisée pour calculer l'ombre.
  final double elevation;

  // ==========================================================================
  // DIMENSIONS
  // ==========================================================================

  /// Largeur explicite facultative.
  final double? width;

  /// Largeur minimale du menu.
  final double minWidth;

  /// Largeur maximale du menu.
  final double maxWidth;

  // ==========================================================================
  // EFFETS
  // ==========================================================================

  /// Désactive les effets d'arrière-plan Glass.
  final bool disableBackdropEffects;

  /// Désactive l'ombre du conteneur.
  final bool disableShadow;

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    // ------------------------------------------------------------------------
    // NORMALISATION DES PARAMÈTRES
    // ------------------------------------------------------------------------

    final double opacity = backgroundOpacity.clamp(0.0, 1.0).toDouble();

    final double effectiveMinWidth =
        minWidth.clamp(0.0, double.infinity).toDouble();

    final double effectiveMaxWidth = maxWidth < effectiveMinWidth
        ? effectiveMinWidth
        : maxWidth;

    final double effectiveRadius =
        borderRadius.clamp(0.0, double.infinity).toDouble();

    final BorderRadius radius = BorderRadius.circular(effectiveRadius);

    final BoxConstraints constraints = BoxConstraints(
      minWidth: effectiveMinWidth,
      maxWidth: effectiveMaxWidth,
    );

    final Widget content = Padding(
      padding: padding,
      child: child,
    );

    // ------------------------------------------------------------------------
    // CONTENEUR GLASS
    // ------------------------------------------------------------------------
    //
    // Lorsque le style Glass est fourni et qu'aucun dégradé n'est demandé,
    // le rendu visuel est confié à GlassSurfaceContainer.
    //
    // ClipRRect applique également le découpage extérieur afin de respecter
    // le rayon configuré.
    // ------------------------------------------------------------------------

    if (glassStyle != null && gradient == null) {
      return ConstrainedBox(
        constraints: constraints,
        child: ClipRRect(
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: GlassSurfaceContainer(
            style: glassStyle,
            role: GlassSurfaceRole.card,
            width: width,
            constraints: constraints,
            padding: EdgeInsets.zero,
            borderRadius: radius,
            liftOnHover: false,
            disableShadow: disableShadow,
            disableBackdropEffects: disableBackdropEffects,
            backgroundColor: backgroundColor,
            backgroundOpacity: opacity,
            child: content,
          ),
        ),
      );
    }

    // ------------------------------------------------------------------------
    // FOND CLASSIQUE OU DÉGRADÉ
    // ------------------------------------------------------------------------

    final BoxDecoration decoration = BoxDecoration(
      color: gradient == null
          ? (backgroundColor ?? Theme.of(context).colorScheme.surface)
              .withValues(alpha: opacity)
          : null,
      gradient: gradient,
      borderRadius: radius,
      boxShadow: elevation <= 0.0 || disableShadow
          ? null
          : <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: elevation * 2.0,
                offset: Offset(0.0, elevation / 2.0),
              ),
            ],
    );

    return ConstrainedBox(
      constraints: constraints,
      child: ClipRRect(
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Container(
          width: width,
          decoration: decoration,
          child: content,
        ),
      ),
    );
  }
}

