
import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

import 'app_mobile_menu_controller.dart';

/// ============================================================================
/// APP MOBILE MENU
/// ============================================================================
///
/// Déclare les actions communes du menu mobile de l'application.
///
/// Responsabilités :
/// - construire les trois actions communes ;
/// - utiliser le contrôleur latéral du scaffold courant ;
/// - permettre l'ajout d'actions spécifiques à une page.
///
/// L'actualisation et l'ouverture des paramètres sont centralisées dans
/// AppMobileMenuController.
///
/// Les actions spécifiques sont ajoutées après les actions communes.
/// ============================================================================
class AppMobileMenu {
  AppMobileMenu._();

  /// Construit les actions communes du menu mobile.
  ///
  /// [sidebarController] est le contrôleur du menu latéral du scaffold courant.
  ///
  /// [additionalActions] permet à une page d'ajouter ses propres actions,
  /// par exemple « À propos », sans remplacer les actions communes.
  static List<GlassAppBarMenuAction> build(
    BuildContext context, {
    required GlassSidebarMenuController sidebarController,
    List<GlassAppBarMenuAction> additionalActions =
        const <GlassAppBarMenuAction>[],
  }) {
    final controller = AppMobileMenuController.instance;

    return <GlassAppBarMenuAction>[
      // ----------------------------------------------------------------------
      // Navigation
      // ----------------------------------------------------------------------
      GlassAppBarMenuAction(
        label: 'Navigation',
        transform: GlassControlTransform.extrudedLong(),
        iconBubble: true,
        iconBubbleSize: 30,
        icon: Icons.menu_rounded,
        onPressed: sidebarController.toggle,
      ),

      // ----------------------------------------------------------------------
      // Actualisation
      // ----------------------------------------------------------------------
      GlassAppBarMenuAction(
        label: 'Actualiser',
        transform: GlassControlTransform.extrudedLong(),
        iconBubble: true,
        iconBubbleSize: 30,
        icon: Icons.refresh_rounded,
        onPressed: controller.refresh,
      ),

      // ----------------------------------------------------------------------
      // Paramètres
      // ----------------------------------------------------------------------
      GlassAppBarMenuAction(
        label: 'Paramètres',
        transform: GlassControlTransform.extrudedLong(),
        iconBubble: true,
        iconBubbleSize: 30,
        icon: Icons.settings_outlined,
        onPressed: () => controller.openSettings(context),
      ),

      // ----------------------------------------------------------------------
      // Actions spécifiques à la page
      // ----------------------------------------------------------------------
      ...additionalActions,
    ];
  }
}

