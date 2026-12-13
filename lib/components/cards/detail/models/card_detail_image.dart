import 'package:flutter/material.dart';

/// ============================================================================
/// CARD DETAIL IMAGE
/// ============================================================================
///
/// Décrit une image utilisée dans la galerie de [GenericCardDetail].
///
/// La source peut être :
/// - une URL HTTP ou HTTPS ;
/// - un chemin d'image déclaré dans les assets Flutter.
///
/// Le modèle ne charge pas lui-même l'image.
/// Le chargement est effectué par [CardDetailGallery].
///
/// Le paramètre [fit] est facultatif :
/// - s'il est défini, il est prioritaire pour cette image ;
/// - sinon, la galerie utilise son propre mode d'ajustement.
///
/// Exemple avec une image distante :
///
/// `dart
/// const CardDetailImage(
///   source: 'https://example.com/images/villa.jpg',
///   caption: 'Vue extérieure de la villa',
///   fit: BoxFit.cover,
/// )
/// `
///
/// Exemple avec une image locale :
///
/// `dart
/// const CardDetailImage(
///   source: 'assets/images/villa.jpg',
///   caption: 'Vue principale',
/// )
/// `
///
/// Exemple utilisant le [BoxFit] défini par la galerie :
///
/// `dart
/// const CardDetailImage(
///   source: 'assets/images/plan-villa.jpg',
///   caption: 'Plan de la villa',
/// )
/// `
@immutable
class CardDetailImage {
/// Crée une image destinée à une fiche détaillée.
const CardDetailImage({
required this.source,
this.caption,
this.description,
this.fit,
this.alignment = Alignment.center,
this.semanticLabel,
});

/// URL distante ou chemin d'un asset Flutter.
///
/// Exemples :
/// - `https://example.com/image.jpg`
/// - `assets/images/image.jpg`
final String source;

/// Légende courte affichée éventuellement sur l'image.
final String? caption;

/// Description complémentaire de l'image.
final String? description;

/// Mode d'ajustement spécifique à cette image.
///
/// Lorsque cette valeur est `null`, [CardDetailGallery] utilise son
/// propre paramètre `fit`.
///
/// Exemples :
/// - [BoxFit.cover] : remplit la zone, avec un recadrage éventuel ;
/// - [BoxFit.contain] : affiche l'image entière ;
/// - [BoxFit.fill] : remplit la zone en pouvant déformer l'image.
final BoxFit? fit;

/// Alignement de l'image dans sa zone d'affichage.
final AlignmentGeometry alignment;

/// Description accessible destinée aux technologies d'assistance.
final String? semanticLabel;

/// Indique si la source contient une URL HTTP ou HTTPS valide.
bool get isNetworkImage {
final Uri? uri = Uri.tryParse(source);


return uri != null &&
    (uri.scheme == 'http' || uri.scheme == 'https') &&
    uri.host.isNotEmpty;


}

/// Indique si la source est vide.
bool get isEmpty => source.trim().isEmpty;

/// Indique si une légende exploitable est disponible.
bool get hasCaption => caption?.trim().isNotEmpty ?? false;

/// Indique si une description exploitable est disponible.
bool get hasDescription => description?.trim().isNotEmpty ?? false;
}
