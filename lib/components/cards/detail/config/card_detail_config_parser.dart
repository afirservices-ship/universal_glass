
import 'dart:convert';

import 'package:universal_glass/components/cards/detail/models/card_detail_image.dart';
import 'package:universal_glass/enums/glass_enums.dart';

import 'card_detail_config.dart';
import 'card_detail_config_validator.dart';
import 'card_detail_metadata_config.dart';
import 'card_detail_section_config.dart';

// ============================================================================
// CARD DETAIL CONFIG PARSER
// ============================================================================

/// Convertit une configuration JSON en [CardDetailConfig].
///
/// Sources possibles :
/// - fichier JSON local ;
/// - réponse d'une API ;
/// - configuration reçue d'un serveur ;
/// - données chargées depuis un système de gestion.
///
/// Ce parseur ne construit aucun Widget et n'effectue aucune requête réseau.
///
/// Deux modes sont disponibles :
///
/// - [parse] et [fromMap] : parsing tolérant ;
/// - [parseValidated] et [fromMapValidated] : validation stricte avant
///   conversion.
class CardDetailConfigParser {
  const CardDetailConfigParser._();

  // ==========================================================================
  // PARSING TOLÉRANT
  // ==========================================================================

  /// Analyse une chaîne JSON sans imposer la validation stricte du schéma.
  ///
  /// Lève [FormatException] si le JSON est invalide ou si sa racine n'est
  /// pas un objet JSON.
  static CardDetailConfig parse(String source) {
    return fromMap(_decodeObject(source));
  }

  /// Analyse une Map sans imposer la validation stricte du schéma.
  ///
  /// Les propriétés absentes ou incorrectes utilisent les valeurs par défaut.
  static CardDetailConfig fromMap(
    Map<String, dynamic> json,
  ) {
    return _buildConfig(json);
  }

  // ==========================================================================
  // PARSING VALIDÉ
  // ==========================================================================

  /// Analyse une chaîne JSON après validation du schéma.
  ///
  /// Lève [FormatException] lorsque le JSON est invalide ou que la
  /// configuration contient des erreurs bloquantes.
  static CardDetailConfig parseValidated(String source) {
    return fromMapValidated(_decodeObject(source));
  }

  /// Valide puis convertit une Map en configuration.
  ///
  /// Une configuration contenant des erreurs bloquantes n'est pas convertie.
  static CardDetailConfig fromMapValidated(
    Map<String, dynamic> json,
  ) {
    final CardDetailConfigValidationResult validation =
        CardDetailConfigValidator.validate(json);

    if (!validation.isValid) {
      throw FormatException(
        'Configuration de fiche détaillée invalide :\n'
        '${validation.errors.map((String error) => '- $error').join('\n')}',
      );
    }

    return _buildConfig(json);
  }

  // ==========================================================================
  // VALIDATION SANS CONVERSION
  // ==========================================================================

  /// Valide une chaîne JSON et retourne le résultat de validation.
  static CardDetailConfigValidationResult validate(String source) {
    return validateMap(_decodeObject(source));
  }

  /// Valide une Map sans construire de [CardDetailConfig].
  static CardDetailConfigValidationResult validateMap(
    Map<String, dynamic> json,
  ) {
    return CardDetailConfigValidator.validate(json);
  }

  // ==========================================================================
  // DÉCODAGE JSON
  // ==========================================================================

  static Map<String, dynamic> _decodeObject(String source) {
    final dynamic decoded = jsonDecode(source);

    if (decoded is! Map) {
      throw const FormatException(
        'La configuration de la fiche doit être un objet JSON.',
      );
    }

    return _toStringMap(decoded);
  }

  // ==========================================================================
  // CONSTRUCTION DE LA CONFIGURATION
  // ==========================================================================

