// file: src/components/tooltip/glass_tooltip.dart
import 'package:flutter/material.dart';
import 'package:universal_glass/components/tooltip/balloon_painter.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/theme/glass_effects.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';
import 'package:universal_glass/utils/glass_tooltip_colors.dart';

class GlassTooltip extends StatelessWidget {
  final String title;
  final String body;
  final GlassTooltipIcon iconType;
  final GlassTooltipPosition position;
  final Color? backgroundColor;
  final Gradient? gradient;
  final Color? borderColor;
  final double borderWidth;
  final double borderRadius;
  final double arrowWidth;
  final double arrowHeight;
  final double arrowOffset;
  final double width;
  final Color? infoIconColor;
  final Color? warnIconColor;
  final Color? titleColor;
  final Color? bodyColor;
  final GlassStyle? style;
  final GlassEffects? effects;
  final GlassControlTransform? transform;

  const GlassTooltip({
    super.key,
    required this.title,
    required this.body,
    this.iconType = GlassTooltipIcon.info,
    this.position = GlassTooltipPosition.top,
    this.backgroundColor,
    this.gradient,
    this.borderColor,
    this.borderWidth = 1.0,
    this.borderRadius = 12.0,
    this.arrowWidth = 12.0,
    this.arrowHeight = 12.0,
    this.arrowOffset = 20.0,
    this.width = 260.0,
    this.infoIconColor,
    this.warnIconColor,
    this.titleColor,
    this.bodyColor,
    this.style,
    this.effects,
    this.transform,
  });

  @override
  Widget build(BuildContext context) {
    final scopedLayout = GlassLayoutScope.maybeOf(context);
    final isWarn = iconType == GlassTooltipIcon.warn;

    final effectiveBorderRadius = scopedLayout == null ? borderRadius : scopedLayout.radius(borderRadius);
    final effectiveArrowWidth = scopedLayout == null ? arrowWidth : scopedLayout.size(arrowWidth);
    final effectiveArrowHeight = scopedLayout == null ? arrowHeight : scopedLayout.size(arrowHeight);
    final effectiveArrowOffset = scopedLayout == null ? arrowOffset : scopedLayout.size(arrowOffset);
    final effectiveWidth = scopedLayout == null ? width : scopedLayout.size(width);
    final effectiveBorderWidth = scopedLayout == null ? borderWidth : scopedLayout.visual(borderWidth);
    final effectiveTitleFontSize = scopedLayout == null ? 14.0 : scopedLayout.fontSize(14.0);
    final effectiveBodyFontSize = scopedLayout == null ? 12.5 : scopedLayout.fontSize(12.5);

    final palette = scopedLayout?.palette;

    final resolvedBackgroundColor = GlassTooltipColors.resolveBg(explicit: backgroundColor);
    final resolvedTitleColor = GlassTooltipColors.resolveTitle(explicit: titleColor);
    final resolvedBodyColor = GlassTooltipColors.resolveBody(explicit: bodyColor);

    final resolvedInfoIconColor = infoIconColor ?? palette?.accent ?? GlassTooltipColors.info;
    final resolvedWarnIconColor = warnIconColor ?? GlassTooltipColors.warn;
    final iconBackgroundColor = isWarn ? resolvedWarnIconColor : resolvedInfoIconColor;
    final iconCharacter = isWarn ? '!' : 'i';

    // FIX BUSSEAU : on garde bg blanc, mais on prend border + shadows du transform
    final effectiveTransform = transform ?? const GlassControlTransform.neon(depth: 2);
    final decorated = effectiveTransform.decorate(
      const BoxDecoration(),
      iconBackgroundColor,
      resolvedBackgroundColor,
    );

    // border du busseau (sinon invisible)
    final Color finalBorderColor;
    final double finalBorderWidth;
    if (decorated.border is Border) {
      final b = decorated.border as Border;
      finalBorderColor = b.top.color;
      finalBorderWidth = b.top.width;
    } else {
      finalBorderColor = GlassTooltipColors.resolveBorder(explicit: borderColor);
      finalBorderWidth = effectiveBorderWidth;
    }

    final List<BoxShadow> finalShadows = decorated.boxShadow ?? const [
      BoxShadow(color: Color(0x1A000000), blurRadius: 16, offset: Offset(0, 4)),
    ];

    return Container(
      width: effectiveWidth,
      decoration: BoxDecoration(boxShadow: finalShadows),
      child: CustomPaint(
        painter: BalloonPainter(
          position: position,
          backgroundColor: resolvedBackgroundColor, // toujours blanc
          gradient: gradient, // on ignore le gradient noir du busseau volontairement
          borderColor: finalBorderColor,
          borderWidth: finalBorderWidth,
          borderRadius: effectiveBorderRadius,
          arrowWidth: effectiveArrowWidth,
          arrowHeight: effectiveArrowHeight,
          arrowOffset: effectiveArrowOffset,
        ),
        child: Padding(
          padding: EdgeInsets.all(scopedLayout == null ? 12.0 : scopedLayout.spacing(12.0)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: scopedLayout == null ? 24.0 : scopedLayout.size(24.0),
                height: scopedLayout == null ? 24.0 : scopedLayout.size(24.0),
                decoration: BoxDecoration(color: iconBackgroundColor, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Text(iconCharacter, style: TextStyle(color: Colors.white, fontSize: scopedLayout == null ? 14.0 : scopedLayout.fontSize(14.0), fontWeight: FontWeight.bold, height: 1.0)),
              ),
              SizedBox(width: scopedLayout == null ? 10.0 : scopedLayout.spacing(10.0)),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: resolvedTitleColor, fontSize: effectiveTitleFontSize, fontWeight: FontWeight.w700, height: 1.2)),
                    SizedBox(height: scopedLayout == null ? 4.0 : scopedLayout.spacing(4.0)),
                    Text(body, style: TextStyle(color: resolvedBodyColor, fontSize: effectiveBodyFontSize, height: 1.35)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}