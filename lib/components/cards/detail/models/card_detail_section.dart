
import 'package:flutter/material.dart';

/// ============================================================================
/// CARD DETAIL SECTION
/// ============================================================================
///
/// Décrit une section personnalisée de [GenericCardDetail].
///
/// Le modèle permet de définir un titre, un texte descriptif, une icône
/// et un widget facultatif.
///
/// Le widget personnalisé permet d'insérer un contenu spécifique au domaine
/// utilisé :
/// - caractéristiques d'une villa ;
/// - informations sur un terrain ;
/// - détails d'un reportage ;
/// - informations commerciales ;
/// - tout autre contenu Flutter.
///
/// Exemple avec une description :
///
/// ```dart
/// const CardDetailSection(
///   title: 'À propos',
///   description: 'Découvrez la culture et les traditions du Burkina Faso.',
///   icon: Icons.info_outline,
/// )
/// ```
///
/// Exemple avec un contenu personnalisé :
///
/// ```dart
/// CardDetailSection(
///   title: 'Caractéristiques',
///   icon: Icons.home_outlined,
///   content: Column(
///     crossAxisAlignment: CrossAxisAlignment.start,
///     children: const [
///       Text('4 chambres'),
///       Text('2 salles de bains'),
///       Text('240 m²'),
///     ],
///   ),
/// )
/// ```
@immutable
class CardDetailSection {
  /// Crée une section de fiche détaillée.
  const CardDetailSection({
    required this.title,
    this.description,
    this.icon,
    this.content,
    this.initiallyExpanded = true,
  });

  /// Titre de la section.
  ///
  /// Exemple : `Caractéristiques`, `À propos` ou `Localisation`.
  final String title;

  /// Texte descriptif facultatif.
  final String? description;

  /// Icône facultative affichée à côté du titre.
  final IconData? icon;

  /// Widget facultatif contenant des informations personnalisées.
  ///
  /// Lorsque cette propriété est renseignée, le widget de section pourra
  /// afficher ce contenu en complément de la description.
  final Widget? content;

  /// Indique si la section doit être initialement développée.
  ///
  /// Cette propriété sera utilisée par le widget qui affichera la section
  /// lorsqu'il prendra en charge un affichage repliable.
  final bool initiallyExpanded;

  /// Indique si une description exploitable est disponible.
  bool get hasDescription => description?.trim().isNotEmpty ?? false;

  /// Indique si un contenu personnalisé est fourni.
  bool get hasContent => content != null;

  /// Indique si la section possède au moins un contenu.
  bool get hasContentToDisplay => hasDescription || hasContent;
}

