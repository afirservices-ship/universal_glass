import 'package:flutter/material.dart';

import '../effects/card_shadow_effect.dart';

/// Construit les ombres décoratives d'une carte.
abstract final class CardShadowRenderer {
CardShadowRenderer._();

/// Retourne l'ombre configurée ou une liste vide si elle est désactivée.
static List<BoxShadow> buildShadows({
required CardShadowEffect effect,
required Color fallbackColor,
bool enabled = true,
}) {
if (!enabled || !effect.enabled) {
return const <BoxShadow>[];
}


final Color shadowColor = effect.color ?? fallbackColor;

return <BoxShadow>[
  BoxShadow(
    color: shadowColor,
    blurRadius: effect.blurRadius,
    spreadRadius: effect.spreadRadius,
    offset: effect.offset,
  ),
];


}

/// Construit une décoration d'ombre.
static BoxDecoration? buildDecoration({
required CardShadowEffect effect,
required Color fallbackColor,
bool enabled = true,
BorderRadius borderRadius = const BorderRadius.all(Radius.circular(16)),
}) {
final List<BoxShadow> shadows = buildShadows(
effect: effect,
fallbackColor: fallbackColor,
enabled: enabled,
);


if (shadows.isEmpty) {
  return null;
}

return BoxDecoration(
  borderRadius: borderRadius,
  boxShadow: shadows,
);


}

/// Applique une décoration d'ombre derrière [child].
static Widget build({
required Widget child,
required CardShadowEffect effect,
required Color fallbackColor,
bool enabled = true,
BorderRadius borderRadius = const BorderRadius.all(Radius.circular(16)),
}) {
final BoxDecoration? decoration = buildDecoration(
effect: effect,
fallbackColor: fallbackColor,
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
