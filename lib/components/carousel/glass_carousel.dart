import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/utils/glass_control_transform.dart';

import 'glass_carousel_animation.dart';
import 'glass_carousel_controller.dart';
import 'glass_carousel_effects.dart';
import 'glass_carousel_navigation.dart';
import 'glass_carousel_parallax.dart';
import 'glass_carousel_state.dart';

/// Carousel Universal Glass.
///
/// Ce widget expose la configuration publique du carousel.
///
/// La gestion du PageController, de la navigation, de l'autoplay,
/// du défilement circulaire et du cycle de vie est assurée par
/// [GlassCarouselState].
///
/// Les responsabilités visuelles sont réparties entre plusieurs
/// composants :
///
/// - [GlassCarouselAnimation] : animations de transition entre les pages ;
/// - [GlassCarouselEffects] : effets visuels appliqués aux éléments ;
/// - [GlassCarouselParallax] : configuration de l'effet de parallaxe ;
/// - [GlassControlTransform] : transformation visuelle des surfaces ;
/// - [GlassCarouselNavigation] : apparence et interactions des boutons.
///
/// La transformation configurée avec [transform] est destinée à être
/// partagée entre les éléments du carousel et les boutons de navigation.
///
/// La forme, l'opacité et le rayon des boutons sont configurables
/// indépendamment des éléments du carousel.
///
/// Lorsque [transform] vaut null, la transformation par défaut du thème
/// Glass est utilisée par le state.
///
/// Exemple :
///
/// ```dart
/// GlassCarousel(
///   children: [
///     FirstCard(),
///     SecondCard(),
///     ThirdCard(),
///   ],
///   height: 320,
///   autoPlay: true,
///   animationType: GlassCarouselAnimationType.depth,
///   parallax: GlassCarouselParallax.balanced,
///   effects: GlassCarouselEffects.premium,
///   transform: GlassControlTransform.convex(
///     depth: 4,
///     bevel: 2,
///   ),
///   navigationButtonShape: GlassCarouselNavigationButtonShape.circle,
///   navigationBackgroundOpacity: 0.65,
///   navigationBorderRadius: 12,
/// )
/// ```
class GlassCarousel extends ConsumerStatefulWidget {
  const GlassCarousel({
    super.key,
    required this.children,
    this.controller,
    this.height = 320.0,
    this.viewportFraction = 1.0,
    this.autoPlay = false,
    this.autoPlayDuration = const Duration(seconds: 6),
    this.animationDuration = const Duration(milliseconds: 550),
    this.animationCurve = Curves.easeOutCubic,
    this.loop = true,
    this.animationType = GlassCarouselAnimationType.none,
    this.parallax = GlassCarouselParallax.none,
    this.effects = GlassCarouselEffects.balanced,
    this.showNavigation = true,
    this.showIndicators = true,
    this.navigationHorizontalPadding = 10.0,
    this.navigationButtonShape = GlassCarouselNavigationButtonShape.circle,
    this.navigationBackgroundOpacity = 0.65,
    this.navigationBorderRadius = 12.0,
    this.indicatorSpacing = 10.0,
    this.pauseOnInteraction = true,
    this.pauseOnHover = true,
    this.clipBehavior = Clip.hardEdge,
    this.transform,
    this.itemPadding,
    this.itemBorderRadius,
    this.itemWrapSurface = false,
    this.itemLiftOnHover,
    this.accentColor,
  }) : assert(
          navigationBackgroundOpacity >= 0.0 &&
              navigationBackgroundOpacity <= 1.0,
          'navigationBackgroundOpacity doit être comprise entre 0.0 et 1.0.',
        );

  // ===========================================================================
  // CONTENU
  // ===========================================================================

  /// Pages affichées dans le carousel.
  final List<Widget> children;

  /// Contrôleur permettant de piloter le carousel depuis l'extérieur.
  final GlassCarouselController? controller;

  // ===========================================================================
  // DIMENSIONS
  // ===========================================================================

  /// Hauteur du carousel.
  final double height;

  /// Fraction de largeur occupée par une page.
  ///
  /// La valeur est sécurisée par le state entre 0.1 et 1.0.
  final double viewportFraction;

  // ===========================================================================
  // AUTOPLAY
  // ===========================================================================

  /// Active automatiquement le défilement du carousel.
  final bool autoPlay;

  /// Durée entre deux changements automatiques de page.
  final Duration autoPlayDuration;

  /// Met l'autoplay en pause pendant une interaction utilisateur.
  ///
  /// Lorsque l'utilisateur termine l'interaction, l'autoplay reprend
  /// automatiquement s'il était actif avant celle-ci.
  final bool pauseOnInteraction;

  /// Met l'autoplay en pause lorsque le pointeur entre dans le carousel.
  final bool pauseOnHover;

  // ===========================================================================
  // ANIMATIONS
  // ===========================================================================

