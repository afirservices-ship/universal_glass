import 'package:flutter/foundation.dart';

/// ============================================================================
/// ARTICLE ITEM
/// ============================================================================
///
/// Modèle générique représentant un article dans l'application.
///
/// Le modèle peut être utilisé pour :
/// - les actualités ;
/// - les tutoriels ;
/// - les conseils immobiliers ;
/// - les guides pratiques ;
/// - les contenus éditoriaux personnalisés.
///
/// Les champs optionnels permettent de réutiliser le modèle sans imposer
/// une structure identique à toutes les catégories d'articles.
///
/// Compatibilité JSON :
/// - image ou imageUrl pour une image unique ;
/// - images pour une liste d'images ;
/// - tags sous forme de liste de chaînes ;
/// - metadata pour les informations complémentaires.
/// ============================================================================
@immutable
class ArticleItem {
  const ArticleItem({
    required this.id,
    required this.title,
    this.subtitle,
    this.description,
    this.content,
    this.category = 'Général',
    this.type = 'article',
    this.imageUrl,
    this.images = const <String>[],
    this.author,
    this.publishedAt,
    this.updatedAt,
    this.tags = const <String>[],
    this.metadata = const <String, dynamic>{},
    this.routeName,
    this.isPublished = true,
    this.isFeatured = false,
    this.readingTimeMinutes,
  });

  /// Identifiant unique de l'article.
  final String id;

  /// Titre principal.
  final String title;

  /// Sous-titre facultatif.
  final String? subtitle;

  /// Description courte utilisée notamment dans les cartes.
  final String? description;

  /// Contenu détaillé de l'article.
  ///
  /// Le format du contenu est volontairement libre.
  /// Il pourra être adapté ultérieurement au format éditorial retenu.
  final String? content;

  /// Catégorie de l'article.
  ///
  /// Exemples : Actualités, Immobilier, Conseils, Tutoriels.
  final String category;

  /// Type de contenu.
  ///
  /// Exemples : article, tutorial, news, guide.
  final String type;

  /// Image principale facultative.
  ///
  /// Accepte notamment un chemin d'asset Flutter ou une URL.
  final String? imageUrl;

  /// Images complémentaires de l'article.
  ///
  /// La première image de cette liste est prioritaire pour l'affichage
  /// lorsque la liste n'est pas vide.
  final List<String> images;

  /// Auteur facultatif.
  final String? author;

  /// Date de publication.
  final DateTime? publishedAt;

  /// Date de dernière modification.
  final DateTime? updatedAt;

  /// Mots-clés associés à l'article.
  final List<String> tags;

  /// Informations complémentaires propres à chaque catégorie.
  ///
  /// Exemple :
  /// {
  ///   'location': 'Ouagadougou',
  ///   'propertyType': 'Villa',
  ///   'featuredLabel': 'À la une',
  /// }
  final Map<String, dynamic> metadata;

  /// Nom de route permettant d'ouvrir une page spécifique.
  ///
  /// Si ce champ est absent, la navigation pourra utiliser une page
  /// générique de détail d'article.
  final String? routeName;

  /// Indique si l'article est publié et visible.
  final bool isPublished;

  /// Indique si l'article doit être mis en avant.
  final bool isFeatured;

  /// Durée de lecture estimée, en minutes.
  final int? readingTimeMinutes;

  /// Image principale à utiliser dans les cartes et les détails.
  ///
  /// Priorité :
  /// 1. Première image de [images].
  /// 2. [imageUrl].
  /// 3. Aucune image.
  String? get primaryImage {
    for (final image in images) {
      final normalized = image.trim();

      if (normalized.isNotEmpty) {
        return normalized;
      }
    }

    final normalizedImageUrl = imageUrl?.trim();

    if (normalizedImageUrl != null && normalizedImageUrl.isNotEmpty) {
      return normalizedImageUrl;
    }

    return null;
  }

  /// Indique si l'article possède au moins une image exploitable.
  bool get hasImages => primaryImage != null;

  /// Retourne une liste normalisée des images.
  ///
  /// Supprime les chaînes vides et les doublons en conservant l'ordre.
  List<String> get normalizedImages {
    final result = <String>[];
    final seen = <String>{};

    void addImage(String? value) {
      final normalized = value?.trim();

      if (normalized == null || normalized.isEmpty) {
        return;
      }

      if (seen.add(normalized)) {
        result.add(normalized);
      }
    }

    for (final image in images) {
      addImage(image);
    }

    addImage(imageUrl);

    return List<String>.unmodifiable(result);
  }

