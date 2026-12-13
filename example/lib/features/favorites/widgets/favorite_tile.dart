
import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/features/favorites/models/favorite_item.dart';

// =============================================================================
// FAVORITE TILE
// =============================================================================

/// Carte compacte représentant un favori.
///
/// Responsabilités :
/// - présenter les informations principales du favori ;
/// - afficher son image, son titre et son sous-titre ;
/// - afficher sa catégorie ;
/// - proposer les actions d'ouverture et de suppression ;
/// - déléguer les interactions à FavoritesPage.
///
/// GenericCard gère le rendu visuel et les interactions.
/// Les métadonnées restent dans FavoriteItem, sans être affichées sur la carte.
///
/// Ce widget ne gère ni la navigation ni la persistance des favoris.
class FavoriteTile extends StatelessWidget {
  const FavoriteTile({
    super.key,
    required this.item,
    required this.onTap,
    required this.onRemove,
  });

  // ===========================================================================
  // PARAMETERS
  // ===========================================================================

  /// Données du favori à afficher.
  final FavoriteItem item;

  /// Action appelée lors de l'ouverture du favori.
  final VoidCallback onTap;

  /// Action appelée lors de la suppression du favori.
  final VoidCallback onRemove;

  // ===========================================================================
  // VISUAL EFFECTS
  // ===========================================================================

  /// Construit les effets visuels de la carte.
  ///
  /// Le preset minimal conserve une présentation légère.
  /// Les effets de survol et d'ombre sont personnalisés pour les favoris.
  CardEffects _buildCardEffects() {
    return CardEffectsPreset.minimal.copyWith(
      hover: const CardHoverEffect(
        enabled: true,
        scale: 1.015,
        translateY: -2,
        tilt: 0.003,
        elevation: 5,
      ),
      shadow: const CardShadowEffect(
        enabled: true,
        blurRadius: 12,
        spreadRadius: 0,
        offset: Offset(0, 4),
        elevation: 3,
      ),
    );
  }

  // ===========================================================================
  // FLOATING ACTIONS
  // ===========================================================================

  /// Construit les actions flottantes de la carte.
  ///
  /// - Cœur : retirer le favori.
  /// - Ouverture : consulter l'élément.
  List<CardBubbleAction> _buildBubbleActions() {
    return <CardBubbleAction>[
      CardBubbleAction(
        icon: Icons.favorite_rounded,
        tooltip: 'Retirer des favoris',
        semanticLabel: 'Retirer ${item.title} des favoris',
        onPressed: onRemove,
      ),
      CardBubbleAction(
        icon: Icons.open_in_new_rounded,
        tooltip: 'Ouvrir',
        semanticLabel: 'Ouvrir ${item.title}',
        onPressed: onTap,
      ),
    ];
  }

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    final String? imageUrl = item.imageUrl?.trim();
    final String? subtitle = item.subtitle?.trim();

    return GenericCard(
      imageUrl: imageUrl == null || imageUrl.isEmpty ? null : imageUrl,
      title: item.title,
      subtitle: subtitle == null || subtitle.isEmpty ? null : subtitle,
      category: _resolveCategory(item.type),
      effects: _buildCardEffects(),
      showMetadata: false,
      metadata: const <CardMetadata>[],
      bubbleActions: _buildBubbleActions(),
      onTap: onTap,
    );
  }

  // ===========================================================================
  // CATEGORY
  // ===========================================================================

  /// Convertit le type technique du favori en catégorie lisible.
  String _resolveCategory(String type) {
    switch (type.toLowerCase()) {
      case 'property':
      case 'villa':
        return 'Immobilier';

      case 'land':
        return 'Terrain';

      case 'customer':
        return 'Client';

      case 'reservation':
        return 'Réservation';

      case 'document':
        return 'Document';

      case 'discover':
        return 'Découverte';

      default:
        return 'Favori';
    }
  }
}

