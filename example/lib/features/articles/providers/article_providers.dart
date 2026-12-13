import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/article_item.dart';
import '../services/article_service.dart';

/// ============================================================================
/// ARTICLE PROVIDERS
/// ============================================================================
///
/// Centralise les providers Riverpod de la fonctionnalité Articles.
///
/// Le service est injectable afin de faciliter les tests et de permettre
/// ultérieurement le remplacement du chargement local par une API.
///
/// Utilisation dans un ConsumerWidget :
///
/// final articlesAsync = ref.watch(articlesProvider);
///
/// Utilisation pour actualiser les données :
///
/// ref.invalidate(articlesProvider);
/// ============================================================================
final articleServiceProvider = Provider<ArticleService>((ref) {
  return ArticleService();
});

/// Charge l'ensemble des articles depuis la source configurée.
///
/// Ce provider conserve le résultat de son chargement conformément
/// au fonctionnement de FutureProvider.
///
/// Pour relancer le chargement :
///
/// ref.invalidate(articlesProvider);
final articlesProvider = FutureProvider<List<ArticleItem>>((ref) async {
  final service = ref.watch(articleServiceProvider);

  return service.loadLocal();
});

/// Fournit uniquement les articles publiés.
///
/// Ce provider dépend de [articlesProvider] et réutilise donc son résultat.
/// Les articles non publiés restent accessibles dans [articlesProvider]
/// pour les futurs besoins d'administration.
final publishedArticlesProvider =
    Provider<AsyncValue<List<ArticleItem>>>((ref) {
  final articlesAsync = ref.watch(articlesProvider);

  return articlesAsync.whenData(
    (articles) => List<ArticleItem>.unmodifiable(
      articles.where((article) => article.isPublished),
    ),
  );
});

/// Fournit les catégories distinctes des articles publiés.
///
/// La catégorie "Général" est utilisée lorsque le modèle ne possède pas
/// de catégorie explicite.
///
/// L'état asynchrone est conservé afin que l'interface puisse gérer
/// le chargement et les erreurs de la même manière que pour les articles.
final articleCategoriesProvider =
    Provider<AsyncValue<List<String>>>((ref) {
  final articlesAsync = ref.watch(publishedArticlesProvider);

  return articlesAsync.whenData((articles) {
    final categories = articles
        .map((article) => article.category.trim())
        .where((category) => category.isNotEmpty)
        .toSet()
        .toList();

    categories.sort(
      (a, b) => a.toLowerCase().compareTo(b.toLowerCase()),
    );

    return List<String>.unmodifiable(categories);
  });
});

/// Fournit les articles publiés mis en avant.
final featuredArticlesProvider =
    Provider<AsyncValue<List<ArticleItem>>>((ref) {
  final articlesAsync = ref.watch(publishedArticlesProvider);

  return articlesAsync.whenData(
    (articles) => List<ArticleItem>.unmodifiable(
      articles.where((article) => article.isFeatured),
    ),
  );
});