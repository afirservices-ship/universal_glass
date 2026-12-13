
import 'package:flutter/material.dart';

import 'package:universal_glass/core/colors/app_colors.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';

/// Indicateurs de pagination du GenericCarousel.
///
/// L'indicateur actif utilise :
/// - un anneau extérieur translucide et en relief ;
/// - un point central accentué ;
/// - un halo lumineux.
///
/// Les indicateurs inactifs restent discrets.
///
/// Lorsque [glass] est fourni, les dimensions et les espacements
/// sont adaptés au contexte de mise en page Universal Glass.
class GenericCarouselIndicators extends StatelessWidget {
  const GenericCarouselIndicators({
    super.key,
    required this.itemCount,
    required this.currentPage,
    this.activeColor,
    this.inactiveColor,
    this.verticalPadding = 10,
    this.glass,
    this.onPageSelected,
    this.dotSize = 7.0,
    this.activeSize = 14.0,
    this.spacing = 6.0,
    this.ringWidth = 1.4,
    this.centerScale = 0.48,
    this.activeAlpha = 0.95,
    this.inactiveAlpha = 0.30,
    this.glowIntensity = 0.32,
    this.transform,
  });

  final int itemCount;
  final int currentPage;

  /// Couleur de l'indicateur actif.
  ///
  /// Par défaut, utilise [GlassLayoutContext.focusColor] si disponible,
  /// sinon la couleur principale de l'application.
  final Color? activeColor;

  /// Couleur des indicateurs inactifs.
  final Color? inactiveColor;

  /// Espacement vertical du composant.
  final double verticalPadding;

  /// Contexte Universal Glass facultatif.
  final GlassLayoutContext? glass;

  /// Callback déclenché lorsqu'un indicateur est sélectionné.
  ///
  /// Si aucun callback n'est fourni, les indicateurs restent décoratifs.
  final ValueChanged<int>? onPageSelected;

  final double dotSize;
  final double activeSize;
  final double spacing;
  final double ringWidth;
  final double centerScale;
  final double activeAlpha;
  final double inactiveAlpha;
  final double glowIntensity;
  /// Transformation visuelle facultative fournie par le carrousel.
///
/// Si elle est absente, les transformations spécifiques aux indicateurs
/// sont conservées.
final GlassControlTransform? transform;

  static const Duration _animationDuration =
      Duration(milliseconds: 220);

  static const Curve _animationCurve = Curves.easeOutCubic;

