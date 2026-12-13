
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Types d'animations disponibles pour [GlassCarousel].
///
/// La position relative de chaque page est définie ainsi :
///
/// - `0.0` : page active ;
/// - `-1.0` : page précédente ;
/// - `1.0` : page suivante.
///
/// Les valeurs intermédiaires produisent des transitions fluides.
enum GlassCarouselAnimationType {
  /// Aucun effet supplémentaire.
  none,

  /// Fondu progressif.
  fade,

  /// Réduction et agrandissement.
  zoom,

  /// Déplacement horizontal.
  slide,

  /// Rotation 3D façon cube.
  cube,

  /// Rotation autour de l'axe Z.
  rotate,

  /// Rotation 3D autour de l'axe Y.
  flip,

  /// Profondeur, réduction et opacité.
  depth,

  /// Empilement avec translation et réduction.
  stack,

  /// Effet Cover Flow.
  coverflow,

  /// Translation horizontale avec réduction légère.
  parallax,

  /// Fondu combiné à un zoom.
  fadeZoom,

  /// Rotation pendulaire.
  swing,

  /// Flou progressif selon la distance au centre.
  blur,

  /// Zoom avec courbe élastique.
  elastic,

  /// Déplacement vertical.
  vertical,

  /// Déplacement diagonal.
  diagonal,

  /// Inclinaison 3D selon les axes X et Y.
  tilt,

  /// Profondeur combinée à une rotation 3D.
  depthRotation,

  /// Mise au point progressive.
  focus,

  /// Rotation alternée autour de l'axe Y.
  flipAlternate,
}

/// Utilitaire centralisant les animations visuelles du carousel.
///
/// Cette classe transforme chaque page en fonction de sa position.
///
/// Elle ne gère pas le PageController, l'autoplay ou la navigation.
///
/// Exemple :
///
/// ```dart
/// final Widget animatedChild = GlassCarouselAnimation.buildTransition(
///   type: GlassCarouselAnimationType.coverflow,
///   position: position,
///   child: card,
/// );
/// ```
class GlassCarouselAnimation {
  const GlassCarouselAnimation._();

