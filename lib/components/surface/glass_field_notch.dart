import 'package:flutter/material.dart';

class GlassFieldNotch extends StatelessWidget {
  final double notchStart;
  final double notchWidth;
  final Color color;
  final Color borderColor;
  final double borderWidth;
  final BorderRadius borderRadius;
  final bool visible;

  const GlassFieldNotch({
    super.key,
    required this.notchStart,
    required this.notchWidth,
    required this.color,
    required this.borderColor,
    required this.borderWidth,
    required this.borderRadius,
    this.visible = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();

    return Positioned.fill(
      child: IgnorePointer(
        child: CustomPaint(
          painter: GlassFieldNotchPainter(
            notchStart: notchStart,
            notchWidth: notchWidth,
            color: color,
            borderColor: borderColor,
            borderWidth: borderWidth,
            borderRadius: borderRadius,
          ),
        ),
      ),
    );
  }
}

class GlassFieldNotchPainter extends CustomPainter {
  final double notchStart;
  final double notchWidth;
  final Color color;
  final Color borderColor;
  final double borderWidth;
  final BorderRadius borderRadius;

  const GlassFieldNotchPainter({
    required this.notchStart,
    required this.notchWidth,
    required this.color,
    required this.borderColor,
    required this.borderWidth,
    required this.borderRadius,
  });

  static const double notchDepth = 12.0;
  static const double notchRadius = 6.0;
  static const double notchInset = 2.0;

  // Augmente légèrement l'opacité de la couleur d'origine pour améliorer le contraste du fond
  Color get _enhancedColor {
    // ignore: deprecated_member_use
    final double targetOpacity = (color.a + 0.15).clamp(0.0, 1.0).toDouble();
    return color.withValues(alpha: targetOpacity);
  }

  _NotchGeometry _getGeometry(Size size) {
    if (size.width <= 0) return const _NotchGeometry(start: 0, end: 0);
    final double minX = notchRadius;
    final double maxX = size.width - notchRadius;
    final double start = (notchStart + notchInset).clamp(minX, maxX);
    final double safeWidth = notchWidth.clamp(0.0, size.width);
    final double end = (start + safeWidth).clamp(start + notchRadius, maxX);
    return _NotchGeometry(start: start, end: end);
  }

  // TRACÉ DE LA BORDURE (Ligne ouverte vers le haut)
  Path _buildBorderPath(Size size) {
    final geometry = _getGeometry(size);
    final start = geometry.start;
    final end = geometry.end;

    final double effectiveDepth = notchDepth.clamp(0.0, double.infinity);
    final double effectiveRadius = notchRadius.clamp(0.0, effectiveDepth);

    return Path()
      ..moveTo(start - effectiveRadius, 0)
      ..quadraticBezierTo(start, 0, start, -effectiveRadius)
      ..lineTo(start, -effectiveDepth + effectiveRadius)
      ..quadraticBezierTo(
        start,
        -effectiveDepth,
        start + effectiveRadius,
        -effectiveDepth,
      )
      ..lineTo(end - effectiveRadius, -effectiveDepth)
      ..quadraticBezierTo(
        end,
        -effectiveDepth,
        end,
        -effectiveDepth + effectiveRadius,
      )
      ..lineTo(end, -effectiveRadius)
      ..quadraticBezierTo(end, 0, end + effectiveRadius, 0);
  }

  // TRACÉ DU FOND (Fermé au ras du haut du champ)
  Path _buildBackgroundPath(Size size) {
    final geometry = _getGeometry(size);
    final path = _buildBorderPath(size);

    // Le masque descend d'un pixel pour mordre proprement sur la ligne du dessous
    const double cutDepth = 1.0;

    path.lineTo(geometry.end + notchRadius, cutDepth);
    path.lineTo(geometry.start - notchRadius, cutDepth);
    path.close();

    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final backgroundPath = _buildBackgroundPath(size);

    // On isole le dessin dans un calque pour appliquer le masque d'effacement sans impacter le fond général
    canvas.saveLayer(
      Rect.fromLTWH(
        0,
        -notchDepth - 5,
        size.width,
        size.height + notchDepth + 5,
      ),
      Paint(),
    );

    // ÉTAPE 1 : Effacer la ligne du champ de texte située juste en dessous
    final eraserPaint = Paint()
      ..style = PaintingStyle.fill
      ..blendMode = BlendMode.clear;
    canvas.drawPath(backgroundPath, eraserPaint);

    // ÉTAPE 2 : Dessiner le fond avec l'opacité légèrement augmentée
    final backgroundPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = _enhancedColor; // <- Utilise la couleur optimisée
    canvas.drawPath(backgroundPath, backgroundPaint);

    canvas.restore();

    // ÉTAPE 3 : DESSIN DE LA BORDURE DE L'ENCOCHE
    final safeBorderWidth = borderWidth.clamp(0.0, 20.0);
    if (safeBorderWidth <= 0.0) return;

    final borderPath = _buildBorderPath(size);
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = safeBorderWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = borderColor;

    canvas.drawPath(borderPath, borderPaint);
  }

  @override
  bool shouldRepaint(covariant GlassFieldNotchPainter oldDelegate) {
    return oldDelegate.notchStart != notchStart ||
        oldDelegate.notchWidth != notchWidth ||
        oldDelegate.color != color ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.borderWidth != borderWidth ||
        oldDelegate.borderRadius != borderRadius;
  }
}

class _NotchGeometry {
  final double start;
  final double end;
  const _NotchGeometry({required this.start, required this.end});
}