  @override
  Widget build(BuildContext context) {
    if (itemCount <= 1) {
      return const SizedBox.shrink();
    }

    final int safeIndex = currentPage.clamp(0, itemCount - 1);

    final bool isDark =
        Theme.of(context).brightness == Brightness.dark;

    final Color accentColor =
        activeColor ?? glass?.focusColor ?? AppColors.primaryRed;

    final Color effectiveInactiveColor = inactiveColor ??
        (isDark ? Colors.white30 : Colors.grey.shade400);

    final double safeDotSize = _size(dotSize);
    final double safeActiveSize = _size(activeSize);
    final double safeSpacing = _spacing(spacing);
    final double safeRingWidth = _size(ringWidth);
    final double safeVerticalPadding = _spacing(verticalPadding);

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: safeVerticalPadding,
      ),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: List<Widget>.generate(
            itemCount,
            (int index) {
              final bool active = index == safeIndex;

              return Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: safeSpacing / 2,
                ),
                child: Semantics(
                  button: onPageSelected != null,
                  selected: active,
                  label: 'Page ${index + 1} sur $itemCount',
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onPageSelected == null
                          ? null
                          : () => onPageSelected!(index),
                      customBorder: const CircleBorder(),
                      child: SizedBox(
                        width: safeActiveSize,
                        height: safeActiveSize,
                        child: Center(
                          child: _GenericCarouselIndicatorDot(
                            active: active,
                            size: active
                                ? safeActiveSize
                                : safeDotSize,
                            accentColor: accentColor,
                            inactiveColor: effectiveInactiveColor,
                            ringWidth: safeRingWidth,
                            centerScale: centerScale,
                            activeAlpha: activeAlpha,
                            inactiveAlpha: inactiveAlpha,
                            glowIntensity: glowIntensity,
                            animationDuration: _animationDuration,
                            animationCurve: _animationCurve,
                            transform: transform,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  double _size(double value) {
    return glass?.size(value) ?? value;
  }

  double _spacing(double value) {
    return glass?.spacing(value) ?? value;
  }
}

/// Indicateur individuel avec relief, anneau et halo lumineux.
class _GenericCarouselIndicatorDot extends StatelessWidget {
  const _GenericCarouselIndicatorDot({
    required this.active,
    required this.size,
    required this.accentColor,
    required this.inactiveColor,
    required this.ringWidth,
    required this.centerScale,
    required this.activeAlpha,
    required this.inactiveAlpha,
    required this.glowIntensity,
    required this.animationDuration,
    required this.animationCurve,
    required this.transform,
  });

  final bool active;
  final double size;
  final Color accentColor;
  final Color inactiveColor;
  final double ringWidth;
  final double centerScale;
  final double activeAlpha;
  final double inactiveAlpha;
  final double glowIntensity;
  final Duration animationDuration;
  final Curve animationCurve;
final GlassControlTransform? transform;
  static const GlassControlTransform _activeTransform =
      GlassControlTransform.convex(
    depth: 3,
    bevel: 2,
  );

  static const GlassControlTransform _inactiveTransform =
      GlassControlTransform.convex(
    depth: 1,
    bevel: 1,
  );

  static const GlassControlTransform _centerTransform =
      GlassControlTransform.convex(
    depth: 2,
    bevel: 1,
  );

  @override
  Widget build(BuildContext context) {
    final double centerSize = size * centerScale;

    final Color outerBackground = active
        ? accentColor.withValues(alpha: activeAlpha * 0.16)
        : inactiveColor.withValues(alpha: inactiveAlpha);

    final List<BoxShadow>? halo = active
        ? <BoxShadow>[
            BoxShadow(
              color: accentColor.withValues(
                alpha: glowIntensity,
              ),
              blurRadius: size * 0.9,
              spreadRadius: 0.5,
            ),
          ]
        : null;

    final BoxDecoration baseOuterDecoration = BoxDecoration(
      shape: BoxShape.circle,
      color: outerBackground,
      border: active
          ? Border.all(
              color: accentColor.withValues(
                alpha: activeAlpha,
              ),
              width: ringWidth,
            )
          : null,
      boxShadow: halo,
    );

    final BoxDecoration transformedOuterDecoration = active
        ? _activeTransform.decorate(
            baseOuterDecoration,
            accentColor,
            outerBackground,
          )
        : _inactiveTransform.decorate(
            baseOuterDecoration,
            accentColor,
            outerBackground,
          );

    // Préserve le halo après application du relief.
    final BoxDecoration outerDecoration =
        transformedOuterDecoration.copyWith(
      boxShadow: halo,
    );

    final Color centerBackground = active
        ? accentColor
        : inactiveColor.withValues(alpha: inactiveAlpha);

    final BoxDecoration baseCenterDecoration = BoxDecoration(
      shape: BoxShape.circle,
      color: centerBackground,
    );

    final BoxDecoration centerDecoration =
        _centerTransform.decorate(
      baseCenterDecoration,
      accentColor,
      centerBackground,
    );

    return AnimatedContainer(
      duration: animationDuration,
      curve: animationCurve,
      width: size,
      height: size,
      decoration: outerDecoration,
      child: Center(
        child: AnimatedContainer(
          duration: animationDuration,
          curve: animationCurve,
          width: active ? centerSize : size,
          height: active ? centerSize : size,
          decoration: centerDecoration,
        ),
      ),
    );
  }
}

