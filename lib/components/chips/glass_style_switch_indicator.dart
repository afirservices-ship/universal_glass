import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/provider/glass_theme_provider.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';

/// Indicateur visuel compact représentant l'état actif/inactif d'un contrôle.
///
/// Le composant récupère automatiquement la transformation par défaut depuis
/// le thème Universal Glass.
///
/// Lorsque [transform] est `null`, le composant utilise :
///
/// ```dart
/// ref.watch(glassThemeProvider).defaultTransform
/// ```
///
/// Il est toutefois possible de fournir une transformation locale pour
/// surcharger le comportement du thème.
///
/// Exemple :
///
/// ```dart
/// GlassStyleSwitchIndicator(
///   value: enabled,
///   accentColor: accentColor,
///   textColor: textColor,
/// )
/// ```
///
/// Avec une transformation locale :
///
/// ```dart
/// GlassStyleSwitchIndicator(
///   value: enabled,
///   accentColor: accentColor,
///   textColor: textColor,
///   transform: const GlassControlTransform.neon(
///     depth: 6,
///   ),
/// )
/// ```
class GlassStyleSwitchIndicator extends ConsumerWidget {
  // ==========================================================================
  // CONSTANTES
  // ==========================================================================

  /// Durée de l'animation du changement d'état.
  static const Duration animationDuration = Duration(
    milliseconds: 180,
  );

  /// Courbe utilisée pour les animations.
  static const Curve animationCurve = Curves.easeOutCubic;

  /// Largeur du track.
  static const double trackWidth = 27;

  /// Hauteur du track.
  static const double trackHeight = 15;

  /// Taille du thumb.
  static const double thumbSize = 9;

  /// Padding interne du track.
  static const double trackPadding = 2;

  /// Rayon du track.
  static const double trackRadius = 20;

  // ==========================================================================
  // PROPRIÉTÉS
  // ==========================================================================

  /// État actuel de l'indicateur.
  final bool value;

  /// Couleur active.
  final Color accentColor;

  /// Couleur utilisée pour l'état inactif.
  final Color textColor;

  /// Transformation locale optionnelle.
  ///
  /// Lorsque `null`, la transformation définie par le thème est utilisée.
  final GlassControlTransform? transform;

  /// Indique si la transformation doit également être appliquée au thumb.
  final bool transformThumb;

  /// Durée de l'animation.
  final Duration duration;

  /// Courbe de l'animation.
  final Curve curve;

  const GlassStyleSwitchIndicator({
    super.key,
    required this.value,
    required this.accentColor,
    required this.textColor,
    this.transform,
    this.transformThumb = true,
    this.duration = animationDuration,
    this.curve = animationCurve,
  });

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(
    BuildContext context,
    WidgetRef ref,
  ) {
    // ------------------------------------------------------------------------
    // THÈME
    // ------------------------------------------------------------------------

    final themeState = ref.watch(glassThemeProvider);

    // ------------------------------------------------------------------------
    // TRANSFORMATION
    // ------------------------------------------------------------------------
    //
    // Priorité :
    //
    //   1. transform fourni localement
    //   2. transformation par défaut du thème
    //
    // ------------------------------------------------------------------------

    final GlassControlTransform baseTransform =
        transform ?? themeState.defaultTransform;

    // ------------------------------------------------------------------------
    // TRANSFORMATION EFFECTIVE
    // ------------------------------------------------------------------------
    //
    // L'indicateur n'est pas un contrôle drag.
    // On conserve néanmoins le mécanisme afin que le composant puisse être
    // utilisé dans un contexte où l'état pressé est fourni ultérieurement.
    //
    // Ici, value représente l'état fonctionnel et non l'état "pressed".
    //
    // ------------------------------------------------------------------------

    final GlassControlTransform effectiveTransform =
        baseTransform;

    // ------------------------------------------------------------------------
    // COULEURS
    // ------------------------------------------------------------------------

    final Color trackColor = value
        ? accentColor.withValues(alpha: 0.22)
        : textColor.withValues(alpha: 0.10);

    final Color trackBorderColor = value
        ? accentColor.withValues(alpha: 0.32)
        : textColor.withValues(alpha: 0.12);

    final Color thumbColor = value
        ? accentColor
        : textColor.withValues(alpha: 0.40);

    // ------------------------------------------------------------------------
    // TRACK
    // ------------------------------------------------------------------------

    final BoxDecoration trackBaseDecoration = BoxDecoration(
      color: trackColor,
      borderRadius: BorderRadius.circular(trackRadius),
      border: Border.all(
        color: trackBorderColor,
        width: 0.6,
      ),
    );

    final BoxDecoration trackDecoration =
        effectiveTransform.decorate(
      trackBaseDecoration,
      accentColor,
      trackColor,
    );

    // ------------------------------------------------------------------------
    // THUMB
    // ------------------------------------------------------------------------

    final BoxDecoration thumbBaseDecoration = BoxDecoration(
      color: thumbColor,
      shape: BoxShape.circle,
      boxShadow: value
          ? [
              BoxShadow(
                color: accentColor.withValues(alpha: 0.35),
                blurRadius: 5,
              ),
            ]
          : null,
    );

    final BoxDecoration thumbDecoration = transformThumb
        ? effectiveTransform.thumbDecoration(accentColor).copyWith(
            color: thumbColor,
            boxShadow: value
                ? [
                    BoxShadow(
                      color: accentColor.withValues(alpha: 0.35),
                      blurRadius: 5,
                    ),
                  ]
                : null,
          )
        : thumbBaseDecoration;

    // ------------------------------------------------------------------------
    // WIDGET
    // ------------------------------------------------------------------------

    return AnimatedContainer(
      duration: duration,
      curve: curve,
      width: trackWidth,
      height: trackHeight,
      padding: const EdgeInsets.all(trackPadding),
      decoration: trackDecoration,
      alignment: value
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: AnimatedContainer(
        duration: duration,
        curve: curve,
        width: thumbSize,
        height: thumbSize,
        decoration: thumbDecoration,
      ),
    );
  }
}