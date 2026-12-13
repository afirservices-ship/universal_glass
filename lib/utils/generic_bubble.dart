
import 'package:flutter/material.dart';


import 'package:universal_glass/utils/glass_control_transform.dart';

/// ============================================================================
/// CARD DETAIL BUBBLE
/// ============================================================================
///
/// Bulle visuelle réutilisable pour les icônes, les titres et les descriptions
/// d'une fiche détaillée.
///
/// Fonctionnalités :
/// - dimensions configurables ;
/// - forme rectangulaire arrondie ou circulaire ;
/// - couleurs et bordures personnalisables ;
/// - transformation visuelle facultative ;
/// - padding et margin configurables.
///
/// Lorsque [circle] vaut `true`, le widget impose une forme circulaire parfaite.
/// La dimension retenue est la plus grande entre la largeur et la hauteur
/// configurées.
///
/// Exemple circulaire :
///
/// ```dart
/// CardDetailBubble(
///   width: 40,
///   height: 40,
///   circle: true,
///   backgroundColor: Colors.cyan.withValues(alpha: 0.08),
///   borderColor: Colors.cyan.withValues(alpha: 0.18),
///   transform: const GlassControlTransform.extrudedLong(depth: 5),
///   alignment: Alignment.center,
///   child: const Icon(Icons.home_outlined),
/// )
/// ```
///
/// Exemple rectangulaire :
///
/// ```dart
/// CardDetailBubble(
///   padding: const EdgeInsets.all(10),
///   borderRadius: 12,
///   transform: const GlassControlTransform.relief(depth: 3),
///   child: const Text('Description'),
/// )
/// ```
class GenericBubble extends StatelessWidget {
  const GenericBubble({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(8),
    this.margin = EdgeInsets.zero,
    this.borderRadius = 12,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth = 1,
    this.alignment,
    this.width,
    this.height,
    this.circle = false,
    this.transform,
  });

  /// Contenu affiché dans la bulle.
  final Widget child;

  /// Espacement intérieur.
  final EdgeInsetsGeometry padding;

  /// Espacement extérieur.
  final EdgeInsetsGeometry margin;

  /// Rayon des coins lorsque [circle] vaut `false`.
  final double borderRadius;

  /// Couleur de fond.
  final Color? backgroundColor;

  /// Couleur de bordure.
  final Color? borderColor;

  /// Épaisseur de la bordure.
  final double borderWidth;

  /// Alignement du contenu.
  final AlignmentGeometry? alignment;

  /// Largeur facultative.
  final double? width;

  /// Hauteur facultative.
  final double? height;

  /// Indique si la bulle doit être un cercle parfait.
  ///
  /// Lorsque cette option est activée, la largeur et la hauteur effectives
  /// sont identiques. La dimension retenue correspond à la plus grande
  /// des dimensions configurées.
  ///
  /// Si aucune dimension n'est fournie, le widget utilise la taille naturelle
  /// de son contenu et les contraintes disponibles pour déterminer sa forme.
  final bool circle;

  /// Transformation visuelle facultative.
  ///
  /// Lorsqu'elle est absente, la bulle conserve son apparence habituelle.
  final GlassControlTransform? transform;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

   

    final Color effectiveBackgroundColor =
        backgroundColor ?? colors.primary.withValues(alpha: 0.08);

    final Color effectiveBorderColor =
        borderColor ?? colors.primary.withValues(alpha: 0.18);

    final double? effectiveWidth;
    final double? effectiveHeight;
    final double effectiveBorderRadius;

    if (circle) {
      final double? diameter;

      if (width != null && height != null) {
        diameter = width! > height! ? width : height;
      } else {
        diameter = width ?? height;
      }

      effectiveWidth = diameter;
      effectiveHeight = diameter;

      // Le rayon n'est pas utilisé lorsque la forme est circulaire.
      effectiveBorderRadius = 0;
    } else {
      effectiveWidth = width;
      effectiveHeight = height;
      effectiveBorderRadius = borderRadius;
    }

    final BoxDecoration baseDecoration = BoxDecoration(
      color: effectiveBackgroundColor,
      shape: circle ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: circle
          ? null
          : BorderRadius.circular(effectiveBorderRadius),
      border: borderWidth > 0
          ? Border.all(
              color: effectiveBorderColor,
              width: borderWidth,
            )
          : null,
    );

    final BoxDecoration effectiveDecoration = transform == null
        ? baseDecoration
        : transform!.decorate(
            baseDecoration,
            colors.primary,
            effectiveBackgroundColor,
          );

    return SizedBox(
      width: effectiveWidth,
      height: effectiveHeight,
      child: Container(
        margin: margin,
        padding: padding,
        alignment: alignment,
        decoration: effectiveDecoration,
        child: child,
      ),
    );
  }
}

