import 'package:flutter/material.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';
import '../../enums/glass_enums.dart';

class GlassSliderTrack extends StatelessWidget {
  final double trackTop;
  final double trackHeight;
  final double thumbLeft;
  final double activeTrackWidth;
  final double thumbOuterSize;
  final double thumbInnerSize;
  final Color activeColor;
  final Color trackColor;
  final bool isDragging;
  final GlassSliderTickMark tickMark;
  final List<double> tickPositions;
  final Color tickColor;
  final double tickDotSize;
  final double tickLineWidth;
  final double tickLineHeight;
  final GlassControlTransform transform;
  final GlassStyle? style;

  const GlassSliderTrack({
    required this.trackTop,
    required this.trackHeight,
    required this.thumbLeft,
    required this.activeTrackWidth,
    required this.thumbOuterSize,
    required this.thumbInnerSize,
    required this.activeColor,
    required this.trackColor,
    required this.isDragging,
    required this.tickMark,
    required this.tickPositions,
    required this.tickColor,
    required this.transform,
    this.style,
    this.tickDotSize = 6.0,
    this.tickLineWidth = 2.0,
    this.tickLineHeight = 8.0,
    super.key,
  });

  bool _isAqua(GlassStyle? s) {
    if (s == null) return true;
    return s == GlassStyle.transparentAqua || s == GlassStyle.solidAqua;
  }

  @override
  Widget build(BuildContext context) {
    final safeTrackTop = trackTop.isFinite ? trackTop : 0.0;
    final safeTrackHeight = trackHeight.isFinite ? trackHeight.clamp(0.0, double.infinity).toDouble() : 0.0;
    final safeThumbOuterSize = thumbOuterSize.isFinite ? thumbOuterSize.clamp(0.0, double.infinity).toDouble() : 0.0;
    final safeThumbInnerSize = thumbInnerSize.isFinite ? thumbInnerSize.clamp(0.0, double.infinity).toDouble() : 0.0;
    final safeTickDotSize = tickDotSize.isFinite ? tickDotSize.clamp(0.0, double.infinity).toDouble() : 0.0;
    final safeTickLineWidth = tickLineWidth.isFinite ? tickLineWidth.clamp(0.0, double.infinity).toDouble() : 0.0;
    final safeTickLineHeight = tickLineHeight.isFinite ? tickLineHeight.clamp(0.0, double.infinity).toDouble() : 0.0;

    final thumbTop = safeTrackTop + (safeTrackHeight / 2) - (safeThumbOuterSize / 2);
    final effectiveTransform = transform.copyWithPressed(isDragging);
    final isAquaStyle = _isAqua(style);

    return MouseRegion(
      cursor: isDragging ? SystemMouseCursors.grabbing : SystemMouseCursors.click,
      child: LayoutBuilder(builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite ? constraints.maxWidth.clamp(0.0, double.infinity).toDouble() : 0.0;
        final effectiveUsableWidth = (width - safeThumbOuterSize).clamp(0.0, double.infinity).toDouble();
        final safeActiveTrackWidth = activeTrackWidth.isFinite ? activeTrackWidth.clamp(0.0, effectiveUsableWidth).toDouble() : 0.0;

        return Stack(clipBehavior: Clip.none, children: [
          // RAIL INACTIF
          Positioned(
            top: safeTrackTop, left: safeThumbOuterSize / 2, right: safeThumbOuterSize / 2,
            child: Container(
              height: safeTrackHeight,
              decoration: BoxDecoration(
                color: isAquaStyle ? trackColor : trackColor.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(safeTrackHeight),
              ),
            ),
          ),
          // RAIL ACTIF
          Positioned(
            top: safeTrackTop, left: safeThumbOuterSize / 2, width: safeActiveTrackWidth,
            child: Container(
              height: safeTrackHeight,
              decoration: BoxDecoration(
                color: isAquaStyle ? activeColor : activeColor,
                gradient: isAquaStyle ? null : LinearGradient(colors: [activeColor, activeColor.withValues(alpha: 0.7)]),
                borderRadius: BorderRadius.circular(safeTrackHeight),
              ),
            ),
          ),
          // REPERES
          if (tickMark != GlassSliderTickMark.none)
            ...tickPositions.map((position) {
              final safePosition = position.clamp(0.0, 1.0).toDouble();
              final centerX = (safeThumbOuterSize / 2) + (safePosition * effectiveUsableWidth);
              if (tickMark == GlassSliderTickMark.dot) {
                return Positioned(
                  left: centerX - (safeTickDotSize / 2), top: safeTrackTop + (safeTrackHeight / 2) - (safeTickDotSize / 2),
                  child: Container(width: safeTickDotSize, height: safeTickDotSize, decoration: BoxDecoration(color: tickColor, shape: BoxShape.circle)),
                );
              }
              return Positioned(
                left: centerX - (safeTickLineWidth / 2), top: safeTrackTop + (safeTrackHeight / 2) - (safeTickLineHeight / 2),
                child: Container(width: safeTickLineWidth, height: safeTickLineHeight, decoration: BoxDecoration(color: tickColor, borderRadius: BorderRadius.circular(safeTickLineWidth))),
              );
            }),
          // THUMB
          Positioned(
            left: thumbLeft, top: thumbTop,
            child: Container(
              width: safeThumbOuterSize, height: safeThumbOuterSize,
              decoration: effectiveTransform.thumbDecoration(activeColor),
              child: Center(child: Container(width: safeThumbInnerSize, height: safeThumbInnerSize, decoration: BoxDecoration(color: activeColor, shape: BoxShape.circle))),
            ),
          ),
        ]);
      }),
    );
  }
}