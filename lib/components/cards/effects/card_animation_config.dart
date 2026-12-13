
import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

/// Configuration d'une animation individuelle de carte.
///
/// Chaque animation peut disposer de sa propre durée, de sa propre courbe
/// et d'un délai avant son démarrage.
@immutable
class CardAnimationSpec {
  /// Durée de l'animation.
  final Duration duration;

  /// Courbe de l'animation.
  final Curve curve;

  /// Délai avant le démarrage.
  final Duration delay;

  const CardAnimationSpec({
    this.duration = const Duration(milliseconds: 220),
    this.curve = Curves.easeOutCubic,
    this.delay = Duration.zero,
  });

  /// Animation instantanée.
  static const CardAnimationSpec none = CardAnimationSpec(
    duration: Duration.zero,
    curve: Curves.linear,
  );

  /// Animation rapide.
  static const CardAnimationSpec fast = CardAnimationSpec(
    duration: Duration(milliseconds: 140),
    curve: Curves.easeOut,
  );

  /// Animation standard.
  static const CardAnimationSpec standard = CardAnimationSpec();

  /// Animation lente et progressive.
  static const CardAnimationSpec slow = CardAnimationSpec(
    duration: Duration(milliseconds: 420),
    curve: Curves.easeInOutCubic,
  );

  CardAnimationSpec copyWith({
    Duration? duration,
    Curve? curve,
    Duration? delay,
  }) {
    return CardAnimationSpec(
      duration: duration ?? this.duration,
      curve: curve ?? this.curve,
      delay: delay ?? this.delay,
    );
  }

  /// Résout la durée en fonction des préférences d'accessibilité.
  Duration resolveDuration({
    required bool disableAnimations,
    bool respectReducedMotion = true,
  }) {
    if (respectReducedMotion && disableAnimations) {
      return Duration.zero;
    }

    return duration;
  }
}

/// Configuration des animations des composants de carte.
///
/// Chaque famille d'effets peut être animée indépendamment :
///
/// - survol ;
/// - échelle ;
/// - translation ;
/// - inclinaison ;
/// - élévation ;
/// - brillance ;
/// - ombre ;
/// - bordure ;
/// - superposition ;
/// - apparition et disparition ;
/// - badges et icônes.
///
/// Cette classe décrit les paramètres d'animation. Le rendu effectif
/// doit utiliser ces paramètres dans les widgets ou les renderers.
@immutable
class CardAnimationConfig {
  /// Respecte les préférences système de réduction des animations.
  final bool respectReducedMotion;

  /// Animation générale de survol.
  final CardAnimationSpec hover;

  /// Animation de mise à l'échelle.
  final CardAnimationSpec scale;

  /// Animation de translation.
  final CardAnimationSpec translation;

  /// Animation d'inclinaison.
  final CardAnimationSpec tilt;

  /// Animation de l'élévation.
  final CardAnimationSpec elevation;

  /// Animation de brillance.
  final CardAnimationSpec glow;

  /// Animation de l'ombre.
  final CardAnimationSpec shadow;

  /// Animation de la bordure.
  final CardAnimationSpec border;

  /// Animation de superposition.
  final CardAnimationSpec overlay;

  /// Animation d'apparition.
  final CardAnimationSpec entrance;

  /// Animation de disparition.
  final CardAnimationSpec exit;

  /// Animation des badges.
  final CardAnimationSpec badge;

  /// Animation de l'icône de lecture.
  final CardAnimationSpec playIcon;

  const CardAnimationConfig({
    this.respectReducedMotion = true,
    this.hover = const CardAnimationSpec(
      duration: Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    ),
    this.scale = const CardAnimationSpec(
      duration: Duration(milliseconds: 200),
      curve: Curves.easeOutBack,
    ),
    this.translation = const CardAnimationSpec(
      duration: Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    ),
    this.tilt = const CardAnimationSpec(
      duration: Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    ),
    this.elevation = const CardAnimationSpec(
      duration: Duration(milliseconds: 220),
      curve: Curves.easeOut,
    ),
    this.glow = const CardAnimationSpec(
      duration: Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    ),
    this.shadow = const CardAnimationSpec(
      duration: Duration(milliseconds: 240),
      curve: Curves.easeOut,
    ),
    this.border = const CardAnimationSpec(
      duration: Duration(milliseconds: 180),
      curve: Curves.easeInOut,
    ),
    this.overlay = const CardAnimationSpec(
      duration: Duration(milliseconds: 200),
      curve: Curves.easeInOut,
    ),
    this.entrance = const CardAnimationSpec(
      duration: Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
    ),
    this.exit = const CardAnimationSpec(
      duration: Duration(milliseconds: 180),
      curve: Curves.easeInCubic,
    ),
    this.badge = const CardAnimationSpec(
      duration: Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
    ),
    this.playIcon = const CardAnimationSpec(
      duration: Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
    ),
  });