  static CardDetailConfig _buildConfig(
    Map<String, dynamic> json,
  ) {
    final List<CardDetailImage> images = _parseImages(
      json['images'],
    );

    final List<CardDetailMetadataConfig> metadata = _parseMetadata(
      json['metadata'],
    );

    final List<CardDetailSectionConfig> sections = _parseSections(
      json['sections'],
    );

    return CardDetailConfig(
      // ----------------------------------------------------------------------
      // VERSION DU SCHÉMA
      // ----------------------------------------------------------------------
      schemaVersion: _readInt(
        json['schemaVersion'],
        fallback: CardDetailConfig.currentSchemaVersion,
        minimum: 1,
      ),

      // ----------------------------------------------------------------------
      // CONTENU PRINCIPAL
      // ----------------------------------------------------------------------
      title: _readString(
        json['title'],
        fallback: '',
      ),
      appBarTitle: _readString(
        json['appBarTitle'],
        fallback: 'Détails',
      ),
      subtitle: _readNullableString(json['subtitle']),
      category: _readNullableString(json['category']),
      categoryIconKey: _readNullableString(
        json['categoryIconKey'] ?? json['categoryIcon'],
      ),
      supportingText: _readNullableString(json['supportingText']),

      // ----------------------------------------------------------------------
      // DESCRIPTION
      // ----------------------------------------------------------------------
      descriptionTitle: _readString(
        json['descriptionTitle'],
        fallback: 'À propos',
      ),
      descriptionIconKey: _readNullableString(
        json['descriptionIconKey'] ?? json['descriptionIcon'],
      ) ??
          'info',
      description: _readNullableString(json['description']),

      // ----------------------------------------------------------------------
      // OPTIONS D'AFFICHAGE
      // ----------------------------------------------------------------------
      showAppBar: _readBool(
        json['showAppBar'],
        fallback: true,
      ),
      showGallery: _readBool(
        json['showGallery'],
        fallback: true,
      ),
      showHeader: _readBool(
        json['showHeader'],
        fallback: true,
      ),
      showMetadata: _readBool(
        json['showMetadata'],
        fallback: true,
      ),
      showMetadataTitle: _readBool(
        json['showMetadataTitle'],
        fallback: true,
      ),
      showDescription: _readBool(
        json['showDescription'],
        fallback: true,
      ),
      showActions: _readBool(
        json['showActions'],
        fallback: true,
      ),
      showShare: _readBool(
        json['showShare'],
        fallback: true,
      ),
      showFavorite: _readBool(
        json['showFavorite'],
        fallback: true,
      ),
      showBack: _readBool(
        json['showBack'],
        fallback: true,
      ),
      showGalleryNavigation: _readBool(
        json['showGalleryNavigation'],
        fallback: true,
      ),
      showGalleryCounter: _readBool(
        json['showGalleryCounter'],
        fallback: true,
      ),
      showGalleryCaption: _readBool(
        json['showGalleryCaption'],
        fallback: true,
      ),
      showGalleryDescription: _readBool(
        json['showGalleryDescription'],
        fallback: false,
      ),
      showSectionDividers: _readBool(
        json['showSectionDividers'],
        fallback: true,
      ),

      // ----------------------------------------------------------------------
      // DIMENSIONS
      // ----------------------------------------------------------------------
      galleryHeight: _readDouble(
        json['galleryHeight'],
        fallback: 360,
        minimum: 0,
        exclusiveMinimum: true,
      ),
      maxContentWidth: _readDouble(
        json['maxContentWidth'],
        fallback: 1100,
        minimum: 0,
        exclusiveMinimum: true,
      ),
      sectionSpacing: _readDouble(
        json['sectionSpacing'],
        fallback: 24,
        minimum: 0,
      ),
      iconSize: _readDouble(
        json['iconSize'],
        fallback: 16,
        minimum: 0,
        exclusiveMinimum: true,
      ),
      iconBubbleSize: _readDouble(
        json['iconBubbleSize'],
        fallback: 20,
        minimum: 0,
        exclusiveMinimum: true,
      ),

      // ----------------------------------------------------------------------
      // MÉTADONNÉES
      // ----------------------------------------------------------------------
      metadataLayout: _parseMetadataLayout(
        json['metadataLayout'],
      ),

      // ----------------------------------------------------------------------
      // COLLECTIONS
      // ----------------------------------------------------------------------
      images: List<CardDetailImage>.unmodifiable(images),
      metadata: List<CardDetailMetadataConfig>.unmodifiable(metadata),
      sections: List<CardDetailSectionConfig>.unmodifiable(sections),
    );
  }

  // ==========================================================================
  // IMAGES
  // ==========================================================================

