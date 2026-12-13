
import 'package:flutter/material.dart';

import '../core/glass_menu_config.dart';
import '../core/glass_menu_item.dart';
import '../core/glass_menu_types.dart';
import 'glass_popup_menu_panel.dart';

/// ============================================================================
/// GLASS POPUP MENU ROUTE RESULT
/// ============================================================================
///
/// Résultat de la création d'un menu popup Glass.
///
/// Expose la route et le résultat de fermeture afin que le déclencheur puisse
/// fermer uniquement le menu qu'il a ouvert.
class GlassPopupMenuRouteResult {
  const GlassPopupMenuRouteResult({
    required this.route,
    required this.completed,
  });

  /// Route précise créée pour ce menu.
  final RawDialogRoute<GlassMenuItem> route;

  /// Résultat obtenu lorsque la route est fermée.
  final Future<GlassMenuItem?> completed;
}

/// ============================================================================
/// OPEN GLASS POPUP MENU ROUTE
/// ============================================================================
///
/// Crée et affiche un menu popup Glass.
///
/// Responsabilités :
/// - calculer la position du popup dans l'écran ;
/// - limiter ses dimensions à l'espace disponible ;
/// - afficher le panneau du menu ;
/// - exécuter l'action de l'élément sélectionné ;
/// - notifier le callback global facultatif ;
/// - fermer uniquement la route de ce menu.
///
/// POSITIONNEMENT :
///
/// Lorsque [GlassMenuConfig.openBelowTrigger] vaut `true` :
/// - le menu s'ouvre sous le rectangle du déclencheur ;
/// - il peut toucher le bord droit de l'écran avec l'alignement `end` ;
/// - les marges extérieures horizontales et verticales sont supprimées.
///
/// IMPORTANT :
///
/// Le bord inférieur du menu est calculé à partir du rectangle fourni dans
/// [position]. Pour coller exactement au bord inférieur de toute l'AppBar,
/// le rectangle transmis doit représenter l'AppBar, et non uniquement son
/// bouton de menu.
///
/// Le callback [GlassMenuItem.onPressed] est exécuté dans cette fonction.
/// [GlassPopupMenuPanel] transmet uniquement l'élément sélectionné.
GlassPopupMenuRouteResult openGlassPopupMenuRoute({
  required BuildContext context,
  required RelativeRect position,
  required List<GlassMenuItem> items,
  GlassMenuConfig config = const GlassMenuConfig(),
  ValueChanged<GlassMenuItem>? onItemSelected,
}) {
  final Duration transitionDuration = config.enableAnimation
      ? config.animationDuration
      : Duration.zero;

  final NavigatorState navigator = Navigator.of(context);

  late final RawDialogRoute<GlassMenuItem> route;

  route = RawDialogRoute<GlassMenuItem>(
    barrierDismissible: config.closeOnOutsideTap,
    barrierLabel: 'Close menu',
    barrierColor: Colors.transparent,
    transitionDuration: transitionDuration,
    pageBuilder: (
      BuildContext dialogContext,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
    ) {
      final Size screenSize = MediaQuery.sizeOf(dialogContext);

      // ----------------------------------------------------------------------
      // MARGES DE SÉCURITÉ
      // ----------------------------------------------------------------------
      //
      // En mode openBelowTrigger, le menu peut être collé aux bords de l'écran.
      //
      // En mode historique, on conserve une marge de sécurité de 8 pixels.

      final double horizontalMargin = config.openBelowTrigger ? 0.0 : 8.0;
      final double verticalMargin = config.openBelowTrigger ? 0.0 : 8.0;

      // ----------------------------------------------------------------------
      // LARGEUR DISPONIBLE
      // ----------------------------------------------------------------------

      final double availableWidth = (screenSize.width - horizontalMargin * 2)
          .clamp(0.0, double.infinity)
          .toDouble();

      final double menuMaxWidth = config.maxWidth
          .clamp(0.0, availableWidth)
          .toDouble();

      final double menuMinWidth = config.minWidth
          .clamp(0.0, menuMaxWidth)
          .toDouble();

      final double preferredWidth = (config.width ?? menuMaxWidth)
          .clamp(menuMinWidth, menuMaxWidth)
          .toDouble();

      // ----------------------------------------------------------------------
      // POSITION HORIZONTALE
      // ----------------------------------------------------------------------

      final double triggerLeft = position.left;
      final double triggerRight = screenSize.width - position.right;
      final double triggerCenter = (triggerLeft + triggerRight) / 2;

      final double requestedLeft = switch (config.alignment) {
        GlassMenuAlignment.start =>
          triggerLeft + config.offset.dx,
        GlassMenuAlignment.center =>
          triggerCenter - preferredWidth / 2 + config.offset.dx,
        GlassMenuAlignment.end =>
          triggerRight - preferredWidth + config.offset.dx,
      };

      // Position maximale permettant de coller le menu au bord droit.
      final double rightAlignedLeft =
          (screenSize.width - preferredWidth)
              .clamp(0.0, screenSize.width)
              .toDouble();

      // Limites horizontales normales.
      final double maxLeft = (screenSize.width -
              preferredWidth -
              horizontalMargin)
          .clamp(horizontalMargin, double.infinity)
          .toDouble();

      // Avec openBelowTrigger + alignment.end, le menu touche le bord droit.
      //
      // Les autres configurations conservent leur comportement historique.
      final double safeLeft = config.openBelowTrigger &&
              config.alignment == GlassMenuAlignment.end
          ? rightAlignedLeft
          : requestedLeft
              .clamp(
                horizontalMargin,
                maxLeft,
              )
              .toDouble();

      // ----------------------------------------------------------------------
      // POSITION VERTICALE
      // ----------------------------------------------------------------------
      //
      // position.bottom représente la distance entre le bord inférieur du
      // rectangle de référence et le bord inférieur de l'écran.
      //
      // triggerBottom correspond donc à la coordonnée verticale du bord
      // inférieur de ce rectangle dans l'écran.

      final double triggerBottom = screenSize.height - position.bottom;

      final double requestedTop = config.openBelowTrigger
          ? triggerBottom + config.offset.dy
          : position.top + config.offset.dy;

      final double maxTop = (screenSize.height - verticalMargin)
          .clamp(verticalMargin, double.infinity)
          .toDouble();

      final double safeTop = requestedTop
          .clamp(
            verticalMargin,
            maxTop,
          )
          .toDouble();

      // ----------------------------------------------------------------------
      // HAUTEUR DISPONIBLE À PARTIR DE LA POSITION DU MENU
      // ----------------------------------------------------------------------

      final double availableHeightFromTop = (screenSize.height -
              safeTop -
              verticalMargin)
          .clamp(0.0, double.infinity)
          .toDouble();

      final double availableHeight = config.openBelowTrigger
          ? availableHeightFromTop
          : (screenSize.height - verticalMargin * 2)
              .clamp(0.0, double.infinity)
              .toDouble();

      final double effectiveMaxHeight = config.maxHeight == null
          ? availableHeight
          : config.maxHeight!
              .clamp(0.0, availableHeight)
              .toDouble();

      // ----------------------------------------------------------------------
      // CONFIGURATION EFFECTIVE
      // ----------------------------------------------------------------------

      final GlassMenuConfig effectiveConfig = config.copyWith(
        minWidth: menuMinWidth,
        maxWidth: menuMaxWidth,
        width: preferredWidth,
        maxHeight: effectiveMaxHeight,
      );

      // ----------------------------------------------------------------------
      // PANNEAU DU MENU
      // ----------------------------------------------------------------------

      return Stack(
        children: [
          Positioned(
            left: safeLeft,
            top: safeTop,
            child: Material(
              type: MaterialType.transparency,
              child: GlassPopupMenuPanel(
                items: items,
                config: effectiveConfig,
                onItemSelected: (GlassMenuItem item) {
                  if (!item.isEnabled) {
                    return;
                  }

                  // 1. Exécuter l'action de l'élément.
                  item.onPressed?.call();

                  // 2. Informer l'appelant si nécessaire.
                  onItemSelected?.call(item);

                  // 3. Fermer uniquement la route de ce popup.
                  if (config.closeOnItemTap &&
                      routeIsCurrent(dialogContext)) {
                    Navigator.of(dialogContext).pop<GlassMenuItem>(item);
                  }
                },
              ),
            ),
          ),
        ],
      );
    },

    // ------------------------------------------------------------------------
    // TRANSITION
    // ------------------------------------------------------------------------

    transitionBuilder: (
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child,
    ) {
      if (!config.enableAnimation) {
        return child;
      }

      final Animation<double> curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );

      // Animation spécifique : le menu descend jusqu'à sa position finale.
      if (config.slideDownAnimation) {
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, -0.08),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      }

      // Animation historique : légère translation verticale et fondu.
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -0.025),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );

  // --------------------------------------------------------------------------
  // OUVERTURE
  // --------------------------------------------------------------------------

  navigator.push<GlassMenuItem>(route);

  return GlassPopupMenuRouteResult(
    route: route,
    completed: route.popped,
  );
}

/// ============================================================================
/// ROUTE STATE
/// ============================================================================
///
/// Vérifie que le contexte appartient toujours à une route active et visible.
bool routeIsCurrent(BuildContext context) {
  final ModalRoute<dynamic>? route = ModalRoute.of(context);

  return route != null && route.isActive && route.isCurrent;
}

/// ============================================================================
/// SHOW GLASS POPUP MENU
/// ============================================================================
///
/// Affiche un menu Glass à une position relative à l'overlay.
///
/// Retourne l'élément sélectionné ou `null` si le menu est fermé sans
/// sélection.
///
/// Cette fonction conserve l'API publique historique.
Future<GlassMenuItem?> showGlassPopupMenu({
  required BuildContext context,
  required RelativeRect position,
  required List<GlassMenuItem> items,
  GlassMenuConfig config = const GlassMenuConfig(),
  ValueChanged<GlassMenuItem>? onItemSelected,
}) {
  return openGlassPopupMenuRoute(
    context: context,
    position: position,
    items: items,
    config: config,
    onItemSelected: onItemSelected,
  ).completed;
}

