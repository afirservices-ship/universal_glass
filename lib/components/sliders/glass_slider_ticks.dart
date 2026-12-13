import 'package:flutter/material.dart';

/// Affiche les valeurs des divisions sous le rail du slider.
///
/// Ce composant est uniquement responsable du rendu des valeurs.
/// Le calcul des divisions et leur logique restent dans
/// [UniversalGlassSlider].
///
/// Exemple d'utilisation interne :
///
/// ```dart
/// GlassSliderTicks(
///   divisions: <double>[0, 25, 50, 75, 100],
///   valueFormatter: (value) => '${value.toStringAsFixed(0)}%',
///   fontSize: 11,
///   color: Colors.white70,
///   horizontalPadding: 22,
/// )
/// ```
class GlassSliderTicks extends StatelessWidget {
  /// Valeurs affichées sous le slider.
  final List<double> divisions;

  /// Formateur utilisé pour afficher chaque valeur.
  final String Function(double value) valueFormatter;

  /// Taille du texte des valeurs.
  final double fontSize;

  /// Couleur des valeurs.
  final Color color;

  /// Marge horizontale correspondant aux centres des thumbs
  /// aux deux extrémités du slider.
  final double horizontalPadding;

  const GlassSliderTicks({
    required this.divisions,
    required this.valueFormatter,
    required this.fontSize,
    required this.color,
    this.horizontalPadding = 0.0,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (divisions.isEmpty) {
      return const SizedBox.shrink();
    }

    final double safeFontSize = fontSize.isFinite
        ? fontSize.clamp(9.0, 13.0)
        : 11.0;

    final double safeHorizontalPadding = horizontalPadding.isFinite
        ? horizontalPadding.clamp(0.0, double.infinity)
        : 0.0;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: safeHorizontalPadding,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: divisions.map(
          (value) {
            return Text(
              valueFormatter(value),
              style: TextStyle(
                fontSize: safeFontSize,
                color: color,
              ),
            );
          },
        ).toList(),
      ),
    );
  }
}