  /// Applique une animation à un élément du carousel.
  ///
  /// [position] indique la position relative de la page.
  ///
  /// [slideDistance] contrôle la distance des translations.
  ///
  /// [zoomMinScale] définit l'échelle minimale des pages éloignées.
  ///
  /// [perspective] contrôle la perspective des transformations 3D.
  ///
  /// [rotation] définit l'intensité des rotations.
  ///
  /// [blurSigma] définit l'intensité maximale du flou.
  ///
  /// [verticalDistance] contrôle les translations verticales.
  static Widget buildTransition({
    required GlassCarouselAnimationType type,
    required double position,
    required Widget child,
    double slideDistance = 80.0,
    double zoomMinScale = 0.82,
    double perspective = 0.0015,
    double rotation = 0.20,
    double blurSigma = 5.0,
    double verticalDistance = 45.0,
  }) {
    final double p = position.clamp(-1.0, 1.0).toDouble();
    final double distance = p.abs();
    final double focus = _inverseAbs(p);

    final double safeMinScale =
        zoomMinScale.clamp(0.1, 1.0).toDouble();

    final double safePerspective =
        perspective.clamp(0.00001, 0.01).toDouble();

    final double safeBlur =
        blurSigma.clamp(0.0, 20.0).toDouble();

    switch (type) {
      case GlassCarouselAnimationType.none:
        return child;

      case GlassCarouselAnimationType.fade:
        return _opacity(child, focus);

      case GlassCarouselAnimationType.zoom:
        return _scaleOpacity(
          child,
          scale: _lerp(1.0, safeMinScale, distance),
          opacity: _lerp(1.0, 0.45, distance),
        );

      case GlassCarouselAnimationType.slide:
        return _translate(
          child,
          Offset(p * slideDistance, 0.0),
        );

      case GlassCarouselAnimationType.cube:
        return _cube(
          child,
          p,
          safePerspective,
        );

      case GlassCarouselAnimationType.rotate:
        return Transform.rotate(
          angle: p * rotation,
          child: _opacity(child, _lerp(1.0, 0.55, distance)),
        );

      case GlassCarouselAnimationType.flip:
        return _flip(
          child,
          p,
          safePerspective,
        );

      case GlassCarouselAnimationType.depth:
        return _depth(
          child,
          p,
          minScale: safeMinScale,
        );

      case GlassCarouselAnimationType.stack:
        return _stack(
          child,
          p,
          minScale: safeMinScale,
          distance: slideDistance,
        );

      case GlassCarouselAnimationType.coverflow:
        return _coverflow(
          child,
          p,
          safePerspective,
        );

      case GlassCarouselAnimationType.parallax:
        return _parallax(
          child,
          p,
          distance: slideDistance,
        );

      case GlassCarouselAnimationType.fadeZoom:
        return _fadeZoom(
          child,
          p,
          minScale: safeMinScale,
        );

      case GlassCarouselAnimationType.swing:
        return _swing(
          child,
          p,
          rotation: rotation,
        );

      case GlassCarouselAnimationType.blur:
        return _blur(
          child,
          p,
          sigma: safeBlur,
        );

      case GlassCarouselAnimationType.elastic:
        return _elastic(
          child,
          p,
          minScale: safeMinScale,
        );

      case GlassCarouselAnimationType.vertical:
        return _vertical(
          child,
          p,
          distance: verticalDistance,
        );

      case GlassCarouselAnimationType.diagonal:
        return _translate(
          child,
          Offset(
            p * slideDistance * 0.7,
            distance * verticalDistance * (p.isNegative ? -1.0 : 1.0),
          ),
        );

      case GlassCarouselAnimationType.tilt:
        return _tilt(
          child,
          p,
          perspective: safePerspective,
          rotation: rotation,
        );

      case GlassCarouselAnimationType.depthRotation:
        return _depthRotation(
          child,
          p,
          perspective: safePerspective,
          minScale: safeMinScale,
          rotation: rotation,
        );

      case GlassCarouselAnimationType.focus:
        return _focus(
          child,
          p,
          minScale: safeMinScale,
        );

      case GlassCarouselAnimationType.flipAlternate:
  return _flipAlternate(
    child,
    p,
    safePerspective,
  );
    }
  }

  // ===========================================================================
  // FADE
  // ===========================================================================

  static Widget _opacity(
    Widget child,
    double opacity,
  ) {
    return Opacity(
      opacity: opacity.clamp(0.0, 1.0).toDouble(),
      child: child,
    );
  }

  // ===========================================================================
  // SCALE + OPACITY
  // ===========================================================================

  static Widget _scaleOpacity(
    Widget child, {
    required double scale,
    required double opacity,
  }) {
    return Transform.scale(
      scale: scale,
      child: _opacity(child, opacity),
    );
  }

  // ===========================================================================
  // TRANSLATION
  // ===========================================================================

  static Widget _translate(
    Widget child,
    Offset offset,
  ) {
    return Transform.translate(
      offset: offset,
      child: child,
    );
  }

  // ===========================================================================
  // CUBE
  // ===========================================================================

  static Widget _cube(
    Widget child,
    double position,
    double perspective,
  ) {
    final Matrix4 matrix = Matrix4.identity()
      ..setEntry(3, 2, perspective)
      ..rotateY(position * math.pi / 2);

    return Transform(
      alignment: position > 0
          ? Alignment.centerLeft
          : Alignment.centerRight,
      transform: matrix,
      child: child,
    );
  }

  // ===========================================================================
  // FLIP
  // ===========================================================================

  static Widget _flip(
    Widget child,
    double position,
    double perspective,
  ) {
    final Matrix4 matrix = Matrix4.identity()
      ..setEntry(3, 2, perspective)
      ..rotateY(position * math.pi);

    return Transform(
      alignment: Alignment.center,
      transform: matrix,
      child: _opacity(
        child,
        _lerp(1.0, 0.25, position.abs()),
      ),
    );
  }

