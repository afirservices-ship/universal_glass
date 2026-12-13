import 'package:flutter/material.dart';

import '../effects/card_overlay_effect.dart';

/// Construit le voile de superposition d'une carte.
abstract final class CardOverlayRenderer {
CardOverlayRenderer._();

/// Construit la couche de superposition.
///
/// Retourne [SizedBox.shrink] lorsque le voile ne doit pas être affiché.
static Widget build({
required CardOverlayEffect effect,
required Color fallbackColor,
required bool isHovered,
bool enabled = true,
BorderRadius borderRadius = const BorderRadius.all(Radius.circular(16)),
Widget? child,
}) {
if (!enabled || !effect.enabled) {
return const SizedBox.shrink();
}


if (effect.onHoverOnly && !isHovered) {
  return const SizedBox.shrink();
}

final double opacity = effect.opacity.clamp(0.0, 1.0).toDouble();

if (opacity <= 0) {
  return const SizedBox.shrink();
}

return ClipRRect(
  borderRadius: borderRadius,
  child: ColoredBox(
    color: fallbackColor.withValues(alpha: opacity),
    child: child ?? const SizedBox.expand(),
  ),
);


}
}



