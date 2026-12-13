import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

import 'home_welcome_card.dart';

/// ============================================================================
/// HOME CAROUSEL
/// ============================================================================
///
/// Carousel principal de la page d'accueil.
///
/// Présente les différentes sections de démonstration de Universal Glass
/// avec une configuration responsive adaptée aux différentes tailles
/// d'écran.
///
/// Fonctionnalités :
/// - lecture automatique avec boucle infinie ;
/// - transitions de profondeur ;
/// - parallaxe équilibré ;
/// - effets visuels Glass ;
/// - navigation et indicateurs ;
/// - largeur des pages adaptée à l'écran ;
/// - transformations Glass configurables ;
/// - cartes illustrées et cartes de découverte ;
/// - démonstration d'une carte immobilière personnalisée.
class HomeCarousel extends StatelessWidget {
const HomeCarousel({super.key});

// ===========================================================================
// DIMENSIONS
// ===========================================================================

static const double _height = 300.0;
static const double _cardBorderRadius = 24.0;
static const double _itemHorizontalPadding = 8.0;

// ===========================================================================
// AUTOPLAY ET ANIMATION
// ===========================================================================

static const Duration _autoPlayDuration = Duration(seconds: 5);
static const Duration _animationDuration = Duration(milliseconds: 400);

// ===========================================================================
// NAVIGATION
// ===========================================================================

static const double _navigationHorizontalPadding = 10.0;
static const double _indicatorSpacing = 10.0;

// ===========================================================================
// TRANSFORMATIONS
// ===========================================================================

static const GlassControlTransform _carouselTransform =
GlassControlTransform.convex(
depth: 4,
bevel: 2,
);

static const GlassControlTransform _cardTransform =
GlassControlTransform.extrudedLong(depth: 3);

// ===========================================================================
// CONTENU
// ===========================================================================

static const List<Widget> _items = <Widget>[
HomeWelcomeCard(),


GlassCard(
  transform: _cardTransform,
  borderRadius: _cardBorderRadius,
  image: 'assets/images/home/glass_controls.jpeg',
  imagePosition: GlassCardImagePosition.background,
  icon: Icons.tune_rounded,
  title: 'Contrôlez votre environnement Glass',
  subtitle:
      'Accédez rapidement aux contrôles et paramètres de votre interface.',
  showChevron: true,
),

GlassCard(
  transform: _cardTransform,
  borderRadius: _cardBorderRadius,
  image: 'assets/images/home/glass_components.jpeg',
  imagePosition: GlassCardImagePosition.background,
  icon: Icons.widgets_outlined,
  title: 'Explorez les composants',
  subtitle:
      'Découvrez les champs, boutons, surfaces, sliders et autres composants.',
  showChevron: true,
),

GlassCard(
  transform: _cardTransform,
  borderRadius: _cardBorderRadius,
  image: 'assets/images/home/glass_system.jpeg',
  imagePosition: GlassCardImagePosition.background,
  icon: Icons.auto_awesome_outlined,
  title: 'Un système visuel unifié',
  subtitle:
      'Une architecture cohérente pour construire des interfaces Glass.',
  showChevron: true,
),

// -------------------------------------------------------------------------
// EXEMPLE : CARTE IMMOBILIÈRE PERSONNALISÉE
// -------------------------------------------------------------------------

GenericCard(
  imageUrl: 'assets/images/villa.jpg',
  title: 'Villa moderne F4',
  subtitle: 'Ouagadougou — Zone résidentielle',
  category: 'Immobilier',
  duration: 'Disponible',
  height: 200,

  // Effets visuels.
  effects: CardEffectsPreset.property,

  // Bouton central personnalisé.
  playIcon: Icons.sell_rounded,
  playIconColor: Colors.white,
  playButtonBackgroundColor: Colors.green,
  playButtonSize: 48,
  playIconSize: 28,

  // Badge immobilier.
  discoverLabel: 'À VENDRE',
  discoverIcon: Icons.home_work_rounded,
  discoverBackgroundColor: Colors.green,
  discoverForegroundColor: Colors.white,
  discoverIconColor: Colors.white,

  // Typographie des actions.
  actionFontFamily: 'Trebuchet MS',

  // Interaction.
  onTap: _onVillaTap,
),


];

/// Action exécutée lors de la sélection de la villa.
static void _onVillaTap() {
debugPrint('Ouvrir la fiche de la villa');
}

@override
Widget build(BuildContext context) {
final GlassLayoutContext glass = context.glassLayout;
final double width = MediaQuery.sizeOf(context).width;


return GlassCarousel(
  // Dimensions.
  height: _height,
  viewportFraction: _viewportFraction(width),

  // Transformation Glass du carousel.
  transform: _carouselTransform,

  // Navigation.
  navigationButtonShape: GlassCarouselNavigationButtonShape.circle,
  navigationBackgroundOpacity: 0.05,
  navigationBorderRadius: 12,
  navigationHorizontalPadding: _navigationHorizontalPadding,

  // Autoplay.
  autoPlay: true,
  autoPlayDuration: _autoPlayDuration,
  pauseOnInteraction: true,
  pauseOnHover: true,

  // Animation.
  animationDuration: _animationDuration,
  animationCurve: Curves.easeIn,
  animationType: GlassCarouselAnimationType.flipAlternate,

  // Effets visuels.
  parallax: GlassCarouselParallax.balanced,
  effects: GlassCarouselEffects.premium,

  // Boucle infinie.
  loop: true,

  // Navigation et indicateurs.
  showNavigation: true,
  showIndicators: true,
  indicatorSpacing: _indicatorSpacing,

  // Espacement entre les cartes.
  itemPadding: EdgeInsets.symmetric(
    horizontal: glass.spacing(_itemHorizontalPadding),
  ),

  // Contenu.
  children: _items,
);


}

// ===========================================================================
// RESPONSIVE
// ===========================================================================

/// Détermine la largeur relative de chaque page.
///
/// - Mobile : une carte occupe toute la page.
/// - Tablette : deux cartes peuvent être visibles.
/// - Desktop : trois cartes peuvent être visibles.
double _viewportFraction(double width) {
if (width < 700.0) {
return 1.0;
}


if (width < 1100.0) {
  return 0.5;
}

return 1.0 / 3.0;


}
}
