import 'package:flutter/material.dart';
import 'package:universal_glass/components/toggle/glass_breaker_switch.dart';
import 'package:universal_glass/enums/glass_enums.dart';

import 'physical_toggles.dart';

/// ============================================================================
/// GLASS PHYSICAL TOGGLE
/// ============================================================================
///
/// Point d'entrée unifié pour les switches physiques Glass.
///
/// Modèles disponibles :
///
/// - [GlassToggleType.metal]
/// - [GlassToggleType.rocker]
/// - [GlassToggleType.rotary]
/// - [GlassToggleType.pushButton]
/// - [GlassToggleType.guarded]
/// - [GlassToggleType.slider]
/// - [GlassToggleType.glass]
/// - [GlassToggleType.breaker]
///
/// Tailles disponibles :
///
/// - [GlassToggleSize.small]
/// - [GlassToggleSize.medium]
/// - [GlassToggleSize.large]
///
/// Les dimensions explicites [width], [height] et [rotarySize] sont
/// prioritaires sur [GlassToggleSize].
/// ============================================================================
class GlassPhysicalToggle extends StatelessWidget {
  const GlassPhysicalToggle({
    super.key,
    required this.type,
    required this.value,
    required this.onChanged,
    this.size = GlassToggleSize.medium,
    this.orientation,
    this.width,
    this.height,
    this.rotarySize,
  });

  /// Modèle de switch à afficher.
  final GlassToggleType type;

  /// État actuel du switch.
  final bool value;

  /// Callback appelé lorsque le switch change d'état.
  final ValueChanged<bool> onChanged;

  /// Taille prédéfinie du switch.
  final GlassToggleSize size;

  /// Orientation du switch.
  ///
  /// Si non définie, l'orientation native du modèle est utilisée.
  final ToggleOrientation? orientation;

  /// Largeur personnalisée.
  ///
  /// Prioritaire sur [size].
  final double? width;

  /// Hauteur personnalisée.
  ///
  /// Prioritaire sur [size].
  final double? height;

  /// Taille personnalisée du Rotary.
  ///
  /// Prioritaire sur [size].
  final double? rotarySize;

  /// ==========================================================================
  /// FACTEUR DE TAILLE
  /// ==========================================================================

  double get _sizeFactor {
    switch (size) {
      case GlassToggleSize.small:
        return 0.8;

      case GlassToggleSize.medium:
        return 1.0;

      case GlassToggleSize.large:
        return 1.25;
    }
  }

  double _scaled(double value) {
    return value * _sizeFactor;
  }

  double _scaledWidth(double value) {
    return width ?? _scaled(value);
  }

  double _scaledHeight(double value) {
    return height ?? _scaled(value);
  }

  /// ==========================================================================
  /// BUILD
  /// ==========================================================================

  @override
  Widget build(BuildContext context) {
    switch (type) {
      case GlassToggleType.metal:
        return MetalToggleSwitch(
          value: value,
          onChanged: onChanged,
          orientation: orientation ?? ToggleOrientation.vertical,
          width: _scaledWidth(48),
          height: _scaledHeight(72),
        );

      case GlassToggleType.rocker:
        return RockerSwitch(
          value: value,
          onChanged: onChanged,
          orientation: orientation ?? ToggleOrientation.vertical,
          width: _scaledWidth(48),
          height: _scaledHeight(68),
        );

      case GlassToggleType.rotary:
        return RotarySwitch(
          value: value,
          onChanged: onChanged,
          orientation: orientation ?? ToggleOrientation.vertical,
          size: rotarySize ?? _scaled(70),
        );

      case GlassToggleType.pushButton:
        return PushButtonSwitch(
          value: value,
          onChanged: onChanged,
          orientation: orientation ?? ToggleOrientation.vertical,
          width: _scaledWidth(58),
          height: _scaledHeight(58),
        );

      case GlassToggleType.guarded:
        return GuardedSwitch(
          value: value,
          onChanged: onChanged,
          orientation: orientation ?? ToggleOrientation.vertical,
          width: _scaledWidth(52),
          height: _scaledHeight(75),
        );

      case GlassToggleType.slider:
        return SliderSwitch(
          value: value,
          onChanged: onChanged,
          orientation: orientation ?? ToggleOrientation.horizontal,
          width: _scaledWidth(80),
          height: _scaledHeight(32),
        );

      case GlassToggleType.glass:
        return GlassToggleSwitch(
          value: value,
          onChanged: onChanged,
          orientation: orientation ?? ToggleOrientation.horizontal,
          width: _scaledWidth(82),
          height: _scaledHeight(36),
        );

      case GlassToggleType.breaker:
        return GlassBreakerSwitch(
          value: value,
          onChanged: onChanged,
          width: _scaledWidth(78),
          height: _scaledHeight(42),
        );
    }
  }
}
