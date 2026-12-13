import 'package:flutter/material.dart';

import 'package:universal_glass/components/inputs/glass_search_auto_complete_internal.dart';
import 'package:universal_glass/utils/glass_input_style.dart';

/// ============================================================================
/// GLASS SEARCH AUTO COMPLETE TEXT FIELD
/// ============================================================================
///
/// API publique du champ de recherche avec autocomplétion.
///
/// Responsabilités :
/// - exposer une API simple et stable ;
/// - conserver la compatibilité avec l'API historique ;
/// - fournir les valeurs par défaut ;
/// - transmettre les paramètres à l'implémentation interne.
///
/// Le rendu, la gestion du focus, le filtrage, la validation visuelle
/// et l'affichage de l'overlay sont gérés par :
///
///     GlassSearchAutoCompleteInternal
///
/// Le contexte Glass est récupéré directement par l'implémentation interne
/// via GlassLayoutScope.
///
/// [GlassInputStyle] constitue la source de vérité du style lorsqu'il
/// est fourni par l'application.
/// ============================================================================
class GlassSearchAutoCompleteTextField<T> extends StatelessWidget {
  // ==========================================================================
  // DIMENSIONS
  // ==========================================================================

  /// Hauteur historique du champ.
  ///
  /// Utilisée comme fallback lorsque [style] n'est pas fourni.
  ///
  /// Lorsque [style] est fourni, [GlassInputStyle.fieldHeight] devient
  /// la valeur effective.
  final double fieldHeight;

  /// Largeur du champ.
  ///
  /// `double.infinity` utilise toute la largeur disponible.
  ///
  /// La largeur effective est résolue par l'implémentation interne afin
  /// de garantir l'alignement entre le champ et l'overlay.
  final double width;

  // ==========================================================================
  // STYLE
  // ==========================================================================

  /// Style visuel et comportemental du champ.
  ///
  /// Lorsqu'il est fourni, [GlassInputStyle] devient la source de vérité
  /// pour :
  ///
  /// - hauteur ;
  /// - typographie ;
  /// - espacements ;
  /// - blur ;
  /// - opacité ;
  /// - bordure ;
  /// - ombre ;
  /// - rayon ;
  /// - forme ;
  /// - état enabled ;
  /// - hover.
  ///
  /// Lorsqu'il est absent, l'implémentation interne construit un style
  /// compatible avec l'API historique à partir de [fieldHeight].
  final GlassInputStyle? style;

  // ==========================================================================
  // TEXTES
  // ==========================================================================

  /// Label flottant du champ.
  final String label;

  /// Texte d'aide affiché lorsque le label est flottant.
  final String hintText;

  // ==========================================================================
  // AUTOCOMPLÉTION
  // ==========================================================================

  /// Liste complète des éléments pouvant être proposés.
  final List<T> suggestions;

  /// Transforme un élément en texte searchable et affichable.
  final String Function(T item) stringExtractor;

  /// Callback appelé lorsqu'un élément est sélectionné.
  final void Function(T selectedItem)? onSelected;

  /// Permet de personnaliser entièrement le rendu d'une suggestion.
  final Widget Function(BuildContext context, T item, bool isHovered)?
  itemBuilder;

  // ==========================================================================
  // CONTROLLER
  // ==========================================================================

  /// Controller externe optionnel.
  ///
  /// Si aucun controller n'est fourni, l'implémentation interne en crée
  /// automatiquement un et le gère durant son cycle de vie.
  final TextEditingController? controller;

  // ==========================================================================
  // OVERLAY
  // ==========================================================================

  /// Couleur de l'icône dans l'overlay.
  final Color? overlayIconColor;

  /// Couleur utilisée pour la sélection et la mise en évidence
  /// des correspondances dans l'overlay.
  final Color? overlayHighlightColor;

  // ==========================================================================
  // CONSTRUCTOR
  // ==========================================================================

  const GlassSearchAutoCompleteTextField({
    super.key,
    this.fieldHeight = 56.0,
    this.width = double.infinity,
    this.style,
    this.label = 'Recherche',
    this.hintText = 'Rechercher...',
    required this.suggestions,
    required this.stringExtractor,
    this.onSelected,
    this.itemBuilder,
    this.controller,
    this.overlayIconColor,
    this.overlayHighlightColor,
  });

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    return GlassSearchAutoCompleteInternal<T>(
      fieldHeight: fieldHeight,
      width: width,
      style: style,
      label: label,
      hintText: hintText,
      suggestions: suggestions,
      stringExtractor: stringExtractor,
      onSelected: onSelected,
      itemBuilder: itemBuilder,
      controller: controller,
      overlayIconColor: overlayIconColor,
      overlayHighlightColor: overlayHighlightColor,
    );
  }
}
