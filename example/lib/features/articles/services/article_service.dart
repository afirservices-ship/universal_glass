import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/article_item.dart';

/// ============================================================================
/// ARTICLE SERVICE
/// ============================================================================
///
/// Service de chargement des articles.
///
/// Responsabilités :
/// - lire le fichier JSON local ;
/// - convertir les données en ArticleItem ;
/// - accepter plusieurs formats de réponse JSON ;
/// - fournir un tri cohérent des articles.
///
/// Le service ne dépend ni de Flutter Riverpod ni des widgets de présentation.
///
/// Source locale par défaut : assets/json/articles.json
/// ============================================================================
class ArticleService {
  ArticleService({
    this.assetPath = defaultAssetPath,
  });

  /// Chemin du fichier JSON contenant les articles.
  final String assetPath;

  /// Chemin par défaut du catalogue.
  static const String defaultAssetPath = 'assets/json/articles.json';

  /// Charge les articles depuis les assets Flutter.
  Future<List<ArticleItem>> loadLocal() async {
    final jsonString = await rootBundle.loadString(assetPath);

    return loadFromJsonString(jsonString);
  }

  /// Convertit une chaîne JSON en liste d'articles.
  ///
  /// Formats acceptés :
  ///
  /// 1. Liste directe :
  /// [
  ///   {"id": "1", "title": "Premier article"}
  /// ]
  ///
  /// 2. Objet avec articles :
  /// {
  ///   "articles": [
  ///     {"id": "1", "title": "Premier article"}
  ///   ]
  /// }
  ///
  /// 3. Objet avec items :
  /// {
  ///   "items": [
  ///     {"id": "1", "title": "Premier article"}
  ///   ]
  /// }
  List<ArticleItem> loadFromJsonString(String jsonString) {
    final dynamic decoded;

    try {
      decoded = jsonDecode(jsonString);
    } on FormatException catch (error) {
      throw FormatException(
        'Le fichier "$assetPath" contient un JSON invalide : '
        '${error.message}',
      );
    }

    final List<dynamic> rawArticles;

    if (decoded is List) {
      rawArticles = decoded;
    } else if (decoded is Map) {
      final dynamic articlesValue =
          decoded['articles'] ?? decoded['items'];

      if (articlesValue is! List) {
        throw FormatException(
          'Le fichier "$assetPath" doit contenir une liste JSON '
          'ou une clé "articles" ou "items" contenant une liste.',
        );
      }

      rawArticles = articlesValue;
    } else {
      throw FormatException(
        'Le contenu de "$assetPath" doit être une liste '
        'ou un objet JSON.',
      );
    }

    final articles = <ArticleItem>[];

    for (var index = 0; index < rawArticles.length; index++) {
      final dynamic entry = rawArticles[index];

      if (entry is! Map) {
        throw FormatException(
          'Article invalide à la position $index dans "$assetPath" : '
          'un objet JSON était attendu.',
        );
      }

      final json = <String, dynamic>{};

      for (final item in entry.entries) {
        if (item.key is String) {
          json[item.key as String] = item.value;
        }
      }

      final article = ArticleItem.fromJson(json);

      if (article.id.isEmpty) {
        throw FormatException(
          'L’article à la position $index dans "$assetPath" '
          'ne possède pas d’identifiant "id" ou "slug".',
        );
      }

      if (article.title.isEmpty) {
        throw FormatException(
          'L’article "${article.id}" dans "$assetPath" '
          'ne possède pas de titre.',
        );
      }

      articles.add(article);
    }

    return List<ArticleItem>.unmodifiable(_sortArticles(articles));
  }

  /// Trie les articles :
  /// - les articles mis en avant en premier ;
  /// - puis les dates de publication les plus récentes ;
  /// - les articles sans date sont placés après ceux qui en possèdent une.
  List<ArticleItem> _sortArticles(List<ArticleItem> articles) {
    final result = List<ArticleItem>.of(articles);

    result.sort((a, b) {
      if (a.isFeatured != b.isFeatured) {
        return a.isFeatured ? -1 : 1;
      }

      final dateA = a.publishedAt;
      final dateB = b.publishedAt;

      if (dateA == null && dateB == null) {
        return a.title.toLowerCase().compareTo(b.title.toLowerCase());
      }

      if (dateA == null) {
        return 1;
      }

      if (dateB == null) {
        return -1;
      }

      return dateB.compareTo(dateA);
    });

    return result;
  }
}