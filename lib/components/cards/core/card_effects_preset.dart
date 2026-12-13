import 'dart:ui';

import 'package:universal_glass/enums/glass_enums.dart';

import '../effects/card_border_effect.dart';
import '../effects/card_glow_effect.dart';
import '../effects/card_hover_effect.dart';
import '../effects/card_overlay_effect.dart';
import '../effects/card_shadow_effect.dart';
import 'card_effects.dart';

// ============================================================================
// CARD EFFECTS PRESETS
// ============================================================================

/// Presets réutilisables pour les cartes.
///
/// Chaque preset retourne une configuration immuable de [CardEffects].
///
/// Exemple :
///
/// `dart
/// final CardEffects effects = CardEffectsPreset.discover;
///
/// GenericCard(
///   title: 'Découverte du Burkina',
///   effects: effects,
/// );
/// `
abstract final class CardEffectsPreset {
CardEffectsPreset._();

// --------------------------------------------------------------------------
// STANDARD
// --------------------------------------------------------------------------

/// Configuration standard sans effets supplémentaires.
static const CardEffects standard = CardEffects();

// --------------------------------------------------------------------------
// PREMIUM
// --------------------------------------------------------------------------

/// Carte premium avec zoom, lueur, ombre et voile au survol.
static const CardEffects premium = CardEffects(
hover: CardHoverEffect(
enabled: true,
scale: 1.04,
translateY: -4,
elevation: 12,
),
glow: CardGlowEffect(
enabled: true,
intensity: 0.55,
blurRadius: 24,
),
shadow: CardShadowEffect(
enabled: true,
blurRadius: 20,
spreadRadius: 1,
offset: Offset(0, 6),
elevation: 8,
),
overlay: CardOverlayEffect(
enabled: true,
opacity: 0.18,
onHoverOnly: true,
),
showPlayIcon: true,
);

// --------------------------------------------------------------------------
// LIVE
// --------------------------------------------------------------------------

/// Carte de contenu diffusé en direct.
static const CardEffects live = CardEffects(
hover: CardHoverEffect(
enabled: true,
scale: 1.025,
translateY: -2,
elevation: 8,
),
glow: CardGlowEffect(
enabled: true,
intensity: 0.4,
blurRadius: 18,
),
shadow: CardShadowEffect(
enabled: true,
blurRadius: 16,
offset: Offset(0, 4),
elevation: 6,
),
showLiveBadge: true,
showFollowAction: true,
);

// --------------------------------------------------------------------------
// DISCOVER
// --------------------------------------------------------------------------

/// Carte de découverte.
static const CardEffects discover = CardEffects(
hover: CardHoverEffect(
enabled: true,
scale: 1.04,
translateY: -3,
elevation: 10,
),
glow: CardGlowEffect(
enabled: true,
intensity: 0.3,
blurRadius: 16,
),
shadow: CardShadowEffect(
enabled: true,
blurRadius: 18,
offset: Offset(0, 5),
elevation: 7,
),
showDiscoverBadge: true,
showPlayIcon: true,
);

// --------------------------------------------------------------------------
// PRODUCT
// --------------------------------------------------------------------------

/// Carte de produit.
static const CardEffects product = CardEffects(
hover: CardHoverEffect(
enabled: true,
scale: 1.025,
translateY: -3,
elevation: 6,
),
border: CardBorderEffect(
enabled: true,
width: 1,
),
shadow: CardShadowEffect(
enabled: true,
blurRadius: 12,
offset: Offset(0, 3),
elevation: 4,
),
);

// --------------------------------------------------------------------------
// PROPERTY
// --------------------------------------------------------------------------

/// Carte immobilière.
static const CardEffects property = CardEffects(
hover: CardHoverEffect(
enabled: true,
scale: 1.025,
translateY: -3,
elevation: 8,
),
glow: CardGlowEffect(
enabled: true,
intensity: 0.2,
blurRadius: 14,
),
shadow: CardShadowEffect(
enabled: true,
blurRadius: 16,
offset: Offset(0, 5),
elevation: 5,
),
);

// --------------------------------------------------------------------------
// PROFILE
// --------------------------------------------------------------------------

/// Carte de profil.
static const CardEffects profile = CardEffects(
hover: CardHoverEffect(
enabled: true,
scale: 1.015,
translateY: -2,
elevation: 4,
),
border: CardBorderEffect(
enabled: true,
width: 1,
),
shadow: CardShadowEffect(
enabled: true,
blurRadius: 10,
offset: Offset(0, 2),
elevation: 3,
),
);

// --------------------------------------------------------------------------
// STATISTIC
// --------------------------------------------------------------------------

/// Carte statistique.
static const CardEffects statistic = CardEffects(
hover: CardHoverEffect(
enabled: true,
translateY: -2,
elevation: 6,
),
shadow: CardShadowEffect(
enabled: true,
blurRadius: 12,
offset: Offset(0, 3),
elevation: 4,
),
);

// --------------------------------------------------------------------------
// EDITORIAL
// --------------------------------------------------------------------------

/// Carte éditoriale avec voile au survol.
static const CardEffects editorial = CardEffects(
hover: CardHoverEffect(
enabled: true,
scale: 1.015,
translateY: -2,
elevation: 4,
),
overlay: CardOverlayEffect(
enabled: true,
opacity: 0.12,
onHoverOnly: true,
),
shadow: CardShadowEffect(
enabled: true,
blurRadius: 12,
offset: Offset(0, 3),
elevation: 4,
),
);

// --------------------------------------------------------------------------
// MINIMAL
// --------------------------------------------------------------------------

/// Carte minimaliste, sans effets supplémentaires.
static const CardEffects minimal = CardEffects();

// --------------------------------------------------------------------------
// FEATURED
// --------------------------------------------------------------------------

/// Carte mise en avant.
static const CardEffects featured = CardEffects(
hover: CardHoverEffect(
enabled: true,
scale: 1.04,
translateY: -5,
elevation: 14,
),
glow: CardGlowEffect(
enabled: true,
intensity: 0.45,
blurRadius: 26,
),
border: CardBorderEffect(
enabled: true,
width: 1.5,
),
shadow: CardShadowEffect(
enabled: true,
blurRadius: 24,
spreadRadius: 1,
offset: Offset(0, 8),
elevation: 10,
),
);

// --------------------------------------------------------------------------
// CUSTOM
// --------------------------------------------------------------------------

/// Configuration neutre destinée à être personnalisée.
static const CardEffects custom = CardEffects();

// --------------------------------------------------------------------------
// FACTORY
// --------------------------------------------------------------------------

/// Retourne le preset correspondant au style fourni.
static CardEffects fromStyle(CardStyle style) {
switch (style) {
case CardStyle.standard:
return standard;


  case CardStyle.premium:
    return premium;

  case CardStyle.live:
    return live;

  case CardStyle.discover:
    return discover;

  case CardStyle.product:
    return product;

  case CardStyle.property:
    return property;

  case CardStyle.profile:
    return profile;

  case CardStyle.statistic:
    return statistic;

  case CardStyle.editorial:
    return editorial;

  case CardStyle.minimal:
    return minimal;

  case CardStyle.featured:
    return featured;

  case CardStyle.custom:
    return custom;
}


}
}
