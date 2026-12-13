import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/settings/widgets/appearance/appearance_profiles_notifier.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_settings.dart';
import 'package:universal_glass_example/settings/widgets/appearance/glass_style_adapter.dart';

import 'afir_search_controller.dart';
import 'afir_search_state.dart';

/// ============================================================================
/// AFIR SEARCH FIELD
/// ============================================================================
///
/// Façade AfirServices du champ de recherche avec autocomplétion.
///
/// Architecture :
///
/// ```text
/// AfirSearchField<T>
///        │
///        ├── AfirSearchController<T>
///        │       │
///        │       └── AfirSearchFieldState<T>
///        │              ├── query
///        │              └── selectedItem
///        │
///        ├── Appearance
///        │       │
///        │       └── GlassInputStyle
///        │
///        └── GlassSearchAutoCompleteTextField<T>
/// ```
///
/// RESPONSABILITÉS
/// ---------------
///
/// [AfirSearchField] :
/// - expose l'API publique AfirServices ;
/// - connecter le controller Afir au champ ;
/// - récupérer le profil d'apparence actif ;
/// - convertir les réglages input en [GlassInputStyle] ;
/// - fournir le rendu Glass par défaut des suggestions ;
/// - transmettre la configuration à Universal Glass.
///
/// Universal Glass reste responsable de :
/// - l'autocomplétion ;
/// - le filtrage ;
/// - le positionnement de l'overlay ;
/// - le rendu interne du champ.
/// ============================================================================

class AfirSearchField<T> extends ConsumerStatefulWidget {
  // ==========================================================================
  // DIMENSIONS
  // ==========================================================================

  /// Hauteur du champ.
  final double fieldHeight;

  /// Largeur du champ.
  final double width;

  // ==========================================================================
  // TEXTES
  // ==========================================================================

  /// Label flottant du champ.
  final String label;

  /// Texte d'aide affiché lorsque le champ est vide.
  final String hintText;

  // ==========================================================================
  // AUTOCOMPLÉTION
  // ==========================================================================

  /// Liste complète des éléments pouvant être proposés.
  final List<T> suggestions;

  /// Transforme un élément en texte searchable/affichable.
  final String Function(T item) stringExtractor;

  /// Callback appelé lorsqu'un élément est sélectionné.
  final ValueChanged<T>? onSelected;

  /// Callback appelé lorsque la requête change.
  final ValueChanged<String>? onQueryChanged;

  /// Callback appelé lorsque l'état Afir change.
  final ValueChanged<AfirSearchFieldState<T>>? onStateChanged;

  /// Personnalise entièrement le rendu d'une suggestion.
  ///
  /// Si null, AfirSearchField utilise son rendu Glass standard.
  final Widget Function(BuildContext context, T item, bool isHovered)?
  itemBuilder;

  // ==========================================================================
  // CONTROLLER
  // ==========================================================================

  /// Contrôleur texte externe optionnel.
  ///
  /// Si null, AfirSearchField crée et gère automatiquement son contrôleur.
  final TextEditingController? controller;

  // ==========================================================================
  // OVERLAY
  // ==========================================================================

  /// Couleur de l'icône dans l'overlay.
  final Color? overlayIconColor;

  /// Couleur de sélection et de mise en évidence des correspondances.
  final Color? overlayHighlightColor;

  // ==========================================================================
  // CONSTRUCTOR
  // ==========================================================================

  const AfirSearchField({
    super.key,
    this.fieldHeight = 56.0,
    this.width = double.infinity,
    this.label = 'Recherche',
    this.hintText = 'Rechercher...',
    required this.suggestions,
    required this.stringExtractor,
    this.onSelected,
    this.onQueryChanged,
    this.onStateChanged,
    this.itemBuilder,
    this.controller,
    this.overlayIconColor,
    this.overlayHighlightColor,
  });

  @override
  ConsumerState<AfirSearchField<T>> createState() => _AfirSearchFieldState<T>();
}

/// ============================================================================
/// INTERNAL STATE
/// ============================================================================
///
/// État Flutter uniquement.
///
/// Cette classe ne contient pas la logique métier du champ.
/// Elle connecte :
///
/// - AfirSearchController ;
/// - Appearance AfirServices ;
/// - Universal Glass.
/// ============================================================================

class _AfirSearchFieldState<T> extends ConsumerState<AfirSearchField<T>> {
  // ==========================================================================
  // CONTROLLER
  // ==========================================================================

  late AfirSearchController<T> _searchController;

  // ==========================================================================
  // CALLBACK SYNCHRONIZATION
  // ==========================================================================

  late String _lastQuery;

  // ==========================================================================
  // LIFECYCLE
  // ==========================================================================

  @override
  void initState() {
    super.initState();

    _createSearchController(widget.controller);
  }

