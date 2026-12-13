
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/core/layout/app_glass_scaffold.dart';
import 'package:universal_glass_example/core/routing/app_routes.dart';
import 'package:universal_glass_example/features/favorites/models/favorite_item.dart';
import 'package:universal_glass_example/features/favorites/pages/favorites_page_content.dart';
import 'package:universal_glass_example/features/favorites/providers/favorite_providers.dart';
import 'package:universal_glass_example/features/favorites/utils/favorites_filter_sort.dart';
import 'package:universal_glass_example/features/favorites/widgets/favorites_toolbar.dart';

// =============================================================================
// FAVORITES PAGE
// =============================================================================

/// Page centrale des favoris de l'application.
///
/// Responsabilités :
/// - observer les favoris enregistrés via Riverpod ;
/// - gérer la recherche dans les favoris ;
/// - gérer les filtres par catégorie ;
/// - gérer le tri des résultats ;
/// - configurer le scaffold et ses menus ;
/// - ouvrir un élément lorsqu'une route est disponible ;
/// - permettre de retirer un favori ;
/// - transmettre les résultats à FavoritesPageContent.
///
/// La persistance reste gérée par [favoriteProvider].
/// La recherche, les filtres et le tri ne modifient jamais le stockage.
class FavoritesPage extends ConsumerStatefulWidget {
  const FavoritesPage({super.key});

  @override
  ConsumerState<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends ConsumerState<FavoritesPage> {
  // ===========================================================================
  // STATE
  // ===========================================================================

  late final TextEditingController _searchController;

  String _query = '';

  String _selectedCategoryId = FavoritesFilterSort.allCategory.id;

  FavoritesSortOption _sortOption = FavoritesSortOption.newestFirst;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    final GlassThemeState theme = ref.watch(glassThemeProvider);

    final List<FavoriteItem> favorites = ref.watch(favoriteProvider);

    // -------------------------------------------------------------------------
    // CATEGORIES
    // -------------------------------------------------------------------------
    // Les catégories sont calculées à partir des favoris actuellement
    // enregistrés : aucune liste de catégories n'est codée en dur ici.
    final List<FavoriteCategory> categories =
        FavoritesFilterSort.availableCategories(favorites);

    // -------------------------------------------------------------------------
    // EFFECTIVE CATEGORY
    // -------------------------------------------------------------------------
    // Si la suppression du dernier élément d'une catégorie rend la sélection
    // obsolète, on revient visuellement à toutes les catégories.
    //
    // Cette valeur calculée évite d'appeler setState pendant build().
    final String effectiveCategoryId = categories.any(
      (FavoriteCategory category) =>
          category.id == _selectedCategoryId,
    )
        ? _selectedCategoryId
        : FavoritesFilterSort.allCategory.id;

    // -------------------------------------------------------------------------
    // FILTERING AND SORTING
    // -------------------------------------------------------------------------
    // Recherche, catégorie et tri sont appliqués uniquement à la liste
    // affichée. La liste originale issue de Riverpod reste intacte.
    final List<FavoriteItem> visibleFavorites =
        FavoritesFilterSort.apply(
      favorites: favorites,
      query: _query,
      categoryId: effectiveCategoryId,
      sortOption: _sortOption,
    );

    final bool hasActiveFilters = _hasActiveFilters(effectiveCategoryId);

    // -------------------------------------------------------------------------
    // APP BAR SUBTITLE
    // -------------------------------------------------------------------------
    final String subtitle;

    if (favorites.isEmpty) {
      subtitle = 'Retrouvez vos éléments enregistrés';
    } else if (hasActiveFilters) {
      subtitle = '${visibleFavorites.length} résultat'
          '${visibleFavorites.length > 1 ? 's' : ''} '
          'sur ${favorites.length} favori'
          '${favorites.length > 1 ? 's' : ''}';
    } else {
      subtitle = '${favorites.length} favori'
          '${favorites.length > 1 ? 's' : ''}';
    }

    // -------------------------------------------------------------------------
    // SCAFFOLD
    // -------------------------------------------------------------------------
    return AppGlassScaffold(
      title: 'Mes favoris',
      subtitle: subtitle,
      showLogo: false,
      showBackButton: true,
      appBarEnabled: true,
      includeAppBarSpacing: false,

      // =========================================================================
      // MOBILE MENU
      // =========================================================================
      //
      // Les actions Navigation, Actualiser et Paramètres sont construites
      // par AppMobileMenu à l'intérieur de AppGlassScaffold.
      // =========================================================================
      mobileActionsBreakpoint: 700,

      mobileMenuBackgroundOpacity: 1,
      mobileMenuBorderRadius: 5,
      mobileMenuElevation: 12,
      mobileMenuPadding: const EdgeInsets.all(8),
      mobileMenuGradient: null,
      mobileMenuGlassStyle: theme.glassStyle,
      mobileMenuDisableBackdropEffects: true,
      mobileMenuDisableShadow: false,

      // =========================================================================
      // SIDEBAR MENU CONFIGURATION
      // =========================================================================
      sidebarMenuConfig: GlassMenuConfig(
        type: GlassMenuType.sidebar,

        // Dimensions.
        width: 300,
        maxWidth: 360,

        // Apparence.
        glassStyle: theme.glassStyle,
        backgroundColor: null,
        gradient: null,

        // Géométrie.
        borderRadius: 0,
        elevation: 12,

        // Comportement.
        enableAnimation: true,
        closeOnItemTap: true,
        closeOnOutsideTap: true,

        // Effets.
        disableBackdropEffects: true,
        disableShadow: false,
      ),

      // =========================================================================
      // CONTENT CONFIGURATION
      // =========================================================================

      // Le contenu gère lui-même son défilement.
      enableScroll: false,

      // Largeur de référence cohérente avec HomePage.
      maxWidth: 1200,

      child: FavoritesPageContent(
        favorites: visibleFavorites,
        totalCount: favorites.length,

        // ---------------------------------------------------------------------
        // TOOLBAR
        // ---------------------------------------------------------------------
        // La barre d'outils n'est pas nécessaire lorsqu'aucun favori
        // n'est enregistré.
        toolbar: favorites.isEmpty
            ? null
            : FavoritesToolbar(
                searchController: _searchController,
                query: _query,
                favorites: favorites,
                categories: categories,
                selectedCategoryId: effectiveCategoryId,
                sortOption: _sortOption,
                onQueryChanged: _onQueryChanged,
                onCategoryChanged: _onCategoryChanged,
                onSortChanged: _onSortChanged,
                onReset: _resetFilters,
                totalCount: favorites.length,
                resultCount: visibleFavorites.length,
              ),

        onReset: _resetFilters,
        onOpen: (FavoriteItem item) => _openFavorite(context, item),
        onRemove: (FavoriteItem item) => _removeFavorite(context, item),
      ),
    );
  }

