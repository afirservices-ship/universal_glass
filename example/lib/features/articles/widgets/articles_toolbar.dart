import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/previews/form/afir_button.dart';

import '../utils/articles_filter_sort.dart';
import 'articles_search_field.dart';
import 'articles_sort_menu.dart';

/// ============================================================================
/// ARTICLES TOOLBAR
/// ============================================================================
///
/// Barre d'outils responsive de la page des articles.
///
/// Responsabilités :
/// - proposer un champ de recherche avec suggestions ;
/// - permettre le changement du tri ;
/// - afficher le nombre d'articles et de résultats ;
/// - permettre la réinitialisation de la recherche et du tri.
///
/// Les filtres de catégories sont volontairement séparés dans
/// ArticlesFilterChips.
///
/// Mobile :
/// - recherche, tri et actions secondaires sur une seule ligne ;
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
class ArticlesToolbar extends StatelessWidget {
const ArticlesToolbar({
super.key,
required this.searchController,
required this.query,
required this.suggestions,
required this.sortOption,
required this.onQueryChanged,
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

/// Suggestions de recherche provenant des articles disponibles.
final List<String> suggestions;

final ArticlesSortOption sortOption;

final int totalCount;
final int resultCount;

// ==========================================================================
// CALLBACKS
// ==========================================================================

final ValueChanged<String> onQueryChanged;
final ValueChanged<ArticlesSortOption> onSortChanged;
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

/// Indique si une recherche ou un tri personnalisé est actif.
bool get _hasActiveFilters {
return query.trim().isNotEmpty ||
sortOption != ArticlesSortOption.newestFirst;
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

    final searchField = ArticlesSearchField(
      controller: searchController,
      onChanged: onQueryChanged,
      suggestions: suggestions,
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

        GlassCountRow(
          label: _buildCountLabel(),
          icon: Icons.article_rounded,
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

    ArticlesSortMenu(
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
final sortMenu = ArticlesSortMenu(
value: sortOption,
onChanged: onSortChanged,
expanded: true,
effects: _buttonEffects,
);


final resetButton = _ResetButton(
  onPressed: _hasActiveFilters ? onReset : null,
);

// ------------------------------------------------------------------------
// TABLETTE
// ------------------------------------------------------------------------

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

// ------------------------------------------------------------------------
// DESKTOP
// ------------------------------------------------------------------------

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
return 'Aucun article';
}


if (resultCount == totalCount) {
  return '$totalCount ${totalCount > 1 ? 'articles' : 'article'}';
}

return '$resultCount résultat${resultCount > 1 ? 's' : ''} '
    'sur $totalCount articles';


}
}

/// ============================================================================
/// RESET BUTTON
/// ============================================================================
///
/// Bouton de réinitialisation utilisant le style AfirButton.
///
/// Désactivé lorsqu'aucune recherche ou aucun tri personnalisé n'est actif.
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
  effects: ArticlesToolbar._buttonEffects,
  leadingIcon: Icons.refresh_rounded,
  onTap: onPressed ?? () {},
  enabled: onPressed != null,
  height: 46.0,
  style: glassTheme.glassStyle,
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
