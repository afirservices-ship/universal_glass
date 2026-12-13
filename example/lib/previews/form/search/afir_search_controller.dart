import 'package:flutter/material.dart';

import 'afir_search_state.dart';

/// ============================================================================
/// AFIR SEARCH CONTROLLER
/// ============================================================================
///
/// Controller fonctionnel du champ de recherche.
///
/// Responsabilités :
/// - posséder ou synchroniser le TextEditingController ;
/// - maintenir AfirSearchFieldState ;
/// - synchroniser la requête texte avec l'état ;
/// - gérer la sélection ;
/// - notifier l'UI lorsqu'une donnée change.
///
/// Ne gère pas :
/// - le filtrage des suggestions ;
/// - l'affichage de l'overlay ;
/// - le rendu Glass ;
/// - l'apparence AfirServices.
/// ============================================================================

class AfirSearchController<T> extends ChangeNotifier {
  // ==========================================================================
  // TEXT CONTROLLER
  // ==========================================================================

  /// Controller texte utilisé par le champ.
  final TextEditingController textController;

  /// Indique si le controller texte appartient à cette instance.
  final bool _ownsTextController;

  // ==========================================================================
  // STATE
  // ==========================================================================

  AfirSearchFieldState<T> _state;

  bool _disposed = false;

  // ==========================================================================
  // CONSTRUCTOR
  // ==========================================================================

  AfirSearchController({
    TextEditingController? textController,
    AfirSearchFieldState<T>? initialState,
  }) : _ownsTextController = textController == null,
       textController = textController ?? TextEditingController(),
       _state =
           initialState ??
           AfirSearchFieldState<T>(query: textController?.text ?? '') {
    this.textController.addListener(_handleTextChanged);
  }

  // ==========================================================================
  // GETTERS
  // ==========================================================================

  /// État complet du champ.
  AfirSearchFieldState<T> get state => _state;

  /// Requête courante.
  String get query => _state.query;

  /// Élément sélectionné.
  T? get selectedItem => _state.selectedItem;

  /// Indique si une requête est présente.
  bool get hasQuery => _state.hasQuery;

  /// Indique si un élément est sélectionné.
  bool get hasSelection => _state.hasSelection;

  /// Indique si le champ est vide.
  bool get isEmpty => _state.isEmpty;

  // ==========================================================================
  // QUERY
  // ==========================================================================

  /// Définit la requête programmatiquement.
  ///
  /// La modification passe par [TextEditingController] afin de conserver
  /// une seule source de vérité pour le texte affiché.
  void setQuery(String value) {
    if (_disposed || textController.text == value) {
      return;
    }

    textController.value = textController.value.copyWith(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
      composing: TextRange.empty,
    );
  }

  // ==========================================================================
  // SELECTION
  // ==========================================================================

  /// Sélectionne un élément.
  void select(T item) {
    if (_disposed) {
      return;
    }

    final AfirSearchFieldState<T> newState = _state.copyWith(
      selectedItem: item,
    );

    _updateState(newState);
  }

  /// Supprime uniquement la sélection courante.
  void clearSelection() {
    if (_disposed || !_state.hasSelection) {
      return;
    }

    _updateState(_state.copyWith(clearSelection: true));
  }

  // ==========================================================================
  // CLEAR
  // ==========================================================================

  /// Réinitialise complètement le champ.
  void clear() {
    if (_disposed) {
      return;
    }

    if (textController.text.isNotEmpty) {
      textController.clear();
    }

    if (_state.hasSelection) {
      _updateState(_state.copyWith(clearSelection: true));
    }
  }

  // ==========================================================================
  // TEXT SYNCHRONIZATION
  // ==========================================================================

  void _handleTextChanged() {
    if (_disposed) {
      return;
    }

    final String newQuery = textController.text;

    if (newQuery == _state.query) {
      return;
    }

    _updateState(_state.copyWith(query: newQuery, clearSelection: true));
  }

  // ==========================================================================
  // STATE UPDATE
  // ==========================================================================

  void _updateState(AfirSearchFieldState<T> newState) {
    if (_disposed || newState == _state) {
      return;
    }

    _state = newState;
    notifyListeners();
  }

  // ==========================================================================
  // DISPOSE
  // ==========================================================================

  @override
  void dispose() {
    if (_disposed) {
      return;
    }

    _disposed = true;

    textController.removeListener(_handleTextChanged);

    if (_ownsTextController) {
      textController.dispose();
    }

    super.dispose();
  }
}
