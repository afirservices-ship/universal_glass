// =============================================================================
// HOME WIDGETS EXPORTS
// =============================================================================
//
// Barrel file interne du module Home.
//
// Responsabilités :
// - centraliser les exports des widgets de la page d'accueil ;
// - simplifier les imports dans home_page.dart ;
// - faciliter l'évolution du module Home.
//
// Important :
// - ne pas exporter home_page.dart afin d'éviter les dépendances circulaires ;
// - conserver les chemins correspondant à l'organisation réelle des fichiers ;
// - ajouter ici les nouveaux widgets partagés par plusieurs composants Home.
//
// =============================================================================

// -----------------------------------------------------------------------------
// SECTIONS
// -----------------------------------------------------------------------------

export 'sections/system_section.dart';

// -----------------------------------------------------------------------------
// WIDGETS
// -----------------------------------------------------------------------------

export 'widgets/home_theme_indicator.dart';
export 'widgets/home_welcome_card.dart';
export 'widgets/home_quick_access.dart';
export 'widgets/home_action_card.dart';

// -----------------------------------------------------------------------------
// APERÇUS UNIVERSAL GLASS
// -----------------------------------------------------------------------------

export 'widgets/universal_glass_home_preview.dart';

export 'widgets/home_carousel.dart';