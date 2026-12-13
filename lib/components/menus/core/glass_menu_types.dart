/// ============================================================================
/// GLASS MENU TYPES
/// ============================================================================
///
/// Types communs aux menus popup et latéraux de Universal Glass.
///
/// Ce fichier définit les modes d'affichage, les côtés d'ouverture du panneau
/// latéral et les règles d'alignement du popup.
library;

/// Modes d'affichage pris en charge par l'API Glass Menu.
enum GlassMenuType {
  /// Choisit un popup pour les dispositions compactes.
  ///
  /// Le comportement dépend de la configuration [GlassMenuConfig].
  auto,

  /// Menu flottant ancré à un déclencheur.
  popup,

  /// Panneau qui glisse depuis un côté de l'écran.
  sidebar,
}

/// Côté depuis lequel le panneau latéral entre à l'écran.
enum GlassMenuSide {
  /// Le panneau entre depuis la gauche.
  left,

  /// Le panneau entre depuis la droite.
  right,
}

/// Alignement du popup par rapport à son déclencheur.
enum GlassMenuAlignment {
  /// Aligne le début du popup avec le début du déclencheur.
  start,

  /// Centre le popup par rapport au déclencheur.
  center,

  /// Aligne la fin du popup avec la fin du déclencheur.
  end,
}