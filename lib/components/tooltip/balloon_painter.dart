
import 'package:flutter/material.dart';

import '../../enums/glass_enums.dart';

/// ============================================================================
/// BALLOON PAINTER
/// ============================================================================
///
/// Dessine le ballon du tooltip avec :
/// - fond uni ou gradient ;
/// - bordure ;
/// - coins arrondis ;
/// - flèche intégrée directement au contour ;
/// - position top / bottom / left / right ;
/// - offset configurable de la flèche.
///
/// La flèche fait partie du même [Path] que le ballon afin d'éviter tout
/// espace visuel entre les deux.
/// ============================================================================
class BalloonPainter extends CustomPainter {
  final Color backgroundColor;
  final Gradient? gradient;
  final Color borderColor;
  final double borderWidth;
  final double borderRadius;
  final double arrowWidth;
  final double arrowHeight;
  final double arrowOffset;
  final GlassTooltipPosition position;

  const BalloonPainter({
    required this.backgroundColor,
    this.gradient,
    required this.borderColor,
    required this.borderWidth,
    required this.borderRadius,
    required this.arrowWidth,
    required this.arrowHeight,
    required this.arrowOffset,
    required this.position,
  });

  /// Construit le contour complet du ballon + sa flèche.
  ///
  /// La flèche est intégrée au contour principal plutôt que dessinée
  /// séparément afin d'éviter les espaces visuels entre les deux.
  Path buildPath(Size size) {
    final Path path = Path();

    final double radius = borderRadius.clamp(
      0.0,
      size.shortestSide / 2,
    );

    final double safeArrowWidth = arrowWidth.clamp(
      0.0,
      size.width,
    );

    final double safeArrowHeight = arrowHeight.clamp(
      0.0,
      size.shortestSide,
    );

    switch (position) {
      // ======================================================================
      // FLÈCHE EN BAS
      // ======================================================================
      case GlassTooltipPosition.top:
        final double arrowStart = _clampArrowOffset(
          arrowOffset,
          safeArrowWidth,
          size.width,
          radius,
        );

        final double arrowEnd = arrowStart + safeArrowWidth;
        final double arrowCenter = arrowStart + safeArrowWidth / 2;

        path.moveTo(radius, 0.0);

        // Coin supérieur droit.
        path.lineTo(size.width - radius, 0.0);
        path.arcToPoint(
          Offset(size.width, radius),
          radius: Radius.circular(radius),
        );

        // Côté droit.
        path.lineTo(size.width, size.height - radius);

        // Coin inférieur droit.
        path.arcToPoint(
          Offset(size.width - radius, size.height),
          radius: Radius.circular(radius),
        );

        // Bord inférieur jusqu'à la flèche.
        path.lineTo(arrowEnd, size.height);

        // Flèche.
        path.lineTo(
          arrowCenter,
          size.height + safeArrowHeight,
        );

        path.lineTo(
          arrowStart,
          size.height,
        );

        // Bord inférieur restant.
        path.lineTo(radius, size.height);

        // Coin inférieur gauche.
        path.arcToPoint(
          Offset(0.0, size.height - radius),
          radius: Radius.circular(radius),
        );

        // Côté gauche.
        path.lineTo(0.0, radius);

        // Coin supérieur gauche.
        path.arcToPoint(
          Offset(radius, 0.0),
          radius: Radius.circular(radius),
        );

        path.close();
        break;

      // ======================================================================
      // FLÈCHE EN HAUT
      // ======================================================================
      case GlassTooltipPosition.bottom:
        final double arrowStart = _clampArrowOffset(
          arrowOffset,
          safeArrowWidth,
          size.width,
          radius,
        );

        final double arrowEnd = arrowStart + safeArrowWidth;
        final double arrowCenter = arrowStart + safeArrowWidth / 2;

        path.moveTo(radius, 0.0);

        // Bord supérieur jusqu'à la flèche.
        path.lineTo(arrowStart, 0.0);

        // Flèche.
        path.lineTo(
          arrowCenter,
          -safeArrowHeight,
        );

        path.lineTo(
          arrowEnd,
          0.0,
        );

        // Suite du bord supérieur.
        path.lineTo(size.width - radius, 0.0);

        // Coin supérieur droit.
        path.arcToPoint(
          Offset(size.width, radius),
          radius: Radius.circular(radius),
        );

        // Côté droit.
        path.lineTo(size.width, size.height - radius);

        // Coin inférieur droit.
        path.arcToPoint(
          Offset(size.width - radius, size.height),
          radius: Radius.circular(radius),
        );

        // Bord inférieur.
        path.lineTo(radius, size.height);

        // Coin inférieur gauche.
        path.arcToPoint(
          Offset(0.0, size.height - radius),
          radius: Radius.circular(radius),
        );

        // Côté gauche.
        path.lineTo(0.0, radius);

        // Coin supérieur gauche.
        path.arcToPoint(
          Offset(radius, 0.0),
          radius: Radius.circular(radius),
        );

        path.close();
        break;

      // ======================================================================
      // FLÈCHE À GAUCHE
      // ======================================================================
      case GlassTooltipPosition.left:
        final double arrowStart = _clampArrowOffset(
          arrowOffset,
          safeArrowWidth,
          size.height,
          radius,
        );

        final double arrowEnd = arrowStart + safeArrowWidth;
        final double arrowCenter = arrowStart + safeArrowWidth / 2;

        path.moveTo(radius, 0.0);

        // Bord supérieur.
        path.lineTo(size.width - radius, 0.0);

        // Coin supérieur droit.
        path.arcToPoint(
          Offset(size.width, radius),
          radius: Radius.circular(radius),
        );

        // Côté droit.
        path.lineTo(size.width, size.height - radius);

        // Coin inférieur droit.
        path.arcToPoint(
          Offset(size.width - radius, size.height),
          radius: Radius.circular(radius),
        );

        // Bord inférieur.
        path.lineTo(radius, size.height);

        // Coin inférieur gauche.
        path.arcToPoint(
          Offset(0.0, size.height - radius),
          radius: Radius.circular(radius),
        );

        // Côté gauche jusqu'à la flèche.
        path.lineTo(0.0, arrowEnd);

        // Flèche.
        path.lineTo(
          -safeArrowHeight,
          arrowCenter,
        );

        path.lineTo(
          0.0,
          arrowStart,
        );

        // Suite du côté gauche.
        path.lineTo(0.0, radius);

        // Coin supérieur gauche.
        path.arcToPoint(
          Offset(radius, 0.0),
          radius: Radius.circular(radius),
        );

        path.close();
        break;

      // ======================================================================
      // FLÈCHE À DROITE
      // ======================================================================
      case GlassTooltipPosition.right:
        final double arrowStart = _clampArrowOffset(
          arrowOffset,
          safeArrowWidth,
          size.height,
          radius,
        );

        final double arrowEnd = arrowStart + safeArrowWidth;
        final double arrowCenter = arrowStart + safeArrowWidth / 2;

        path.moveTo(radius, 0.0);

        // Bord supérieur.
        path.lineTo(size.width - radius, 0.0);

        // Coin supérieur droit.
        path.arcToPoint(
          Offset(size.width, radius),
          radius: Radius.circular(radius),
        );

        // Côté droit jusqu'à la flèche.
        path.lineTo(size.width, arrowStart);

        // Flèche.
        path.lineTo(
          size.width + safeArrowHeight,
          arrowCenter,
        );

        path.lineTo(
          size.width,
          arrowEnd,
        );

        // Suite du côté droit.
        path.lineTo(size.width, size.height - radius);

        // Coin inférieur droit.
        path.arcToPoint(
          Offset(size.width - radius, size.height),
          radius: Radius.circular(radius),
        );

        // Bord inférieur.
        path.lineTo(radius, size.height);

        // Coin inférieur gauche.
        path.arcToPoint(
          Offset(0.0, size.height - radius),
          radius: Radius.circular(radius),
        );

        // Côté gauche.
        path.lineTo(0.0, radius);

        // Coin supérieur gauche.
        path.arcToPoint(
          Offset(radius, 0.0),
          radius: Radius.circular(radius),
        );

        path.close();
        break;
    }

    return path;
  }

