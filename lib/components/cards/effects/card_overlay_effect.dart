import 'package:flutter/material.dart';

/// Configure le voile superposé au contenu d'une carte.
@immutable
class CardOverlayEffect {
/// Active ou désactive le voile.
final bool enabled;

/// Couleur du voile.
final Color color;

/// Opacité du voile, généralement comprise entre 0 et 1.
final double opacity;

/// Affiche le voile uniquement au survol.
final bool onHoverOnly;

const CardOverlayEffect({
this.enabled = false,
this.color = Colors.black,
this.opacity = 0.25,
this.onHoverOnly = false,
});

/// Aucun voile.
static const CardOverlayEffect none = CardOverlayEffect();

/// Voile sombre standard.
static const CardOverlayEffect standard = CardOverlayEffect(
enabled: true,
color: Colors.black,
opacity: 0.25,
);

CardOverlayEffect copyWith({
bool? enabled,
Color? color,
double? opacity,
bool? onHoverOnly,
}) {
return CardOverlayEffect(
enabled: enabled ?? this.enabled,
color: color ?? this.color,
opacity: opacity ?? this.opacity,
onHoverOnly: onHoverOnly ?? this.onHoverOnly,
);
}
}