  /// Durée de l'animation lors d'un changement de page.
  final Duration animationDuration;

  /// Courbe utilisée lors des changements de page.
  final Curve animationCurve;

  /// Active ou désactive le défilement circulaire.
  final bool loop;

  /// Animation visuelle appliquée aux pages.
  ///
  /// Cette propriété contrôle uniquement la transition visuelle des pages.
  /// Elle ne contrôle ni la navigation, ni l'autoplay, ni le PageController.
  final GlassCarouselAnimationType animationType;

  /// Effet de parallaxe appliqué aux pages.
  ///
  /// Le parallaxe utilise la position relative de chaque page pendant
  /// le déplacement pour produire un mouvement visuel supplémentaire.
  ///
  /// Valeurs disponibles :
  ///
  /// - [GlassCarouselParallax.none] ;
  /// - [GlassCarouselParallax.subtle] ;
  /// - [GlassCarouselParallax.balanced] ;
  /// - [GlassCarouselParallax.immersive].
  ///
  /// Cet effet reste purement visuel et ne modifie pas la navigation.
  final GlassCarouselParallax parallax;

  /// Effets visuels appliqués aux éléments.
  ///
  /// Permet notamment de contrôler :
  ///
  /// - le scale ;
  /// - l'opacité ;
  /// - l'élévation ;
  /// - le glow ;
  /// - la rotation ;
  /// - les effets au survol.
  final GlassCarouselEffects effects;

  // ===========================================================================
  // NAVIGATION
  // ===========================================================================

  /// Affiche les boutons de navigation précédent et suivant.
  final bool showNavigation;

  /// Affiche les indicateurs de position.
  final bool showIndicators;

  /// Espacement horizontal des boutons de navigation.
  ///
  /// L'espacement est adapté au contexte de disposition Glass.
  final double navigationHorizontalPadding;

  /// Forme des boutons de navigation.
  ///
  /// Valeurs disponibles :
  ///
  /// - [GlassCarouselNavigationButtonShape.circle] : boutons circulaires ;
  /// - [GlassCarouselNavigationButtonShape.square] : boutons carrés ;
  /// - [GlassCarouselNavigationButtonShape.pill] : boutons capsules.
  ///
  /// Par défaut, les boutons sont circulaires.
  ///
  /// Exemple :
  ///
  /// ```dart
  /// navigationButtonShape: GlassCarouselNavigationButtonShape.pill,
  /// ```
  final GlassCarouselNavigationButtonShape navigationButtonShape;

  /// Opacité du fond des boutons de navigation.
  ///
  /// Valeur comprise entre 0.0 et 1.0 :
  ///
  /// - `0.0` : fond transparent ;
  /// - `0.5` : opacité de 50 % ;
  /// - `1.0` : fond opaque.
  ///
  /// Le rendu final dépend également du pipeline de surfaces Universal Glass.
  ///
  /// Par défaut, l'opacité est de 65 %.
  final double navigationBackgroundOpacity;

  /// Rayon des coins des boutons de navigation.
  ///
  /// Cette propriété concerne principalement la forme carrée.
  /// Les formes circulaire et capsule conservent leurs coins arrondis.
  ///
  /// La valeur est adaptée au contexte Glass.
  ///
  /// Par défaut, le rayon est de 12 pixels logiques.
  final double navigationBorderRadius;

  /// Espacement entre les indicateurs et le bas du carousel.
  final double indicatorSpacing;

  // ===========================================================================
  // APPARENCE DES SURFACES
  // ===========================================================================
/// Comportement de clipping appliqué au carousel.
final Clip clipBehavior;
  /// Transformation visuelle des éléments et des boutons de navigation.
  ///
  /// Cette propriété permet de personnaliser l'apparence des surfaces
  /// du carousel depuis son API publique.
  ///
  /// Lorsqu'elle est absente, le state utilise la transformation par défaut
  /// fournie par le thème Glass.
  ///
  /// Exemple :
  ///
  /// ```dart
  /// transform: GlassControlTransform.convex(
  ///   depth: 4,
  ///   bevel: 2,
  /// ),
  /// ```
  final GlassControlTransform? transform;

  /// Padding appliqué à chaque élément du carousel.
  final EdgeInsetsGeometry? itemPadding;

  /// Rayon des éléments du carousel.
  final double? itemBorderRadius;

  /// Indique si chaque élément doit être enveloppé dans une surface Glass.
  final bool itemWrapSurface;

  /// Active ou désactive l'effet de soulèvement au survol des éléments.
  final bool? itemLiftOnHover;

  /// Couleur d'accent utilisée par les effets visuels.
  ///
  /// Si cette valeur est absente, le state utilise la couleur de focus
  /// issue du contexte Glass.
  final Color? accentColor;

  @override
  ConsumerState<GlassCarousel> createState() => GlassCarouselState();
}