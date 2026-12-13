import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Configuration des effets visuels appliqués aux éléments d'un
/// [GlassCarousel].
///
/// Cette classe est indépendante de la navigation, de l'autoplay et du
/// [PageController].
///
/// Elle gère uniquement la présentation visuelle d'un élément à partir de
/// sa position relative dans le carousel.
///
/// Les effets disponibles sont :
///
/// - scale dynamique ;
/// - opacité dynamique ;
/// - rotation légère ;
/// - translation verticale ;
/// - profondeur ;
/// - glow ;
/// - effets au survol.
///
/// La valeur de [position] utilisée par [build] est généralement comprise
/// entre `-1.0` et `1.0` :
///
/// ```text
/// -1.0          0.0          +1.0
/// précédent     actif        suivant
/// ```
///
/// Exemple :
///
/// ```dart
/// GlassCarouselEffects(
///   inactiveScale: 0.88,
///   inactiveOpacity: 0.65,
///   glowEnabled: true,
///   hoverEnabled: true,
/// )
/// ```
class GlassCarouselEffects {
  const GlassCarouselEffects({
    this.enabled = true,
    this.activeScale = 1.0,
    this.inactiveScale = 0.90,
    this.activeOpacity = 1.0,
    this.inactiveOpacity = 0.68,
    this.maxRotation = 0.018,
    this.maxTranslationY = 8.0,
    this.elevation = 0.0,
    this.activeElevation = 8.0,
    this.glowEnabled = true,
    this.glowIntensity = 0.18,
    this.glowRadius = 24.0,
    this.glowSpread = 0.0,
    this.hoverEnabled = true,
    this.hoverScale = 1.015,
    this.hoverElevation = 10.0,
    this.hoverTilt = 0.015,
    this.clipBehavior = Clip.none,
  });

  /// Active ou désactive tous les effets.
  final bool enabled;

  /// Scale de l'élément actif.
  final double activeScale;

  /// Scale des éléments éloignés.
  final double inactiveScale;

  /// Opacité de l'élément actif.
  final double activeOpacity;

  /// Opacité des éléments éloignés.
  final double inactiveOpacity;

  /// Rotation maximale en radians.
  final double maxRotation;

  /// Translation verticale maximale.
  final double maxTranslationY;

  /// Élévation logique de base des éléments.
  ///
  /// Cette valeur est conservée dans la configuration pour permettre une
  /// future intégration avec le renderer Glass.
  ///
  /// [GlassCarouselEffects] ne crée cependant pas de [Material] uniquement
  /// pour produire cette élévation.
  final double elevation;

  /// Élévation logique de l'élément actif.
  final double activeElevation;

  /// Active le glow de l'élément actif.
  final bool glowEnabled;

  /// Intensité maximale du glow.
  final double glowIntensity;

  /// Rayon du glow.
  final double glowRadius;

  /// Extension du glow.
  final double glowSpread;

  /// Active les effets au survol.
  final bool hoverEnabled;

  /// Scale supplémentaire appliqué au survol.
  final double hoverScale;

  /// Élévation logique supplémentaire au survol.
  final double hoverElevation;

  /// Inclinaison supplémentaire au survol en radians.
  final double hoverTilt;

  /// Clipping appliqué au conteneur des effets.
  final Clip clipBehavior;

  /// Configuration désactivant tous les effets.
  static const GlassCarouselEffects none = GlassCarouselEffects(
    enabled: false,
    glowEnabled: false,
    hoverEnabled: false,
    elevation: 0.0,
    activeElevation: 0.0,
  );

  /// Configuration équilibrée pour une interface Glass.
  static const GlassCarouselEffects balanced = GlassCarouselEffects();

  /// Configuration plus spectaculaire.
  static const GlassCarouselEffects premium = GlassCarouselEffects(
    activeScale: 1.0,
    inactiveScale: 0.86,
    activeOpacity: 1.0,
    inactiveOpacity: 0.58,
    maxRotation: 0.025,
    maxTranslationY: 12.0,
    elevation: 2.0,
    activeElevation: 14.0,
    glowEnabled: true,
    glowIntensity: 0.24,
    glowRadius: 30.0,
    hoverEnabled: true,
    hoverScale: 1.02,
    hoverElevation: 16.0,
    hoverTilt: 0.02,
  );

