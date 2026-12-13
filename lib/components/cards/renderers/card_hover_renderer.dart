
import 'package:flutter/material.dart';

import '../effects/card_hover_effect.dart';

/// Applique l'inclinaison visuelle d'une carte.
///
/// L'échelle et la translation sont gérées par GenericCard au moyen
/// de widgets animés indépendants pour éviter les transformations doublées.
abstract final class CardHoverRenderer {
  CardHoverRenderer._();

  /// Applique uniquement l'inclinaison associée au survol.
  ///
  /// [child] est le contenu à transformer.
  /// [effect] contient les paramètres du survol.
  /// [isHovered] indique si la carte est survolée.
  /// [enabled] permet de désactiver l'effet.
  /// [alignment] définit le point de transformation.
  static Widget build({
    required Widget child,
    required CardHoverEffect effect,
    required bool isHovered,
    bool enabled = true,
    Alignment alignment = Alignment.center,
  }) {
    if (!enabled || !effect.enabled || !isHovered || effect.tilt == 0.0) {
      return child;
    }

    return Transform.rotate(
      angle: effect.tilt,
      alignment: alignment,
      child: child,
    );
  }
}

