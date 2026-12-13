import 'package:flutter/material.dart';

import 'package:universal_glass/components/surface/glass_surface_container.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';

import 'glass_carousel_effects.dart';

/// Élément individuel utilisé par [GlassCarousel].
///
/// Responsabilités :
/// - construire la surface facultative de l'élément ;
/// - appliquer le transform lorsque la surface ne le prend pas en charge ;
/// - appliquer les effets visuels de [GlassCarouselEffects] ;
/// - gérer localement l'état de survol ;
/// - appliquer le padding et le rayon de bordure.
///
/// Le contexte Glass est fourni par le carousel. Ce widget ne consulte
/// directement aucun provider.
///
/// Le hover local reste distinct du pauseOnHover du carousel :
/// - le carousel contrôle l'autoplay global ;
/// - cet élément contrôle ses propres effets visuels.
///
/// Exemple :
///
/// ```dart
/// GlassCarouselItem(
///   glass: glass,
///   transform: GlassControlTransform.none,
///   effects: GlassCarouselEffects.premium,
///   child: const MyCard(),
/// )
/// ```
class GlassCarouselItem extends StatefulWidget {
  const GlassCarouselItem({
    super.key,
    required this.child,
    required this.glass,
    required this.transform,
    this.position = 0.0,
    this.effects = GlassCarouselEffects.balanced,
    this.accentColor,
    this.padding,
    this.borderRadius,
    this.liftOnHover,
    this.wrapSurface = false,
  });

  /// Contenu de l'élément.
  final Widget child;

  /// Contexte Glass résolu par le carousel.
  final GlassLayoutContext glass;

  /// Transformation visuelle de l'élément.
  final GlassControlTransform transform;

  /// Position relative à l'élément actif.
  ///
  /// `0.0` représente l'élément actif.
  /// Les valeurs proches de `-1.0` et `1.0` représentent les voisins.
  final double position;

  /// Effets visuels du carousel.
  final GlassCarouselEffects effects;

  /// Couleur d'accent, notamment pour le glow.
  ///
  /// Si cette valeur est absente, [GlassLayoutContext.focusColor]
  /// est utilisée.
  final Color? accentColor;

  /// Espacement intérieur autour du contenu.
  final EdgeInsetsGeometry? padding;

  /// Rayon de bordure personnalisé.
  final double? borderRadius;

  /// Active le lift natif de [GlassSurfaceContainer] au survol.
  final bool? liftOnHover;

  /// Entoure le contenu avec une [GlassSurfaceContainer].
  final bool wrapSurface;

  @override
  State<GlassCarouselItem> createState() => _GlassCarouselItemState();
}

class _GlassCarouselItemState extends State<GlassCarouselItem> {
  bool _isHovered = false;

  // ===========================================================================
  // HOVER
  // ===========================================================================

  void _setHovered(bool value) {
    if (!mounted || _isHovered == value) {
      return;
    }

    setState(() {
      _isHovered = value;
    });
  }

  // ===========================================================================
  // RADIUS
  // ===========================================================================

  double _resolveRadius() {
    return widget.borderRadius ??
        widget.glass.radius(
          widget.glass.isMobile ? 20.0 : 24.0,
        );
  }

  BorderRadius _resolveBorderRadius() {
    return BorderRadius.circular(_resolveRadius());
  }

  // ===========================================================================
  // SURFACE
  // ===========================================================================

  Widget _buildSurface(Widget child) {
    if (!widget.wrapSurface) {
      return child;
    }

  return GlassSurfaceContainer(
  transform: widget.transform,
  style: widget.glass.theme.glassStyle,
  effects: widget.glass.effects,
  borderRadius: _resolveBorderRadius(),
  padding: EdgeInsets.zero,
  liftOnHover: widget.liftOnHover ?? widget.glass.theme.enableHover,
  child: child,
);
  }

  // ===========================================================================
  // TRANSFORM
  // ===========================================================================

  Widget _buildTransformDecoration(Widget child) {
    // Aucun wrapper supplémentaire pour un transform plat.
    if (widget.transform.isFlat) {
      return child;
    }

    // Lorsque GlassSurfaceContainer est présent, on lui délègue
    // le rendu du transform pour éviter deux décorations superposées.
    //
    // Le transform doit être transmis explicitement à la surface.
    if (widget.wrapSurface) {
      return child;
    }

    final Color accentColor =
        widget.accentColor ?? widget.glass.focusColor;

    // Conserver un fond transparent : la décoration de relief ne doit
    // pas rendre automatiquement opaques les éléments du carousel.
    final Color backgroundColor =
        widget.glass.theme.palette.surface;

    final BoxDecoration baseDecoration = BoxDecoration(
      color: backgroundColor,
      borderRadius: _resolveBorderRadius(),
    );

    final BoxDecoration decoration = widget.transform.decorate(
      baseDecoration,
      accentColor,
      backgroundColor,
    );

    return DecoratedBox(
      decoration: decoration,
      child: child,
    );
  }

  // ===========================================================================
  // EFFECTS
  // ===========================================================================

  Widget _buildEffects(Widget child) {
    if (!widget.effects.enabled) {
      return child;
    }

    return widget.effects.build(
      child: child,
      position: widget.position,
      accentColor: widget.accentColor ?? widget.glass.focusColor,
      isHovered: _isHovered,
    );
  }

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    Widget result = widget.child;

    result = _buildSurface(result);

    result = _buildTransformDecoration(result);

    result = _buildEffects(result);

    if (widget.padding != null) {
      result = Padding(
        padding: widget.padding!,
        child: result,
      );
    }

    return MouseRegion(
      onEnter: widget.effects.hoverEnabled
          ? (_) => _setHovered(true)
          : null,
      onExit: widget.effects.hoverEnabled
          ? (_) => _setHovered(false)
          : null,
      child: SizedBox.expand(
        child: result,
      ),
    );
  }
}

