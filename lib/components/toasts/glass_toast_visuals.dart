import 'package:flutter/material.dart';

import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/enums/glass_enums.dart';

/// Résolution interne des propriétés visuelles d'un Toast.
///
/// Cette classe ne construit aucun widget.
///
/// Elle détermine uniquement l'identité visuelle du Toast
/// à partir de son type, du contexte Glass actif et des
/// éventuelles personnalisations fournies par l'appelant.
class GlassToastVisuals {
  final IconData icon;
  final Color statusColor;
  final GlassStyle style;
  final Color backgroundColor;

  const GlassToastVisuals({
    required this.icon,
    required this.statusColor,
    required this.style,
    required this.backgroundColor,
  });

  /// Résout les propriétés visuelles d'un Toast.
  ///
  /// Les couleurs de statut sont propres au Toast.
  ///
  /// La couleur d'accent du thème actif provient du
  /// [GlassLayoutContext].
  ///
  /// [style] permet de remplacer le style Glass par défaut
  /// du type de Toast.
  ///
  /// [backgroundColor] permet de remplacer uniquement la
  /// couleur de fond sans modifier le style Glass.
  static GlassToastVisuals resolve({
    required GlassToastType type,
    required GlassLayoutContext glass,
    GlassStyle? style,
    Color? backgroundColor,
  }) {
    final Color accent = glass.focusColor;

    switch (type) {
      case GlassToastType.success:
        return GlassToastVisuals(
          icon: Icons.check_circle_outline_rounded,
          statusColor: const Color(0xFF69F0AE),
          style: style ?? GlassStyle.transparentGreen,
          backgroundColor:
              backgroundColor ??
              const Color(0xFF69F0AE).withValues(alpha: 0.15),
        );

      case GlassToastType.error:
        return GlassToastVisuals(
          icon: Icons.error_outline_rounded,
          statusColor: Colors.redAccent,
          style: style ?? GlassStyle.transparentRed,
          backgroundColor:
              backgroundColor ??
              Colors.redAccent.withValues(alpha: 0.15),
        );

      case GlassToastType.warning:
        return GlassToastVisuals(
          icon: Icons.warning_amber_rounded,
          statusColor: Colors.amberAccent,
          style: style ?? GlassStyle.solidAqua,
          backgroundColor:
              backgroundColor ??
              Colors.amberAccent.withValues(alpha: 0.15),
        );

      case GlassToastType.info:
        return GlassToastVisuals(
          icon: Icons.info_outline_rounded,
          statusColor: accent,
          style: style ?? GlassStyle.solidAqua,
          backgroundColor:
              backgroundColor ??
              accent.withValues(alpha: 0.15),
        );
    }
  }
}