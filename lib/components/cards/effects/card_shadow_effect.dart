import 'package:flutter/material.dart';

/// Configure l'ombre portée d'une carte.
@immutable
class CardShadowEffect {
/// Active ou désactive l'ombre personnalisée.
final bool enabled;

/// Couleur de l'ombre.
///
/// Une valeur nulle permet au résolveur de choisir une couleur adaptée
/// au thème actif.
final Color? color;

/// Rayon du flou de l'ombre.
final double blurRadius;

/// Extension de l'ombre.
final double spreadRadius;

/// Décalage horizontal et vertical de l'ombre.
final Offset offset;

/// Élévation logique de la carte.
///
/// Cette valeur doit être interprétée par le composant de rendu.
final double elevation;

const CardShadowEffect({
this.enabled = false,
this.color,
this.blurRadius = 12,
this.spreadRadius = 0,
this.offset = const Offset(0, 4),
this.elevation = 4,
});

/// Aucune ombre personnalisée.
static const CardShadowEffect none = CardShadowEffect();

/// Ombre discrète.
static const CardShadowEffect standard = CardShadowEffect(
enabled: true,
blurRadius: 12,
spreadRadius: 0,
offset: Offset(0, 4),
elevation: 4,
);

/// Ombre plus prononcée.
static const CardShadowEffect pronounced = CardShadowEffect(
enabled: true,
blurRadius: 22,
spreadRadius: 1,
offset: Offset(0, 8),
elevation: 8,
);

CardShadowEffect copyWith({
bool? enabled,
Color? color,
double? blurRadius,
double? spreadRadius,
Offset? offset,
double? elevation,
bool clearColor = false,
}) {
return CardShadowEffect(
enabled: enabled ?? this.enabled,
color: clearColor ? null : color ?? this.color,
blurRadius: blurRadius ?? this.blurRadius,
spreadRadius: spreadRadius ?? this.spreadRadius,
offset: offset ?? this.offset,
elevation: elevation ?? this.elevation,
);
}
}
