import 'package:flutter/material.dart';

@immutable
class GlassSliderStyle {
  /// Hauteur de la barre du slider.
  final double trackHeight;

  /// Diamètre du bouton de contrôle (Thumb).
  final double thumbRadius;

  /// Couleur de la jauge active (progression).
  final Color activeTrackColor;

  /// Couleur du bouton de contrôle.
  final Color thumbColor;

  /// Intensité du flou de fond pour la piste.
  final double blur;

  /// Opacité de la surface vitrée en arrière-plan.
  final double backgroundOpacity;

  const GlassSliderStyle({
    this.trackHeight = 12.0,
    this.thumbRadius = 10.0,
    this.activeTrackColor = Colors.blueAccent,
    this.thumbColor = Colors.white,
    this.blur = 20.0,
    this.backgroundOpacity = 0.12,
  });
}
