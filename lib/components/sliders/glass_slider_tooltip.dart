import 'package:flutter/material.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';

class GlassSliderTooltip extends StatefulWidget {
  final String value;
  final GlassSliderTooltipShape shape;
  final bool visible;
  final Color activeColor;
  final Color textColor;
  final Color? backgroundColor;
  final double borderRadius;
  final double borderWidth;
  final double backgroundOpacity;
  final double borderOpacity;
  final GlassControlTransform transform;
  final GlassStyle? style;
  final bool isDragging;

  const GlassSliderTooltip({
    super.key,
    required this.value,
    required this.shape,
    required this.visible,
    required this.activeColor,
    required this.textColor,
    required this.transform,
    this.style,
    this.backgroundColor,
    this.borderRadius = 6.0,
    this.borderWidth = 1.0,
    this.backgroundOpacity = 0.14,
    this.borderOpacity = 0.30,
    this.isDragging = false,
  });

  Color get color => activeColor;

  @override
  State<GlassSliderTooltip> createState() => _GlassSliderTooltipState();
}

class _GlassSliderTooltipState extends State<GlassSliderTooltip> {
  bool _isAqua(GlassStyle? s) => s == null || s == GlassStyle.transparentAqua || s == GlassStyle.solidAqua;

  Color _resolveBackgroundColor(bool isAquaStyle) {
    if (widget.backgroundColor != null) return widget.backgroundColor!;
    // IMPORTANT: pas de Colors.white en dur, on garde activeColor pour voir le busseau
    if (isAquaStyle) return Colors.white.withValues(alpha: widget.backgroundOpacity);
    return widget.activeColor.withValues(alpha: widget.backgroundOpacity.clamp(0.0, 1.0));
  }

  Color _resolveBorderColor(bool isAquaStyle) {
    if (isAquaStyle) return Colors.white.withValues(alpha: widget.borderOpacity);
    return widget.activeColor.withValues(alpha: widget.borderOpacity);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.visible) return const SizedBox(width: 48, height: 58);
    final isAquaStyle = _isAqua(widget.style);
    final effectiveTransform = widget.transform.copyWithPressed(widget.isDragging);
    final bg = _resolveBackgroundColor(isAquaStyle);
    final border = _resolveBorderColor(isAquaStyle);

    switch (widget.shape) {
      case GlassSliderTooltipShape.rectangular:
        return _RectangularTooltip(value: widget.value, activeColor: widget.activeColor, textColor: widget.textColor, backgroundColor: bg, borderColor: border, borderRadius: widget.borderRadius, borderWidth: widget.borderWidth, transform: effectiveTransform);
      case GlassSliderTooltipShape.paddle:
        return _PaddleTooltip(value: widget.value, activeColor: widget.activeColor, textColor: widget.textColor, backgroundColor: bg, borderColor: border, transform: effectiveTransform);
    }
  }
}

class _RectangularTooltip extends StatelessWidget {
  final String value; final Color activeColor; final Color textColor; final Color backgroundColor; final Color borderColor; final double borderRadius; final double borderWidth; final GlassControlTransform transform;
  const _RectangularTooltip({required this.value, required this.activeColor, required this.textColor, required this.backgroundColor, required this.borderColor, required this.borderRadius, required this.borderWidth, required this.transform});
  @override
  Widget build(BuildContext context) {
    final baseDeco = BoxDecoration(color: backgroundColor, borderRadius: BorderRadius.circular(borderRadius), border: Border.all(color: borderColor, width: borderWidth));
    final withTransform = transform.decorate(baseDeco, activeColor, backgroundColor);
    final finalDeco = withTransform.copyWith(borderRadius: BorderRadius.circular(borderRadius));
    return SizedBox(height: 58, child: Column(mainAxisSize: MainAxisSize.min, children: [
      AnimatedContainer(duration: const Duration(milliseconds: 120), constraints: const BoxConstraints(minWidth: 36), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: finalDeco, child: Text(value, textAlign: TextAlign.center, style: TextStyle(color: textColor, fontSize: 12, fontWeight: FontWeight.bold))),
      CustomPaint(size: const Size(10, 6), painter: _TrianglePainter(finalDeco.color ?? backgroundColor)),
    ]));
  }
}

class _PaddleTooltip extends StatelessWidget {
  final String value; final Color activeColor; final Color textColor; final Color backgroundColor; final Color borderColor; final GlassControlTransform transform;
  const _PaddleTooltip({required this.value, required this.activeColor, required this.textColor, required this.backgroundColor, required this.borderColor, required this.transform});
  @override
  Widget build(BuildContext context) {
    final baseDeco = BoxDecoration(color: backgroundColor, border: Border.all(color: borderColor, width: 1));
    final withTransform = transform.decorate(baseDeco, activeColor, backgroundColor);
    return SizedBox(height: 58, child: Stack(alignment: Alignment.topCenter, clipBehavior: Clip.none, children: [
      Positioned.fill(child: CustomPaint(painter: _PaddlePainter(color: withTransform.color ?? backgroundColor, shadows: withTransform.boxShadow ?? const [], gradient: withTransform.gradient))),
      Padding(padding: const EdgeInsets.only(top: 6), child: Text(value, style: TextStyle(color: textColor, fontSize: 11, fontWeight: FontWeight.bold))),
    ]));
  }
}

class _TrianglePainter extends CustomPainter { final Color color; const _TrianglePainter(this.color); @override void paint(Canvas c, Size s) { c.drawPath(Path()..moveTo(0,0)..lineTo(s.width/2,s.height)..lineTo(s.width,0)..close(), Paint()..color=color..isAntiAlias=true); } @override bool shouldRepaint(covariant _TrianglePainter o) => o.color!=color; }
class _PaddlePainter extends CustomPainter {
  final Color color; final List<BoxShadow> shadows; final Gradient? gradient; const _PaddlePainter({required this.color, required this.shadows, this.gradient});
  @override void paint(Canvas canvas, Size size) {
    const cx=22.0, cy=14.0, r=13.5, tx=22.0, ty=58.0;
    final path = Path()..addArc(Rect.fromCircle(center: const Offset(cx,cy), radius: r), 0.45, 5.38)..lineTo(tx,ty)..close();
    for(final s in shadows){ canvas.drawPath(path.shift(s.offset), s.toPaint()); }
    final p = Paint()..isAntiAlias=true;
    if(gradient!=null){ p.shader=gradient!.createShader(Rect.fromLTWH(0,0,size.width,size.height)); } else { p.color=color; }
    canvas.drawPath(path, p);
  }
  @override bool shouldRepaint(covariant _PaddlePainter o) => o.color!=color || o.shadows!=shadows || o.gradient!=gradient;
}