
import 'package:flutter/material.dart';

import 'package:universal_glass/components/carousel/generic_carousel_navigation.dart';

/// Affichage mobile du carrousel générique.
///
/// Fonctionnalités :
/// - cartes occupant toute la largeur disponible par défaut ;
/// - navigation avec PageView ;
/// - animation d'échelle de la carte active ;
/// - espacement horizontal configurable entre les cartes ;
/// - sélection des éléments ;
/// - prise en charge du défilement tactile.
///
/// Pour afficher une carte sur toute la largeur disponible, conserver
/// [viewportFraction] et [cardWidthFactor] à 1.0.
///
/// Pour réduire l'espace horizontal entre les cartes :
///
/// ```dart
/// GenericCarouselConfig.standard.copyWith(
///   viewportFraction: 1.0,
///   cardWidthFactor: 1.0,
///   horizontalPadding: 0,
///   spacing: 4,
///   mobileItemMargin: EdgeInsets.zero,
///   inactiveScale: 1.0,
/// )
/// ```
class GenericCarouselMobile<T> extends StatelessWidget {
  /// Éléments à afficher.
  final List<T> items;

  /// Constructeur d'un élément.
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  /// Gestionnaire de navigation partagé avec le carrousel parent.
  final GenericCarouselNavigation navigation;

  /// Hauteur du carrousel.
  final double height;

  /// Fraction de largeur utilisée par le PageController.
  ///
  /// Cette valeur doit correspondre à celle utilisée pour construire
  /// [navigation].
  final double viewportFraction;

  /// Proportion de largeur occupée par une carte dans sa page.
  ///
  /// Une valeur de 1.0 utilise toute la largeur disponible.
  final double cardWidthFactor;

  /// Marge horizontale extérieure du carrousel.
  final double horizontalPadding;

  /// Marge appliquée autour de chaque carte.
  final EdgeInsetsGeometry itemMargin;

  /// Échelle minimale des cartes inactives.
  final double inactiveScale;

  /// Espace horizontal entre les cartes.
  ///
  /// L'espace est réparti de chaque côté de la carte :
  /// une valeur de 4 correspond à 2 pixels à gauche et à droite.
  ///
  /// Avec [viewportFraction] égal à 1.0, les pages se touchent
  /// horizontalement. Pour créer un espace visible entre elles,
  /// la largeur des cartes doit donc être réduite ou leurs marges
  /// doivent être augmentées.
  final double spacing;

  /// Autorise ou interdit le défilement.
  final bool scrollable;

  /// Physique de défilement personnalisée.
  final ScrollPhysics? physics;

  /// Active l'animation d'échelle.
  final bool animateActivePage;

  /// Callback de changement de page.
  final ValueChanged<int>? onPageChanged;

  /// Callback de sélection d'une carte.
  final ValueChanged<int>? onItemTap;

  const GenericCarouselMobile({
    super.key,
    required this.items,
    required this.itemBuilder,
    required this.navigation,
    required this.height,
    this.viewportFraction = 1.0,
    this.cardWidthFactor = 1.0,
    this.horizontalPadding = 0,
    this.itemMargin = EdgeInsets.zero,
    this.inactiveScale = 0.96,
    this.spacing = 8,
    this.scrollable = true,
    this.physics,
    this.animateActivePage = true,
    this.onPageChanged,
    this.onItemTap,
  })  : assert(viewportFraction > 0 && viewportFraction <= 1),
        assert(cardWidthFactor > 0 && cardWidthFactor <= 1),
        assert(inactiveScale > 0 && inactiveScale <= 1),
        assert(spacing >= 0),
        assert(horizontalPadding >= 0);

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: height,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
        ),
        child: PageView.builder(
          controller: navigation.pageController,
          itemCount: items.length,
          physics: scrollable
              ? physics
              : const NeverScrollableScrollPhysics(),
          onPageChanged: onPageChanged,
          itemBuilder: (BuildContext context, int index) {
            final T item = items[index];

            return AnimatedBuilder(
              animation: navigation,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onItemTap == null ? null : () => onItemTap!(index),
                child: SizedBox(
                  width: double.infinity,
                  height: height,
                  child: itemBuilder(context, item, index),
                ),
              ),
              builder: (BuildContext context, Widget? child) {
                final double distance =
                    (navigation.currentPage - index).abs().toDouble();

                final double scale = !animateActivePage
                    ? 1.0
                    : (1.0 - distance * (1.0 - inactiveScale))
                        .clamp(inactiveScale, 1.0)
                        .toDouble();

                return LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final double pageWidth = constraints.maxWidth;

                    // La largeur de la carte tient compte du facteur choisi
                    // et de l'espace horizontal configuré.
                    final double availableCardWidth =
                        (pageWidth - spacing).clamp(0.0, pageWidth).toDouble();

                    final double cardWidth = availableCardWidth * cardWidthFactor;

                    return Center(
                      child: Transform.scale(
                        scale: scale,
                        child: SizedBox(
                          width: cardWidth,
                          height: height,
                          child: Padding(
                            padding: itemMargin,
                            child: child,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}

