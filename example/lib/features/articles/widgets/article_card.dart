
import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

import '../models/article_item.dart';

/// ============================================================================
/// ARTICLE CARD
/// ============================================================================
///
/// Carte réutilisable pour présenter un article.
///
/// Responsabilités :
/// - afficher l'image principale si elle existe ;
/// - afficher un visuel de remplacement si aucune image n'est disponible ;
/// - afficher le titre, le sous-titre et la catégorie ;
/// - appliquer les effets visuels de Universal Glass ;
/// - transmettre l'action d'ouverture à la page parente.
///
/// La navigation et le chargement des données restent à l'extérieur.
/// ============================================================================
class ArticleCard extends StatelessWidget {
  const ArticleCard({
    super.key,
    required this.article,
    required this.onTap,
  });

  final ArticleItem article;

  /// Action déclenchée lors de l'ouverture de l'article.
  final VoidCallback onTap;

  // ==========================================================================
  // EFFETS VISUELS
  // ==========================================================================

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

  // ==========================================================================
  // ACTIONS
  // ==========================================================================

  List<CardBubbleAction> _buildBubbleActions() {
    return <CardBubbleAction>[
      CardBubbleAction(
        icon: Icons.open_in_new_rounded,
        tooltip: 'Lire l’article',
        semanticLabel: 'Lire l’article ${article.title}',
        onPressed: onTap,
      ),
    ];
  }

  // ==========================================================================
  // CONTENU
  // ==========================================================================

  String? _resolveSubtitle() {
    final subtitle = article.subtitle?.trim();

    if (subtitle != null && subtitle.isNotEmpty) {
      return subtitle;
    }

    final description = article.description?.trim();

    if (description != null && description.isNotEmpty) {
      return description;
    }

    return null;
  }

  /// Construit une carte de remplacement lorsqu'aucune image n'est disponible.
  ///
  /// Aucun appel à GenericCard n'est effectué dans ce cas, afin de respecter
  /// son assertion exigeant une image ou une URL.
  Widget _buildCardWithoutImage(BuildContext context) {
    final glass = GlassLayoutScope.maybeOf(context);
    final palette = glass?.palette;
    final theme = Theme.of(context);

    final backgroundColor =
        palette?.surface ?? theme.colorScheme.surface;

    final accentColor =
        palette?.accent ?? theme.colorScheme.primary;

    final titleColor =
        palette?.textPrimary ?? theme.colorScheme.onSurface;

    final subtitleColor =
        palette?.textSecondary ?? theme.colorScheme.onSurfaceVariant;

    final subtitle = _resolveSubtitle();

    return Semantics(
      label: 'Article : ${article.title}',
      button: true,
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Ink(
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: accentColor.withValues(alpha: 0.25),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.article_outlined,
                        color: accentColor,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          article.category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: accentColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    article.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: titleColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: subtitleColor,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const Spacer(),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      color: accentColor,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final String? image = article.primaryImage?.trim();

    // GenericCard exige une image ou une URL.
    // Une image absente ou une chaîne vide doit donc être traitée séparément.
    if (image == null || image.isEmpty) {
      return _buildCardWithoutImage(context);
    }

    final subtitle = _resolveSubtitle();

    return Semantics(
      label: 'Article : ${article.title}',
      button: true,
      child: GenericCard(
        imageUrl: image,
        title: article.title,
        subtitle: subtitle,
        category: article.category,
        effects: _buildCardEffects(),
        showMetadata: false,
        metadata: const <CardMetadata>[],
        bubbleActions: _buildBubbleActions(),
        onTap: onTap,
      ),
    );
  }
}

