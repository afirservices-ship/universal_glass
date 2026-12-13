
import 'package:flutter/material.dart';

import 'card_detail_icon_registry.dart';

/// ============================================================================
/// CARD DETAIL CONFIG VALIDATION RESULT
/// ============================================================================
///
/// Résultat de validation d'une configuration de fiche détaillée.
///
/// Les erreurs empêchent l'utilisation de la configuration en mode strict.
/// Les avertissements signalent des problèmes non bloquants, comme une icône
/// inconnue ou une propriété dont le type mérite une attention particulière.
@immutable
class CardDetailConfigValidationResult {
  CardDetailConfigValidationResult({
    List<String> errors = const <String>[],
    List<String> warnings = const <String>[],
  })  : errors = List<String>.unmodifiable(errors),
        warnings = List<String>.unmodifiable(warnings);

  /// Erreurs bloquantes.
  final List<String> errors;

  /// Avertissements non bloquants.
  final List<String> warnings;

  /// Indique si la configuration ne comporte aucune erreur bloquante.
  bool get isValid => errors.isEmpty;

  /// Indique si des avertissements sont présents.
  bool get hasWarnings => warnings.isNotEmpty;

  /// Indique si la configuration peut être utilisée sans message.
  bool get isClean => isValid && !hasWarnings;
}

/// ============================================================================
/// CARD DETAIL CONFIG VALIDATOR
/// ============================================================================
///
/// Valide la structure d'une configuration JSON de fiche détaillée.
///
/// Responsabilités :
/// - vérifier la version du schéma ;
/// - vérifier les propriétés et leurs types ;
/// - contrôler les dimensions et les couleurs ;
/// - vérifier les listes d'images, de métadonnées et de sections ;
/// - signaler les clés d'icônes inconnues ;
/// - ne construire aucun Widget.
///
/// Exemple :
///
/// ```dart
/// final result = CardDetailConfigValidator.validate(json);
///
/// if (!result.isValid) {
///   for (final error in result.errors) {
///     debugPrint(error);
///   }
/// }
///
/// for (final warning in result.warnings) {
///   debugPrint(warning);
/// }
/// ```
class CardDetailConfigValidator {
  const CardDetailConfigValidator._();

  /// Versions du schéma actuellement prises en charge.
  static const Set<int> supportedSchemaVersions = <int>{1};