  /// Désactive toutes les animations.
  static const CardAnimationConfig none = CardAnimationConfig(
    respectReducedMotion: true,
    hover: CardAnimationSpec.none,
    scale: CardAnimationSpec.none,
    translation: CardAnimationSpec.none,
    tilt: CardAnimationSpec.none,
    elevation: CardAnimationSpec.none,
    glow: CardAnimationSpec.none,
    shadow: CardAnimationSpec.none,
    border: CardAnimationSpec.none,
    overlay: CardAnimationSpec.none,
    entrance: CardAnimationSpec.none,
    exit: CardAnimationSpec.none,
    badge: CardAnimationSpec.none,
    playIcon: CardAnimationSpec.none,
  );

  /// Configuration équilibrée pour les cartes classiques.
  static const CardAnimationConfig standard = CardAnimationConfig();

  /// Configuration plus dynamique pour les cartes mises en avant.
  static const CardAnimationConfig expressive = CardAnimationConfig(
    hover: CardAnimationSpec(
      duration: Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    ),
    scale: CardAnimationSpec(
      duration: Duration(milliseconds: 260),
      curve: Curves.easeOutBack,
    ),
    translation: CardAnimationSpec(
      duration: Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    ),
    tilt: CardAnimationSpec(
      duration: Duration(milliseconds: 320),
      curve: Curves.easeOutBack,
    ),
    elevation: CardAnimationSpec(
      duration: Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    ),
    glow: CardAnimationSpec(
      duration: Duration(milliseconds: 380),
      curve: Curves.easeInOutCubic,
    ),
    shadow: CardAnimationSpec(
      duration: Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    ),
    border: CardAnimationSpec(
      duration: Duration(milliseconds: 240),
      curve: Curves.easeInOutCubic,
    ),
    overlay: CardAnimationSpec(
      duration: Duration(milliseconds: 280),
      curve: Curves.easeInOutCubic,
    ),
    entrance: CardAnimationSpec(
      duration: Duration(milliseconds: 520),
      curve: Curves.easeOutBack,
    ),
    exit: CardAnimationSpec(
      duration: Duration(milliseconds: 220),
      curve: Curves.easeInCubic,
    ),
    badge: CardAnimationSpec(
      duration: Duration(milliseconds: 300),
      curve: Curves.easeOutBack,
    ),
    playIcon: CardAnimationSpec(
      duration: Duration(milliseconds: 260),
      curve: Curves.easeOutBack,
    ),
  );

  /// Durée générale, conservée pour faciliter la migration.
  ///
  /// Elle correspond à la durée de l'animation de survol.
  Duration get duration => hover.duration;

  /// Courbe générale, conservée pour faciliter la migration.
  ///
  /// Elle correspond à la courbe de l'animation de survol.
  Curve get curve => hover.curve;

  CardAnimationConfig copyWith({
    bool? respectReducedMotion,
    CardAnimationSpec? hover,
    CardAnimationSpec? scale,
    CardAnimationSpec? translation,
    CardAnimationSpec? tilt,
    CardAnimationSpec? elevation,
    CardAnimationSpec? glow,
    CardAnimationSpec? shadow,
    CardAnimationSpec? border,
    CardAnimationSpec? overlay,
    CardAnimationSpec? entrance,
    CardAnimationSpec? exit,
    CardAnimationSpec? badge,
    CardAnimationSpec? playIcon,
    Duration? duration,
    Curve? curve,
  }) {
    return CardAnimationConfig(
      respectReducedMotion:
          respectReducedMotion ?? this.respectReducedMotion,
      hover: this.hover.copyWith(
        duration: duration,
        curve: curve,
      ).copyWith(
        // Une valeur spécifique remplace la valeur héritée.
        duration: hover?.duration ?? duration ?? this.hover.duration,
        curve: hover?.curve ?? curve ?? this.hover.curve,
        delay: hover?.delay ?? this.hover.delay,
      ),
      scale: scale ?? this.scale,
      translation: translation ?? this.translation,
      tilt: tilt ?? this.tilt,
      elevation: elevation ?? this.elevation,
      glow: glow ?? this.glow,
      shadow: shadow ?? this.shadow,
      border: border ?? this.border,
      overlay: overlay ?? this.overlay,
      entrance: entrance ?? this.entrance,
      exit: exit ?? this.exit,
      badge: badge ?? this.badge,
      playIcon: playIcon ?? this.playIcon,
    );
  }

  /// Résout la durée d'une animation donnée.
  Duration resolveDuration(
    CardAnimationSpec spec, {
    required bool disableAnimations,
  }) {
    return spec.resolveDuration(
      disableAnimations: disableAnimations,
      respectReducedMotion: respectReducedMotion,
    );
  }
}

