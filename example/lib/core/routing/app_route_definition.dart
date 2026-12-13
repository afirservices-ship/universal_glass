import 'package:flutter/material.dart';

/// Définition d'une route de l'application.
///
/// Cette classe centralise les métadonnées utilisées par :
/// - le routeur pour construire les pages ;
/// - les menus de navigation ;
/// - les raccourcis de l'accueil ;
/// - les éventuels registres de navigation.
///
/// Elle ne contient aucune logique de navigation.
class AppRouteDefinition {
/// Nom unique de la route.
final String route;

/// Titre affiché dans les menus et les raccourcis.
final String title;

/// Description complémentaire de la destination.
final String subtitle;

/// Icône représentant la destination.
final IconData icon;

/// Constructeur du contenu de la page.
final WidgetBuilder builder;

/// Indique si la route doit apparaître dans les accès rapides.
final bool showInQuickAccess;

/// Crée une définition de route.
const AppRouteDefinition({
required this.route,
required this.title,
required this.subtitle,
required this.icon,
required this.builder,
this.showInQuickAccess = false,
});
}
