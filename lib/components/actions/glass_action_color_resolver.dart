import 'package:flutter/material.dart';
import 'package:universal_glass/constants/app_constants.dart';
import 'package:universal_glass/theme/glass_color_palette.dart';

enum GlassActionColor {
  auto,
  // Bootstrap base
  primary,
  secondary,
  success,
  danger,
  warning,
  info,
  light,
  dark,
  // Bootstrap extended
  indigo,
  purple,
  pink,
  teal,
  orange,
  // jQuery / Bootstrap link
  link,
}

class GlassActionColorResolver {
  const GlassActionColorResolver._();

  // Hex Bootstrap 5.3
  static const _bootstrap = <GlassActionColor, Color>{
    GlassActionColor.primary: Color(0xFF0D6EFD),
    GlassActionColor.secondary: Color(0xFF6C757D),
    GlassActionColor.success: Color(0xFF198754),
    GlassActionColor.danger: Color(0xFFDC3545),
    GlassActionColor.warning: Color(0xFFFFC107),
    GlassActionColor.info: Color(0xFF0DCAF0),
    GlassActionColor.light: Color(0xFFF8F9FA),
    GlassActionColor.dark: Color(0xFF212529),
    GlassActionColor.indigo: Color(0xFF6610F2),
    GlassActionColor.purple: Color(0xFF6F42C1),
    GlassActionColor.pink: Color(0xFFD63384),
    GlassActionColor.teal: Color(0xFF20C997),
    GlassActionColor.orange: Color(0xFFFD7E14),
    GlassActionColor.link: Color(0xFF0D6EFD),
  };

  static Color resolve({
    required GlassActionColor role,
    required GlassColorPalette palette,
    required bool isPrimary,
    required bool isDestructive,
  }) {
    switch (role) {
      case GlassActionColor.primary:
      case GlassActionColor.secondary:
      case GlassActionColor.success:
      case GlassActionColor.danger:
      case GlassActionColor.indigo:
      case GlassActionColor.purple:
      case GlassActionColor.pink:
      case GlassActionColor.dark:
        return Colors.white;
      case GlassActionColor.warning:
      case GlassActionColor.info:
      case GlassActionColor.light:
      case GlassActionColor.teal:
      case GlassActionColor.orange:
        return Colors.black;
      case GlassActionColor.link:
        return _bootstrap[GlassActionColor.link]!;
      case GlassActionColor.auto:
        if (isDestructive) return palette.error;
        if (isPrimary) return AppConstants.aquaAccent;
        return palette.textPrimary;
    }
  }

  static Color? resolveBackground({
    required GlassActionColor role,
    required GlassColorPalette palette,
    required bool isPrimary,
    required bool isDestructive,
  }) {
    switch (role) {
      case GlassActionColor.auto:
        return null;
      case GlassActionColor.link:
        return Colors.transparent;
      default:
        final base = _bootstrap[role]?? AppConstants.aquaAccent;
        // warning / light / info / teal ont besoin de plus d'opacité pour la lisibilité
        final double alpha = (role == GlassActionColor.light)? 0.90 : 0.82;
        return base.withValues(alpha: alpha);
    }
  }

  // Pour les variants outline à la Bootstrap si tu veux plus tard
  static Color resolveBorder({
    required GlassActionColor role,
    required GlassColorPalette palette,
  }) {
    if (role == GlassActionColor.auto) return Colors.transparent;
    return _bootstrap[role]?? palette.textSecondary;
  }
}