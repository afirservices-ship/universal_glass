import 'package:flutter/material.dart';

import 'package:universal_glass/components/surface/glass_surface_container.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';

/// Forme des boutons de navigation du carrousel.
enum GlassCarouselNavigationButtonShape {
  /// Bouton parfaitement circulaire.
  circle,

  /// Bouton carré avec des coins personnalisables.
  square,

  /// Bouton en forme de capsule.
  pill,
}

/// Navigation latérale d'un [GlassCarousel].
///
/// Cette classe ne connaît pas le PageController et ne gère pas
/// la logique de navigation du carrousel.
///
/// Les propriétés visuelles des boutons sont configurables :
///
/// - [buttonShape] : forme circulaire, carrée ou capsule ;
/// - [backgroundOpacity] : opacité du fond ;
/// - [borderRadius] : rayon des coins pour la forme carrée ;
/// - [transform] : effet de relief ou autre transformation Glass.
///
/// Exemple :
///
/// ```dart
/// GlassCarouselNavigation(
///   glass: glass,
///   onPrevious: previous,
///   onNext: next,
///   buttonShape: GlassCarouselNavigationButtonShape.circle,
///   backgroundOpacity: 0.65,
///   buttonSize: 44,
/// )
/// ```
class GlassCarouselNavigation extends StatelessWidget {
  const GlassCarouselNavigation({
    super.key,
    required this.glass,
    required this.onPrevious,
    required this.onNext,
    this.canGoPrevious = true,
    this.canGoNext = true,
    this.horizontalPadding = 10.0,
    this.iconSize = 20.0,
    this.buttonSize = 42.0,
    this.buttonShape = GlassCarouselNavigationButtonShape.circle,
    this.backgroundOpacity = 0.65,
    this.borderRadius = 12.0,
    this.transform,
  }) : assert(
          backgroundOpacity >= 0.0 && backgroundOpacity <= 1.0,
          'backgroundOpacity doit être compris entre 0.0 et 1.0.',
        );

  /// Contexte visuel Glass.
  final GlassLayoutContext glass;

  /// Callback de navigation vers l'élément précédent.
  final VoidCallback onPrevious;

  /// Callback de navigation vers l'élément suivant.
  final VoidCallback onNext;

  /// Disponibilité du bouton précédent.
  final bool canGoPrevious;

  /// Disponibilité du bouton suivant.
  final bool canGoNext;

  /// Espacement horizontal par rapport aux bords du carrousel.
  final double horizontalPadding;

  /// Taille de l'icône.
  final double iconSize;

  /// Largeur et hauteur des boutons.
  final double buttonSize;

  /// Forme des boutons de navigation.
  ///
  /// Par défaut, les boutons sont circulaires.
  final GlassCarouselNavigationButtonShape buttonShape;

  /// Opacité du fond des boutons, comprise entre 0.0 et 1.0.
  ///
  /// - 0.0 : fond transparent ;
  /// - 0.5 : fond à 50 % d'opacité ;
  /// - 1.0 : fond opaque.
  ///
  /// La couleur et le rendu finaux restent soumis au pipeline de surfaces
  /// Universal Glass.
  final double backgroundOpacity;

  /// Rayon des coins pour la forme carrée.
  ///
  /// Cette propriété est également utilisée comme rayon de base pour
  /// les autres formes, mais [buttonShape] détermine la forme finale.
  final double borderRadius;

  /// Transform appliqué aux surfaces des boutons.
  ///
  /// Si null, GlassSurfaceContainer utilise le transform du thème.
  final GlassControlTransform? transform;