  // ===========================================================================
  // DEPTH
  // ===========================================================================

  static Widget _depth(
    Widget child,
    double position, {
    required double minScale,
  }) {
    final double distance = position.abs();

    final double scale = _lerp(
      1.0,
      minScale,
      distance,
    );

    final double opacity = _lerp(
      1.0,
      0.30,
      distance,
    );

    return Transform.translate(
      offset: Offset(position * 30.0, 0.0),
      child: _scaleOpacity(
        child,
        scale: scale,
        opacity: opacity,
      ),
    );
  }

  // ===========================================================================
  // STACK
  // ===========================================================================

  static Widget _stack(
    Widget child,
    double position, {
    required double minScale,
    required double distance,
  }) {
    final double absPosition = position.abs();

    return Transform.translate(
      offset: Offset(position * distance * 0.35, 0.0),
      child: _scaleOpacity(
        child,
        scale: _lerp(1.0, minScale, absPosition),
        opacity: _lerp(1.0, 0.55, absPosition),
      ),
    );
  }

  // ===========================================================================
  // COVER FLOW
  // ===========================================================================

  static Widget _coverflow(
    Widget child,
    double position,
    double perspective,
  ) {
    final double distance = position.abs();

    final Matrix4 matrix = Matrix4.identity()
      ..setEntry(3, 2, perspective)
      ..rotateY(position * math.pi / 6);

    return Transform(
      alignment: position < 0
          ? Alignment.centerRight
          : Alignment.centerLeft,
      transform: matrix,
      child: _scaleOpacity(
        child,
        scale: _lerp(1.0, 0.82, distance),
        opacity: _lerp(1.0, 0.65, distance),
      ),
    );
  }

  // ===========================================================================
  // PARALLAX
  // ===========================================================================

  static Widget _parallax(
    Widget child,
    double position, {
    required double distance,
  }) {
    final double focus = _inverseAbs(position);

    return Transform.translate(
      offset: Offset(position * distance, 0.0),
      child: _scaleOpacity(
        child,
        scale: _lerp(0.94, 1.0, focus),
        opacity: _lerp(0.70, 1.0, focus),
      ),
    );
  }

  // ===========================================================================
  // FADE ZOOM
  // ===========================================================================

  static Widget _fadeZoom(
    Widget child,
    double position, {
    required double minScale,
  }) {
    final double distance = position.abs();

    final double scale = _lerp(
      1.0,
      minScale,
      distance,
    );

    final double opacity = _lerp(
      1.0,
      0.0,
      distance,
    );

    return _scaleOpacity(
      child,
      scale: scale,
      opacity: opacity,
    );
  }

  // ===========================================================================
  // SWING
  // ===========================================================================

  static Widget _swing(
    Widget child,
    double position, {
    required double rotation,
  }) {
    final double distance = position.abs();

    return Transform.rotate(
      alignment: position < 0
          ? Alignment.topRight
          : Alignment.topLeft,
      angle: position * rotation * 1.8,
      child: _scaleOpacity(
        child,
        scale: _lerp(1.0, 0.88, distance),
        opacity: _lerp(1.0, 0.50, distance),
      ),
    );
  }

  // ===========================================================================
  // BLUR
  // ===========================================================================

  static Widget _blur(
    Widget child,
    double position, {
    required double sigma,
  }) {
    final double distance = position.abs();

    final double blurAmount = sigma * distance;

    if (blurAmount <= 0.01) {
      return child;
    }

    return ImageFiltered(
      imageFilter: ui.ImageFilter.blur(
        sigmaX: blurAmount,
        sigmaY: blurAmount,
      ),
      child: _opacity(
        child,
        _lerp(1.0, 0.45, distance),
      ),
    );
  }

  // ===========================================================================
  // ELASTIC
  // ===========================================================================

