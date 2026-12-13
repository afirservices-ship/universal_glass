import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/glass.dart';

/// ============================================================================
/// AFIR BREAKER SWITCH
/// ============================================================================
///
/// Adaptateur AfirServices autour de [GlassBreakerSwitch].
///
/// Ce composant expose une API simple et cohérente avec les autres composants
/// AfirServices tout en laissant le rendu et les animations au composant
/// Universal Glass.
///
/// Responsabilités :
///
/// - exposer l'API publique AfirServices ;
/// - transmettre la valeur ON/OFF ;
/// - transmettre le callback [onChanged] ;
/// - transmettre les dimensions au composant Universal Glass.
///
/// Le breaker n'est pas un champ de formulaire et ne participe donc pas au
/// système [GlassValidatable] / [GlassValidationRegistry].
///
/// Exemple simple :
///
/// ```dart
/// AfirBreakerSwitch(
///   value: _isEnabled,
///   onChanged: (value) {
///     setState(() {
///       _isEnabled = value;
///     });
///   },
/// )
/// ```
///
/// Exemple avec des dimensions personnalisées :
///
/// ```dart
/// AfirBreakerSwitch(
///   value: _isEnabled,
///   width: 84,
///   height: 44,
///   onChanged: (value) {
///     setState(() {
///       _isEnabled = value;
///     });
///   },
/// )
/// ```
class AfirBreakerSwitch extends ConsumerWidget {
  /// État actuel du breaker.
  ///
  /// `true` correspond à ON.
  /// `false` correspond à OFF.
  final bool value;

  /// Callback appelé lorsque l'état du breaker change.
  final ValueChanged<bool> onChanged;

  /// Largeur du breaker.
  final double width;

  /// Hauteur du breaker.
  final double height;

  const AfirBreakerSwitch({
    required this.value,
    required this.onChanged,
    this.width = 78.0,
    this.height = 42.0,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GlassBreakerSwitch(
      value: value,
      onChanged: onChanged,
      width: width,
      height: height,
    );
  }
}