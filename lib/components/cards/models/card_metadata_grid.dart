import 'package:flutter/material.dart';

import 'package:universal_glass/components/cards/models/card_metadata.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';

import 'card_metadata_tile.dart';

/// ============================================================================
/// CARD METADATA GRID
/// ============================================================================
///
/// Grille responsive des métadonnées d'une fiche.
///
/// Chaque élément est rendu dans sa propre [CardMetadataTile].
///
/// La largeur disponible détermine automatiquement le nombre de colonnes.
///
/// Fonctionnalités :
/// - cartes individuelles Universal Glass ;
/// - adaptation à la largeur disponible ;
/// - espacement horizontal et vertical configurable ;
/// - largeur minimale souhaitée pour chaque carte ;
/// - prise en compte du contexte responsive Universal Glass.
///
/// Exemple :
///
/// `dart
/// CardMetadataGrid(
///   metadata: villaMetadata,
///   spacing: 12.0,
///   runSpacing: 12.0,
///   minItemWidth: 150.0,
/// )
/// `
class CardMetadataGrid extends StatelessWidget {
  const CardMetadataGrid({
    super.key,
    required this.metadata,
    this.spacing = 10.0,
    this.runSpacing = 8.0,
    this.minItemWidth = 150.0,
  });

  /// Métadonnées à afficher.
  final List<CardMetadata> metadata;

  /// Espacement horizontal entre les cartes.
  final double spacing;

  /// Espacement vertical entre les rangées.
  final double runSpacing;

  /// Largeur minimale souhaitée pour une carte.
  final double minItemWidth;

  @override
  Widget build(BuildContext context) {
    if (metadata.isEmpty) {
      return const SizedBox.shrink();
    }

    final GlassLayoutContext glass = GlassLayoutScope.of(context);

    // Largeur de référence si les contraintes du parent sont infinies.
    final double availableWidth = glass.size(MediaQuery.sizeOf(context).width);

    final double effectiveSpacing = glass.spacing(spacing);
    final double effectiveRunSpacing = glass.spacing(runSpacing);
    final double effectiveMinWidth = glass.size(minItemWidth);

    return LayoutBuilder(
      builder: (context, constraints) {
        // Privilégie la largeur réellement disponible dans le parent.
        final double width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : availableWidth;

        // Sécurise la largeur pour éviter une division par zéro.
        final double safeWidth = width > 0.0 ? width : effectiveMinWidth;

        // Calcule le nombre de colonnes selon l'espace disponible.
        final int columns =
            ((safeWidth + effectiveSpacing) /
                    (effectiveMinWidth + effectiveSpacing))
                .floor()
                .clamp(1, metadata.length);

        // Calcule la largeur de chaque carte en tenant compte des espacements.
        final double itemWidth =
            (safeWidth - (columns - 1) * effectiveSpacing) / columns;

        return Wrap(
          spacing: effectiveSpacing,
          runSpacing: effectiveRunSpacing,
          children: [
            for (final CardMetadata item in metadata)
              SizedBox(
                width: itemWidth,
                child: CardMetadataTile(metadata: item),
              ),
          ],
        );
      },
    );
  }
}
