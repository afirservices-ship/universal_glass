
import 'package:flutter/material.dart';

/// Définit une règle associant un mot-clé à une icône.
class CardDetailBulletIconRule {
  const CardDetailBulletIconRule({
    required this.keywords,
    required this.icon,
  });

  /// Mots ou expressions qui déclenchent cette règle.
  final List<String> keywords;

  /// Icône à afficher lorsque l'un des mots-clés correspond.
  final IconData icon;
}