  static List<CardDetailImage> _parseImages(dynamic value) {
    if (value is! List) {
      return <CardDetailImage>[];
    }

    final List<CardDetailImage> result = <CardDetailImage>[];

    for (final dynamic item in value) {
      if (item is! Map) {
        continue;
      }

      final Map<String, dynamic> json = _toStringMap(item);

      final String source = _readString(
        json['source'] ?? json['url'] ?? json['path'],
        fallback: '',
      ).trim();

      if (source.isEmpty) {
        continue;
      }

      result.add(
        CardDetailImage(
          source: source,
          caption: _readNullableString(json['caption']),
        ),
      );
    }

    return result;
  }

  // ==========================================================================
  // MÉTADONNÉES
  // ==========================================================================

  static List<CardDetailMetadataConfig> _parseMetadata(
    dynamic value,
  ) {
    if (value is! List) {
      return <CardDetailMetadataConfig>[];
    }

    final List<CardDetailMetadataConfig> result =
        <CardDetailMetadataConfig>[];

    for (final dynamic item in value) {
      if (item is! Map) {
        continue;
      }

      result.add(
        CardDetailMetadataConfig.fromJson(
          _toStringMap(item),
        ),
      );
    }

    return result;
  }

  // ==========================================================================
  // SECTIONS
  // ==========================================================================

  static List<CardDetailSectionConfig> _parseSections(
    dynamic value,
  ) {
    if (value is! List) {
      return <CardDetailSectionConfig>[];
    }

    final List<CardDetailSectionConfig> result =
        <CardDetailSectionConfig>[];

    for (final dynamic item in value) {
      if (item is! Map) {
        continue;
      }

      final Map<String, dynamic> json = _toStringMap(item);

      final String title = _readString(
        json['title'],
        fallback: '',
      ).trim();

      if (title.isEmpty) {
        continue;
      }

      result.add(
        CardDetailSectionConfig.fromJson(json),
      );
    }

    return result;
  }

  // ==========================================================================
  // DISPOSITION DES MÉTADONNÉES
  // ==========================================================================

  static CardMetadataLayout _parseMetadataLayout(dynamic value) {
    if (value is CardMetadataLayout) {
      return value;
    }

    if (value is String) {
      switch (value.trim().toLowerCase()) {
        case 'grid':
          return CardMetadataLayout.grid;

        default:
          return CardMetadataLayout.grid;
      }
    }

    return CardMetadataLayout.grid;
  }

  // ==========================================================================
  // CONVERSIONS
  // ==========================================================================

  static Map<String, dynamic> _toStringMap(
    Map<dynamic, dynamic> source,
  ) {
    return source.map<String, dynamic>(
      (dynamic key, dynamic value) => MapEntry<String, dynamic>(
        key.toString(),
        value,
      ),
    );
  }

  static String _readString(
    dynamic value, {
    required String fallback,
  }) {
    if (value == null) {
      return fallback;
    }

    return value.toString();
  }

  static String? _readNullableString(dynamic value) {
    if (value == null) {
      return null;
    }

    final String result = value.toString();

    return result.trim().isEmpty ? null : result;
  }

  static bool _readBool(
    dynamic value, {
    required bool fallback,
  }) {
    if (value is bool) {
      return value;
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

    if (value is num) {
      if (value == 1) {
        return true;
      }

      if (value == 0) {
        return false;
      }
    }

    return fallback;
  }

  static int _readInt(
    dynamic value, {
    required int fallback,
    required int minimum,
  }) {
    final int? parsed;

    if (value is int) {
      parsed = value;
    } else if (value is num && value.isFinite && value == value.roundToDouble()) {
      parsed = value.toInt();
    } else if (value is String) {
      parsed = int.tryParse(value.trim());
    } else {
      parsed = null;
    }

    if (parsed == null || parsed < minimum) {
      return fallback;
    }

    return parsed;
  }

  static double _readDouble(
    dynamic value, {
    required double fallback,
    required double minimum,
    bool exclusiveMinimum = false,
  }) {
    final double? parsed;

    if (value is num) {
      parsed = value.toDouble();
    } else if (value is String) {
      parsed = double.tryParse(value.trim());
    } else {
      parsed = null;
    }

    if (parsed == null || !parsed.isFinite) {
      return fallback;
    }

    if (exclusiveMinimum ? parsed <= minimum : parsed < minimum) {
      return fallback;
    }

    return parsed;
  }
}
