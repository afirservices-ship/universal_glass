
import 'package:flutter/material.dart';

/// ============================================================================
/// CARD METADATA
/// ============================================================================
///
/// Représente une information complémentaire affichée dans une fiche.
///
/// Le libellé est facultatif. Lorsqu'il est absent ou vide, la valeur
/// peut occuper directement la première ligne, à côté de l'icône.
///
/// Exemple avec un libellé :
///
/// ```dart
/// const CardMetadata(
///   label: 'Prix',
///   value: '22 500 000 FCFA',
///   icon: Icons.payments_rounded,
/// )
/// ```
///
/// Exemple sans libellé :
///
/// ```dart
/// const CardMetadata(
///   value: 'Disponible',
///   icon: Icons.check_circle_rounded,
/// )
/// ```
@immutable
class CardMetadata {
  const CardMetadata({
    this.label,
    required this.value,
    this.icon,
    this.valueColor,
    this.labelColor,
    this.backgroundColor,
    this.isHighlighted = false,
    this.isBadge = false,
  });

  /// Libellé facultatif de l'information.
  ///
  /// Si la valeur est nulle ou vide, le rendu peut afficher directement
  /// la valeur sur la première ligne.
  final String? label;

  /// Valeur de l'information.
  final String value;

  /// Icône facultative.
  final IconData? icon;

  /// Couleur personnalisée de la valeur.
  ///
  /// Si elle est absente, la palette Universal Glass est utilisée.
  final Color? valueColor;

  /// Couleur personnalisée du libellé.
  ///
  /// Si elle est absente, la palette Universal Glass est utilisée.
  final Color? labelColor;

  /// Couleur de fond personnalisée.
  final Color? backgroundColor;

  /// Indique si la valeur doit être mise en évidence.
  final bool isHighlighted;

  /// Indique si la valeur doit être présentée comme un badge.
  final bool isBadge;

  /// Indique si le libellé contient du texte exploitable.
  bool get hasLabel => label?.trim().isNotEmpty ?? false;
}

