
import 'package:flutter/material.dart';

import '../../routing/app_routes.dart';

/// ============================================================================
/// APP MOBILE MENU CONTROLLER
/// ============================================================================
///
/// Centralise les comportements communs du menu mobile.
///
/// Responsabilités :
/// - déclencher une demande d'actualisation ;
/// - notifier les composants qui doivent actualiser leurs données ;
/// - ouvrir les paramètres de l'application.
///
/// Le contrôleur du menu latéral appartient à chaque AppGlassScaffold.
/// Il n'est donc pas conservé dans ce singleton.
///
/// Ce contrôleur appartient à l'application et non au package Universal Glass.
/// ============================================================================
class AppMobileMenuController {
  AppMobileMenuController._();

  /// Instance partagée de l'application.
  static final AppMobileMenuController instance =
      AppMobileMenuController._();

  /// Signal partagé d'actualisation.
  ///
  /// La valeur augmente à chaque demande d'actualisation.
  ///
  /// Les composants qui chargent des données peuvent écouter ce notifier
  /// pour déclencher leur propre rechargement.
  final ValueNotifier<int> refreshSignal = ValueNotifier<int>(0);

  /// Déclenche une demande d'actualisation globale.
  ///
  /// Cette méthode émet un événement même si aucun composant n'écoute le signal.
  /// Les composants statiques peuvent simplement ignorer cet événement.
  void refresh() {
    refreshSignal.value++;
  }

  /// Ouvre la page des paramètres de l'application.
  void openSettings(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.settings);
  }
}

