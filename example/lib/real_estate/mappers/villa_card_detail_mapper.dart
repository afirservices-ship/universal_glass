import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/models/villa_spec_model.dart';

/// ============================================================================
/// VILLA CARD DETAIL MAPPER
/// ============================================================================
///
/// Transforme les données du catalogue des villas en CardDetailConfig.
///
/// Responsabilités :
/// - retrouver un type de villa par son code ;
/// - construire les métadonnées de la fiche ;
/// - transformer toutes les images en galerie ;
/// - construire les sections de composition et de finitions ;
/// - intégrer les zones et les conditions de paiement.
///
/// Les images peuvent être déclarées dans le JSON avec :
///
/// "images": [
///   "asset:assets/villas/f4_standard.png",
///   "asset:assets/villas/f4_standard_salon.png",
///   "asset:assets/villas/f4_standard_chambre.png"
/// ]
///
/// L'ancien format "image" reste pris en charge par VillaType.
/// ============================================================================

class VillaCardDetailMapper {
VillaCardDetailMapper._();

// ==========================================================================
// CONFIGURATION PRINCIPALE
// ==========================================================================

/// Convertit un type de villa en configuration de fiche détaillée.
///
/// `galleryImages` permet d'ajouter des images supplémentaires provenant
/// d'une autre source. Elles sont ajoutées après les images du catalogue.
static CardDetailConfig toConfig({
required VillaSpecModel catalog,
required VillaType villa,
List<CardDetailImage> galleryImages = const <CardDetailImage>[],
}) {
final List<CardDetailImage> images = _buildImages(
villa: villa,
galleryImages: galleryImages,
);


final List<CardDetailMetadataConfig> metadata = _buildMetadata(villa);

final List<CardDetailSectionConfig> sections = _buildSections(
  catalog: catalog,
  villa: villa,
);

return CardDetailConfig(
  title: villa.label,
  appBarTitle: villa.label,
  subtitle: villa.category,
  category: villa.category,
  categoryIconKey: 'home',
  supportingText: villa.isSocial
      ? 'Type de villa à vocation sociale'
      : 'Type de villa résidentielle',
  showAppBar: true,
  showGallery: images.isNotEmpty,
  showHeader: true,
  showMetadata: metadata.isNotEmpty,
  showMetadataTitle: metadata.isNotEmpty,
  showDescription: false,
  showActions: true,
  showShare: true,
  showFavorite: true,
  showBack: true,
  showGalleryNavigation: images.length > 1,
  showGalleryCounter: images.length > 1,
  showGalleryCaption: true,
  showGalleryDescription: false,
  showSectionDividers: true,
  galleryHeight: 360,
  maxContentWidth: 1100,
  sectionSpacing: 24,
  iconSize: 16,
  iconBubbleSize: 20,
  metadataLayout: CardMetadataLayout.grid,
  images: images,
  metadata: metadata,
  sections: sections,
);


}

// ==========================================================================
// RECHERCHE D'UNE VILLA
// ==========================================================================

/// Recherche une villa par son code.
///
/// La comparaison ne tient pas compte de la casse ni des espaces
/// superflus.
static VillaType? findVillaByCode({
required VillaSpecModel catalog,
required String code,
}) {
final String normalizedCode = code.trim().toLowerCase();


if (normalizedCode.isEmpty) return null;

for (final VillaType villa in catalog.types) {
  if (villa.code.trim().toLowerCase() == normalizedCode) {
    return villa;
  }
}

return null;


}

// ==========================================================================
// IMAGES
// ==========================================================================

/// Construit la galerie à partir de toutes les images du modèle.
///
/// `VillaType.images` contient les images normalisées. Si le catalogue
/// utilise encore l'ancien champ `image`, le modèle le reprend également.
static List<CardDetailImage> _buildImages({
required VillaType villa,
required List<CardDetailImage> galleryImages,
}) {
final List<CardDetailImage> result = <CardDetailImage>[];


final List<String> sourceImages = villa.images.isNotEmpty
    ? villa.images
    : <String>[
        if (villa.primaryImage != null) villa.primaryImage!,
      ];

final Set<String> seenSources = <String>{};

for (int index = 0; index < sourceImages.length; index++) {
  final String originalSource = sourceImages[index].trim();

  if (originalSource.isEmpty) continue;

  final String source = _normalizeImageSource(originalSource);

  // Évite d'ajouter deux fois le même chemin d'image.
  if (source.isEmpty || !seenSources.add(source)) continue;

  final String caption = _captionFor(
    villa: villa,
    index: index,
    total: sourceImages.length,
  );

  result.add(
    CardDetailImage(
      source: source,
      caption: caption,
      semanticLabel: '$caption — ${villa.label}',
      fit: BoxFit.cover,
    ),
  );
}

// Ajoute les images supplémentaires transmises par l'appelant.
for (final CardDetailImage image in galleryImages) {
  final String source = _normalizeImageSource(image.source.trim());

  if (source.isEmpty || !seenSources.add(source)) continue;

  result.add(
    CardDetailImage(
      source: source,
      caption: image.caption,
      description: image.description,
      semanticLabel: image.semanticLabel,
      fit: image.fit,
    ),
  );
}

return List<CardDetailImage>.unmodifiable(result);


}

/// Retire le préfixe `asset:` attendu dans le catalogue JSON.
///
/// Exemples :
/// `asset:assets/villas/f4_standard.png`
/// devient :
/// `assets/villas/f4_standard.png`
///
/// Les URL restent inchangées.
static String _normalizeImageSource(String source) {
final String value = source.trim();


if (value.startsWith('asset:')) {
  return value.substring('asset:'.length).trim();
}

if (value.startsWith('url:')) {
  return value.substring('url:'.length).trim();
}

return value;


}

/// Génère une légende adaptée à la position de l'image.
static String _captionFor({
required VillaType villa,
required int index,
required int total,
}) {
if (total <= 1) {
return villa.label;
}


if (index == 0) {
  return '${villa.label} — Vue principale';
}

return '${villa.label} — Vue ${index + 1}';


}

// ==========================================================================
// MÉTADONNÉES
// ==========================================================================

static List<CardDetailMetadataConfig> _buildMetadata(VillaType villa) {
final List<CardDetailMetadataConfig> result = <CardDetailMetadataConfig>[
CardDetailMetadataConfig(
label: 'Prix',
value: villa.prix.display,
iconKey: 'payments',
isHighlighted: true,
),
];


final String terrain = villa.terrain.trim();

if (terrain.isNotEmpty) {
  result.add(
    CardDetailMetadataConfig(
      label: 'Terrain',
      value: terrain,
      iconKey: 'landscape',
    ),
  );
}

final String bati = villa.bati.trim();

if (bati.isNotEmpty) {
  result.add(
    CardDetailMetadataConfig(
      label: 'Surface bâtie',
      value: bati,
      iconKey: 'home',
    ),
  );
}

if (villa.category.trim().isNotEmpty) {
  result.add(
    CardDetailMetadataConfig(
      label: 'Catégorie',
      value: villa.category,
      iconKey: 'category',
    ),
  );
}

if (villa.code.trim().isNotEmpty) {
  result.add(
    CardDetailMetadataConfig(
      label: 'Référence',
      value: villa.code,
      iconKey: 'tag',
    ),
  );
}

return List<CardDetailMetadataConfig>.unmodifiable(result);


}

// ==========================================================================
// SECTIONS
// ==========================================================================

static List<CardDetailSectionConfig> _buildSections({
required VillaSpecModel catalog,
required VillaType villa,
}) {
final List<CardDetailSectionConfig> sections = <CardDetailSectionConfig>[];


// ------------------------------------------------------------------------
// COMPOSITION
// ------------------------------------------------------------------------

final List<String> compositionItems = villa.composition
    .map((SpecItem item) => item.label.trim())
    .where((String label) => label.isNotEmpty)
    .toList(growable: false);

if (compositionItems.isNotEmpty) {
  sections.add(
    CardDetailSectionConfig(
      title: 'Composition de la villa',
      description: 'Principaux espaces du logement',
      iconKey: 'home',
      contentType: 'bulletList',
      bulletIconKey: '',
      bulletIconSize: 18,
      contentConfig: <String, dynamic>{
        'items': compositionItems,
      },
    ),
  );
}

// ------------------------------------------------------------------------
// FINITIONS
// ------------------------------------------------------------------------

final List<String> finitionItems = villa.finition
    .map((SpecItem item) => item.label.trim())
    .where((String label) => label.isNotEmpty)
    .toList(growable: false);

if (finitionItems.isNotEmpty) {
  sections.add(
    CardDetailSectionConfig(
      title: 'Finitions',
      description: 'Caractéristiques et équipements',
      iconKey: 'format_paint',
      contentType: 'bulletList',
      bulletIconKey: '',
      bulletIconSize: 18,
      contentConfig: <String, dynamic>{
        'items': finitionItems,
      },
    ),
  );
}

// ------------------------------------------------------------------------
// ZONES
// ------------------------------------------------------------------------

final List<String> zoneItems = catalog.zones
    .map((String zone) => zone.trim())
    .where((String zone) => zone.isNotEmpty)
    .toList(growable: false);

if (zoneItems.isNotEmpty) {
  sections.add(
    CardDetailSectionConfig(
      title: 'Zones disponibles',
      description: 'Zones proposées dans le catalogue',
      iconKey: 'location_on',
      contentType: 'bulletList',
      bulletIconKey: '',
      bulletIconSize: 18,
      contentConfig: <String, dynamic>{
        'items': zoneItems,
      },
    ),
  );
}

// ------------------------------------------------------------------------
// CONDITIONS DE PAIEMENT
// ------------------------------------------------------------------------

final List<String> conditionItems = catalog.conditions
    .where((PayCondition condition) => condition.checked)
    .map((PayCondition condition) => condition.label.trim())
    .where((String label) => label.isNotEmpty)
    .toList(growable: false);

if (conditionItems.isNotEmpty) {
  sections.add(
    CardDetailSectionConfig(
      title: 'Conditions de paiement',
      description: 'Modalités proposées dans le catalogue',
      iconKey: 'payments',
      contentType: 'bulletList',
      bulletIconKey: '',
      bulletIconSize: 18,
      contentConfig: <String, dynamic>{
        'items': conditionItems,
      },
    ),
  );
}

return List<CardDetailSectionConfig>.unmodifiable(sections);


}
}
