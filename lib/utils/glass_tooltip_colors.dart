// file: src/components/tooltip/glass_tooltip_colors.dart
import 'package:flutter/material.dart';

/// Palette tooltip indépendante de GlassColorPalette.
/// Toujours light par défaut, même si ta palette est dark.
class GlassTooltipColors {
  const GlassTooltipColors._();

  // === COULEURS FIXES TOOLTIP (jamais noir par défaut) ===
  static const Color bg = Color(0xFFFFFFE1);
  static const Color bgDark = Color(0xFF1C1C1E); // gardé si tu veux dark plus tard
  
  static const Color border = Color(0x14000000);
  static const Color borderDark = Color(0x33FFFFFF);

  static const Color title = Color(0xFF101828);
  static const Color titleDark = Color(0xFFF8FAFC);

  static const Color body = Color(0xFF475467);
  static const Color bodyDark = Color(0xFF98A2B3);

  static const Color info = Color(0xFF107573);
  static const Color warn = Color(0xFFEF4444);

  static const Color surfaceLight = Color(0xFFF8FAFC);
  static const Color surfaceContainer = Color(0xFFFFFFFF);

  // === HELPERS FOND PARTOUT ===

  static Color withOpacity(Color c, double opacity) => c.withValues(alpha: opacity);

  static Color lighten(Color c, [double amount = 0.1]) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
  }

  static Color darken(Color c, [double amount = 0.1]) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }

  // === RESOLVE TOUJOURS LIGHT ===
  // On ignore isDarkMode volontairement pour garder le ballon blanc
  static Color resolveBg({Color? explicit}) {
    return explicit ?? bg;
  }

  static Color resolveBorder({Color? explicit}) {
    return explicit ?? border;
  }

  static Color resolveTitle({Color? explicit}) {
    return explicit ?? title;
  }

  static Color resolveBody({Color? explicit}) {
    return explicit ?? body;
  }

  // Variante si tu veux dark plus tard :
  static Color resolveBgAuto({Color? explicit, bool isDarkMode = false}) {
    if (explicit != null) return explicit;
    return isDarkMode ? bgDark : bg;
  }
}