import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

/// ============================================================================
/// ARTICLES FILTER CHIPS
/// ============================================================================
///
/// Liste responsive des filtres de catégories des articles.
///
/// Responsabilités :
/// - afficher les catégories disponibles ;
/// - mettre en évidence la catégorie sélectionnée ;
/// - transmettre la catégorie choisie au parent ;
/// - prendre en charge l'affichage horizontal ou avec retour à la ligne ;
/// - réutiliser GlassModeChip pour conserver l'apparence Universal Glass.
///
/// Le filtrage effectif reste géré par ArticlesPage.
class ArticlesFilterChips extends StatelessWidget {
const ArticlesFilterChips({
super.key,
required this.categories,
required this.selectedCategory,
required this.onCategoryChanged,
this.scrollable = false,
});

/// Catégories disponibles.
///
/// La catégorie générale « Toutes les catégories » doit être fournie
/// par le parent si elle est souhaitée.
final List<String> categories;

/// Catégorie actuellement sélectionnée.
final String selectedCategory;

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
  final normalizedCategory = category.trim();

  if (normalizedCategory.isEmpty) {
    return const SizedBox.shrink();
  }

  return Padding(
    padding: const EdgeInsets.only(
      right: 8,
      bottom: 4,
    ),
    child: GlassModeChip<String>(
      label: normalizedCategory,
      icon: _iconForCategory(normalizedCategory),
      mode: normalizedCategory,
      selected: selectedCategory,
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

/// Icône associée à une catégorie.
///
/// Les correspondances sont indicatives : les catégories personnalisées
/// utilisent une icône générique.
IconData _iconForCategory(String category) {
final value = category.trim().toLowerCase();


switch (value) {
  case 'toutes les catégories':
  case 'tous':
  case 'all':
    return Icons.apps_rounded;

  case 'général':
  case 'general':
    return Icons.article_rounded;

  case 'actualité':
  case 'actualités':
  case 'actualite':
  case 'actualites':
  case 'news':
    return Icons.newspaper_rounded;

  case 'immobilier':
  case 'immobilier résidentiel':
    return Icons.apartment_rounded;

  case 'conseils':
  case 'conseil':
    return Icons.lightbulb_outline_rounded;

  case 'guides':
  case 'guide':
    return Icons.menu_book_rounded;

  case 'marché':
  case 'marches':
  case 'marché immobilier':
    return Icons.trending_up_rounded;

  case 'investissement':
  case 'investissements':
    return Icons.business_center_rounded;

  case 'terrain':
  case 'terrains':
    return Icons.landscape_rounded;

  case 'location':
  case 'locations':
    return Icons.key_rounded;

  case 'vente':
  case 'ventes':
    return Icons.sell_rounded;

  case 'événements':
  case 'evenements':
    return Icons.event_rounded;

  default:
    return Icons.category_rounded;
}


}
}
