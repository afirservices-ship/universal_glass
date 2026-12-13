import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/previews/form/afir_button.dart';


import '../models/favorite_item.dart';
import '../utils/favorites_filter_sort.dart';
import 'favorites_filter_chips.dart';
import 'favorites_search_field.dart';
import 'favorites_sort_menu.dart';

/// ============================================================================
/// FAVORITES TOOLBAR
/// ============================================================================
///
/// Barre d'outils responsive de la page des favoris.
///
/// Mobile :
/// - recherche sur une seule ligne avec le tri et les actions secondaires ;
/// - catégories accessibles horizontalement ;
/// - compteur compact ;
/// - réinitialisation accessible depuis le menu secondaire.
///
/// Tablette et ordinateur :
/// - contrôles plus explicites ;
/// - tri et réinitialisation visibles.
///
/// La disposition reste locale à cette barre d'outils. Elle ne modifie pas
/// la configuration globale des grilles Universal Glass.
///
/// Les boutons utilisent le dégradé Midnight et la résolution automatique
/// des couleurs assurée par AfirButtonState.
class FavoritesToolbar extends StatelessWidget {
  const FavoritesToolbar({
    super.key,
    required this.searchController,
    required this.query,
    required this.favorites,
    required this.categories,
    required this.selectedCategoryId,
    required this.sortOption,
    required this.onQueryChanged,
    required this.onCategoryChanged,
    required this.onSortChanged,
    required this.onReset,
    required this.totalCount,
    required this.resultCount,
  });

  // ==========================================================================
  // DONNÉES
  // ==========================================================================

  final TextEditingController searchController;
  final String query;

  /// Favoris disponibles pour alimenter les suggestions de recherche.
  final List<FavoriteItem> favorites;

  final List<FavoriteCategory> categories;
  final String selectedCategoryId;
  final FavoritesSortOption sortOption;

  final int totalCount;
  final int resultCount;

  // ==========================================================================
  // CALLBACKS
  // ==========================================================================

  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<FavoritesSortOption> onSortChanged;
  final VoidCallback onReset;

  // ==========================================================================
  // RESPONSIVE
  // ==========================================================================

  static const double _mobileBreakpoint = 600.0;
  static const double _desktopBreakpoint = 1000.0;

  // ==========================================================================
  // EFFETS DES BOUTONS
  // ==========================================================================

  /// Dégradé commun aux boutons de la barre d'outils.
  ///
  /// Les couleurs du texte, des icônes et du spinner sont automatiquement
  /// calculées par AfirButtonState à partir de ce dégradé.
  static const GlassEffects _buttonEffects = GlassEffects(
    bgGradient: GlassGradientPresets.midnight,
  );

  // ==========================================================================
  // FILTRES
  // ==========================================================================

  /// Indique si une recherche, une catégorie ou un tri personnalisé est actif.
  bool get _hasActiveFilters {
    return query.trim().isNotEmpty ||
        selectedCategoryId != FavoritesFilterSort.allCategory.id ||
        sortOption != FavoritesSortOption.newestFirst;
  }

  // ==========================================================================
  // SUGGESTIONS
  // ==========================================================================

