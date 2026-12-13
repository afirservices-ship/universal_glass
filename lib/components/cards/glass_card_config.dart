import 'package:flutter/material.dart';

/// Position de l'image dans un [GlassCard].
enum GlassCardImagePosition {
  /// Aucune image.
  none,

  /// Image à gauche du contenu.
  left,

  /// Image à droite du contenu.
  right,

  /// Image au-dessus du contenu.
  top,

  /// Image sous le contenu.
  bottom,

  /// Image utilisée comme arrière-plan de toute la carte.
  background,
}

/// Configuration visuelle et dimensionnelle d'un [GlassCard].
///
/// Cette configuration centralise les dimensions, espacements et paramètres
/// liés à l'image afin de garder [GlassCard] générique et évolutif.
///
/// Exemple :
///
/// ```dart
/// const GlassCardConfig(
///   minHeight: 120,
///   imagePosition: GlassCardImagePosition.left,
///   imageWidth: 100,
///   borderRadius: 18,
/// )
/// ```
class GlassCardConfig {
  const GlassCardConfig({
    this.width,
    this.minHeight,
    this.maxHeight,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 18,
    this.imageWidth = 110,
    this.imageHeight = 150,
    this.imageFit = BoxFit.cover,
    this.imagePosition = GlassCardImagePosition.none,
    this.imageOpacity = 1.0,
    this.backgroundImageOpacity = 1.0,
    this.backgroundOverlayColor,
    this.backgroundOverlayOpacity = 0.35,
    this.clipBehavior = Clip.antiAlias,
    this.enabled = true,
  });

  // ===========================================================================
  // DIMENSIONS
  // ===========================================================================

  /// Largeur explicite de la carte.
  ///
  /// Si `null`, la carte utilise les contraintes de son parent.
  final double? width;

  /// Hauteur minimale de la carte.
  final double? minHeight;

  /// Hauteur maximale de la carte.
  ///
  /// Si `null`, aucune hauteur maximale explicite n'est imposée.
  final double? maxHeight;

  // ===========================================================================
  // APPARENCE
  // ===========================================================================

  /// Espacement interne de la carte.
  final EdgeInsetsGeometry padding;

  /// Rayon des coins de la carte.
  ///
  /// Ce rayon est également utilisé pour le clipping de l'image.
  final double borderRadius;

  // ===========================================================================
  // IMAGE
  // ===========================================================================

  /// Largeur de l'image pour les positions [GlassCardImagePosition.left]
  /// et [GlassCardImagePosition.right].
  final double imageWidth;

  /// Hauteur de l'image pour les positions [GlassCardImagePosition.top]
  /// et [GlassCardImagePosition.bottom].
  final double imageHeight;

  /// Mode d'ajustement de l'image.
  final BoxFit imageFit;

  /// Position de l'image dans la carte.
  final GlassCardImagePosition imagePosition;

  /// Opacité de l'image dans une zone dédiée.
  ///
  /// Valeur attendue : de 0.0 à 1.0.
  final double imageOpacity;

  /// Opacité de l'image lorsqu'elle est utilisée comme arrière-plan.
  ///
  /// Valeur attendue : de 0.0 à 1.0.
  final double backgroundImageOpacity;

  /// Couleur de l'overlay placé au-dessus de l'image d'arrière-plan.
  ///
  /// Si `null`, aucun overlay n'est ajouté.
  final Color? backgroundOverlayColor;

  /// Opacité de l'overlay d'arrière-plan.
  ///
  /// Valeur attendue : de 0.0 à 1.0.
  final double backgroundOverlayOpacity;

  // ===========================================================================
  // COMPORTEMENT
  // ===========================================================================

  /// Comportement de clipping de la carte.
  final Clip clipBehavior;

  /// Indique si la carte est active.
  final bool enabled;

  // ===========================================================================
  // CONTRAINTES
  // ===========================================================================

  /// Construit les contraintes dimensionnelles de la carte.
  ///
  /// Une hauteur maximale non définie reste infinie, ce qui permet
  /// notamment l'utilisation dans un [SingleChildScrollView].
  ///
  /// Les valeurs fournies doivent respecter les règles de [BoxConstraints].
  BoxConstraints buildConstraints() {
    final double effectiveMinHeight = minHeight ?? 0.0;
    final double effectiveMaxHeight = maxHeight ?? double.infinity;

    assert(
      effectiveMinHeight >= 0.0,
      'GlassCardConfig.minHeight doit être positive ou nulle.',
    );

    assert(
      effectiveMaxHeight >= effectiveMinHeight,
      'GlassCardConfig.maxHeight doit être supérieure ou égale à minHeight.',
    );

    assert(
      width == null || width! >= 0.0,
      'GlassCardConfig.width doit être positive ou nulle.',
    );

    assert(
      imageWidth >= 0.0,
      'GlassCardConfig.imageWidth doit être positive ou nulle.',
    );

    assert(
      imageHeight >= 0.0,
      'GlassCardConfig.imageHeight doit être positive ou nulle.',
    );

    return BoxConstraints(
      minHeight: effectiveMinHeight,
      maxHeight: effectiveMaxHeight,
    );
  }

  // ===========================================================================
  // COPIE
  // ===========================================================================

  /// Crée une copie de cette configuration avec les valeurs indiquées.
  ///
  /// Les paramètres omis conservent leur valeur actuelle.
  GlassCardConfig copyWith({
    double? width,
    double? minHeight,
    double? maxHeight,
    EdgeInsetsGeometry? padding,
    double? borderRadius,
    double? imageWidth,
    double? imageHeight,
    BoxFit? imageFit,
    GlassCardImagePosition? imagePosition,
    double? imageOpacity,
    double? backgroundImageOpacity,
    Color? backgroundOverlayColor,
    double? backgroundOverlayOpacity,
    Clip? clipBehavior,
    bool? enabled,
  }) {
    return GlassCardConfig(
      width: width ?? this.width,
      minHeight: minHeight ?? this.minHeight,
      maxHeight: maxHeight ?? this.maxHeight,
      padding: padding ?? this.padding,
      borderRadius: borderRadius ?? this.borderRadius,
      imageWidth: imageWidth ?? this.imageWidth,
      imageHeight: imageHeight ?? this.imageHeight,
      imageFit: imageFit ?? this.imageFit,
      imagePosition: imagePosition ?? this.imagePosition,
      imageOpacity: imageOpacity ?? this.imageOpacity,
      backgroundImageOpacity:
          backgroundImageOpacity ?? this.backgroundImageOpacity,
      backgroundOverlayColor:
          backgroundOverlayColor ?? this.backgroundOverlayColor,
      backgroundOverlayOpacity:
          backgroundOverlayOpacity ?? this.backgroundOverlayOpacity,
      clipBehavior: clipBehavior ?? this.clipBehavior,
      enabled: enabled ?? this.enabled,
    );
  }
}