// ignore: dangling_library_doc_comments
/// ============================================================================
/// AFIR SEARCH FIELD STATE
/// ============================================================================
///
/// État immutable du champ de recherche.
///
/// Responsabilités :
/// - conserver la requête courante ;
/// - conserver l'élément sélectionné ;
/// - exposer quelques indicateurs utiles à l'UI.
///
/// Aucune logique de rendu, de filtrage ou de persistance ici.
/// ============================================================================

class AfirSearchFieldState<T> {
  // ==========================================================================
  // DONNÉES
  // ==========================================================================

  /// Requête actuellement saisie.
  final String query;

  /// Élément actuellement sélectionné.
  final T? selectedItem;

  // ==========================================================================
  // CONSTRUCTOR
  // ==========================================================================

  const AfirSearchFieldState({this.query = '', this.selectedItem});

  // ==========================================================================
  // GETTERS
  // ==========================================================================

  /// Indique si une requête non vide est présente.
  bool get hasQuery => query.trim().isNotEmpty;

  /// Indique si un élément est sélectionné.
  bool get hasSelection => selectedItem != null;

  /// Indique si le champ ne contient aucune donnée active.
  bool get isEmpty => !hasQuery && !hasSelection;

  // ==========================================================================
  // COPY
  // ==========================================================================

  /// Crée une copie de l'état.
  ///
  /// [clearSelection] permet explicitement de supprimer la sélection,
  /// car un simple `selectedItem: null` ne permettrait pas de distinguer
  /// une valeur absente d'une valeur explicitement supprimée.
  AfirSearchFieldState<T> copyWith({
    String? query,
    T? selectedItem,
    bool clearSelection = false,
  }) {
    return AfirSearchFieldState<T>(
      query: query ?? this.query,
      selectedItem: clearSelection ? null : selectedItem ?? this.selectedItem,
    );
  }

  // ==========================================================================
  // EQUALITY
  // ==========================================================================

  @override
  bool operator ==(Object other) {
    return other is AfirSearchFieldState<T> &&
        other.query == query &&
        other.selectedItem == selectedItem;
  }

  @override
  int get hashCode => Object.hash(query, selectedItem);
}
