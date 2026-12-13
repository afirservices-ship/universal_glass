import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

import '../utils/favorites_filter_sort.dart';

/// ============================================================================
/// FAVORITES FILTER CHIPS
/// ============================================================================
///
/// Liste responsive des filtres de catégories des favoris.
///
/// Responsabilités :
/// - afficher les catégories disponibles ;
/// - mettre en évidence la catégorie sélectionnée ;
/// - transmettre la catégorie choisie au parent ;
/// - prendre en charge l'affichage horizontal ou avec retour à la ligne ;
/// - réutiliser GlassModeChip pour conserver l'apparence Universal Glass.
///
/// Le filtrage effectif reste géré par FavoritesFilterSort et FavoritesPage.
class FavoritesFilterChips extends StatelessWidget {
const FavoritesFilterChips({
super.key,
required this.categories,
required this.selectedCategoryId,
required this.onCategoryChanged,
this.scrollable = false,
});

/// Catégories disponibles.
final List<FavoriteCategory> categories;

/// Identifiant de la catégorie actuellement sélectionnée.
final String selectedCategoryId;

/// Callback appelé lors de la sélection d'une catégorie.
final ValueChanged<String> onCategoryChanged;

/// Affiche les catégories sur une seule ligne avec défilement horizontal.
///
/// Si false, les catégories passent à la ligne suivante lorsque nécessaire.
final bool scrollable;

@override
Widget build(BuildContext context) {
if (categories.isEmpty) {
return const SizedBox.shrink();
}


final chips = categories.map((category) {
  final normalizedId = category.id.trim();
  final normalizedLabel = category.label.trim();

  if (normalizedId.isEmpty || normalizedLabel.isEmpty) {
    return const SizedBox.shrink();
  }

  return Padding(
    padding: const EdgeInsets.only(
      right: 8,
      bottom: 4,
    ),
    child: GlassModeChip<String>(
      label: normalizedLabel,
      icon: _iconForCategory(normalizedId),
      mode: normalizedId,
      selected: selectedCategoryId,
      onSelected: onCategoryChanged,
      height: 42,
      horizontalPadding: 10,
      borderRadius: 14,
      iconSize: 17,
      iconContainerSize: 27,
      backgroundOpacity: 0.055,
      borderOpacity: 0.16,
      enableBlur: true,
      enableGlow: true,
    ),
  );
}).toList(growable: false);

if (scrollable) {
  return SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: chips,
    ),
  );
}

return Wrap(
  spacing: 0,
  runSpacing: 4,
  children: chips,
);


}

/// Icône associée à chaque catégorie.
///
/// Les identifiants correspondent aux catégories définies dans
/// FavoritesFilterSort.
IconData _iconForCategory(String categoryId) {
switch (categoryId) {
case 'all':
return Icons.apps_rounded;


  case 'property':
    return Icons.apartment_rounded;

  case 'land':
    return Icons.landscape_rounded;

  case 'customer':
    return Icons.people_alt_rounded;

  case 'reservation':
    return Icons.event_available_rounded;

  case 'document':
    return Icons.description_rounded;

  case 'discover':
    return Icons.explore_rounded;

  case 'other':
  default:
    return Icons.category_rounded;
}

}
}