  /// Maintient la flèche dans une zone raisonnable du bord.
  ///
  /// Cela évite que la flèche :
  /// - touche un coin arrondi ;
  /// - sorte du ballon ;
  /// - soit partiellement écrasée par un rayon trop important.
  double _clampArrowOffset(
    double offset,
    double width,
    double availableSize,
    double radius,
  ) {
    final double minimum = radius;
    final double maximum = availableSize - radius - width;

    if (maximum <= minimum) {
      return (availableSize - width) / 2;
    }

    return offset.clamp(minimum, maximum);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = buildPath(size);

    // ------------------------------------------------------------------------
    // Fond
    // ------------------------------------------------------------------------
    final Paint backgroundPaint = Paint()
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    if (gradient != null) {
      backgroundPaint.shader = gradient!.createShader(
        Rect.fromLTWH(
          0.0,
          0.0,
          size.width,
          size.height,
        ),
      );
    } else {
      backgroundPaint.color = backgroundColor;
    }

    canvas.drawPath(path, backgroundPaint);

    // ------------------------------------------------------------------------
    // Bordure
    // ------------------------------------------------------------------------
    if (borderWidth > 0.0) {
      final Paint borderPaint = Paint()
        ..color = borderColor
        ..strokeWidth = borderWidth
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..isAntiAlias = true;

      canvas.drawPath(path, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant BalloonPainter oldDelegate) {
    return oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.gradient != gradient ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.borderWidth != borderWidth ||
        oldDelegate.borderRadius != borderRadius ||
        oldDelegate.arrowWidth != arrowWidth ||
        oldDelegate.arrowHeight != arrowHeight ||
        oldDelegate.arrowOffset != arrowOffset ||
        oldDelegate.position != position;
  }
}

/// ============================================================================
/// BALLOON CLIPPER
/// ============================================================================
///
/// Utilisé lorsqu'un widget doit être découpé exactement selon la forme
/// du ballon.
/// ============================================================================
class BalloonClipper extends CustomClipper<Path> {
  final BalloonPainter painter;
  final Size sizeRef;

  BalloonClipper(
    this.painter,
    this.sizeRef,
  );

  @override
  Path getClip(Size size) {
    return painter.buildPath(sizeRef);
  }

  @override
  bool shouldReclip(covariant BalloonClipper oldClipper) {
    return oldClipper.painter != painter ||
        oldClipper.sizeRef != sizeRef;
  }
}