  /// Construit les effets visuels autour de [child].
  ///
  /// [position] représente la position relative de l'élément dans le
  /// carousel.
  ///
  /// [accentColor] est utilisée uniquement pour le glow.
  ///
  /// [isHovered] permet d'appliquer les effets supplémentaires de survol.
  Widget build({
    required Widget child,
    required double position,
    required Color accentColor,
    bool isHovered = false,
  }) {
    if (!enabled) {
      return child;
    }

    final double normalizedPosition = _normalizedPosition(position);

    final double activeFactor = proximity(position);

    final double scale = interpolate(
      inactiveScale,
      activeScale,
      position,
    );

    final double opacity = interpolate(
      inactiveOpacity,
      activeOpacity,
      position,
    );

    final double rotation = rotationFor(
      position,
      maxRotation,
    );

    final double translationY =
        normalizedPosition * maxTranslationY;

    final bool hovered =
        isHovered && hoverEnabled;

    final double effectiveScale =
        scale * (hovered ? hoverScale : 1.0);

    final double effectiveRotation =
        rotation + (hovered ? hoverTilt : 0.0);

    final bool showGlow =
        glowEnabled && activeFactor > 0.75;

    Widget result = Transform.translate(
      offset: Offset(
        0.0,
        translationY,
      ),
      child: Transform.rotate(
        angle: effectiveRotation,
        child: Transform.scale(
          scale: effectiveScale,
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );

    result = Opacity(
      opacity: opacity.clamp(0.0, 1.0),
      child: result,
    );

    if (showGlow) {
      result = _buildGlow(
        child: result,
        accentColor: accentColor,
        activeFactor: activeFactor,
      );
    }

    return ClipRect(
      clipBehavior: clipBehavior,
      child: result,
    );
  }

  /// Construit le glow dynamique.
  Widget _buildGlow({
    required Widget child,
    required Color accentColor,
    required double activeFactor,
  }) {
    final double glowAlpha = (
      glowIntensity * activeFactor
    ).clamp(0.0, 1.0);

    return DecoratedBox(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: glowColor(
              accentColor,
              glowAlpha,
            ),
            blurRadius: glowRadius,
            spreadRadius: glowSpread,
          ),
        ],
      ),
      child: child,
    );
  }

  /// Normalise une position dans `[0, 1]`.
  static double _normalizedPosition(
    double position,
  ) {
    return position.abs().clamp(0.0, 1.0).toDouble();
  }

  /// Retourne la proximité de l'élément actif.
  ///
  /// ```text
  /// position = 0.0  → 1.0
  /// position = 0.5  → 0.5
  /// position = 1.0  → 0.0
  /// ```
  static double proximity(
    double position,
  ) {
    return 1.0 - _normalizedPosition(position);
  }

  /// Retourne la rotation correspondant à [position].
  static double rotationFor(
    double position,
    double maxRotation,
  ) {
    final double normalized =
        position.clamp(-1.0, 1.0).toDouble();

    return normalized * maxRotation;
  }

  /// Interpole une valeur entre [from] et [to].
  ///
  /// La progression est déterminée par la proximité avec l'élément actif.
  static double interpolate(
    double from,
    double to,
    double position,
  ) {
    final double t = proximity(position);

    return from + (to - from) * t;
  }

  /// Retourne une couleur avec une opacité correspondant à [intensity].
  static Color glowColor(
    Color color,
    double intensity,
  ) {
    return color.withValues(
      alpha: intensity.clamp(0.0, 1.0),
    );
  }

  /// Retourne une intensité de profondeur comprise entre `0` et `1`.
  static double depth(
    double position,
  ) {
    return math.max(
      0.0,
      proximity(position),
    );
  }
}