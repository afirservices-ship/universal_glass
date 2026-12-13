import 'package:flutter/material.dart';

/// Données textuelles utilisées par [GlassWelcomeCard].
///
/// Ce modèle permet de séparer complètement le contenu métier
/// du rendu graphique de la carte.
@immutable
class GlassWelcomeContentData {
  const GlassWelcomeContentData({
    this.eyebrow,
    required this.title,
    this.description,
  });

  /// Petit libellé affiché au-dessus du titre.
  final String? eyebrow;

  /// Titre principal de la carte.
  final String title;

  /// Description secondaire affichée sous le titre.
  final String? description;
}

/// Données d'un élément du bandeau défilant.
@immutable
class GlassWelcomeTickerItemData {
  const GlassWelcomeTickerItemData({
    required this.label,
  });

  /// Texte affiché dans le bandeau.
  final String label;
}