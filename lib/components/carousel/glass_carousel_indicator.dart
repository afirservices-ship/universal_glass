
import 'package:flutter/material.dart';

import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';

/// Indicateurs de position du [GlassCarousel].
///
/// L'indicateur actif est représenté par :
/// - un anneau extérieur translucide avec relief ;
/// - un point central accentué ;
/// - un halo lumineux.
///
/// Les indicateurs inactifs restent discrets.
/// Les animations implicites originales sont conservées.
class GlassCarouselIndicator extends StatelessWidget {
  const GlassCarouselIndicator({
    super.key,
    required this.itemCount,
    required this.currentIndex,
    required this.onTap,
    required this.glass,
    this.dotSize = 7.0,
    this.activeSize = 14.0,
    this.spacing = 6.0,
    this.ringWidth = 1.4,
    this.centerScale = 0.48,
    this.activeAlpha = 0.95,
    this.inactiveAlpha = 0.30,
    this.glowIntensity = 0.32,
  });

  final int itemCount;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final GlassLayoutContext glass;

  final double dotSize;
  final double activeSize;
  final double spacing;
  final double ringWidth;
  final double centerScale;
  final double activeAlpha;
  final double inactiveAlpha;
  final double glowIntensity;

  static const Duration _animationDuration = Duration(milliseconds: 220);
  static const Curve _animationCurve = Curves.easeOutCubic;

  @override
  Widget build(BuildContext context) {
    if (itemCount <= 1) {
      return const SizedBox.shrink();
    }

    final Color accentColor = glass.focusColor;
    final int safeIndex = currentIndex.clamp(0, itemCount - 1);

    final double safeDotSize = glass.size(dotSize);
    final double safeActiveSize = glass.size(activeSize);
    final double safeSpacing = glass.spacing(spacing);
    final double safeRingWidth = glass.size(ringWidth);

    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int index = 0; index < itemCount; index++)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: safeSpacing / 2,
              ),
              child: Semantics(
                button: true,
                selected: index == safeIndex,
                label: 'Aller à la page ${index + 1}',
                child: InkWell(
                  onTap: () => onTap(index),
                  borderRadius: BorderRadius.circular(safeActiveSize),
                  child: SizedBox(
                    width: safeActiveSize,
                    height: safeActiveSize,
                    child: Center(
                      child: _IndicatorDot(
                        // Pas de clé dépendant de l'état actif :
                        // le widget conserve son état entre les transitions.
                        active: index == safeIndex,
                        size: index == safeIndex
                            ? safeActiveSize
                            : safeDotSize,
                        accentColor: accentColor,
                        ringWidth: safeRingWidth,
                        centerScale: centerScale,
                        activeAlpha: activeAlpha,
                        inactiveAlpha: inactiveAlpha,
                        glowIntensity: glowIntensity,
                        animationDuration: _animationDuration,
                        animationCurve: _animationCurve,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

  class _IndicatorDot extends StatelessWidget {
  const _IndicatorDot({
    required this.active,
    required this.size,
    required this.accentColor,
    required this.ringWidth,
    required this.centerScale,
    required this.activeAlpha,
    required this.inactiveAlpha,
    required this.glowIntensity,
    required this.animationDuration,
    required this.animationCurve,
  });

  final bool active;
  final double size;
  final Color accentColor;
  final double ringWidth;
  final double centerScale;
  final double activeAlpha;
  final double inactiveAlpha;
  final double glowIntensity;
  final Duration animationDuration;
  final Curve animationCurve;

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

    final Color outerBackground = accentColor.withValues(
      alpha: active ? activeAlpha * 0.16 : inactiveAlpha,
    );

    final List<BoxShadow>? halo = active
        ? [
            BoxShadow(
              color: accentColor.withValues(alpha: glowIntensity),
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
              color: accentColor.withValues(alpha: activeAlpha),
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

    // Le transform ne doit pas supprimer le halo lumineux.
    final BoxDecoration outerDecoration =
        transformedOuterDecoration.copyWith(boxShadow: halo);

    final Color centerBackground = active
        ? accentColor
        : accentColor.withValues(alpha: inactiveAlpha);

    final BoxDecoration baseCenterDecoration = BoxDecoration(
      shape: BoxShape.circle,
      color: centerBackground,
    );

    final BoxDecoration centerDecoration = _centerTransform.decorate(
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
      child: AnimatedAlign(
        duration: animationDuration,
        curve: animationCurve,
        alignment: Alignment.center,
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

