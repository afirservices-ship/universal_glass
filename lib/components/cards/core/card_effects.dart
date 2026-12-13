import 'package:flutter/material.dart';
import 'package:universal_glass/enums/glass_enums.dart';

import '../effects/card_animation_config.dart';
import '../effects/card_border_effect.dart';
import '../effects/card_glow_effect.dart';
import '../effects/card_hover_effect.dart';
import '../effects/card_overlay_effect.dart';
import '../effects/card_shadow_effect.dart';

/// Configuration générique et combinable des effets visuels d'une carte.
///
/// Cette classe centralise les configurations des différents effets.
/// Chaque effet est défini dans son propre fichier afin de faciliter
/// la maintenance et la réutilisation.
@immutable
class CardEffects {
// ===========================================================================
// INTERACTIONS
// ===========================================================================

/// Transformations appliquées lorsque la carte est survolée.
final CardHoverEffect hover;

// ===========================================================================
// EFFETS LUMINEUX
// ===========================================================================

/// Halo lumineux autour de la carte.
final CardGlowEffect glow;

// ===========================================================================
// BORDURE
// ===========================================================================

/// Configuration de la bordure.
final CardBorderEffect border;

// ===========================================================================
// OMBRE
// ===========================================================================

/// Ombre portée de la carte, indépendante de sa lueur.
final CardShadowEffect shadow;

// ===========================================================================
// VOILE VISUEL
// ===========================================================================

/// Voile superposé au contenu de la carte.
final CardOverlayEffect overlay;

// ===========================================================================
// ANIMATIONS
// ===========================================================================

/// Configuration des transitions animées.
final CardAnimationConfig animation;

// ===========================================================================
// INDICATEURS
// ===========================================================================

/// Affiche un indicateur de diffusion en direct.
final bool showLiveBadge;

/// Affiche une icône de lecture.
final bool showPlayIcon;

/// Affiche un badge de découverte.
final bool showDiscoverBadge;

/// Affiche une action permettant de suivre un profil.
final bool showFollowAction;

// ===========================================================================
// CONSTRUCTEUR
// ===========================================================================

const CardEffects({
this.hover = const CardHoverEffect(),
this.glow = const CardGlowEffect(),
this.border = const CardBorderEffect(),
this.shadow = const CardShadowEffect(),
this.overlay = const CardOverlayEffect(),
this.animation = const CardAnimationConfig(),
this.showLiveBadge = false,
this.showPlayIcon = false,
this.showDiscoverBadge = false,
this.showFollowAction = false,
});

// ===========================================================================
// COPIE AVEC MODIFICATIONS
// ===========================================================================

/// Crée une copie en remplaçant uniquement les propriétés fournies.
CardEffects copyWith({
CardHoverEffect? hover,
CardGlowEffect? glow,
CardBorderEffect? border,
CardShadowEffect? shadow,
CardOverlayEffect? overlay,
CardAnimationConfig? animation,
bool? showLiveBadge,
bool? showPlayIcon,
bool? showDiscoverBadge,
bool? showFollowAction,
}) {
return CardEffects(
hover: hover ?? this.hover,
glow: glow ?? this.glow,
border: border ?? this.border,
shadow: shadow ?? this.shadow,
overlay: overlay ?? this.overlay,
animation: animation ?? this.animation,
showLiveBadge: showLiveBadge ?? this.showLiveBadge,
showPlayIcon: showPlayIcon ?? this.showPlayIcon,
showDiscoverBadge: showDiscoverBadge ?? this.showDiscoverBadge,
showFollowAction: showFollowAction ?? this.showFollowAction,
);
}

// ===========================================================================
// PRESETS PAR STYLE
// ===========================================================================

/// Construit une configuration d'effets à partir d'un style de carte.
factory CardEffects.fromStyle(CardStyle style) {
switch (style) {
case CardStyle.standard:
return const CardEffects();


  case CardStyle.premium:
    return const CardEffects(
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
        spreadRadius: 0,
        offset: Offset(0, 6),
        elevation: 12,
      ),
      overlay: CardOverlayEffect(
        enabled: true,
        opacity: 0.18,
        onHoverOnly: true,
      ),
      showPlayIcon: true,
    );

  case CardStyle.live:
    return const CardEffects(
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
        blurRadius: 14,
        offset: Offset(0, 4),
        elevation: 8,
      ),
      showLiveBadge: true,
      showFollowAction: true,
    );

  case CardStyle.discover:
    return const CardEffects(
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
        blurRadius: 16,
        offset: Offset(0, 5),
        elevation: 10,
      ),
      showDiscoverBadge: true,
      showPlayIcon: true,
    );

  case CardStyle.product:
    return const CardEffects(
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
        blurRadius: 10,
        offset: Offset(0, 3),
        elevation: 6,
      ),
    );

  case CardStyle.property:
    return const CardEffects(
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
        elevation: 8,
      ),
    );

  case CardStyle.profile:
    return const CardEffects(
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
        blurRadius: 8,
        offset: Offset(0, 2),
        elevation: 4,
      ),
    );

  case CardStyle.statistic:
    return const CardEffects(
      hover: CardHoverEffect(
        enabled: true,
        translateY: -2,
        elevation: 6,
      ),
      shadow: CardShadowEffect(
        enabled: true,
        blurRadius: 12,
        offset: Offset(0, 4),
        elevation: 6,
      ),
    );

  case CardStyle.editorial:
    return const CardEffects(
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
        blurRadius: 10,
        offset: Offset(0, 3),
        elevation: 4,
      ),
    );

  case CardStyle.minimal:
    return const CardEffects();

  case CardStyle.featured:
    return const CardEffects(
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
        elevation: 14,
      ),
    );

  case CardStyle.custom:
    return const CardEffects();
}


}
}
