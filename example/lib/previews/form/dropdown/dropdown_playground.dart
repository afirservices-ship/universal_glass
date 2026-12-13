import 'package:flutter/material.dart';

import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/previews/form/afir_dropdown_text.dart';

import 'dropdown_playground_data.dart';

/// ============================================================================
/// DROPDOWN PLAYGROUND
/// ============================================================================
///
/// Laboratoire interactif de [AfirDropdownText].
///
/// Les paramètres modifiés ici concernent uniquement le dropdown du
/// playground. Aucun autre dropdown de l'application n'est impacté.
///
/// Le laboratoire permet de tester en direct :
///
/// - recherche ;
/// - effacement ;
/// - numérotation ;
/// - tri ;
/// - mode Drop / Liste ;
/// - nombre d'éléments visibles ;
/// - sélection d'un élément ;
/// - mise à jour dynamique du résultat.
class DropdownPlayground extends StatefulWidget {
  const DropdownPlayground({super.key});

  @override
  State<DropdownPlayground> createState() => _DropdownPlaygroundState();
}

class _DropdownPlaygroundState extends State<DropdownPlayground> {
  // ==========================================================================
  // SÉLECTION
  // ==========================================================================

  DropdownPlaygroundItem? _selectedItem;

  // ==========================================================================
  // CONFIGURATION
  // ==========================================================================

  bool _searchEnabled = true;
  bool _allowClear = true;
  bool _showItemNumbers = true;

  GlassDropdownSortMode _sortMode = GlassDropdownSortMode.ascending;

  GlassDropdownDisplayMode _displayMode = GlassDropdownDisplayMode.drop;

  int _visibleItemCount = 3;

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final GlassLayoutContext glass = GlassLayoutScope.of(context);

