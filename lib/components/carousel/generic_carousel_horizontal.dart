
import 'package:flutter/material.dart';

/// Carrousel horizontal basé sur un ListView.
///
/// Responsabilités :
/// - afficher les cartes horizontalement ;
/// - contrôler la largeur et la hauteur des cartes ;
/// - gérer l'espacement horizontal ;
/// - gérer les marges extérieures ;
/// - permettre le défilement horizontal ;
/// - gérer la sélection d'une carte.
///
/// Contrairement à GenericCarouselMobile, ce composant n'utilise pas
/// de PageController et n'applique pas d'animation de changement de page.
///
/// Exemple d'utilisation :
/// ```dart
/// GenericCarouselHorizontal<String>(
///   items: const ['Carte 1', 'Carte 2', 'Carte 3'],
///   height: 250,
///   cardWidth: 280,
///   horizontalPadding: 8,
///   spacing: 6,
///   scrollable: true,
///   physics: const BouncingScrollPhysics(),
///   itemBuilder: (context, item, index) {
///     return Card(
///       child: Center(
///         child: Text(item),
///       ),
///     );
///   },
/// )
/// ```
class GenericCarouselHorizontal<T> extends StatelessWidget {
  /// Éléments à afficher.
  final List<T> items;

  /// Construit le contenu d'une carte.
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  /// Hauteur du carrousel.
  final double height;

  /// Largeur fixe de chaque carte.
  final double cardWidth;

  /// Marge horizontale extérieure du carrousel.
  final double horizontalPadding;

  /// Espace horizontal entre deux cartes, en pixels logiques.
  ///
  /// Exemples :
  /// - `0` : cartes sans espace ;
  /// - `4` : espace réduit ;
  /// - `12` : espace plus important.
  final double spacing;

  /// Autorise ou interdit le défilement.
  final bool scrollable;

  /// Physique de défilement personnalisée.
  final ScrollPhysics? physics;

  /// Contrôleur de défilement facultatif.
  final ScrollController? controller;

  /// Callback appelé lorsqu'une carte est sélectionnée.
  ///
  /// Reçoit l'index de la carte sélectionnée.
  final ValueChanged<int>? onItemTap;

  const GenericCarouselHorizontal({
    super.key,
    required this.items,
    required this.height,
    required this.cardWidth,
    this.horizontalPadding = 0,
    this.spacing = 2,
    this.scrollable = true,
    this.physics,
    this.controller,
    this.onItemTap,
    required this.itemBuilder,
  })  : assert(height > 0, 'height doit être strictement positive.'),
        assert(cardWidth > 0, 'cardWidth doit être strictement positive.'),
        assert(spacing >= 0, 'spacing ne peut pas être négatif.'),
        assert(
          horizontalPadding >= 0,
          'horizontalPadding ne peut pas être négatif.',
        );

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: height,
      child: ListView.separated(
        controller: controller,
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
        ),
        physics: scrollable
            ? physics
            : const NeverScrollableScrollPhysics(),
        itemCount: items.length,

        // L'espacement est réellement appliqué entre les cartes.
        separatorBuilder: (BuildContext context, int index) {
          return SizedBox(width: spacing);
        },

        itemBuilder: (BuildContext context, int index) {
          final T item = items[index];

          return SizedBox(
            width: cardWidth,
            height: height,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onItemTap == null ? null : () => onItemTap!(index),
              child: itemBuilder(
                context,
                item,
                index,
              ),
            ),
          );
        },
      ),
    );
  }
}