  // ===========================================================================
  // FILTERS
  // ===========================================================================

  /// Indique si une recherche, une catégorie ou un tri personnalisé est actif.
  bool _hasActiveFilters(String effectiveCategoryId) {
    return _query.trim().isNotEmpty ||
        effectiveCategoryId != FavoritesFilterSort.allCategory.id ||
        _sortOption != FavoritesSortOption.newestFirst;
  }

  /// Met à jour la recherche.
  void _onQueryChanged(String value) {
    setState(() {
      _query = value;
    });
  }

  /// Met à jour la catégorie sélectionnée.
  void _onCategoryChanged(String categoryId) {
    setState(() {
      _selectedCategoryId = categoryId;
    });
  }

  /// Met à jour le tri.
  void _onSortChanged(FavoritesSortOption option) {
    setState(() {
      _sortOption = option;
    });
  }

  /// Réinitialise la recherche, la catégorie et le tri.
  ///
  /// Cette opération ne supprime aucun favori.
  void _resetFilters() {
    _searchController.clear();

    setState(() {
      _query = '';
      _selectedCategoryId = FavoritesFilterSort.allCategory.id;
      _sortOption = FavoritesSortOption.newestFirst;
    });
  }

  // ===========================================================================
  // NAVIGATION
  // ===========================================================================

  /// Ouvre le favori à partir de sa route configurée.
  ///
  /// Si aucune route n'est définie, la page de détails générique est utilisée.
  void _openFavorite(BuildContext context, FavoriteItem item) {
    final String? configuredRoute = item.routeName?.trim();

    final String routeName =
        configuredRoute == null || configuredRoute.isEmpty
            ? AppRoutes.genericCardDetail
            : configuredRoute;

    Navigator.of(context).pushNamed(
      routeName,
      arguments: item,
    );
  }

  // ===========================================================================
  // REMOVAL
  // ===========================================================================

  /// Retire un favori de la persistance Riverpod.
  Future<void> _removeFavorite(
    BuildContext context,
    FavoriteItem item,
  ) async {
    try {
      await ref.read(favoriteProvider.notifier).remove(item.id);

      if (!context.mounted) {
        return;
      }

      _showMessage(
        context,
        '« ${item.title} » retiré des favoris.',
        icon: Icons.favorite_border_rounded,
      );
    } catch (error, stackTrace) {
      debugPrint('[FavoritesPage] Erreur de suppression : $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!context.mounted) {
        return;
      }

      _showMessage(
        context,
        'Impossible de retirer ce favori. Réessayez.',
        icon: Icons.error_outline_rounded,
      );
    }
  }

  // ===========================================================================
  // MESSAGES
  // ===========================================================================

  /// Affiche une notification après une action sur les favoris.
  void _showMessage(
    BuildContext context,
    String message, {
    IconData icon = Icons.info_outline_rounded,
  }) {
    final ScaffoldMessengerState messenger =
        ScaffoldMessenger.of(context);

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: <Widget>[
              Icon(
                icon,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(message),
              ),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
  }
}