  /// Construit un article à partir d'un objet JSON.
  factory ArticleItem.fromJson(Map<String, dynamic> json) {
    final rawImages = json['images'];

    final images = <String>[];

    if (rawImages is List) {
      for (final value in rawImages) {
        if (value == null) {
          continue;
        }

        final image = value.toString().trim();

        if (image.isNotEmpty) {
          images.add(image);
        }
      }
    } else if (rawImages is String && rawImages.trim().isNotEmpty) {
      images.add(rawImages.trim());
    }

    final imageUrl = _readOptionalString(
      json['imageUrl'] ?? json['image'],
    );

    final rawTags = json['tags'];
    final tags = <String>[];

    if (rawTags is List) {
      for (final value in rawTags) {
        if (value == null) {
          continue;
        }

        final tag = value.toString().trim();

        if (tag.isNotEmpty) {
          tags.add(tag);
        }
      }
    } else if (rawTags is String && rawTags.trim().isNotEmpty) {
      tags.addAll(
        rawTags
            .split(',')
            .map((tag) => tag.trim())
            .where((tag) => tag.isNotEmpty),
      );
    }

    final rawMetadata = json['metadata'];
    final metadata = <String, dynamic>{};

    if (rawMetadata is Map) {
      for (final entry in rawMetadata.entries) {
        if (entry.key is String) {
          metadata[entry.key as String] = entry.value;
        }
      }
    }

    return ArticleItem(
      id: _readString(json['id'] ?? json['slug']),
      title: _readString(json['title']),
      subtitle: _readOptionalString(json['subtitle']),
      description: _readOptionalString(json['description']),
      content: _readOptionalString(json['content']),
      category: _readString(
        json['category'],
        fallback: 'Général',
      ),
      type: _readString(
        json['type'],
        fallback: 'article',
      ),
      imageUrl: imageUrl,
      images: List<String>.unmodifiable(images),
      author: _readOptionalString(json['author']),
      publishedAt: _readDateTime(
        json['publishedAt'] ?? json['published_at'],
      ),
      updatedAt: _readDateTime(
        json['updatedAt'] ?? json['updated_at'],
      ),
      tags: List<String>.unmodifiable(tags),
      metadata: Map<String, dynamic>.unmodifiable(metadata),
      routeName: _readOptionalString(json['routeName'] ?? json['route_name']),
      isPublished: _readBool(
        json['isPublished'] ?? json['is_published'],
        fallback: true,
      ),
      isFeatured: _readBool(
        json['isFeatured'] ?? json['is_featured'],
        fallback: false,
      ),
      readingTimeMinutes: _readOptionalInt(
        json['readingTimeMinutes'] ?? json['reading_time_minutes'],
      ),
    );
  }

  /// Convertit l'article en objet JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'description': description,
      'content': content,
      'category': category,
      'type': type,
      'imageUrl': imageUrl,
      'images': images,
      'author': author,
      'publishedAt': publishedAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'tags': tags,
      'metadata': metadata,
      'routeName': routeName,
      'isPublished': isPublished,
      'isFeatured': isFeatured,
      'readingTimeMinutes': readingTimeMinutes,
    };
  }

  /// Crée une copie de l'article avec les modifications demandées.
  ArticleItem copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? description,
    String? content,
    String? category,
    String? type,
    String? imageUrl,
    List<String>? images,
    String? author,
    DateTime? publishedAt,
    DateTime? updatedAt,
    List<String>? tags,
    Map<String, dynamic>? metadata,
    String? routeName,
    bool? isPublished,
    bool? isFeatured,
    int? readingTimeMinutes,
  }) {
    return ArticleItem(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      description: description ?? this.description,
      content: content ?? this.content,
      category: category ?? this.category,
      type: type ?? this.type,
      imageUrl: imageUrl ?? this.imageUrl,
      images: images ?? this.images,
      author: author ?? this.author,
      publishedAt: publishedAt ?? this.publishedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      tags: tags ?? this.tags,
      metadata: metadata ?? this.metadata,
      routeName: routeName ?? this.routeName,
      isPublished: isPublished ?? this.isPublished,
      isFeatured: isFeatured ?? this.isFeatured,
      readingTimeMinutes: readingTimeMinutes ?? this.readingTimeMinutes,
    );
  }

  static String _readString(
    dynamic value, {
    String fallback = '',
  }) {
    if (value == null) {
      return fallback;
    }

    final result = value.toString().trim();

    return result.isEmpty ? fallback : result;
  }

  static String? _readOptionalString(dynamic value) {
    if (value == null) {
      return null;
    }

    final result = value.toString().trim();

    return result.isEmpty ? null : result;
  }

  static DateTime? _readDateTime(dynamic value) {
    if (value == null) {
      return null;
    }

    if (value is DateTime) {
      return value;
    }

    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }

    if (value is String && value.trim().isNotEmpty) {
      return DateTime.tryParse(value.trim());
    }

    return null;
  }

  static int? _readOptionalInt(dynamic value) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    if (value is String) {
      return int.tryParse(value.trim());
    }

    return null;
  }

  static bool _readBool(
    dynamic value, {
    required bool fallback,
  }) {
    if (value is bool) {
      return value;
    }

    if (value is num) {
      return value != 0;
    }

    if (value is String) {
      switch (value.trim().toLowerCase()) {
        case 'true':
        case '1':
        case 'yes':
        case 'oui':
          return true;

        case 'false':
        case '0':
        case 'no':
        case 'non':
          return false;
      }
    }

    return fallback;
  }
}