  /// Valide une configuration JSON déjà décodée.
  ///
  /// [iconRegistry] permet d'utiliser un registre personnalisé pour vérifier
  /// les icônes. À défaut, le registre global est utilisé.
  static CardDetailConfigValidationResult validate(
    Map<String, dynamic> json, {
    CardDetailIconRegistry? iconRegistry,
  }) {
    final List<String> errors = <String>[];
    final List<String> warnings = <String>[];

    final CardDetailIconRegistry registry =
        iconRegistry ?? CardDetailIconRegistry.instance;

    // ------------------------------------------------------------------------
    // VERSION DU SCHÉMA
    // ------------------------------------------------------------------------

    final dynamic rawVersion = json['schemaVersion'];

    if (rawVersion == null) {
      errors.add('La propriété "schemaVersion" est obligatoire.');
    } else if (rawVersion is! int) {
      errors.add('La propriété "schemaVersion" doit être un entier.');
    } else if (!supportedSchemaVersions.contains(rawVersion)) {
      errors.add('Version de schéma non prise en charge : $rawVersion.');
    }

    // ------------------------------------------------------------------------
    // TITRE
    // ------------------------------------------------------------------------

    final dynamic title = json['title'];

    if (title is! String || title.trim().isEmpty) {
      errors.add(
        'La propriété "title" est obligatoire et doit contenir du texte.',
      );
    }

    // ------------------------------------------------------------------------
    // CHAÎNES OPTIONNELLES
    // ------------------------------------------------------------------------

    const List<String> stringProperties = <String>[
      'appBarTitle',
      'subtitle',
      'category',
      'supportingText',
      'descriptionTitle',
      'descriptionIconKey',
      'description',
    ];

    for (final String key in stringProperties) {
      _validateOptionalString(json, key, key, errors);
    }

    // Accepte les anciens alias de configuration.
    _validateOptionalString(
      json,
      'categoryIcon',
      'categoryIcon',
      errors,
    );

    _validateOptionalString(
      json,
      'categoryIconKey',
      'categoryIconKey',
      errors,
    );

    _validateOptionalString(
      json,
      'descriptionIcon',
      'descriptionIcon',
      errors,
    );

    // ------------------------------------------------------------------------
    // DIMENSIONS
    // ------------------------------------------------------------------------

    _validatePositiveNumber(
      json,
      'galleryHeight',
      errors,
      allowZero: false,
    );

    _validatePositiveNumber(
      json,
      'maxContentWidth',
      errors,
      allowZero: false,
    );

    _validatePositiveNumber(
      json,
      'sectionSpacing',
      errors,
      allowZero: true,
    );

    _validatePositiveNumber(
      json,
      'iconSize',
      errors,
      allowZero: false,
    );

    _validatePositiveNumber(
      json,
      'iconBubbleSize',
      errors,
      allowZero: false,
    );

    // ------------------------------------------------------------------------
    // PROPRIÉTÉS BOOLÉENNES
    // ------------------------------------------------------------------------

    const List<String> booleanProperties = <String>[
      'showAppBar',
      'showGallery',
      'showHeader',
      'showMetadata',
      'showMetadataTitle',
      'showDescription',
      'showActions',
      'showShare',
      'showFavorite',
      'showBack',
      'showGalleryNavigation',
      'showGalleryCounter',
      'showGalleryCaption',
      'showGalleryDescription',
      'showSectionDividers',
    ];

    for (final String key in booleanProperties) {
      _validateOptionalBool(json, key, errors);
    }

    // ------------------------------------------------------------------------
    // DISPOSITION DES MÉTADONNÉES
    // ------------------------------------------------------------------------

    final dynamic rawMetadataLayout = json['metadataLayout'];

    if (rawMetadataLayout != null) {
      if (rawMetadataLayout is! String) {
        errors.add('metadataLayout doit être une chaîne.');
      } else if (!_supportedMetadataLayouts.contains(
        rawMetadataLayout.trim().toLowerCase(),
      )) {
        errors.add(
          'metadataLayout invalide : "$rawMetadataLayout". '
          'Valeurs acceptées : ${_supportedMetadataLayouts.join(', ')}.',
        );
      }
    }

    // ------------------------------------------------------------------------
    // LISTES PRINCIPALES
    // ------------------------------------------------------------------------

    _validateList(json, 'images', errors);
    _validateList(json, 'metadata', errors);
    _validateList(json, 'sections', errors);

    // ------------------------------------------------------------------------
    // ICÔNE DE CATÉGORIE
    // ------------------------------------------------------------------------

    _validateIcon(
      json['categoryIconKey'] ?? json['categoryIcon'],
      'categoryIconKey',
      warnings,
      registry,
    );

    // ------------------------------------------------------------------------
    // ICÔNE DE DESCRIPTION
    // ------------------------------------------------------------------------

    _validateIcon(
      json['descriptionIconKey'] ?? json['descriptionIcon'],
      'descriptionIconKey',
      warnings,
      registry,
    );

    // ------------------------------------------------------------------------
    // MÉTADONNÉES
    // ------------------------------------------------------------------------

    final dynamic rawMetadata = json['metadata'];

    if (rawMetadata is List) {
      for (int index = 0; index < rawMetadata.length; index++) {
        final dynamic item = rawMetadata[index];

        if (item is! Map) {
          errors.add('metadata[$index] doit être un objet JSON.');
          continue;
        }

        final Map<String, dynamic> metadata = _toStringMap(item);
        final String path = 'metadata[$index]';

        // La valeur est obligatoire dans CardDetailMetadataConfig.
        final dynamic value = metadata['value'];

        if (value is! String) {
          errors.add('$path.value doit être une chaîne.');
        }

        _validateOptionalString(
          metadata,
          'label',
          '$path.label',
          errors,
        );

        _validateIcon(
          metadata['iconKey'] ?? metadata['icon'],
          '$path.iconKey',
          warnings,
          registry,
        );

        _validateOptionalBool(
          metadata,
          'isHighlighted',
          errors,
          path: path,
        );

        _validateOptionalBool(
          metadata,
          'isBadge',
          errors,
          path: path,
        );

        _validateOptionalColor(
          metadata['valueColor'],
          '$path.valueColor',
          errors,
        );

        _validateOptionalColor(
          metadata['labelColor'],
          '$path.labelColor',
          errors,
        );

        _validateOptionalColor(
          metadata['backgroundColor'],
          '$path.backgroundColor',
          errors,
        );
      }
    }

    // ------------------------------------------------------------------------
    // SECTIONS
    // ------------------------------------------------------------------------

    final dynamic rawSections = json['sections'];

    if (rawSections is List) {
      for (int index = 0; index < rawSections.length; index++) {
        final dynamic item = rawSections[index];

        if (item is! Map) {
          errors.add('sections[$index] doit être un objet JSON.');
          continue;
        }

        final Map<String, dynamic> section = _toStringMap(item);
        final String path = 'sections[$index]';

        final dynamic sectionTitle = section['title'];

        if (sectionTitle is! String || sectionTitle.trim().isEmpty) {
          errors.add(
            '$path.title est obligatoire et doit contenir du texte.',
          );
        }

        _validateOptionalString(
          section,
          'description',
          '$path.description',
          errors,
        );

        _validateIcon(
          section['iconKey'] ?? section['icon'],
          '$path.iconKey',
          warnings,
          registry,
        );

        _validateOptionalBool(
          section,
          'initiallyExpanded',
          errors,
          path: path,
        );

        _validateOptionalString(
          section,
          'contentType',
          '$path.contentType',
          errors,
        );

        final dynamic contentConfig = section['contentConfig'];

        if (contentConfig != null && contentConfig is! Map) {
          errors.add('$path.contentConfig doit être un objet JSON.');
        }
      }
    }

    // ------------------------------------------------------------------------
    // IMAGES
    // ------------------------------------------------------------------------

    final dynamic rawImages = json['images'];

    if (rawImages is List) {
      for (int index = 0; index < rawImages.length; index++) {
        final dynamic item = rawImages[index];

        if (item is! Map) {
          errors.add('images[$index] doit être un objet JSON.');
          continue;
        }

        final Map<String, dynamic> image = _toStringMap(item);
        final String path = 'images[$index]';

        final dynamic source =
            image['source'] ?? image['url'] ?? image['path'];

        if (source is! String || source.trim().isEmpty) {
          errors.add('$path doit posséder une source non vide.');
        }

        _validateOptionalString(
          image,
          'caption',
          '$path.caption',
          errors,
        );

        _validateOptionalString(
          image,
          'description',
          '$path.description',
          errors,
        );
      }
    }

    // ------------------------------------------------------------------------
    // RÉSULTAT
    // ------------------------------------------------------------------------

    return CardDetailConfigValidationResult(
      errors: errors,
      warnings: warnings,
    );
  }