    return GlassSurfaceContainer(
      role: GlassSurfaceRole.card,
      style: glass.effectiveGlassStyle,
      effects: glass.effects,
      borderRadius: BorderRadius.circular(
        glass.radius(glass.theme.borderRadius),
      ),
      padding: EdgeInsets.all(glass.spacing(20.0)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlassSectionHeader(
            title: 'Dropdown Playground',
            subtitle: 'Laboratoire interactif de AfirDropdownText',
            icon: Icons.tune_rounded,
          ),
          SizedBox(height: glass.spacing(20.0)),
          _buildControls(glass),
          SizedBox(height: glass.spacing(20.0)),
          _buildDropdown(glass),
          SizedBox(height: glass.spacing(14.0)),
          _buildSelectionResult(glass),
        ],
      ),
    );
  }

  // ==========================================================================
  // CONTROLS
  // ==========================================================================

  Widget _buildControls(GlassLayoutContext glass) {
    return GlassSurfaceContainer(
      role: GlassSurfaceRole.card,
      style: glass.effectiveGlassStyle,
      effects: glass.effects,
      borderRadius: BorderRadius.circular(glass.radius(12.0)),
      padding: EdgeInsets.all(glass.spacing(14.0)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassText(
            'Configuration du test',
            fontSize: glass.fontSize(14.0),
            fontWeight: FontWeight.w600,
          ),
          SizedBox(height: glass.spacing(12.0)),
          GlassResponsiveGrid(
            spacing: glass.spacing(10.0),
            runSpacing: glass.spacing(8.0),
            mobileColumns: 1,
            tabletColumns: 2,
            desktopColumns: 3,
            expandItems: true,
            children: [
              _buildSearchSwitch(),
              _buildClearSwitch(),
              _buildNumbersSwitch(),
              _buildSortDropdown(),
              _buildDisplayModeDropdown(),
              _buildVisibleCountDropdown(),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // SEARCH SWITCH
  // ==========================================================================

  Widget _buildSearchSwitch() {
    return GlassPreviewSwitch(
      label: 'Recherche',
      subtitle: 'Afficher le champ de recherche',
      value: _searchEnabled,
      icon: Icons.search_rounded,
      onChanged: (bool value) {
        setState(() {
          _searchEnabled = value;
        });
      },
    );
  }

  // ==========================================================================
  // CLEAR SWITCH
  // ==========================================================================

  Widget _buildClearSwitch() {
    return GlassPreviewSwitch(
      label: 'Effacement',
      subtitle: 'Autoriser la suppression',
      value: _allowClear,
      icon: Icons.clear_rounded,
      onChanged: (bool value) {
        setState(() {
          _allowClear = value;
        });
      },
    );
  }

  // ==========================================================================
  // NUMBERS SWITCH
  // ==========================================================================

  Widget _buildNumbersSwitch() {
    return GlassPreviewSwitch(
      label: 'Numérotation',
      subtitle: 'Afficher les numéros',
      value: _showItemNumbers,
      icon: Icons.format_list_numbered_rounded,
      onChanged: (bool value) {
        setState(() {
          _showItemNumbers = value;
        });
      },
    );
  }

  // ==========================================================================
  // SORT DROPDOWN
  // ==========================================================================

  Widget _buildSortDropdown() {
    return AfirDropdownText<GlassDropdownSortMode>(
      label: 'Tri',
      hintText: 'Choisir le tri...',
      items: const [
        GlassDropdownSortMode.none,
        GlassDropdownSortMode.ascending,
        GlassDropdownSortMode.descending,
      ],
      value: _sortMode,
      itemLabelExtractor: _sortModeLabel,
      prefixIcon: Icons.sort_rounded,
      enableSearch: false,
      searchMinItems: 0,
      allowClear: false,
      closeOnSelect: true,
      onChanged: (GlassDropdownSortMode? value) {
        if (value == null) {
          return;
        }

        setState(() {
          _sortMode = value;
        });
      },
    );
  }

  String _sortModeLabel(GlassDropdownSortMode mode) {
    switch (mode) {
      case GlassDropdownSortMode.none:
        return 'Aucun tri';

      case GlassDropdownSortMode.ascending:
        return 'A → Z';

      case GlassDropdownSortMode.descending:
        return 'Z → A';
    }
  }

  // ==========================================================================
  // DISPLAY MODE DROPDOWN
  // ==========================================================================

  Widget _buildDisplayModeDropdown() {
    return AfirDropdownText<GlassDropdownDisplayMode>(
      label: 'Mode',
      hintText: 'Choisir le mode...',
      items: const [
        GlassDropdownDisplayMode.drop,
        GlassDropdownDisplayMode.list,
      ],
      value: _displayMode,
      itemLabelExtractor: _displayModeLabel,
      prefixIcon: Icons.view_agenda_rounded,
      enableSearch: false,
      searchMinItems: 0,
      allowClear: false,
      closeOnSelect: true,
      onChanged: (GlassDropdownDisplayMode? value) {
        if (value == null) {
          return;
        }

        setState(() {
          _displayMode = value;
        });
      },
    );
  }

  String _displayModeLabel(GlassDropdownDisplayMode mode) {
    switch (mode) {
      case GlassDropdownDisplayMode.drop:
        return 'Drop';

      case GlassDropdownDisplayMode.list:
        return 'Liste';
    }
  }

  // ==========================================================================
  // VISIBLE ITEM COUNT DROPDOWN
  // ==========================================================================

  Widget _buildVisibleCountDropdown() {
    return AfirDropdownText<int>(
      label: 'Éléments visibles',
      hintText: 'Nombre de lignes...',
      items: const [3, 4, 5, 6, 8, 10],
      value: _visibleItemCount,
      itemLabelExtractor: (int value) => '$value',
      prefixIcon: Icons.view_list_rounded,
      enableSearch: false,
      searchMinItems: 0,
      allowClear: false,
      closeOnSelect: true,
      onChanged: (int? value) {
        if (value == null) {
          return;
        }

        setState(() {
          _visibleItemCount = value;
        });
      },
    );
  }

  // ==========================================================================
  // DROPDOWN PRINCIPAL
  // ==========================================================================

  Widget _buildDropdown(GlassLayoutContext glass) {
    return AfirDropdownText<DropdownPlaygroundItem>(
      label: 'Ville',
      hintText: 'Sélectionnez une ville...',
      items: DropdownPlaygroundData.playgroundItems,
      value: _selectedItem,
      itemLabelExtractor: (DropdownPlaygroundItem item) => item.name,
      prefixIcon: Icons.location_city_rounded,
      enableSearch: _searchEnabled,
      searchMinItems: 0,
      displayMode: _displayMode,
      visibleItemCount: _visibleItemCount,
      sortMode: _sortMode,
      allowClear: _allowClear,
      showItemNumbers: _showItemNumbers,
      closeOnSelect: true,
      onChanged: (DropdownPlaygroundItem? value) {
        setState(() {
          _selectedItem = value;
        });

        debugPrint(
          'PLAYGROUND — '
          'id=${value?.id}, '
          'nom=${value?.name}, '
          'description=${value?.description}, '
          'pays=${value?.country}',
        );
      },
    );
  }

  // ==========================================================================
  // RESULT
  // ==========================================================================

  Widget _buildSelectionResult(GlassLayoutContext glass) {
    final DropdownPlaygroundItem? item = _selectedItem;

    return GlassSurfaceContainer(
      role: GlassSurfaceRole.card,
      style: glass.effectiveGlassStyle,
      effects: glass.effects,
      borderRadius: BorderRadius.circular(glass.radius(12.0)),
      padding: EdgeInsets.all(glass.spacing(14.0)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            item == null
                ? Icons.info_outline_rounded
                : Icons.check_circle_outline_rounded,
            size: glass.size(22.0),
            color: glass.focusColor,
          ),
          SizedBox(width: glass.spacing(10.0)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GlassText(
                  item == null ? 'Aucune sélection' : 'Élément sélectionné',
                  fontSize: glass.fontSize(14.0),
                  fontWeight: FontWeight.w600,
                ),
                SizedBox(height: glass.spacing(4.0)),
                GlassSubText(
                  item == null
                      ? 'Sélectionnez un élément pour tester le comportement du dropdown.'
                      : 'ID : ${item.id} • '
                            '${item.name} • '
                            '${item.country}',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
