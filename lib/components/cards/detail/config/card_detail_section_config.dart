
import 'package:flutter/material.dart';
import 'package:universal_glass/components/cards/detail/models/card_detail_section.dart';

import 'card_detail_icon_registry.dart';

/// ============================================================================
/// CARD DETAIL SECTION CONFIG
/// ============================================================================
///
/// Configuration sérialisable d'une section de fiche détaillée.
///
/// Cette classe ne stocke aucun Widget dans sa configuration.
///
/// Le contenu est décrit par :
/// - [contentType] : type de contenu à afficher ;
/// - [contentConfig] : données associées à ce type ;
/// - [bulletIconKey] : clé de l'icône des éléments d'une liste à puces ;
/// - [bulletIconSize] : taille de l'icône des éléments d'une liste à puces.
///
/// Un [CardDetailSectionContentResolver] peut transformer cette configuration
/// en Widget lors de la conversion vers [CardDetailSection].
///
/// Exemple :
///
/// ```dart
/// CardDetailSectionConfig(
///   title: 'Composition de la villa',
///   iconKey: 'home',
///   contentType: 'bulletList',
///   bulletIconKey: 'check_circle',
///   bulletIconSize: 18,
///   contentConfig: {
///     'items': [
///       'Quatre chambres',
///       'Un grand salon',
///       'Une cuisine',
///     ],
///   },
/// );
/// ```
@immutable
class CardDetailSectionConfig {
  CardDetailSectionConfig({
    required this.title,
    this.description,
    this.iconKey,
    this.initiallyExpanded = true,
    this.contentType,
    this.bulletIconKey = 'check',
    this.bulletIconSize = 15,
    Map<String, dynamic> contentConfig = const <String, dynamic>{},
  })  : assert(bulletIconSize > 0),
        contentConfig = Map<String, dynamic>.unmodifiable(
          Map<String, dynamic>.from(contentConfig),
        );

  // ==========================================================================
  // JSON
  // ==========================================================================

  /// Construit une configuration à partir d'un objet JSON.
  factory CardDetailSectionConfig.fromJson(
    Map<String, dynamic> json,
  ) {
    return CardDetailSectionConfig(
      title: _readString(json['title']),
      description: _readNullableString(json['description']),
      iconKey: _readNullableString(
        json['icon'] ?? json['iconKey'],
      ),
      initiallyExpanded: _readBool(
        json['initiallyExpanded'],
        fallback: true,
      ),
      contentType: _readNullableString(json['contentType']),
      bulletIconKey:
          _readNullableString(json['bulletIconKey']) ?? 'check',
      bulletIconSize: _readDouble(
        json['bulletIconSize'],
        fallback: 15,
      ),
      contentConfig: _readStringMap(json['contentConfig']),
    );
  }

  // ==========================================================================
  // PROPRIÉTÉS
  // ==========================================================================

  /// Titre de la section.
  final String title;

  /// Description facultative.
  final String? description;

  /// Clé de l'icône du titre de section dans [CardDetailIconRegistry].
  final String? iconKey;

  /// Indique si la section est développée initialement.
  final bool initiallyExpanded;

  /// Type de contenu à résoudre.
  ///
  /// Exemples :
  /// - `text`
  /// - `bulletList`
  /// - `metadata_list`
  /// - `property_features`
  /// - `contact_information`
  final String? contentType;

  /// Clé de l'icône affichée devant chaque élément d'une liste à puces.
  ///
  /// Cette clé est indépendante de [iconKey].
  ///
  /// L'icône est résolue par [CardDetailIconRegistry].
  /// Si la clé est inconnue, le résolveur du contenu peut utiliser
  /// une icône de remplacement.
  final String bulletIconKey;

  /// Taille de l'icône affichée devant chaque élément d'une liste à puces.
  ///
  /// La valeur est exprimée en pixels logiques.
  final double bulletIconSize;

  /// Données nécessaires à la construction du contenu.
  ///
  /// La map est non modifiable. Les collections imbriquées ne sont pas
  /// automatiquement rendues immuables.
  final Map<String, dynamic> contentConfig;

  // ==========================================================================
  // NORMALISATION
  // ==========================================================================

  /// Titre nettoyé.
  String get normalizedTitle => title.trim();

  /// Type de contenu normalisé.
  String? get normalizedContentType {
    final String? value = contentType;

    if (value == null || value.trim().isEmpty) {
      return null;
    }

    return value.trim().toLowerCase();
  }

  /// Clé d'icône du titre de section normalisée.
  String? get normalizedIconKey {
    final String? value = iconKey;

    if (value == null || value.trim().isEmpty) {
      return null;
    }

    return CardDetailIconRegistry.normalizeKey(value);
  }

  /// Clé d'icône de liste normalisée.
  String get normalizedBulletIconKey {
    return CardDetailIconRegistry.normalizeKey(bulletIconKey);
  }

  /// Indique si le titre est valide.
  bool get hasValidTitle => normalizedTitle.isNotEmpty;

  /// Indique si une description existe.
  bool get hasDescription => description?.trim().isNotEmpty ?? false;

  /// Indique si un type de contenu est configuré.
  bool get hasContentType => normalizedContentType != null;

  /// Indique si la configuration contient des données.
  bool get hasContentConfig => contentConfig.isNotEmpty;

