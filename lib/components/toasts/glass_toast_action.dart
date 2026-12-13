import 'package:flutter/material.dart';

/// Action optionnelle affichée dans un Toast Glass.
///
/// Exemple :
///
/// ```dart
/// GlassToastAction(
///   label: 'ANNULER',
///   onPressed: () {
///     // Annuler l'opération.
///   },
/// )
/// ```
class GlassToastAction {
  final String label;
  final VoidCallback onPressed;
  final Color? color;

  const GlassToastAction({
    required this.label,
    required this.onPressed,
    this.color,
  });
}