  /// Construit des suggestions uniques à partir des titres et sous-titres.
  List<String> get _searchSuggestions {
    final seen = <String>{};
    final suggestions = <String>[];

    for (final favorite in favorites) {
      final title = favorite.title.trim();

      if (title.isNotEmpty && seen.add(title.toLowerCase())) {
        suggestions.add(title);
      }

      final subtitle = favorite.subtitle?.trim();

      if (subtitle != null &&
          subtitle.isNotEmpty &&
          seen.add(subtitle.toLowerCase())) {
        suggestions.add(subtitle);
      }
    }

    return List<String>.unmodifiable(suggestions);
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final glass = GlassLayoutScope.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final compact = width < _mobileBreakpoint;
        final desktop = width >= _desktopBreakpoint;

        final searchField = FavoritesSearchField(
          controller: searchController,
          onChanged: onQueryChanged,
          suggestions: _searchSuggestions,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (compact)
              _buildMobileControls(
                context: context,
                searchField: searchField,
                foregroundColor: glass.palette.textPrimary,
              )
            else
              _buildWideControls(
                searchField: searchField,
                desktop: desktop,
              ),

            SizedBox(height: compact ? 8.0 : 16.0),

            FavoritesFilterChips(
              categories: categories,
              selectedCategoryId: selectedCategoryId,
              onCategoryChanged: onCategoryChanged,
              scrollable: compact,
            ),

            SizedBox(height: compact ? 6.0 : 12.0),

            GlassCountRow(
              label: _buildCountLabel(),
              icon: Icons.bookmark_rounded,
              effects: glass.effects,
              config: GlassCountRowConfig(
                compact: compact,
                showReset: false,
              ),
            ),
          ],
        );
      },
    );
  }

  // ==========================================================================
  // CONTRÔLES MOBILE
  // ==========================================================================

  /// Barre mobile compacte :
  ///
  /// [ Recherche........................ ][ Tri ][ Actions ]
  Widget _buildMobileControls({
    required BuildContext context,
    required Widget searchField,
    required Color foregroundColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: searchField),

        const SizedBox(width: 6.0),

        FavoritesSortMenu(
          value: sortOption,
          onChanged: onSortChanged,
          compact: true,
          effects: _buttonEffects,
        ),

        const SizedBox(width: 4.0),

        _buildOverflowMenu(
          context: context,
          foregroundColor: foregroundColor,
        ),
      ],
    );
  }

  // ==========================================================================
  // CONTRÔLES TABLETTE ET DESKTOP
  // ==========================================================================

  Widget _buildWideControls({
    required Widget searchField,
    required bool desktop,
  }) {
    final sortMenu = FavoritesSortMenu(
      value: sortOption,
      onChanged: onSortChanged,
      expanded: true,
      effects: _buttonEffects,
    );

    final resetButton = _ResetButton(
      onPressed: _hasActiveFilters ? onReset : null,
    );

    if (!desktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassResponsiveGrid(
            spacing: 12.0,
            runSpacing: 12.0,
            mobileColumns: 1,
            tabletColumns: 2,
            desktopColumns: 2,
            itemWidth: GlassGridItemWidth.fill,
            expandItems: true,
            children: [
              searchField,
              sortMenu,
            ],
          ),

          if (_hasActiveFilters) ...[
            const SizedBox(height: 8.0),
            Align(
              alignment: Alignment.centerRight,
              child: resetButton,
            ),
          ],
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 3,
          child: searchField,
        ),

        const SizedBox(width: 12.0),

        Expanded(
          flex: 2,
          child: sortMenu,
        ),

        if (_hasActiveFilters) ...[
          const SizedBox(width: 12.0),
          resetButton,
        ],
      ],
    );
  }

  // ==========================================================================
  // MENU SECONDAIRE MOBILE
  // ==========================================================================

  Widget _buildOverflowMenu({
    required BuildContext context,
    required Color foregroundColor,
  }) {
    return PopupMenuButton<String>(
      tooltip: 'Autres actions',
      enabled: _hasActiveFilters,
      constraints: const BoxConstraints(
        minWidth: 30.0,
        minHeight: 30.0,
      ),
      onSelected: (value) {
        if (value == 'reset') {
          onReset();
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          value: 'reset',
          enabled: _hasActiveFilters,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.filter_alt_off_rounded,
                size: 18.0,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              const SizedBox(width: 10.0),
              const Text('Réinitialiser'),
            ],
          ),
        ),
      ],
      child: Container(
        width: 30.0,
        height: 30.0,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20.0),
          border: Border.all(
            color: foregroundColor.withValues(alpha: 0.35),
          ),
        ),
        child: Icon(
          Icons.more_vert_rounded,
          size: 22.0,
          color: foregroundColor,
        ),
      ),
    );
  }

  // ==========================================================================
  // LIBELLÉ DU COMPTEUR
  // ==========================================================================

  String _buildCountLabel() {
    if (totalCount == 0) {
      return 'Aucun favori enregistré';
    }

    if (resultCount == totalCount) {
      return totalCount == 1
          ? '1 favori enregistré'
          : '$totalCount favoris enregistrés';
    }

    return '$resultCount résultat${resultCount > 1 ? 's' : ''} '
        'sur $totalCount favori${totalCount > 1 ? 's' : ''}';
  }
}

/// ============================================================================
/// RESET BUTTON
/// ============================================================================
///
/// Bouton de réinitialisation utilisant le style AfirButton.
///
/// Désactivé lorsqu'aucun filtre n'est actif.
///
/// Le dégradé Midnight est appliqué avec une résolution automatique
/// des couleurs du texte et des icônes.
class _ResetButton extends ConsumerWidget {
  const _ResetButton({
    required this.onPressed,
  });

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final glassTheme = ref.watch(glassThemeProvider);

    return AfirButton(
      label: 'Réinitialiser',

      // Dégradé commun aux boutons de la barre d'outils.
      effects: FavoritesToolbar._buttonEffects,

      leadingIcon: Icons.refresh_rounded,
      onTap: onPressed ?? () {},
      enabled: onPressed != null,
      height: 46.0,

      // Conservation du style Glass actif.
      style: glassTheme.glassStyle,

      // La typographie est personnalisée, mais la couleur reste automatique.
      textStyle: const TextStyle(
        fontFamily: 'Trebuchet MS',
        fontSize: 14.0,
        fontWeight: FontWeight.w600,
      ),

      showGlow: false,
      shape: GlassShapeType.pill,
      useIconBubble: false,
      showTooltip: false,
    );
  }
}