  @override
  void didUpdateWidget(covariant AfirSearchField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller == widget.controller) {
      return;
    }

    _disposeSearchController();

    _createSearchController(widget.controller);
  }

  @override
  void dispose() {
    _disposeSearchController();
    super.dispose();
  }

  // ==========================================================================
  // CONTROLLER LIFECYCLE
  // ==========================================================================

  void _createSearchController(TextEditingController? textController) {
    _searchController = AfirSearchController<T>(textController: textController);

    _lastQuery = _searchController.query;

    _searchController.addListener(_handleStateChanged);
  }

  void _disposeSearchController() {
    _searchController.removeListener(_handleStateChanged);

    _searchController.dispose();
  }

  // ==========================================================================
  // STATE CALLBACK
  // ==========================================================================

  void _handleStateChanged() {
    if (!mounted) {
      return;
    }

    final AfirSearchFieldState<T> state = _searchController.state;

    final bool queryChanged = state.query != _lastQuery;

    _lastQuery = state.query;

    // ------------------------------------------------------------------------
    // QUERY CALLBACK
    // ------------------------------------------------------------------------

    if (queryChanged) {
      widget.onQueryChanged?.call(state.query);
    }

    // ------------------------------------------------------------------------
    // STATE CALLBACK
    // ------------------------------------------------------------------------

    widget.onStateChanged?.call(state);

    // ------------------------------------------------------------------------
    // REBUILD
    // ------------------------------------------------------------------------

    setState(() {});
  }

  // ==========================================================================
  // SELECTION
  // ==========================================================================

  void _handleSelected(T item) {
    _searchController.select(item);

    widget.onSelected?.call(item);
  }

  // ==========================================================================
  // DEFAULT ITEM BUILDER
  // ==========================================================================

  Widget _buildDefaultItem(BuildContext context, T item, bool isHovered) {
    final GlassLayoutContext glass = GlassLayoutScope.of(context);

    final GlassColorPalette palette = glass.palette;

    final Color activeColor = glass.focusColor;

    final Color textColor = palette.textPrimary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ================================================================
          // USER ICON
          // ================================================================
          GlassSurfaceContainer(
            role: GlassSurfaceRole.field,
            shape: GlassShapeType.squareRounded,
            borderRadius: BorderRadius.circular(34.0),
            width: 34.0,
            height: 34.0,
            padding: EdgeInsets.zero,
            disableBackdropEffects: true,
            decoration: const GlassInputDecoration(),
            child: Icon(
              Icons.person_outline_rounded,
              size: 18.0,
              color: activeColor,
            ),
          ),

          const SizedBox(width: 12.0),

          // ================================================================
          // SUGGESTION TEXT
          // ================================================================
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                widget.stringExtractor(item),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: textColor, height: 1.0),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // ITEM BUILDER
  // ==========================================================================

  Widget _buildItem(BuildContext context, T item, bool isHovered) {
    final Widget Function(BuildContext, T, bool)? customBuilder =
        widget.itemBuilder;

    if (customBuilder != null) {
      return customBuilder(context, item, isHovered);
    }

    return _buildDefaultItem(context, item, isHovered);
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    // =========================================================================
    // 1. MODE D'APPARENCE ACTIF
    // =========================================================================

    final GlassThemeState glassTheme = ref.watch(glassThemeProvider);

    final AppThemeMode mode = glassTheme.themeMode;

    // =========================================================================
    // 2. PROFIL D'APPARENCE
    // =========================================================================

    final AppearanceSettings settings = ref.watch(
      appearanceProfileProvider(mode),
    );

    // =========================================================================
    // 3. RÉGLAGES INPUT
    // =========================================================================

    final AppearanceInputSettings input = settings.input;

    // =========================================================================
    // 4. ADAPTATEUR DE STYLE
    // =========================================================================

    final GlassInputStyle style = input.toGlassStyle();

    // =========================================================================
    // 5. COULEURS DE L'OVERLAY
    // =========================================================================

    final Color resolvedOverlayIconColor =
        widget.overlayIconColor ?? glassTheme.palette.textSecondary;

    final Color resolvedOverlayHighlightColor =
        widget.overlayHighlightColor ?? glassTheme.palette.primary;

    // =========================================================================
    // 6. UNIVERSAL GLASS
    // =========================================================================

    return GlassSearchAutoCompleteTextField<T>(
      fieldHeight: widget.fieldHeight,
      width: widget.width,
      style: style,
      label: widget.label,
      hintText: widget.hintText,
      suggestions: widget.suggestions,
      stringExtractor: widget.stringExtractor,
      onSelected: _handleSelected,
      itemBuilder: _buildItem,
      controller: _searchController.textController,
      overlayIconColor: resolvedOverlayIconColor,
      overlayHighlightColor: resolvedOverlayHighlightColor,
    );
  }
}