  // --------------------------------------------------------------------------
  // DISPOSITIONS ACCEPTÉES
  // --------------------------------------------------------------------------

  /// Valeurs compatibles avec le parseur actuel.
  static const Set<String> _supportedMetadataLayouts = <String>{
    'grid',
  };

  // --------------------------------------------------------------------------
  // VALIDATION DES NOMBRES
  // --------------------------------------------------------------------------

  static void _validatePositiveNumber(
    Map<String, dynamic> json,
    String key,
    List<String> errors, {
    required bool allowZero,
  }) {
    final dynamic value = json[key];

    // Une propriété absente conserve sa valeur par défaut dans le modèle.
    if (value == null) return;

    if (value is! num || !value.toDouble().isFinite) {
      errors.add('$key doit être un nombre fini.');
      return;
    }

    if (allowZero ? value < 0 : value <= 0) {
      errors.add(
        allowZero
            ? '$key doit être supérieur ou égal à zéro.'
            : '$key doit être strictement positif.',
      );
    }
  }

  // --------------------------------------------------------------------------
  // VALIDATION DES LISTES
  // --------------------------------------------------------------------------

  static void _validateList(
    Map<String, dynamic> json,
    String key,
    List<String> errors,
  ) {
    final dynamic value = json[key];

    if (value != null && value is! List) {
      errors.add('$key doit être une liste.');
    }
  }

  // --------------------------------------------------------------------------
  // VALIDATION DES CHAÎNES
  // --------------------------------------------------------------------------

  static void _validateOptionalString(
    Map<String, dynamic> json,
    String key,
    String property,
    List<String> errors,
  ) {
    final dynamic value = json[key];

    if (value != null && value is! String) {
      errors.add('$property doit être une chaîne.');
    }
  }

  // --------------------------------------------------------------------------
  // VALIDATION DES BOOLÉENS
  // --------------------------------------------------------------------------

  static void _validateOptionalBool(
    Map<String, dynamic> json,
    String key,
    List<String> errors, {
    String? path,
  }) {
    final dynamic value = json[key];

    if (value == null) return;

    if (value is! bool) {
      errors.add(
        '${path == null ? key : '$path.$key'} doit être un booléen.',
      );
    }
  }

  // --------------------------------------------------------------------------
  // VALIDATION DES ICÔNES
  // --------------------------------------------------------------------------

  static void _validateIcon(
    dynamic value,
    String property,
    List<String> warnings,
    CardDetailIconRegistry registry,
  ) {
    if (value == null) return;

    if (value is! String) {
      warnings.add(
        '$property doit être une chaîne représentant une clé d’icône.',
      );
      return;
    }

    final String key = value.trim();

    if (key.isEmpty) return;

    if (!registry.contains(key)) {
      warnings.add(
        'Icône inconnue "$key" dans $property. '
        'Vérifie le registre d’icônes ou configure une icône de remplacement.',
      );
    }
  }

  // --------------------------------------------------------------------------
  // VALIDATION DES COULEURS
  // --------------------------------------------------------------------------

  static void _validateOptionalColor(
    dynamic value,
    String property,
    List<String> errors,
  ) {
    if (value == null) return;

    if (value is! String) {
      errors.add('$property doit être une couleur hexadécimale.');
      return;
    }

    String hex = value.trim();

    if (hex.startsWith('#')) {
      hex = hex.substring(1);
    } else if (hex.startsWith('0x') || hex.startsWith('0X')) {
      hex = hex.substring(2);
    }

    if (hex.length != 6 && hex.length != 8) {
      errors.add(
        '$property doit utiliser un format hexadécimal à 6 ou 8 chiffres.',
      );
      return;
    }

    if (int.tryParse(hex, radix: 16) == null) {
      errors.add('$property contient une couleur hexadécimale invalide.');
    }
  }

  // --------------------------------------------------------------------------
  // CONVERSION DES MAPS
  // --------------------------------------------------------------------------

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
}