  BorderRadius _buildBorderRadius(double radius) {
    switch (buttonShape) {
      case GlassCarouselNavigationButtonShape.circle:
        return BorderRadius.circular(999.0);

      case GlassCarouselNavigationButtonShape.square:
        return BorderRadius.circular(radius);

      case GlassCarouselNavigationButtonShape.pill:
        return BorderRadius.circular(999.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double safePadding = glass.spacing(horizontalPadding);
    final double safeRadius = glass.radius(borderRadius);

    final BorderRadius resolvedBorderRadius =
        _buildBorderRadius(safeRadius);

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          left: safePadding,
          top: 0,
          bottom: 0,
          child: Align(
            alignment: Alignment.centerLeft,
            child: _NavigationButton(
              glass: glass,
              icon: Icons.chevron_left_rounded,
              tooltip: 'Précédent',
              enabled: canGoPrevious,
              iconSize: iconSize,
              size: buttonSize,
              borderRadius: resolvedBorderRadius,
              backgroundOpacity: backgroundOpacity,
              transform: transform,
              onPressed: onPrevious,
            ),
          ),
        ),
        Positioned(
          right: safePadding,
          top: 0,
          bottom: 0,
          child: Align(
            alignment: Alignment.centerRight,
            child: _NavigationButton(
              glass: glass,
              icon: Icons.chevron_right_rounded,
              tooltip: 'Suivant',
              enabled: canGoNext,
              iconSize: iconSize,
              size: buttonSize,
              borderRadius: resolvedBorderRadius,
              backgroundOpacity: backgroundOpacity,
              transform: transform,
              onPressed: onNext,
            ),
          ),
        ),
      ],
    );
  }
}

// =============================================================================
// NAVIGATION BUTTON
// =============================================================================

class _NavigationButton extends StatefulWidget {
  const _NavigationButton({
    required this.glass,
    required this.icon,
    required this.tooltip,
    required this.enabled,
    required this.iconSize,
    required this.size,
    required this.borderRadius,
    required this.backgroundOpacity,
    required this.onPressed,
    this.transform,
  });

  final GlassLayoutContext glass;
  final IconData icon;
  final String tooltip;
  final bool enabled;
  final double iconSize;
  final double size;
  final BorderRadius borderRadius;
  final double backgroundOpacity;
  final VoidCallback onPressed;
  final GlassControlTransform? transform;

  @override
  State<_NavigationButton> createState() => _NavigationButtonState();
}

class _NavigationButtonState extends State<_NavigationButton> {
  static const Duration _animationDuration =
      Duration(milliseconds: 160);

  static const Curve _animationCurve = Curves.easeOutCubic;

  bool _isHovered = false;

  bool get _isLeftButton =>
      widget.icon == Icons.chevron_left_rounded;

  @override
  void didUpdateWidget(covariant _NavigationButton oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.enabled && !widget.enabled && _isHovered) {
      _isHovered = false;
    }
  }

  void _setHovered(bool value) {
    if (!mounted || _isHovered == value || !widget.enabled) {
      return;
    }

    setState(() {
      _isHovered = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double size = widget.glass.size(widget.size);
    final double iconSize = widget.glass.size(widget.iconSize);

    final Color accentColor = widget.glass.focusColor;
    final bool active = widget.enabled && _isHovered;

    final Color iconColor = !widget.enabled
        ? accentColor.withValues(alpha: 0.28)
        : active
            ? Colors.white
            : accentColor;

    final Offset iconOffset = active
        ? Offset(_isLeftButton ? -0.15 : 0.15, 0.0)
        : Offset.zero;

    return MouseRegion(
      onEnter: widget.enabled ? (_) => _setHovered(true) : null,
      onExit: (_) => _setHovered(false),
      cursor: widget.enabled
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      child: Semantics(
        button: true,
        enabled: widget.enabled,
        label: widget.tooltip,
        child: Tooltip(
          message: widget.tooltip,
          child: AnimatedScale(
            scale: active ? 1.08 : 1.0,
            duration: _animationDuration,
            curve: _animationCurve,
            child: GlassSurfaceContainer(
              transform: widget.transform,
              width: size,
              height: size,
              borderRadius: widget.borderRadius,
              backgroundOpacity: widget.backgroundOpacity,
              liftOnHover: true,
              enabled: widget.enabled,
              onTap: widget.enabled ? widget.onPressed : null,
              padding: EdgeInsets.zero,
              child: Center(
                child: AnimatedSlide(
                  offset: iconOffset,
                  duration: _animationDuration,
                  curve: _animationCurve,
                  child: Icon(
                    widget.icon,
                    size: iconSize,
                    color: iconColor,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}