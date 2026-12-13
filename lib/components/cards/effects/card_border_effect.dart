import 'package:flutter/material.dart';

/// Configure la bordure d'une carte.
@immutable
class CardBorderEffect {
/// Active ou désactive la bordure.
final bool enabled;

/// Couleur normale de la bordure.
final Color? color;

/// Épaisseur de la bordure en pixels.
final double width;

/// Rayon des coins.
///
/// Si cette valeur est nulle, le rayon de la carte est conservé.
final double? radius;

/// Couleur de la bordure au survol.
final Color? hoverColor;

const CardBorderEffect({
this.enabled = false,
this.color,
this.width = 1,
this.radius,
this.hoverColor,
});

/// Aucune bordure personnalisée.
static const CardBorderEffect none = CardBorderEffect();

/// Bordure fine.
static const CardBorderEffect standard = CardBorderEffect(
enabled: true,
width: 1,
);

CardBorderEffect copyWith({
bool? enabled,
Color? color,
double? width,
double? radius,
Color? hoverColor,
bool clearColor = false,
bool clearRadius = false,
bool clearHoverColor = false,
}) {
return CardBorderEffect(
enabled: enabled ?? this.enabled,
color: clearColor ? null : color ?? this.color,
width: width ?? this.width,
radius: clearRadius ? null : radius ?? this.radius,
hoverColor: clearHoverColor ? null : hoverColor ?? this.hoverColor,
);
}
}