  static Widget _elastic(
    Widget child,
    double position, {
    required double minScale,
  }) {
    final double distance = position.abs();

    // L'oscillation diminue à mesure que la page se rapproche du centre.
    final double elasticWave =
        math.sin(distance * math.pi * 2.0) *
        0.035 *
        distance;

    final double scale = (
      _lerp(1.0, minScale, distance) +
      elasticWave
    ).clamp(0.1, 1.15).toDouble();

    return _scaleOpacity(
      child,
      scale: scale,
      opacity: _lerp(1.0, 0.45, distance),
    );
  }

  // ===========================================================================
  // VERTICAL
  // ===========================================================================

  static Widget _vertical(
    Widget child,
    double position, {
    required double distance,
  }) {
    return Transform.translate(
      offset: Offset(0.0, position * distance),
      child: _scaleOpacity(
        child,
        scale: _lerp(1.0, 0.90, position.abs()),
        opacity: _lerp(1.0, 0.50, position.abs()),
      ),
    );
  }

  // ===========================================================================
  // TILT
  // ===========================================================================

  static Widget _tilt(
    Widget child,
    double position, {
    required double perspective,
    required double rotation,
  }) {
    final Matrix4 matrix = Matrix4.identity()
      ..setEntry(3, 2, perspective)
      ..rotateY(position * rotation)
      ..rotateX(position.abs() * rotation * 0.35);

    return Transform(
      alignment: Alignment.center,
      transform: matrix,
      child: _scaleOpacity(
        child,
        scale: _lerp(1.0, 0.88, position.abs()),
        opacity: _lerp(1.0, 0.60, position.abs()),
      ),
    );
  }

  // ===========================================================================
  // DEPTH ROTATION
  // ===========================================================================

  static Widget _depthRotation(
    Widget child,
    double position, {
    required double perspective,
    required double minScale,
    required double rotation,
  }) {
    final double distance = position.abs();

    final Matrix4 matrix = Matrix4.identity()
      ..setEntry(3, 2, perspective)
      ..rotateY(position * rotation);

    return Transform(
      alignment: position < 0
          ? Alignment.centerRight
          : Alignment.centerLeft,
      transform: matrix,
      child: Transform.translate(
        offset: Offset(position * 25.0, 0.0),
        child: _scaleOpacity(
          child,
          scale: _lerp(1.0, minScale, distance),
          opacity: _lerp(1.0, 0.35, distance),
        ),
      ),
    );
  }

  // ===========================================================================
  // FOCUS
  // ===========================================================================

  static Widget _focus(
    Widget child,
    double position, {
    required double minScale,
  }) {
    final double distance = position.abs();

    final double scale = _lerp(
      1.0,
      minScale,
      distance,
    );

    final double opacity = _lerp(
      1.0,
      0.35,
      distance,
    );

    return Transform.scale(
      scale: scale,
      child: _opacity(
        child,
        opacity,
      ),
    );
  }

  // ===========================================================================
  // ALTERNATE FLIP
  // ===========================================================================

  static Widget _flipAlternate(
    Widget child,
    double position,
    double perspective,
  ) {
    final Matrix4 matrix = Matrix4.identity()
      ..setEntry(3, 2, perspective)
      ..rotateY(position * math.pi * 0.85)
      ..rotateX(position.abs() * 0.08);

    return Transform(
      alignment: Alignment.center,
      transform: matrix,
      child: _opacity(
        child,
        _lerp(1.0, 0.30, position.abs()),
      ),
    );
  }

  // ===========================================================================
  // HELPERS
  // ===========================================================================

  /// Retourne 1 au centre et 0 lorsque la position atteint -1 ou 1.
  static double _inverseAbs(double position) {
    return (1.0 - position.abs()).clamp(0.0, 1.0).toDouble();
  }

  /// Interpolation linéaire sécurisée.
  static double _lerp(
    double begin,
    double end,
    double value,
  ) {
    final double t = value.clamp(0.0, 1.0).toDouble();

    return begin + ((end - begin) * t);
  }
}

