
import 'package:flutter/material.dart';

import 'package:universal_glass/components/cards/detail/models/card_detail_image.dart';
import 'package:universal_glass/components/cards/detail/models/card_detail_section.dart';
import 'package:universal_glass/components/cards/models/card_metadata.dart';
import 'package:universal_glass/enums/glass_enums.dart';

import 'card_detail_metadata_config.dart';
import 'card_detail_section_config.dart';

// ============================================================================
// CARD DETAIL CONFIG
// ============================================================================

/// Configuration déclarative d'une fiche détaillée.
///
/// Ce modèle centralise :
/// - les informations principales de la fiche ;
/// - les images de la galerie ;
/// - les métadonnées ;
/// - les sections complémentaires ;
/// - les options d'affichage ;
/// - les dimensions et espacements ;
/// - les icônes déclarées par leur clé ;
/// - les informations de sérialisation JSON.
///
/// La configuration ne contient pas de widgets Flutter sérialisables.
/// Les widgets personnalisés des sections doivent être construits séparément
/// par l'application.
///
/// Exemple :
///
/// ```dart
/// const CardDetailConfig(
///   title: 'Villa moderne',
///   appBarTitle: 'Détails de la villa',
///   category: 'Immobilier',
///   categoryIconKey: 'home',
///   descriptionTitle: 'À propos de cette villa',
///   descriptionIconKey: 'info',
///   description: 'Villa moderne avec jardin et piscine.',
///   showGallery: true,
///   galleryHeight: 320,
/// )
/// ```
@immutable
class CardDetailConfig {
  // ==========================================================================
  // VERSION DU SCHÉMA
  // ==========================================================================

  /// Version actuelle du format de configuration.
  ///
  /// À incrémenter lorsqu'une évolution incompatible du format JSON
  /// devient nécessaire.
  static const int currentSchemaVersion = 1;

  /// Crée une configuration de fiche détaillée.
  const CardDetailConfig({
    this.schemaVersion = currentSchemaVersion,
    required this.title,
    this.appBarTitle = 'Détails',
    this.subtitle,
    this.category,
    this.categoryIconKey,
    this.supportingText,
    this.descriptionTitle = 'À propos',
    this.descriptionIconKey = 'info',
    this.description,
    this.showAppBar = true,
    this.showGallery = true,
    this.showHeader = true,
    this.showMetadata = true,
    this.showMetadataTitle = true,
    this.showDescription = true,
    this.showActions = true,
    this.showShare = true,
    this.showFavorite = true,
    this.showBack = true,
    this.showGalleryNavigation = true,
    this.showGalleryCounter = true,
    this.showGalleryCaption = true,
    this.showGalleryDescription = false,
    this.showSectionDividers = true,
    this.galleryHeight = 360,
    this.maxContentWidth = 1100,
    this.sectionSpacing = 24,
    this.iconSize = 16,
    this.iconBubbleSize = 20,
    this.metadataLayout = CardMetadataLayout.grid,
    this.images = const <CardDetailImage>[],
    this.metadata = const <CardDetailMetadataConfig>[],
    this.sections = const <CardDetailSectionConfig>[],
  })  : assert(schemaVersion > 0),
        assert(title.length > 0),
        assert(galleryHeight > 0),
        assert(maxContentWidth > 0),
        assert(sectionSpacing >= 0),
        assert(iconSize > 0),
        assert(iconBubbleSize > 0);

  // ==========================================================================
  // IDENTIFICATION
  // ==========================================================================

  /// Version du schéma utilisé par cette configuration.
  final int schemaVersion;

  // ==========================================================================
  // CONTENU PRINCIPAL
  // ==========================================================================

  /// Titre principal de la fiche.
  final String title;

  /// Titre de la barre d'application.
  final String appBarTitle;

  /// Sous-titre de la fiche.
  final String? subtitle;

  /// Catégorie du contenu.
  final String? category;

  /// Clé de l'icône de catégorie.
  ///
  /// L'icône réelle est résolue par [CardDetailIconRegistry].
  /// Ce modèle conserve uniquement une clé sérialisable.
  final String? categoryIconKey;

  /// Texte complémentaire affiché dans l'en-tête.
  final String? supportingText;

  /// Titre de la section de description.
  final String descriptionTitle;

  /// Clé de l'icône de la section de description.
  ///
  /// L'icône réelle est résolue par le registre d'icônes.
  final String? descriptionIconKey;

  /// Description principale du contenu.
  final String? description;

  // ==========================================================================
  // OPTIONS D'AFFICHAGE
  // ==========================================================================

  /// Affiche la barre d'application en mode autonome.
  final bool showAppBar;

  /// Affiche la galerie d'images.
  final bool showGallery;

  /// Affiche l'en-tête principal.
  final bool showHeader;

  /// Affiche les métadonnées.
  final bool showMetadata;

  /// Affiche le titre des métadonnées.
  final bool showMetadataTitle;

  /// Affiche la description principale.
  final bool showDescription;

  /// Affiche la zone des actions.
  final bool showActions;

  /// Affiche l'action de partage.
  final bool showShare;

  /// Affiche l'action des favoris.
  final bool showFavorite;

  /// Affiche l'action de retour.
  final bool showBack;

  /// Affiche les commandes de navigation de la galerie.
  final bool showGalleryNavigation;

  /// Affiche le compteur d'images.
  final bool showGalleryCounter;

  /// Affiche les légendes des images.
  final bool showGalleryCaption;

  /// Affiche les descriptions des images.
  final bool showGalleryDescription;

  /// Affiche les séparateurs entre les blocs.
  final bool showSectionDividers;

