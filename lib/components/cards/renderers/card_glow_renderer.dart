import 'package:flutter/material.dart';

import '../effects/card_glow_effect.dart';

/// Construit la lueur décorative d'une carte.
abstract final class CardGlowRenderer {
CardGlowRenderer._();

/// Construit un décor contenant la lueur.
///
/// [color] est la couleur de référence fournie par le thème.
/// [effect] définit l'intensité, le flou et l'étalement de la lueur.
/// [enabled] permet de désactiver la lueur.
static BoxDecoration? buildDecoration({
required CardGlowEffect effect,
required Color color,
bool enabled = true,
BorderRadius borderRadius = const BorderRadius.all(Radius.circular(16)),
}) {
if (!enabled || !effect.enabled || effect.intensity <= 0) {
return null;
}


final double intensity = effect.intensity.clamp(0.0, 1.0).toDouble();

return BoxDecoration(
  borderRadius: borderRadius,
  boxShadow: <BoxShadow>[
    BoxShadow(
      color: color.withValues(alpha: intensity),
      blurRadius: effect.blurRadius,
      spreadRadius: effect.spreadRadius,
    ),
  ],
);


}

/// Construit une couche décorative de lueur derrière [child].
static Widget build({
required Widget child,
required CardGlowEffect effect,
required Color color,
bool enabled = true,
BorderRadius borderRadius = const BorderRadius.all(Radius.circular(16)),
}) {
final BoxDecoration? decoration = buildDecoration(
effect: effect,
color: color,
enabled: enabled,
borderRadius: borderRadius,
);


if (decoration == null) {
  return child;
}

return DecoratedBox(
  decoration: decoration,
  child: child,
);

}
}
