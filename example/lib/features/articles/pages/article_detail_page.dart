import 'package:flutter/material.dart';

import 'package:universal_glass_example/features/articles/models/article_item.dart';

// =============================================================================
// ARTICLE DETAIL PAGE
// =============================================================================

/// Page autonome de détail d'un article.
///
/// Responsabilités :
/// - afficher l'image principale ;
/// - afficher la catégorie et le titre ;
/// - présenter les informations de publication ;
/// - afficher la description et le contenu ;
/// - afficher les mots-clés.
class ArticleDetailPage extends StatelessWidget {
  const ArticleDetailPage({
    super.key,
    required this.article,
  });

  final ArticleItem article;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final List<String> images = article.normalizedImages;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail de l’article'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 900,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // =================================================================
                  // IMAGE
                  // =================================================================

                  if (images.isNotEmpty) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: _ArticleDetailImage(
                          source: images.first,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // =================================================================
                  // CATEGORY
                  // =================================================================

                  Text(
                    article.category,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // =================================================================
                  // TITLE
                  // =================================================================

                  Text(
                    article.title,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  // =================================================================
                  // SUBTITLE
                  // =================================================================

                  if (article.subtitle?.isNotEmpty == true) ...[
                    const SizedBox(height: 8),
                    Text(
                      article.subtitle!,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colors.onSurface.withValues(alpha: 0.72),
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // =================================================================
                  // METADATA
                  // =================================================================

                  ArticleDetailMetadata(
                    article: article,
                  ),

                  // =================================================================
                  // DESCRIPTION
                  // =================================================================

                  if (article.description?.isNotEmpty == true) ...[
                    const SizedBox(height: 24),
                    Text(
                      article.description!,
                      style: theme.textTheme.titleMedium?.copyWith(
                        height: 1.5,
                      ),
                    ),
                  ],

                  // =================================================================
                  // CONTENT
                  // =================================================================

                  if (article.content?.isNotEmpty == true) ...[
                    const SizedBox(height: 20),
                    Text(
                      article.content!,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        height: 1.7,
                      ),
                    ),
                  ],

                  // =================================================================
                  // TAGS
                  // =================================================================

                  if (article.tags.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    Text(
                      'Mots-clés',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: article.tags
                          .map(
                            (String tag) => Chip(
                              label: Text(tag),
                              visualDensity: VisualDensity.compact,
                            ),
                          )
                          .toList(growable: false),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// ARTICLE DETAIL IMAGE
// =============================================================================

/// Affiche une image locale ou distante.
///
/// Formats acceptés :
/// - asset:chemin/vers/image.png
/// - https://...
/// - chemin/vers/image.png
class _ArticleDetailImage extends StatelessWidget {
  const _ArticleDetailImage({
    required this.source,
  });

  final String source;

  @override
  Widget build(BuildContext context) {
    final Widget fallback = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 44,
        ),
      ),
    );

    if (source.startsWith('asset:')) {
      return Image.asset(
        source.substring('asset:'.length),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    }

    if (source.startsWith('http://') || source.startsWith('https://')) {
      return Image.network(
        source,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    }

    return Image.asset(
      source,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}

// =============================================================================
// ARTICLE DETAIL METADATA
// =============================================================================

/// Informations secondaires de l'article.
///
/// Affiche :
/// - l'auteur ;
/// - la date de publication ;
/// - le temps de lecture.
class ArticleDetailMetadata extends StatelessWidget {
  const ArticleDetailMetadata({
    super.key,
    required this.article,
  });

  final ArticleItem article;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final List<String> items = [];

    if (article.author?.isNotEmpty == true) {
      items.add('Par ${article.author}');
    }

    if (article.publishedAt != null) {
      final DateTime date = article.publishedAt!;

      final String day = date.day.toString().padLeft(2, '0');
      final String month = date.month.toString().padLeft(2, '0');

      items.add('$day/$month/${date.year}');
    }

    if (article.readingTimeMinutes != null &&
        article.readingTimeMinutes! > 0) {
      items.add(
        '${article.readingTimeMinutes} min de lecture',
      );
    }

    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: items
          .map(
            (String item) => Text(
              item,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(
                  alpha: 0.65,
                ),
              ),
            ),
          )
          .toList(growable: false),
    );
  }
}