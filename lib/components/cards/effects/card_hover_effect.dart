import 'package:flutter/foundation.dart';

/// Configure les transformations d'une carte au survol.
@immutable
class CardHoverEffect {
/// Active ou désactive les effets de survol.
final bool enabled;

/// Facteur d'agrandissement.
///
/// `1.0` conserve la taille initiale.
/// `1.03` agrandit la carte de 3 %.
final double scale;

/// Déplacement vertical en pixels.
///
/// Une valeur négative déplace la carte vers le haut.
final double translateY;

/// Inclinaison de la carte en radians.
final double tilt;

/// Élévation appliquée à la carte au survol.
final double elevation;

const CardHoverEffect({
this.enabled = false,
this.scale = 1.03,
this.translateY = -4,
this.tilt = 0,
this.elevation = 8,
});

/// Effet de survol standard.
static const CardHoverEffect standard = CardHoverEffect();

/// Effet de survol accentué.
static const CardHoverEffect pronounced = CardHoverEffect(
enabled: true,
scale: 1.05,
translateY: -6,
tilt: 0,
elevation: 12,
);

/// Crée une copie en remplaçant uniquement les propriétés fournies.
CardHoverEffect copyWith({
bool? enabled,
double? scale,
double? translateY,
double? tilt,
double? elevation,
}) {
return CardHoverEffect(
enabled: enabled ?? this.enabled,
scale: scale ?? this.scale,
translateY: translateY ?? this.translateY,
tilt: tilt ?? this.tilt,
elevation: elevation ?? this.elevation,
);
}
}
