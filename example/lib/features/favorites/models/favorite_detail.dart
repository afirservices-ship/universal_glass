
import 'package:flutter/material.dart';

/// ============================================================================
/// FAVORITE DETAIL
/// ============================================================================
///
/// Représente une information complémentaire affichable sur une carte
/// de favori : prix, localisation, surface, statut, référence, etc.
///
/// Le modèle permet également la sérialisation JSON afin de conserver
/// les informations lors de la sauvegarde des favoris.
@immutable
class FavoriteDetail {
  const FavoriteDetail({
    required this.label,
    required this.value,
    this.icon,
    this.color,
  });

  /// Nom de l'information : Prix, Localisation, Surface, etc.
  final String label;

  /// Valeur de l'information.
  final String value;

  /// Icône facultative de l'information.
  final IconData? icon;

  /// Couleur facultative de l'information.
  final Color? color;

  /// Convertit le détail en objet sérialisable en JSON.
  ///
  /// L'icône est enregistrée à partir de son code de caractère.
  /// La couleur est enregistrée sous forme d'entier ARGB.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'label': label,
      'value': value,
      'iconCodePoint': icon?.codePoint,
      'iconFontFamily': icon?.fontFamily,
      'iconFontPackage': icon?.fontPackage,
      'color': color?.toARGB32(),
    };
  }

  /// Reconstruit un détail depuis un objet JSON.
  factory FavoriteDetail.fromJson(Map<String, dynamic> json) {
    final dynamic rawLabel = json['label'];
    final dynamic rawValue = json['value'];

    if (rawLabel is! String || rawValue is! String) {
      throw const FormatException(
        'Les champs label et value de FavoriteDetail doivent être des chaînes.',
      );
    }

    final dynamic rawCodePoint = json['iconCodePoint'];
    final dynamic rawFontFamily = json['iconFontFamily'];
    final dynamic rawFontPackage = json['iconFontPackage'];
    final dynamic rawColor = json['color'];

    IconData? parsedIcon;

    if (rawCodePoint != null) {
      if (rawCodePoint is! int) {
        throw const FormatException(
          'Le champ iconCodePoint doit être un entier.',
        );
      }

      parsedIcon = IconData(
        rawCodePoint,
        fontFamily: rawFontFamily as String?,
        fontPackage: rawFontPackage as String?,
      );
    }

    Color? parsedColor;

    if (rawColor != null) {
      if (rawColor is! int) {
        throw const FormatException(
          'Le champ color doit être un entier.',
        );
      }

      parsedColor = Color(rawColor);
    }

    return FavoriteDetail(
      label: rawLabel,
      value: rawValue,
      icon: parsedIcon,
      color: parsedColor,
    );
  }

  /// Crée une copie du détail en remplaçant les propriétés nécessaires.
  FavoriteDetail copyWith({
    String? label,
    String? value,
    IconData? icon,
    Color? color,
  }) {
    return FavoriteDetail(
      label: label ?? this.label,
      value: value ?? this.value,
      icon: icon ?? this.icon,
      color: color ?? this.color,
    );
  }
}