  // ==========================================================================
  // ICÔNES
  // ==========================================================================

  /// Résout l'icône du titre de section.
  IconData? get resolvedIcon {
    return CardDetailIconRegistry.instance.resolve(iconKey);
  }

  /// Vérifie si l'icône du titre est enregistrée.
  bool get hasRegisteredIcon {
    return CardDetailIconRegistry.instance.contains(iconKey);
  }

  /// Résout l'icône du titre avec une icône de remplacement.
  IconData resolveIconOr(IconData fallback) {
    return CardDetailIconRegistry.instance.resolveOrDefault(
      iconKey,
      fallback: fallback,
    );
  }

  /// Résout l'icône des éléments de liste.
  IconData resolveBulletIconOr(IconData fallback) {
    return CardDetailIconRegistry.instance.resolveOrDefault(
      normalizedBulletIconKey,
      fallback: fallback,
    );
  }

  /// Vérifie si l'icône des éléments de liste est enregistrée.
  bool get hasRegisteredBulletIcon {
    return CardDetailIconRegistry.instance.contains(
      normalizedBulletIconKey,
    );
  }

  // ==========================================================================
  // CONVERSION VERS LE MODÈLE DE RENDU
  // ==========================================================================

  /// Convertit la configuration en [CardDetailSection].
  ///
  /// Si [content] est fourni, il est utilisé directement.
  ///
  /// Sinon, si [contentResolver] est fourni, celui-ci construit le Widget
  /// à partir de la configuration.
  ///
  /// Si aucun des deux n'est fourni, le contenu reste absent.
  CardDetailSection toSection({
    Widget? content,
    CardDetailSectionContentResolver? contentResolver,
  }) {
    final Widget? resolvedContent =
        content ?? contentResolver?.call(this);

    return CardDetailSection(
      title: normalizedTitle,
      description: description,
      icon: resolvedIcon,
      content: resolvedContent,
      initiallyExpanded: initiallyExpanded,
    );
  }

  // ==========================================================================
  // SÉRIALISATION
  // ==========================================================================

  /// Convertit la configuration en objet JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'title': title,
      if (description != null) 'description': description,
      if (iconKey != null) 'icon': iconKey,
      'initiallyExpanded': initiallyExpanded,
      if (contentType != null) 'contentType': contentType,
      'bulletIconKey': bulletIconKey,
      'bulletIconSize': bulletIconSize,
      if (contentConfig.isNotEmpty)
        'contentConfig': _copyJsonMap(contentConfig),
    };
  }

  // ==========================================================================
  // LECTURE JSON
  // ==========================================================================

  static String _readString(dynamic value) {
    if (value == null) return '';

    if (value is String) {
      return value;
    }

    return value.toString();
  }

  static String? _readNullableString(dynamic value) {
    if (value == null) return null;

    if (value is String) {
      return value;
    }

    return value.toString();
  }

  static bool _readBool(
    dynamic value, {
    required bool fallback,
  }) {
    if (value is bool) {
      return value;
    }

    if (value is num) {
      if (value == 1) return true;
      if (value == 0) return false;
    }

    if (value is String) {
      switch (value.trim().toLowerCase()) {
        case 'true':
        case '1':
          return true;
        case 'false':
        case '0':
          return false;
      }
    }

    return fallback;
  }

  /// Lit une valeur numérique positive et finie.
  static double _readDouble(
    dynamic value, {
    required double fallback,
  }) {
    if (value is num) {
      final double result = value.toDouble();

      if (result.isFinite && result > 0) {
        return result;
      }
    }

    if (value is String) {
      final double? result = double.tryParse(value.trim());

      if (result != null && result.isFinite && result > 0) {
        return result;
      }
    }

    return fallback;
  }

  /// Convertit une map JSON en `Map<String, dynamic>`.
  static Map<String, dynamic> _readStringMap(dynamic value) {
    if (value is! Map) {
      return const <String, dynamic>{};
    }

    return value.map<String, dynamic>(
      (dynamic key, dynamic entryValue) => MapEntry<String, dynamic>(
        key.toString(),
        entryValue,
      ),
    );
  }

  /// Copie une map en parcourant récursivement ses valeurs.
  static Map<String, dynamic> _copyJsonMap(
    Map<String, dynamic> source,
  ) {
    return source.map<String, dynamic>(
      (String key, dynamic value) => MapEntry<String, dynamic>(
        key,
        _copyJsonValue(value),
      ),
    );
  }

  static dynamic _copyJsonValue(dynamic value) {
    if (value is Map) {
      return value.map<String, dynamic>(
        (dynamic key, dynamic nestedValue) => MapEntry<String, dynamic>(
          key.toString(),
          _copyJsonValue(nestedValue),
        ),
      );
    }

    if (value is List) {
      return value.map<dynamic>(_copyJsonValue).toList(growable: false);
    }

    return value;
  }
}

/// ============================================================================
/// CARD DETAIL SECTION CONTENT RESOLVER
/// ============================================================================

/// Transforme une configuration de section en Widget.
///
/// Le résolveur peut être fourni par GenericCardDetail ou par l'application.
typedef CardDetailSectionContentResolver = Widget? Function(
  CardDetailSectionConfig config,
);

