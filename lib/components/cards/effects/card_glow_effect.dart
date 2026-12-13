import 'package:flutter/material.dart';

/// Configure la lueur lumineuse autour d'une carte.
@immutable
class CardGlowEffect {
/// Active ou désactive la lueur.
final bool enabled;

/// Couleur du halo.
///
/// Si elle est nulle, la carte pourra utiliser la couleur
/// définie par son thème.
final Color? color;

/// Intensité de la lueur, généralement comprise entre 0 et 1.
final double intensity;

/// Rayon du flou lumineux.
final double blurRadius;

/// Extension du halo.
final double spreadRadius;

const CardGlowEffect({
this.enabled = false,
this.color,
this.intensity = 0.35,
this.blurRadius = 20,
this.spreadRadius = 0,
});

/// Aucune lueur.
static const CardGlowEffect none = CardGlowEffect();

/// Lueur standard.
static const CardGlowEffect standard = CardGlowEffect(
enabled: true,
);

CardGlowEffect copyWith({
bool? enabled,
Color? color,
double? intensity,
double? blurRadius,
double? spreadRadius,
bool clearColor = false,
}) {
return CardGlowEffect(
enabled: enabled ?? this.enabled,
color: clearColor ? null : color ?? this.color,
intensity: intensity ?? this.intensity,
blurRadius: blurRadius ?? this.blurRadius,
spreadRadius: spreadRadius ?? this.spreadRadius,
);
}
}