  // ==========================================================================
  // DIMENSIONS
  // ==========================================================================

  /// Hauteur de la galerie d'images.
  final double galleryHeight;

  /// Largeur maximale de la fiche.
  final double maxContentWidth;

  /// Espacement vertical entre les blocs.
  final double sectionSpacing;

  /// Taille des icônes.
  final double iconSize;

  /// Taille des bulles d'icônes.
  final double iconBubbleSize;

  // ==========================================================================
  // MÉTADONNÉES
  // ==========================================================================

  /// Disposition des métadonnées.
  final CardMetadataLayout metadataLayout;

  /// Images de la fiche.
  final List<CardDetailImage> images;

  /// Configuration des métadonnées.
  final List<CardDetailMetadataConfig> metadata;

  /// Configuration des sections complémentaires.
  final List<CardDetailSectionConfig> sections;

  // ==========================================================================
  // VALIDATION ET NORMALISATION
  // ==========================================================================

  /// Indique si le titre principal est exploitable.
  bool get hasTitle => title.trim().isNotEmpty;

  /// Indique si la configuration possède une description.
  bool get hasDescription =>
      description != null && description!.trim().isNotEmpty;

  /// Indique si la configuration possède des images exploitables.
  bool get hasImages => images.any((CardDetailImage image) => !image.isEmpty);

  /// Indique si des métadonnées sont déclarées.
  bool get hasMetadata => metadata.isNotEmpty;

  /// Indique si des sections sont déclarées.
  bool get hasSections => sections.isNotEmpty;

  /// Indique si la configuration utilise la version de schéma actuelle.
  bool get usesCurrentSchema => schemaVersion == currentSchemaVersion;

  /// Retourne les images utilisables par la galerie.
  List<CardDetailImage> get validImages => List<CardDetailImage>.unmodifiable(
        images.where((CardDetailImage image) => !image.isEmpty),
      );

  // ==========================================================================
  // CONVERSION DES MÉTADONNÉES
  // ==========================================================================

  /// Convertit les configurations de métadonnées en modèles d'affichage.
  ///
  /// Les couleurs, badges, libellés et clés d'icônes sont transmis au modèle
  /// [CardMetadata] par l'intermédiaire de [CardDetailMetadataConfig].
  List<CardMetadata> toMetadata() {
    return List<CardMetadata>.unmodifiable(
      metadata.map(
        (CardDetailMetadataConfig item) => item.toMetadata(),
      ),
    );
  }

  // ==========================================================================
  // CONVERSION DES SECTIONS
  // ==========================================================================

  /// Convertit les configurations en sections d'affichage.
  ///
  /// [contentBuilder] permet à l'application de construire le widget associé
  /// à une configuration de section.
  ///
  /// Le JSON ne peut pas contenir directement un widget Flutter.
  List<CardDetailSection> toSections({
    Widget? Function(CardDetailSectionConfig config)? contentBuilder,
  }) {
    return List<CardDetailSection>.unmodifiable(
      sections.map(
        (CardDetailSectionConfig section) {
          final Widget? content = contentBuilder?.call(section);

          return section.toSection(content: content);
        },
      ),
    );
  }

  // ==========================================================================
  // SÉRIALISATION JSON
  // ==========================================================================

  /// Convertit la configuration en une map sérialisable en JSON.
  ///
  /// Les valeurs absentes sont conservées sous forme de `null` pour fournir
  /// une structure prévisible au parseur et au validateur.
  ///
  /// La reconstruction de la configuration doit être effectuée par
  /// [CardDetailConfigParser], qui centralise la lecture et la validation.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'schemaVersion': schemaVersion,

      // Contenu principal.
      'title': title,
      'appBarTitle': appBarTitle,
      'subtitle': subtitle,
      'category': category,
      'categoryIconKey': categoryIconKey,
      'supportingText': supportingText,
      'descriptionTitle': descriptionTitle,
      'descriptionIconKey': descriptionIconKey,
      'description': description,

      // Options d'affichage.
      'showAppBar': showAppBar,
      'showGallery': showGallery,
      'showHeader': showHeader,
      'showMetadata': showMetadata,
      'showMetadataTitle': showMetadataTitle,
      'showDescription': showDescription,
      'showActions': showActions,
      'showShare': showShare,
      'showFavorite': showFavorite,
      'showBack': showBack,
      'showGalleryNavigation': showGalleryNavigation,
      'showGalleryCounter': showGalleryCounter,
      'showGalleryCaption': showGalleryCaption,
      'showGalleryDescription': showGalleryDescription,
      'showSectionDividers': showSectionDividers,

      // Dimensions.
      'galleryHeight': galleryHeight,
      'maxContentWidth': maxContentWidth,
      'sectionSpacing': sectionSpacing,
      'iconSize': iconSize,
      'iconBubbleSize': iconBubbleSize,

      // Disposition.
      'metadataLayout': metadataLayout.name,

      // Collections.
      'images': images
          .map(_imageToJson)
          .toList(growable: false),
      'metadata': metadata
          .map(
            (CardDetailMetadataConfig item) => item.toJson(),
          )
          .toList(growable: false),
      'sections': sections
          .map(
            (CardDetailSectionConfig section) => section.toJson(),
          )
          .toList(growable: false),
    };
  }

  /// Convertit une image en structure JSON.
  ///
  /// Le modèle d'image utilisé par cette configuration expose `source`
  /// et `caption`.
  Map<String, dynamic> _imageToJson(CardDetailImage image) {
    return <String, dynamic>{
      'source': image.source,
      'caption': image.caption,
    };
  }
}

