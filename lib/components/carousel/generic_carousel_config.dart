import 'package:flutter/material.dart';

/// ============================================================================
/// GENERIC CAROUSEL CONFIG
/// ============================================================================
///
/// Configuration générale du carrousel.
///
/// Cette classe centralise les paramètres de :
/// - dimensions responsives ;
/// - largeur des cartes et espacement ;
/// - comportement du défilement ;
/// - lecture automatique ;
/// - indicateurs de pagination ;
/// - couleurs et décoration ;
/// - adaptation aux différentes tailles d'écran.
///
/// La configuration est immuable et peut être modifiée avec [copyWith].
/// ============================================================================
@immutable
class GenericCarouselConfig {
// ===========================================================================
// DIMENSIONS
// ===========================================================================

/// Hauteur explicite du carrousel.
///
/// Si cette valeur est nulle, la hauteur est déterminée selon
/// la taille de l'écran.
final double? height;

/// Hauteur utilisée sur les écrans mobiles.
final double mobileHeight;

/// Hauteur utilisée sur les tablettes.
final double tabletHeight;

/// Hauteur utilisée sur les écrans de bureau.
final double desktopHeight;

/// Hauteur utilisée sur les grands écrans.
final double tvHeight;

/// Largeur fixe des cartes sur les écrans de bureau.
///
/// Si cette valeur est nulle, la largeur est calculée automatiquement.
final double? desktopCardWidth;

// ===========================================================================
// DISPOSITION DES CARTES
// ===========================================================================

/// Fraction de la largeur disponible occupée par une page.
///
/// Une valeur de `1.0` correspond à une page occupant toute la largeur.
final double viewportFraction;

/// Facteur appliqué à la largeur de la carte.
final double cardWidthFactor;

/// Échelle appliquée aux cartes inactives.
final double inactiveScale;

/// Marge horizontale autour du carrousel.
final double horizontalPadding;

/// Espacement entre les cartes.
final double spacing;

/// Marge individuelle des cartes sur mobile.
final EdgeInsets mobileItemMargin;

/// Espacement vertical des indicateurs de pagination.
final double dotsVerticalPadding;

// ===========================================================================
// COMPORTEMENT RESPONSIVE
// ===========================================================================

/// Utilise un PageView sur mobile lorsque cette option est activée.
final bool usePageViewOnMobile;

/// Force la disposition mobile, indépendamment de la largeur disponible.
///
/// Si cette valeur est nulle, la décision revient au calcul responsive.
final bool? forceMobileLayout;

// ===========================================================================
// DÉFILEMENT ET ANIMATION
// ===========================================================================

/// Active ou désactive le défilement.
final bool scrollable;

/// Physique de défilement personnalisée.
final ScrollPhysics? physics;

/// Anime les changements de page.
final bool animateActivePage;

// ===========================================================================
// LECTURE AUTOMATIQUE
// ===========================================================================

/// Active la lecture automatique.
///
/// Le carrousel passe automatiquement à l'élément suivant.
/// La lecture automatique nécessite au moins deux éléments.
final bool autoPlay;

/// Intervalle entre deux changements automatiques.
///
/// Cette valeur doit être strictement positive pour activer
/// effectivement la lecture automatique.
///
/// La validation est effectuée à l'exécution dans GenericCarousel,
/// et non dans le constructeur const.
final Duration autoPlayInterval;

// ===========================================================================
// INDICATEURS
// ===========================================================================

/// Affiche les indicateurs de pagination.
final bool showDots;

/// Couleur de l'indicateur actif.
final Color? activeIndicatorColor;

// ===========================================================================
// APPARENCE
// ===========================================================================

/// Couleur d'arrière-plan du carrousel.
final Color? backgroundColor;

/// Rayon des coins du carrousel.
final double borderRadius;

/// Coupe le contenu aux limites de la décoration.
final bool clipContent;

// ===========================================================================
// CONSTRUCTEUR
// ===========================================================================

const GenericCarouselConfig({
this.height,
this.mobileHeight = 250,
this.tabletHeight = 280,
this.desktopHeight = 310,
this.tvHeight = 360,
this.desktopCardWidth,
this.viewportFraction = 1.0,
this.cardWidthFactor = 1.0,
this.inactiveScale = 1.0,
this.horizontalPadding = 0,
this.spacing = 16,
this.mobileItemMargin = EdgeInsets.zero,
this.dotsVerticalPadding = 10,
this.usePageViewOnMobile = true,
this.forceMobileLayout,
this.scrollable = true,
this.physics,
this.animateActivePage = true,
this.autoPlay = false,
this.autoPlayInterval = const Duration(seconds: 4),
this.showDots = true,
this.activeIndicatorColor,
this.backgroundColor,
this.borderRadius = 0,
this.clipContent = false,
})  : assert(
height == null || height >= 0,
'height ne peut pas être négatif.',
),
assert(
mobileHeight >= 0,
'mobileHeight ne peut pas être négatif.',
),
assert(
tabletHeight >= 0,
'tabletHeight ne peut pas être négatif.',
),
assert(
desktopHeight >= 0,
'desktopHeight ne peut pas être négatif.',
),
assert(
tvHeight >= 0,
'tvHeight ne peut pas être négatif.',
),
assert(
desktopCardWidth == null || desktopCardWidth >= 0,
'desktopCardWidth ne peut pas être négatif.',
),
assert(
viewportFraction > 0 && viewportFraction <= 1,
'viewportFraction doit être compris entre 0 et 1.',
),
assert(
cardWidthFactor > 0,
'cardWidthFactor doit être strictement positif.',
),
assert(
inactiveScale > 0,
'inactiveScale doit être strictement positif.',
),
assert(
horizontalPadding >= 0,
'horizontalPadding ne peut pas être négatif.',
),
assert(
spacing >= 0,
'spacing ne peut pas être négatif.',
),
assert(
dotsVerticalPadding >= 0,
'dotsVerticalPadding ne peut pas être négatif.',
),
assert(
borderRadius >= 0,
'borderRadius ne peut pas être négatif.',
);

// ===========================================================================
// CONFIGURATIONS PRÉDÉFINIES
// ===========================================================================

/// Configuration standard.
static const GenericCarouselConfig standard = GenericCarouselConfig();

/// Configuration compacte.
static const GenericCarouselConfig compact = GenericCarouselConfig(
mobileHeight: 180,
tabletHeight: 220,
desktopHeight: 250,
tvHeight: 280,
spacing: 12,
dotsVerticalPadding: 8,
);

/// Configuration destinée aux cartes larges.
static const GenericCarouselConfig spacious = GenericCarouselConfig(
mobileHeight: 280,
tabletHeight: 320,
desktopHeight: 360,
tvHeight: 400,
spacing: 24,
horizontalPadding: 16,
dotsVerticalPadding: 12,
);

// ===========================================================================
// COPY WITH
// ===========================================================================

GenericCarouselConfig copyWith({
double? height,
double? mobileHeight,
double? tabletHeight,
double? desktopHeight,
double? tvHeight,
double? desktopCardWidth,
double? viewportFraction,
double? cardWidthFactor,
double? inactiveScale,
double? horizontalPadding,
double? spacing,
EdgeInsets? mobileItemMargin,
double? dotsVerticalPadding,
bool? usePageViewOnMobile,
bool? forceMobileLayout,
bool clearForceMobileLayout = false,
bool? scrollable,
ScrollPhysics? physics,
bool clearPhysics = false,
bool? animateActivePage,
bool? autoPlay,
Duration? autoPlayInterval,
bool? showDots,
Color? activeIndicatorColor,
bool clearActiveIndicatorColor = false,
Color? backgroundColor,
bool clearBackgroundColor = false,
double? borderRadius,
bool? clipContent,
}) {
return GenericCarouselConfig(
height: height ?? this.height,
mobileHeight: mobileHeight ?? this.mobileHeight,
tabletHeight: tabletHeight ?? this.tabletHeight,
desktopHeight: desktopHeight ?? this.desktopHeight,
tvHeight: tvHeight ?? this.tvHeight,
desktopCardWidth: desktopCardWidth ?? this.desktopCardWidth,
viewportFraction: viewportFraction ?? this.viewportFraction,
cardWidthFactor: cardWidthFactor ?? this.cardWidthFactor,
inactiveScale: inactiveScale ?? this.inactiveScale,
horizontalPadding: horizontalPadding ?? this.horizontalPadding,
spacing: spacing ?? this.spacing,
mobileItemMargin: mobileItemMargin ?? this.mobileItemMargin,
dotsVerticalPadding: dotsVerticalPadding ?? this.dotsVerticalPadding,
usePageViewOnMobile:
usePageViewOnMobile ?? this.usePageViewOnMobile,
forceMobileLayout: clearForceMobileLayout
? null
: forceMobileLayout ?? this.forceMobileLayout,
scrollable: scrollable ?? this.scrollable,
physics: clearPhysics ? null : physics ?? this.physics,
animateActivePage: animateActivePage ?? this.animateActivePage,
autoPlay: autoPlay ?? this.autoPlay,
autoPlayInterval: autoPlayInterval ?? this.autoPlayInterval,
showDots: showDots ?? this.showDots,
activeIndicatorColor: clearActiveIndicatorColor
? null
: activeIndicatorColor ?? this.activeIndicatorColor,
backgroundColor: clearBackgroundColor
? null
: backgroundColor ?? this.backgroundColor,
borderRadius: borderRadius ?? this.borderRadius,
clipContent: clipContent ?? this.clipContent,
);
}
}
