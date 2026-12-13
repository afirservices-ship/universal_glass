
import 'package:flutter/material.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';

/// Bouton-bulle décoratif et interactif pour les cartes Universal Glass.
///
/// Caractéristiques :
/// - forme circulaire ;
/// - relief convexe ;
/// - état actif personnalisable ;
/// - animation au survol ;
/// - infobulle accessible ;
/// - dimensions configurables.
///
/// Exemple :
/// ```dart
/// CardBubbleButton(
///   icon: Icons.favorite_border_rounded,
///   tooltip: 'Ajouter aux favoris',
///   onPressed: () {},
/// )
/// ```
class CardBubbleButton extends StatefulWidget {
  const CardBubbleButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.iconColor,
    this.backgroundColor,
    this.activeColor,
    this.isActive = false,
    this.enabled = true,
    this.size = 42,
    this.iconSize = 20,
    this.padding = 0,
    this.transform,
    this.animationDuration = const Duration(milliseconds: 180),
    this.border,
    this.semanticLabel,
  });

  /// Icône affichée au centre de la bulle.
  final IconData icon;

  /// Action exécutée au clic.
  final VoidCallback? onPressed;

  /// Texte affiché dans l'infobulle.
  final String? tooltip;

  /// Couleur de l'icône à l'état normal.
  final Color? iconColor;

  /// Couleur de fond personnalisée.
  final Color? backgroundColor;

  /// Couleur de l'icône et du fond à l'état actif.
  final Color? activeColor;

  /// Indique si le bouton est actif.
  final bool isActive;

  /// Active ou désactive le bouton.
  final bool enabled;

  /// Diamètre de la bulle.
  final double size;

  /// Taille de l'icône.
  final double iconSize;

  /// Espace intérieur supplémentaire.
  final double padding;

  /// Transformation décorative du bouton.
  final GlassControlTransform? transform;

  /// Durée de l'animation visuelle.
  final Duration animationDuration;

  /// Bordure circulaire facultative.
  final Border? border;

  /// Libellé destiné aux technologies d'assistance.
  final String? semanticLabel;

  @override
  State<CardBubbleButton> createState() => _CardBubbleButtonState();
}

class _CardBubbleButtonState extends State<CardBubbleButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  bool get _canInteract => widget.enabled && widget.onPressed != null;

  void _setHovered(bool value) {
    if (_isHovered == value) return;

    setState(() {
      _isHovered = value;
    });
  }

  void _setPressed(bool value) {
    if (_isPressed == value) return;

    setState(() {
      _isPressed = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final GlassLayoutContext glass = GlassLayoutScope.of(context);

    final Color accent = widget.activeColor ?? glass.palette.accent;

    final Color resolvedIconColor = !_canInteract
        ? (widget.iconColor ?? glass.palette.textDisabled)
        : widget.isActive
            ? accent
            : widget.iconColor ?? glass.palette.textPrimary;

    final Color resolvedBackground = widget.backgroundColor ??
        (widget.isActive
            ? accent.withValues(alpha: 0.20)
            : Colors.white.withValues(alpha: 0.10));

    final bool highlighted =
        _canInteract && (_isHovered || _isPressed || widget.isActive);

    final BoxDecoration baseDecoration = BoxDecoration(
      color: highlighted && widget.isActive
          ? accent.withValues(alpha: 0.24)
          : resolvedBackground,
      shape: BoxShape.circle,
      border: widget.border ??
          Border.all(
            color: highlighted
                ? accent.withValues(alpha: 0.55)
                : Colors.white.withValues(alpha: 0.18),
            width: 1,
          ),
    );

    final BoxDecoration decoration = (widget.transform ??
            const GlassControlTransform.convex(
              depth: 4,
              bevel: 2,
            ))
        .decorate(
      baseDecoration,
      resolvedIconColor,
      resolvedBackground,
    );

    final double scale = !_canInteract
        ? 1.0
        : _isPressed
            ? 0.92
            : _isHovered
                ? 1.06
                : 1.0;

    final Widget button = Semantics(
      button: true,
      enabled: _canInteract,
      label: widget.semanticLabel ?? widget.tooltip,
      toggled: widget.isActive,
      child: MouseRegion(
        onEnter: _canInteract ? (_) => _setHovered(true) : null,
        onExit: (_) {
          _setHovered(false);
          _setPressed(false);
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _canInteract ? widget.onPressed : null,
          onTapDown: _canInteract ? (_) => _setPressed(true) : null,
          onTapUp: _canInteract ? (_) => _setPressed(false) : null,
          onTapCancel: () => _setPressed(false),
          child: AnimatedScale(
            scale: scale,
            duration: widget.animationDuration,
            curve: Curves.easeOutCubic,
            child: AnimatedContainer(
              duration: widget.animationDuration,
              curve: Curves.easeOutCubic,
              width: widget.size,
              height: widget.size,
              padding: EdgeInsets.all(widget.padding),
              decoration: decoration,
              alignment: Alignment.center,
              child: Icon(
                widget.icon,
                size: widget.iconSize,
                color: resolvedIconColor,
              ),
            ),
          ),
        ),
      ),
    );

    if (widget.tooltip == null || widget.tooltip!.isEmpty) {
      return button;
    }

    return Tooltip(
      message: widget.tooltip!,
      child: button,
    );
  }
}

