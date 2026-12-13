import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/core/presets/glass_gradient_presets.dart';
import 'package:universal_glass/provider/glass_theme_state.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';

import '../components/tooltip/glass_balloon_wrapper.dart';
import '../enums/glass_enums.dart';
import '../provider/glass_theme_provider.dart';
import '../theme/glass_effects.dart';
import '../utils/glass_button_style.dart';
import 'glass_action_icon.dart';
import 'glass_button.dart';
import 'glass_icon.dart';
import 'glass_painter.dart';

/// ============================================================================
/// GLASS BUTTON STATE
/// ============================================================================
///
/// Gère le rendu visuel et les interactions de GlassButton.
///
/// Les couleurs automatiques sont centralisées dans GlassGradientPresets.
///
/// Comportement des effets :
/// - aucun effet personnalisé : preset Midnight ;
/// - effets personnalisés : conservation des effets transmis ;
/// - couleur personnalisée : priorité sur le dégradé par défaut.
///
/// Gestion des dimensions :
/// - bouton classique : largeur minimale de 120 px ;
/// - bouton icône seule : largeur minimale de 40 px ;
/// - largeur et limites personnalisables ;
/// - adaptation aux contraintes du parent.
class GlassButtonState extends ConsumerState<GlassButton> {
bool _isPressed = false;
bool _isHovered = false;

// ===========================================================================
// EFFETS PAR DÉFAUT
// ===========================================================================

/// Effets utilisés lorsque le bouton ne reçoit aucune personnalisation.
///
/// Le preset Midnight constitue l'apparence par défaut de GlassButton.
GlassEffects get _baseEffects {
return widget.effects ??
GlassGradientPresets.effectsFor(
GlassGradientPresets.midnight,
);
}

// ===========================================================================
// INFOBULLE
// ===========================================================================

bool get _hasTooltip {
if (!widget.showTooltip || !widget.enabled) return false;


final title = widget.tooltipTitle;
final body = widget.tooltipBody;

return title != null &&
    title.trim().isNotEmpty &&
    body != null &&
    body.trim().isNotEmpty;


}

Widget _wrapWithTooltip(Widget child) {
if (!_hasTooltip) return child;


return GlassBalloonWrapper(
  title: widget.tooltipTitle!.trim(),
  body: widget.tooltipBody!.trim(),
  iconType: widget.tooltipIconType,
  position: widget.tooltipPosition,
  enabled: widget.showTooltip && widget.enabled,
  child: child,
);


}

// ===========================================================================
// DIMENSIONS EFFECTIVES
// ===========================================================================

/// Largeur minimale effective.
///
/// Priorité :
/// 1. Valeur explicitement fournie ;
/// 2. 40 px pour un bouton icône seule ;
/// 3. 120 px pour un bouton classique.
double get _effectiveMinWidth {
final double? requested = widget.minWidth;


if (requested != null && requested.isFinite && requested >= 0) {
  return requested;
}

return widget.onlyIcon ? 40.0 : 120.0;


}

/// Largeur maximale effective.
///
/// Une valeur null signifie qu'aucune limite maximale personnalisée
/// n'est imposée.
double? get _effectiveMaxWidth {
final double? requested = widget.maxWidth;


if (requested == null ||
    !requested.isFinite ||
    requested <= 0) {
  return null;
}

return math.max(requested, _effectiveMinWidth);


}

/// Largeur explicite effective.
double? get _requestedWidth {
final double? requested = widget.width;


if (requested != null && requested.isFinite && requested > 0) {
  return requested;
}

return null;


}

/// Résout une largeur en respectant les limites disponibles.
double _clampButtonWidth({
required double width,
required double minWidth,
required double? maxWidth,
required BoxConstraints constraints,
}) {
double result = width;


result = math.max(result, minWidth);

if (maxWidth != null) {
  result = math.min(result, maxWidth);
}

return constraints.constrainWidth(result);


}

// ===========================================================================
// DIMENSIONS ET ESPACEMENTS
// ===========================================================================

double _getContentHorizontalPadding(GlassButtonStyle style) {
switch (style.shape) {
case GlassShapeType.circle:
case GlassShapeType.capsuleVertical:
return 0.0;


  case GlassShapeType.squareRounded:
  case GlassShapeType.pillHorizontal:
  case GlassShapeType.pill:
  case GlassShapeType.stadium:
    return 12.0;
}


}

double _getIconReferenceDimension(
double width,
double height,
GlassButtonStyle style,
) {
switch (style.shape) {
case GlassShapeType.circle:
case GlassShapeType.squareRounded:
return math.min(width, height);


  case GlassShapeType.capsuleVertical:
    return width;

  case GlassShapeType.pillHorizontal:
  case GlassShapeType.pill:
  case GlassShapeType.stadium:
    return height;
}


}

double _getRealIconSize(
double width,
double height,
GlassButtonStyle style,
) {
final double reference = _getIconReferenceDimension(
width,
height,
style,
);


final double scale = style.leadingIconScale
    .clamp(0.0, 100.0)
    .toDouble();

final double calculated = reference * scale / 100.0;

final double maxAllowed = math.max(
  1.0,
  math.min(width, height) - 4.0,
);

return calculated.clamp(1.0, maxAllowed).toDouble();


}

double _getBubbleSize(
double height,
GlassButtonStyle style,
) {
final double safeHeight =
height.isFinite && height > 0 ? height : 0.0;


final double safeRatio =
    style.bubbleRatio.isFinite && style.bubbleRatio > 0
        ? style.bubbleRatio
        : 0.60;

return safeHeight * safeRatio;


}

double _getBubbleIconSize(
double bubbleSize,
GlassButtonStyle style,
) {
final double safeBubbleSize =
bubbleSize.isFinite && bubbleSize > 0 ? bubbleSize : 0.0;


final double safeRatio =
    style.iconRatio.isFinite && style.iconRatio > 0
        ? style.iconRatio
        : 0.66;

return safeBubbleSize * safeRatio;


}

double _getAvailableContentWidth(
double width,
double horizontalPadding,
) {
return math.max(
1.0,
width - horizontalPadding * 2,
);
}

/// Résout la largeur finale du bouton.
///
/// Priorité :
/// 1. Largeur explicite ;
/// 2. Largeur carrée pour onlyIcon ;
/// 3. Largeur disponible du parent ;
/// 4. Largeur de secours de 300 px.
///
/// Dans tous les cas, les limites minWidth et maxWidth sont appliquées.
double _resolveFinalWidth(
BoxConstraints constraints,
GlassButtonStyle style,
) {
final double minWidth = _effectiveMinWidth;
final double? maxWidth = _effectiveMaxWidth;


final double? requestedWidth = _requestedWidth ?? style.width;

// -----------------------------------------------------------------------
// LARGEUR EXPLICITE
// -----------------------------------------------------------------------

if (requestedWidth != null &&
    requestedWidth.isFinite &&
    requestedWidth > 0) {
  return _clampButtonWidth(
    width: requestedWidth,
    minWidth: minWidth,
    maxWidth: maxWidth,
    constraints: constraints,
  );
}

// -----------------------------------------------------------------------
// BOUTON ICÔNE SEULE
// -----------------------------------------------------------------------

if (widget.onlyIcon) {
  return _clampButtonWidth(
    width: style.height,
    minWidth: minWidth,
    maxWidth: maxWidth,
    constraints: constraints,
  );
}

// -----------------------------------------------------------------------
// BOUTON CLASSIQUE
// -----------------------------------------------------------------------

if (constraints.hasBoundedWidth) {
  double availableWidth = constraints.maxWidth;

  if (maxWidth != null) {
    availableWidth = math.min(
      availableWidth,
      maxWidth,
    );
  }

  return _clampButtonWidth(
    width: availableWidth,
    minWidth: minWidth,
    maxWidth: maxWidth,
    constraints: constraints,
  );
}

return _clampButtonWidth(
  width: 300.0,
  minWidth: minWidth,
  maxWidth: maxWidth,
  constraints: constraints,
);


}

// ===========================================================================
// TRANSFORM
// ===========================================================================

GlassControlTransform _resolveActiveTransform(
GlassThemeState theme,
) {
final GlassControlTransform effectiveTransform =
widget.transform ?? theme.defaultTransform;


if (widget.transform != null) {
  return effectiveTransform;
}

return effectiveTransform.copyWith(
  isPressed: widget.enabled &&
      widget.buttonStyle?.enabled != false &&
      _isPressed,
);


}

// ===========================================================================
// RÉSOLUTION DU STYLE
// ===========================================================================

GlassButtonStyle _resolveStyle() {
return widget.buttonStyle ??
GlassButtonStyle(
height: widget.height ?? 50.0,
width: widget.width,
borderRadius: widget.borderRadius,
shape: widget.shape,
fontSize: widget.fontSize ?? 14.0,
leadingIconScale: widget.leadingIconScale,
bubbleRatio: widget.bubbleRatio,
iconRatio: widget.iconRatio,
backgroundColor: widget.backgroundColor,
);
}

// ===========================================================================
// RÉSOLUTION DES COULEURS ET DES DÉGRADÉS
// ===========================================================================

Color? _resolveTint(GlassButtonStyle style) {
return style.backgroundColor ??
widget.backgroundColor ??
_baseEffects.tintColor;
}

Color _resolveBackgroundForPainter({
required GlassButtonStyle style,
required Color? tint,
}) {
if (tint != null) {
return tint.withValues(
alpha: style.backgroundOpacity.clamp(0.0, 1.0).toDouble(),
);
}


if (_baseEffects.bgGradient.isNotEmpty) {
  return _baseEffects.bgGradient.first;
}

return Colors.transparent;


}

List<Color> _resolveBackgroundGradient({
required Color? tint,
required Color backgroundForPainter,
}) {
if (tint != null && tint.a == 0.0) {
return const [
Colors.transparent,
Colors.transparent,
];
}


if (tint != null) {
  return [
    backgroundForPainter,
    backgroundForPainter.withValues(
      alpha: backgroundForPainter.a * 0.9,
    ),
  ];
}

return _baseEffects.bgGradient;


}

List<Color> _resolveBorderGradient({
required Color? tint,
required GlassButtonStyle style,
}) {
if (tint != null && tint.a != 0.0) {
final Color borderColor = tint.withValues(
alpha: style.borderOpacity.clamp(0.0, 1.0).toDouble(),
);


  return [
    borderColor,
    borderColor.withValues(
      alpha: borderColor.a * 0.5,
    ),
  ];
}

return _baseEffects.borderGradient;


}

bool _isExplicitlyTransparent(Color? tint) {
return tint != null && tint.a == 0.0;
}

// ===========================================================================
// EFFETS EFFECTIFS
// ===========================================================================

GlassEffects _resolveEffectiveEffects({
required GlassButtonStyle style,
required List<Color> backgroundGradient,
required List<Color> borderGradient,
}) {
return _baseEffects.copyWith(
blur: style.enableBlur ? style.blur : 0.0,
bgBlur: style.enableBlur ? style.blur : 0.0,
surfaceOpacity: style.backgroundOpacity,
enableBorder: style.enableBorder,
borderOpacity: style.borderOpacity,
borderWidth: style.borderWidth,
borderRadius: style.borderRadius,
enableShadow: style.enableShadow,
shadowOpacity: style.shadowOpacity,
shadowBlur: style.shadowBlur,
shadowOffsetY: style.shadowOffsetY,
bgGradient: backgroundGradient,
borderGradient: borderGradient,
);
}

// ===========================================================================
// COULEURS EFFECTIVES
// ===========================================================================

_ButtonColors _resolveButtonColors({
required List<Color> gradient,
required GlassThemeState theme,
}) {
final bool isTransparentGradient =
gradient.isEmpty ||
gradient.every((color) => color.a == 0.0);


final Color textColor =
    widget.textStyle?.color ??
        widget.textColor ??
        GlassGradientPresets.textColorFor(
          gradient,
          fallback: theme.palette.textPrimary,
        );

final Color iconColor =
    widget.leadingIconColor ??
        (isTransparentGradient
            ? theme.palette.accent
            : GlassGradientPresets.iconColorFor(
                gradient,
                fallback: theme.palette.accent,
              ));

final Color trailingIconColor =
    widget.trailingIconColor ??
        (isTransparentGradient
            ? theme.palette.accent
            : GlassGradientPresets.iconColorFor(
                gradient,
                fallback: theme.palette.accent,
              ));

final Color spinnerColor =
    widget.spinnerColor ??
        (isTransparentGradient
            ? theme.palette.accent
            : GlassGradientPresets.spinnerColorFor(
                gradient,
                fallback: theme.palette.accent,
              ));

final Color bubbleIconColor =
    GlassGradientPresets.bubbleIconColorFor(
  gradient,
  fallback: textColor,
);

final Color bubbleBackgroundColor =
    GlassGradientPresets.bubbleBackgroundFor(
  gradient,
  opacity: 0.20,
  fallback: textColor,
);

final Color bubbleBorderColor =
    GlassGradientPresets.bubbleBorderColorFor(
  gradient,
  opacity: 0.24,
  fallback: textColor,
);

return _ButtonColors(
  text: textColor,
  icon: iconColor,
  trailingIcon: trailingIconColor,
  spinner: spinnerColor,
  bubbleIcon: bubbleIconColor,
  bubbleBackground: bubbleBackgroundColor,
  bubbleBorder: bubbleBorderColor,
);


}

// ===========================================================================
// BUILD
// ===========================================================================

@override
Widget build(BuildContext context) {
final theme = ref.watch(glassThemeProvider);


final GlassControlTransform activeTransform =
    _resolveActiveTransform(theme);

final GlassButtonStyle style = _resolveStyle();

final Color? tint = _resolveTint(style);

final bool isTransparentCard =
    _isExplicitlyTransparent(tint);

final Color backgroundForPainter =
    _resolveBackgroundForPainter(
  style: style,
  tint: tint,
);

final List<Color> effectiveBackgroundGradient =
    _resolveBackgroundGradient(
  tint: tint,
  backgroundForPainter: backgroundForPainter,
);

final List<Color> effectiveBorderGradient =
    _resolveBorderGradient(
  tint: tint,
  style: style,
);

final GlassEffects effectiveEffects =
    _resolveEffectiveEffects(
  style: style,
  backgroundGradient: effectiveBackgroundGradient,
  borderGradient: effectiveBorderGradient,
);

final _ButtonColors colors = _resolveButtonColors(
  gradient: effectiveBackgroundGradient,
  theme: theme,
);

final TextStyle? effectiveTextStyle =
    widget.textStyle?.copyWith(
  color: colors.text,
);

final GlassShapeType effectiveShape =
    style.borderRadius <= 0.5
        ? GlassShapeType.squareRounded
        : style.shape;

return LayoutBuilder(
  builder: (context, constraints) {
    final double finalWidth =
        _resolveFinalWidth(constraints, style);

    final double finalHeight = style.height;

    final double bubbleSize = _getBubbleSize(
      finalHeight,
      style,
    );

    final double bubbleIconSize = _getBubbleIconSize(
      bubbleSize,
      style,
    );

    final double realIconSize = _getRealIconSize(
      finalWidth,
      finalHeight,
      style,
    );

    final clipper = _GlassWidgetClipper(
      shape: effectiveShape,
      radius: style.borderRadius,
    );

    final double horizontalPadding =
        _getContentHorizontalPadding(style);

    final double availableContentWidth =
        _getAvailableContentWidth(
      finalWidth,
      horizontalPadding,
    );

    final bool canTap = widget.enabled && style.enabled;

    // -------------------------------------------------------------------
    // BOUTON ICÔNE SEULE
    // -------------------------------------------------------------------

    if (widget.onlyIcon && widget.leadingIcon != null) {
      return _wrapWithTooltip(
        SizedBox(
          width: finalWidth,
          height: finalHeight,
          child: _buildOnlyIconButton(
            bubbleSize: bubbleSize,
            iconSize: bubbleIconSize,
            canTap: canTap,
            iconColor: colors.bubbleIcon,
            bubbleBackgroundColor: colors.bubbleBackground,
            bubbleBorderColor: colors.bubbleBorder,
          ),
        ),
      );
    }

    // -------------------------------------------------------------------
    // BOUTON COMPLET
    // -------------------------------------------------------------------

    final Widget button = MouseRegion(
      cursor: canTap
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) {
        if (!_isHovered) {
          setState(() => _isHovered = true);
        }
      },
      onExit: (_) {
        if (_isHovered) {
          setState(() => _isHovered = false);
        }
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: canTap
            ? (_) {
                setState(() => _isPressed = true);
              }
            : null,
        onTapUp: canTap
            ? (_) {
                setState(() => _isPressed = false);
              }
            : null,
        onTapCancel: canTap
            ? () {
                setState(() => _isPressed = false);
              }
            : null,
        onTap: canTap ? widget.onTap : null,
        child: Opacity(
          opacity: canTap ? 1.0 : 0.55,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: _isPressed && canTap
                    ? 0.96
                    : (_isHovered && canTap ? 1.02 : 1.0),
                duration: const Duration(milliseconds: 100),
                curve: Curves.easeOut,
                child: Container(
                  width: finalWidth,
                  height: finalHeight,
                  decoration: activeTransform
                      .decorate(
                        BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(
                            style.borderRadius,
                          ),
                        ),
                        tint ?? theme.palette.accent,
                        backgroundForPainter,
                      )
                      .copyWith(
                        borderRadius: BorderRadius.circular(
                          style.borderRadius,
                        ),
                      ),
                  child: ClipPath(
                    clipper: clipper,
                    child: BackdropFilter(
                      filter: ImageFilter.blur(
                        sigmaX: effectiveEffects.blur,
                        sigmaY: effectiveEffects.blur,
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        alignment: Alignment.center,
                        children: [
                          if (!isTransparentCard)
                            IgnorePointer(
                              child: CustomPaint(
                                painter: GlassPainter(
                                  effects: effectiveEffects,
                                  shapeType: effectiveShape,
                                  useAquaReflect:
                                      widget.style ==
                                          GlassStyle.transparentAqua,
                                  customRadius: style.borderRadius,
                                ),
                              ),
                            ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: horizontalPadding,
                            ),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: availableContentWidth,
                                maxHeight: finalHeight,
                              ),
                                  child:
                                      (widget.showSpinner ||
                                          widget.child == null)
                                      ? _buildDynamicContent(
                                          style: style,
                                          calculatedHeight: finalHeight,
                                          realIconSize: realIconSize,
                                          bubbleSize: bubbleSize,
                                          bubbleIconSize: bubbleIconSize,
                                          availableWidth: availableContentWidth,
                                          textColor: colors.text,
                                          textStyle: effectiveTextStyle,
                                          iconColor: colors.icon,
                                          trailingIconColor:
                                              colors.trailingIcon,
                                          spinnerColor: colors.spinner,
                                          bubbleIconColor: colors.bubbleIcon,
                                          bubbleBackgroundColor:
                                              colors.bubbleBackground,
                                          bubbleBorderColor:
                                              colors.bubbleBorder,
                                          canTap: canTap,
                                        )
                                      : widget.child!,
                                ),
                              ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (widget.subLabel != null) ...[
                SizedBox(height: widget.subLabelSpacing),
                Text(
                  widget.subLabel!,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: widget.subLabelStyle ??
                      TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: colors.text.withValues(alpha: 0.70),
                        letterSpacing: 0.5,
                      ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    return _wrapWithTooltip(button);
  },
);


}

// ===========================================================================
// BOUTON ICÔNE SEULE
// ===========================================================================

Widget _buildOnlyIconButton({
required double bubbleSize,
required double iconSize,
required bool canTap,
required Color iconColor,
required Color bubbleBackgroundColor,
required Color bubbleBorderColor,
}) {
return Center(
child: GlassActionIcon(
size: bubbleSize,
enabled: canTap,
isActive: widget.leadingIconIsActive,
useTintedIcon: widget.useTintedIcon,
isInputFieldStyle: true,
color: iconColor,
bubbleBackgroundColor: bubbleBackgroundColor,
bubbleBorderColor: bubbleBorderColor,
glowColor: widget.showGlow
? widget.glowColor
: Colors.transparent,
onTap: canTap
? (widget.onLeadingIconTap ?? widget.onTap)
: null,
child: Icon(
widget.leadingIcon,
size: iconSize,
color: iconColor,
),
),
);
}

// ===========================================================================
// CONTENU DYNAMIQUE
// ===========================================================================

Widget _buildDynamicContent({
  required GlassButtonStyle style,
  required double calculatedHeight,
  required double realIconSize,
  required double bubbleSize,
  required double bubbleIconSize,
  required double availableWidth,
  required Color textColor,
  required TextStyle? textStyle,
  required Color iconColor,
  required Color trailingIconColor,
  required Color spinnerColor,
  required Color bubbleIconColor,
  required Color bubbleBackgroundColor,
  required Color bubbleBorderColor,
  required bool canTap,
}) {
  final bool hasIcon = widget.leadingIcon != null;

  final bool hasLabel =
      widget.label != null && widget.label!.trim().isNotEmpty;

  final bool hasTrailingIcon = widget.trailingIcon != null;

  final double spinnerSize = (calculatedHeight * 0.40)
      .clamp(16.0, 28.0)
      .toDouble();

  final Widget spinner = SizedBox(
    width: spinnerSize,
    height: spinnerSize,
    child: CircularProgressIndicator(
      strokeWidth: 2.2,
      valueColor: AlwaysStoppedAnimation<Color>(spinnerColor),
    ),
  );

  final List<Widget> overlayChildren = <Widget>[];

  // -----------------------------------------------------------------------
  // LIBELLÉ CENTRÉ
  // -----------------------------------------------------------------------

  if (hasLabel) {
    final double leadingReservation = hasIcon &&
            (widget.iconPosition == GlassButtonIconPosition.left ||
                widget.iconPosition == GlassButtonIconPosition.right)
        ? bubbleSize + 8.0
        : 0.0;

    final double trailingReservation = hasTrailingIcon ? 30.0 : 0.0;

    final double sideReservation = math.max(
      leadingReservation,
      trailingReservation,
    );

    final double labelWidth = math.max(
      1.0,
      availableWidth - sideReservation * 2,
    );

    overlayChildren.add(
      Positioned.fill(
        child: Center(
          child: SizedBox(
            width: labelWidth,
            child: Text(
              widget.label!,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textStyle ??
                  TextStyle(
                    fontWeight: FontWeight.w600,
                    color: textColor,
                    fontSize: style.fontSize,
                    letterSpacing: 0.2,
                  ),
            ),
          ),
        ),
      ),
    );
  }

  // -----------------------------------------------------------------------
  // ICÔNE PRINCIPALE
  // -----------------------------------------------------------------------

  if (hasIcon && !(widget.showSpinner && widget.replaceIcon)) {
    final effectivePosition = hasLabel
        ? widget.iconPosition
        : GlassButtonIconPosition.center;

    switch (effectivePosition) {
      case GlassButtonIconPosition.left:
        overlayChildren.add(
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: Align(
              alignment: Alignment.centerLeft,
              child: _buildButtonIcon(
                bubbleSize: bubbleSize,
                bubbleIconSize: bubbleIconSize,
                realIconSize: realIconSize,
                availableWidth: availableWidth,
                iconColor: iconColor,
                bubbleIconColor: bubbleIconColor,
                bubbleBackgroundColor: bubbleBackgroundColor,
                bubbleBorderColor: bubbleBorderColor,
                canTap: canTap,
              ),
            ),
          ),
        );
        break;

      case GlassButtonIconPosition.center:
        overlayChildren.add(
          Positioned.fill(
            child: Center(
              child: _buildButtonIcon(
                bubbleSize: bubbleSize,
                bubbleIconSize: bubbleIconSize,
                realIconSize: realIconSize,
                availableWidth: availableWidth,
                iconColor: iconColor,
                bubbleIconColor: bubbleIconColor,
                bubbleBackgroundColor: bubbleBackgroundColor,
                bubbleBorderColor: bubbleBorderColor,
                canTap: canTap,
              ),
            ),
          ),
        );
        break;

      case GlassButtonIconPosition.right:
        overlayChildren.add(
          Positioned(
            right: hasTrailingIcon ? 28.0 : 0.0,
            top: 0,
            bottom: 0,
            child: Align(
              alignment: Alignment.centerRight,
              child: _buildButtonIcon(
                bubbleSize: bubbleSize,
                bubbleIconSize: bubbleIconSize,
                realIconSize: realIconSize,
                availableWidth: availableWidth,
                iconColor: iconColor,
                bubbleIconColor: bubbleIconColor,
                bubbleBackgroundColor: bubbleBackgroundColor,
                bubbleBorderColor: bubbleBorderColor,
                canTap: canTap,
              ),
            ),
          ),
        );
        break;
    }
  }

  // -----------------------------------------------------------------------
  // ICÔNE SECONDAIRE
  // -----------------------------------------------------------------------

  if (hasTrailingIcon) {
    overlayChildren.add(
      Positioned(
        right: 0,
        top: 0,
        bottom: 0,
        child: Center(
          child: AnimatedRotation(
            turns: widget.trailingIconTurns,
            duration: widget.trailingIconAnimationDuration,
            curve: Curves.easeInOut,
            child: Icon(
              widget.trailingIcon!,
              size: 18,
              color: trailingIconColor,
            ),
          ),
        ),
      ),
    );
  }

  // -----------------------------------------------------------------------
  // INDICATEUR DE CHARGEMENT
  // -----------------------------------------------------------------------

  if (widget.showSpinner) {
    switch (widget.spinnerPosition) {
      case SpinnerPosition.left:
        overlayChildren.add(
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: Align(
              alignment: Alignment.centerLeft,
              child: spinner,
            ),
          ),
        );
        break;

      case SpinnerPosition.right:
        overlayChildren.add(
          Positioned(
            right: hasTrailingIcon ? 26.0 : 0.0,
            top: 0,
            bottom: 0,
            child: Align(
              alignment: Alignment.centerRight,
              child: spinner,
            ),
          ),
        );
        break;
    }
  }

  // -----------------------------------------------------------------------
  // RENDU FINAL
  // -----------------------------------------------------------------------

  if (overlayChildren.isEmpty) {
    return const SizedBox.shrink();
  }

  return SizedBox(
    width: availableWidth,
    height: calculatedHeight,
    child: Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: overlayChildren,
    ),
  );
}


// ===========================================================================
// ICÔNES
// ===========================================================================

Widget _buildButtonIcon({
required double bubbleSize,
required double bubbleIconSize,
required double realIconSize,
required double availableWidth,
required Color iconColor,
required Color bubbleIconColor,
required Color bubbleBackgroundColor,
required Color bubbleBorderColor,
required bool canTap,
}) {
if (widget.useIconBubble) {
return _buildIconBubble(
bubbleSize: bubbleSize,
iconSize: bubbleIconSize,
iconColor: bubbleIconColor,
bubbleBackgroundColor: bubbleBackgroundColor,
bubbleBorderColor: bubbleBorderColor,
canTap: canTap,
);
}


return _buildGlassIcon(
  math.min(realIconSize, availableWidth),
  iconColor,
  canTap: canTap,
);


}

Widget _buildIconBubble({
required double bubbleSize,
required double iconSize,
required Color iconColor,
required Color bubbleBackgroundColor,
required Color bubbleBorderColor,
required bool canTap,
}) {
return GlassActionIcon(
size: bubbleSize,
enabled: canTap,
isActive: widget.leadingIconIsActive,
useTintedIcon: widget.useTintedIcon,
isInputFieldStyle: true,
color: iconColor,
bubbleBackgroundColor: bubbleBackgroundColor,
bubbleBorderColor: bubbleBorderColor,
glowColor: widget.showGlow
? widget.glowColor
: Colors.transparent,
onTap: canTap
? (widget.onLeadingIconTap ?? widget.onTap)
: null,
child: Icon(
widget.leadingIcon,
size: iconSize,
color: iconColor,
),
);
}

Widget _buildGlassIcon(
double realIconSize,
Color iconColor, {
required bool canTap,
}) {
return Center(
child: GlassIcon(
icon: widget.leadingIcon!,
baseColor: iconColor,
size: realIconSize,
isActive: widget.leadingIconIsActive,
onTap: canTap
? (widget.onLeadingIconTap ?? widget.onTap)
: null,
),
);
}
}

// ============================================================================
// COULEURS DU BOUTON
// ============================================================================

class _ButtonColors {
final Color text;
final Color icon;
final Color trailingIcon;
final Color spinner;
final Color bubbleIcon;
final Color bubbleBackground;
final Color bubbleBorder;

const _ButtonColors({
required this.text,
required this.icon,
required this.trailingIcon,
required this.spinner,
required this.bubbleIcon,
required this.bubbleBackground,
required this.bubbleBorder,
});
}

// ============================================================================
// CLIPPER
// ============================================================================

class _GlassWidgetClipper extends CustomClipper<Path> {
final GlassShapeType shape;
final double radius;

const _GlassWidgetClipper({
required this.shape,
required this.radius,
});

@override
Path getClip(Size size) {
final path = Path();
final rect = Offset.zero & size;


final double safeRadius = radius
    .clamp(0.0, 1000.0)
    .toDouble();

switch (shape) {
  case GlassShapeType.circle:
    final double diameter = math.min(
      size.width,
      size.height,
    );

    final double left = (size.width - diameter) / 2;
    final double top = (size.height - diameter) / 2;

    path.addOval(
      Rect.fromLTWH(
        left,
        top,
        diameter,
        diameter,
      ),
    );
    break;

  case GlassShapeType.squareRounded:
  case GlassShapeType.capsuleVertical:
  case GlassShapeType.pillHorizontal:
  case GlassShapeType.pill:
  case GlassShapeType.stadium:
    path.addRRect(
      RRect.fromRectAndRadius(
        rect,
        Radius.circular(safeRadius),
      ),
    );
    break;
}

return path;


}

@override
bool shouldReclip(
covariant _GlassWidgetClipper oldClipper,
) {
return oldClipper.shape != shape ||
oldClipper.radius != radius;
}
}
