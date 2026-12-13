
import 'package:flutter/material.dart';
import 'package:universal_glass/components/cards/models/card_metadata.dart';

import 'card_detail_icon_registry.dart';

/// ============================================================================
/// CARD DETAIL METADATA CONFIG
/// ============================================================================
///
/// Configuration sérialisable d'une métadonnée de fiche détaillée.
///
/// Cette classe sépare les données métier de leur représentation visuelle.
///
/// Les configurations peuvent provenir :
/// - d'un fichier JSON local ;
/// - d'une API distante ;
/// - d'un panneau d'administration ;
/// - d'un système de configuration métier.
///
/// Exemple JSON :
///
/// ```json
/// {
///   "label": "Prix",
///   "value": "22 500 000 FCFA",
///   "icon": "payments",
///   "isHighlighted": true,
///   "isBadge": false,
///   "valueColor": "#FF4DD0E1"
/// }
/// ```
///
/// Une configuration d'icône inconnue ne provoque pas d'erreur :
/// l'icône est ignorée lors de la conversion en [CardMetadata].
@immutable
class CardDetailMetadataConfig {
  const CardDetailMetadataConfig({
    this.label,
    required this.value,
    this.iconKey,
    this.valueColor,
    this.labelColor,
    this.backgroundColor,
    this.isHighlighted = false,
    this.isBadge = false,
  });

  // --------------------------------------------------------------------------
  // JSON
  // --------------------------------------------------------------------------

  /// Construit une configuration à partir d'un objet JSON.
  ///
  /// Accepte `icon` et `iconKey` pour faciliter la compatibilité avec
  /// différentes conventions de configuration.
  ///
  /// Les propriétés absentes utilisent leurs valeurs par défaut.
  factory CardDetailMetadataConfig.fromJson(
    Map<String, dynamic> json,
  ) {
    return CardDetailMetadataConfig(
      label: _readNullableString(json['label']),
      value: _readString(json['value']),
      iconKey: _readNullableString(
        json['icon'] ?? json['iconKey'],
      ),
      valueColor: _readColor(json['valueColor']),
      labelColor: _readColor(json['labelColor']),
      backgroundColor: _readColor(json['backgroundColor']),
      isHighlighted: _readBool(
        json['isHighlighted'],
        fallback: false,
      ),
      isBadge: _readBool(
        json['isBadge'],
        fallback: false,
      ),
    );
  }

  /// Libellé facultatif de la métadonnée.
  final String? label;

  /// Valeur affichée.
  final String value;

  /// Clé de l'icône dans [CardDetailIconRegistry].
  final String? iconKey;

  /// Couleur personnalisée de la valeur.
  final Color? valueColor;

  /// Couleur personnalisée du libellé.
  final Color? labelColor;

  /// Couleur de fond personnalisée.
  final Color? backgroundColor;

  /// Indique si la valeur doit être mise en évidence.
  final bool isHighlighted;

  /// Indique si la valeur doit être affichée sous forme de badge.
  final bool isBadge;

  // --------------------------------------------------------------------------
  // ÉTAT
  // --------------------------------------------------------------------------

  /// Indique si le libellé contient du texte exploitable.
  bool get hasLabel => label?.trim().isNotEmpty ?? false;

  /// Indique si la valeur contient du texte exploitable.
  bool get hasValue => value.trim().isNotEmpty;

  /// Indique si une clé d'icône a été renseignée.
  bool get hasIconKey => iconKey?.trim().isNotEmpty ?? false;

  /// Indique si la clé d'icône existe dans le registre intégré.
  bool get hasRegisteredIcon {
    return CardDetailIconRegistry.instance.contains(iconKey);
  }

  /// Retourne la clé d'icône normalisée.
  String? get normalizedIconKey {
    final String? key = iconKey;

    if (key == null || key.trim().isEmpty) {
      return null;
    }

    return CardDetailIconRegistry.normalizeKey(key);
  }

  // --------------------------------------------------------------------------
  // ICÔNES
  // --------------------------------------------------------------------------

  /// Résout l'icône de cette métadonnée.
  ///
  /// Retourne `null` si aucune icône n'est configurée ou si la clé est
  /// inconnue.
  ///
  /// Utilise le registre intégré par défaut.
  IconData? get resolvedIcon {
    return CardDetailIconRegistry.instance.resolve(iconKey);
  }

  /// Résout l'icône avec une icône de remplacement.
  IconData resolveIconOr(IconData fallback) {
    return CardDetailIconRegistry.instance.resolveOrDefault(
      iconKey,
      fallback: fallback,
    );
  }

  // --------------------------------------------------------------------------
  // CONVERSION VERS LE MODÈLE DE RENDU
  // --------------------------------------------------------------------------

  /// Convertit cette configuration en [CardMetadata].
  ///
  /// Cette méthode conserve la compatibilité avec les composants de cartes
  /// déjà présents dans Universal Glass.
  ///
  /// Les clés d'icônes inconnues sont ignorées sans interrompre le rendu.
  CardMetadata toMetadata() {
    return CardMetadata(
      label: label,
      value: value,
      icon: resolvedIcon,
      valueColor: valueColor,
      labelColor: labelColor,
      backgroundColor: backgroundColor,
      isHighlighted: isHighlighted,
      isBadge: isBadge,
    );
  }

  // --------------------------------------------------------------------------
  // SÉRIALISATION
  // --------------------------------------------------------------------------

  /// Convertit cette configuration en JSON.
  ///
  /// Les couleurs utilisent le format ARGB `#AARRGGBB`.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (label != null) 'label': label,
      'value': value,
      if (iconKey != null) 'icon': iconKey,
      if (valueColor != null)
        'valueColor': _colorToHex(valueColor!),
      if (labelColor != null)
        'labelColor': _colorToHex(labelColor!),
      if (backgroundColor != null)
        'backgroundColor': _colorToHex(backgroundColor!),
      'isHighlighted': isHighlighted,
      'isBadge': isBadge,
    };
  }

  // --------------------------------------------------------------------------
  // LECTURE DES VALEURS JSON
  // --------------------------------------------------------------------------

  static String _readString(dynamic value) {
    if (value == null) {
      return '';
    }

    if (value is String) {
      return value;
    }

    return value.toString();
  }

  static String? _readNullableString(dynamic value) {
    if (value == null) {
      return null;
    }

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

  // --------------------------------------------------------------------------
  // COULEURS
  // --------------------------------------------------------------------------

  /// Lit une couleur au format :
  ///
  /// - `#RRGGBB`
  /// - `#AARRGGBB`
  /// - `0xFFRRGGBB`
  ///
  /// Retourne `null` si la valeur est absente ou invalide.
  static Color? _readColor(dynamic value) {
    if (value is! String || value.trim().isEmpty) {
      return null;
    }

    String hex = value.trim();

    if (hex.startsWith('#')) {
      hex = hex.substring(1);
    } else if (hex.startsWith('0x') || hex.startsWith('0X')) {
      hex = hex.substring(2);
    }

    if (hex.length == 6) {
      hex = 'FF$hex';
    }

    if (hex.length != 8) {
      return null;
    }

    final int? colorValue = int.tryParse(
      hex,
      radix: 16,
    );

    if (colorValue == null) {
      return null;
    }

    return Color(colorValue);
  }

  /// Convertit une couleur en chaîne hexadécimale ARGB.
  static String _colorToHex(Color color) {
    return '#${color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';
  }
}

