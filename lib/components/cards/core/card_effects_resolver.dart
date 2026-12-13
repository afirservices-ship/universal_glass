
import 'package:flutter/material.dart';

import '../effects/card_animation_config.dart';
import '../effects/card_border_effect.dart';
import '../effects/card_glow_effect.dart';
import '../effects/card_hover_effect.dart';
import '../effects/card_overlay_effect.dart';
import '../effects/card_shadow_effect.dart';
import 'card_effects.dart';

// ============================================================================
// RESOLVED CARD EFFECTS
// ============================================================================

/// Configuration des effets d'une carte après résolution.
///
/// Les paramètres d'animation restent accessibles individuellement
/// via [animation].
@immutable
class ResolvedCardEffects {
  /// Configuration du survol.
  final CardHoverEffect hover;

  /// Configuration lumineuse.
  final CardGlowEffect glow;

  /// Configuration de la bordure.
  final CardBorderEffect border;

  /// Configuration de l'ombre.
  final CardShadowEffect shadow;

  /// Configuration du voile.
  final CardOverlayEffect overlay;

  /// Configuration détaillée des animations.
  final CardAnimationConfig animation;

  /// Indique si le survol est effectivement actif.
  final bool hoverEnabled;

  /// Indique si le zoom doit être appliqué.
  final bool scaleEnabled;

  /// Indique si le déplacement doit être appliqué.
  final bool translationEnabled;

  /// Indique si l'élévation au survol doit être appliquée.
  final bool elevationEnabled;

  /// Indique si la lueur doit être affichée.
  final bool glowEnabled;

  /// Indique si la bordure doit être affichée.
  final bool borderEnabled;

  /// Indique si l'ombre doit être affichée.
  final bool shadowEnabled;

  /// Indique si le voile doit être affiché.
  final bool overlayVisible;

  /// Indique si le badge DIRECT doit être affiché.
  final bool showLiveBadge;

  /// Indique si le bouton de lecture doit être affiché.
  final bool showPlayIcon;

  /// Indique si le badge DÉCOUVRIR doit être affiché.
  final bool showDiscoverBadge;

  /// Indique si l'action Suivre doit être affichée.
  final bool showFollowAction;

  /// Durée effective de l'animation de survol.
  ///
  /// Conservée pour compatibilité avec le code existant.
  final Duration effectiveDuration;

  /// Courbe de l'animation de survol.
  ///
  /// Conservée pour compatibilité avec le code existant.
  final Curve effectiveCurve;

  const ResolvedCardEffects({
    required this.hover,
    required this.glow,
    required this.border,
    required this.shadow,
    required this.overlay,
    required this.animation,
    required this.hoverEnabled,
    required this.scaleEnabled,
    required this.translationEnabled,
    required this.elevationEnabled,
    required this.glowEnabled,
    required this.borderEnabled,
    required this.shadowEnabled,
    required this.overlayVisible,
    required this.showLiveBadge,
    required this.showPlayIcon,
    required this.showDiscoverBadge,
    required this.showFollowAction,
    required this.effectiveDuration,
    required this.effectiveCurve,
  });

  /// Résout la durée d'une animation spécifique.
  ///
  /// Chaque effet peut utiliser sa propre durée tout en respectant
  /// les préférences d'accessibilité.
  Duration durationFor(
    CardAnimationSpec spec, {
    required bool disableAnimations,
  }) {
    return animation.resolveDuration(
      spec,
      disableAnimations: disableAnimations,
    );
  }
}

// ============================================================================
// CARD EFFECTS RESOLVER
// ============================================================================

/// Résout la configuration des effets d'une carte.
///
/// Cette classe sépare les règles d'application des effets de leur rendu.
/// Elle ne dépend d'aucun modèle métier.
abstract final class CardEffectsResolver {
  CardEffectsResolver._();

  /// Résout les effets à appliquer à une carte.
  ///
  /// [effects] Configuration initiale.
  ///
  /// [isMobileDevice] Indique si l'appareil est considéré comme mobile.
  ///
  /// [isHovered] Indique si le pointeur survole actuellement la carte.
  ///
  /// [disableAnimations] Indique si le système demande de réduire
  /// les animations.
  static ResolvedCardEffects resolve({
    required CardEffects effects,
    required bool isMobileDevice,
    required bool isHovered,
    required bool disableAnimations,
  }) {
    final CardHoverEffect hover = effects.hover;
    final CardGlowEffect glow = effects.glow;
    final CardBorderEffect border = effects.border;
    final CardShadowEffect shadow = effects.shadow;
    final CardOverlayEffect overlay = effects.overlay;
    final CardAnimationConfig animation = effects.animation;

    // ------------------------------------------------------------------------
    // SURVOL
    // ------------------------------------------------------------------------

    // Les interactions dépendant du pointeur sont désactivées sur mobile.
    final bool effectiveHover = hover.enabled && !isMobileDevice;

    final bool scaleEnabled =
        effectiveHover && hover.scale != 1.0;

    final bool translationEnabled =
        effectiveHover && hover.translateY != 0.0;

    final bool elevationEnabled =
        effectiveHover && hover.elevation > 0.0;

    // ------------------------------------------------------------------------
    // ANIMATION PRINCIPALE — COMPATIBILITÉ
    // ------------------------------------------------------------------------

    // Les anciens consommateurs peuvent encore utiliser ces propriétés.
    // Les nouveaux renderers doivent préférer les spécifications individuelles.
    final Duration effectiveDuration = animation.resolveDuration(
      animation.hover,
      disableAnimations: disableAnimations,
    );

    final Curve effectiveCurve = animation.hover.curve;

    // ------------------------------------------------------------------------
    // VOILE
    // ------------------------------------------------------------------------

    final bool overlayVisible = overlay.enabled &&
        (!overlay.onHoverOnly || (effectiveHover && isHovered));

    // ------------------------------------------------------------------------
    // RÉSULTAT
    // ------------------------------------------------------------------------

    return ResolvedCardEffects(
      hover: hover,
      glow: glow,
      border: border,
      shadow: shadow,
      overlay: overlay,
      animation: animation,
      hoverEnabled: effectiveHover,
      scaleEnabled: scaleEnabled,
      translationEnabled: translationEnabled,
      elevationEnabled: elevationEnabled,
      glowEnabled: glow.enabled,
      borderEnabled: border.enabled,
      shadowEnabled: shadow.enabled,
      overlayVisible: overlayVisible,
      showLiveBadge: effects.showLiveBadge,
      showPlayIcon: effects.showPlayIcon,
      showDiscoverBadge: effects.showDiscoverBadge,
      showFollowAction: effects.showFollowAction,
      effectiveDuration: effectiveDuration,
      effectiveCurve: effectiveCurve,
    );
  }
}

