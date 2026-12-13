
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/glass_effects.dart';

/// ============================================================================
/// GLASS GRADIENT PRESETS
/// ============================================================================
///
/// Centralise les dégradés et la résolution automatique des couleurs associées.
///
/// Les couleurs explicitement définies par les widgets restent prioritaires.
class GlassGradientPresets {
  GlassGradientPresets._();

  // ===========================================================================
  // GRADIENTS
  // ===========================================================================

  static const List<Color> emerald = <Color>[
    Color(0xFF2F7A48),
    Color(0xFF69B424),
  ];

  static const List<Color> deepEmerald = <Color>[
    Color(0xFF2F7A48),
    Color(0xFF202321),
  ];

  static const List<Color> ocean = <Color>[
    Color(0xFF087E8B),
    Color(0xFF00A6A6),
  ];

  static const List<Color> deepOcean = <Color>[
    Color(0xFF123B5D),
    Color(0xFF087E8B),
  ];

  static const List<Color> sunset = <Color>[
    Color(0xFFFF7E5F),
    Color(0xFFFEB47B),
  ];

  static const List<Color> rose = <Color>[
    Color(0xFFB8325A),
    Color(0xFFF06C9B),
  ];

  static const List<Color> violet = <Color>[
    Color(0xFF654EA3),
    Color(0xFF9B6BCC),
  ];

  static const List<Color> gold = <Color>[
    Color(0xFFB7791F),
    Color(0xFFE6B84A),
  ];

  static const List<Color> fire = <Color>[
    Color(0xFFC0392B),
    Color(0xFFE67E22),
  ];

  static const List<Color> ice = <Color>[
    Color(0xFF5DADE2),
    Color(0xFFAED6F1),
  ];

  static const List<Color> graphite = <Color>[
    Color(0xFF555B61),
    Color(0xFF202321),
  ];

  static const List<Color> forest = <Color>[
    Color(0xFF1B4332),
    Color(0xFF52B788),
  ];

  static const List<Color> mint = <Color>[
    Color(0xFF74C69D),
    Color(0xFFD8F3DC),
  ];

  static const List<Color> turquoise = <Color>[
    Color(0xFF008F8C),
    Color(0xFF55D6BE),
  ];

  static const List<Color> sky = <Color>[
    Color(0xFF2193B0),
    Color(0xFF6DD5ED),
  ];

  static const List<Color> midnight = <Color>[
    Color(0xFF0F2027),
    Color(0xFF203A43),
    Color(0xFF2C5364),
  ];

  static const List<Color> lavender = <Color>[
    Color(0xFF8E7CC3),
    Color(0xFFD6CADD),
  ];

  static const List<Color> berry = <Color>[
    Color(0xFF6A0572),
    Color(0xFFAB83A1),
  ];

  static const List<Color> coral = <Color>[
    Color(0xFFFF6B6B),
    Color(0xFFFFD166),
  ];

  static const List<Color> amber = <Color>[
    Color(0xFFF2994A),
    Color(0xFFF2C94C),
  ];

  static const List<Color> silver = <Color>[
    Color(0xFF757F9A),
    Color(0xFFD7DDE8),
  ];

  static const Map<String, List<Color>> presets = <String, List<Color>>{
    'emerald': emerald,
    'deepEmerald': deepEmerald,
    'ocean': ocean,
    'deepOcean': deepOcean,
    'sunset': sunset,
    'rose': rose,
    'violet': violet,
    'gold': gold,
    'fire': fire,
    'ice': ice,
    'graphite': graphite,
    'forest': forest,
    'mint': mint,
    'turquoise': turquoise,
    'sky': sky,
    'midnight': midnight,
    'lavender': lavender,
    'berry': berry,
    'coral': coral,
    'amber': amber,
    'silver': silver,
  };

  // ===========================================================================
  // GLASS EFFECTS
  // ===========================================================================

  static GlassEffects effectsFor(
    List<Color> gradient, {
    List<Color>? borderGradient,
    double blur = 12.0,
    double noise = 0.0,
    double bgBlur = 12.0,
    double bgNoise = 0.0,
    double surfaceOpacity = 1.0,
    double borderRadius = 35.0,
    bool enableBorder = true,
    double borderOpacity = 0.24,
    double borderWidth = 0.72,
    bool enableGlow = true,
    double glowOpacity = 0.20,
    double glowBlur = 18.0,
    bool enableShadow = true,
    double shadowOpacity = 0.18,
    double shadowBlur = 12.0,
    double shadowOffsetY = 7.0,
  }) {
    return GlassEffects(
      bgGradient: gradient,
      borderGradient: borderGradient ?? gradient,
      blur: blur,
      noise: noise,
      bgBlur: bgBlur,
      bgNoise: bgNoise,
      surfaceOpacity: surfaceOpacity,
      borderRadius: borderRadius,
      enableBorder: enableBorder,
      borderOpacity: borderOpacity,
      borderWidth: borderWidth,
      enableGlow: enableGlow,
      glowOpacity: glowOpacity,
      glowBlur: glowBlur,
      enableShadow: enableShadow,
      shadowOpacity: shadowOpacity,
      shadowBlur: shadowBlur,
      shadowOffsetY: shadowOffsetY,
    );
  }

  static GlassEffects get defaultEffects => effectsFor(ocean);

  // ===========================================================================
  // CONTRASTE
  // ===========================================================================

  static double _minimumContrast(
    Color foreground,
    List<Color> backgrounds,
  ) {
    if (backgrounds.isEmpty) return 0.0;

    double minimum = double.infinity;

    for (final Color background in backgrounds) {
      minimum = math.min(
        minimum,
        _contrastRatio(foreground, background),
      );
    }

    return minimum;
  }

  static double _contrastRatio(Color first, Color second) {
    final double firstLuminance = first.computeLuminance();
    final double secondLuminance = second.computeLuminance();

    final double lighter = math.max(
      firstLuminance,
      secondLuminance,
    );

    final double darker = math.min(
      firstLuminance,
      secondLuminance,
    );

    return (lighter + 0.05) / (darker + 0.05);
  }

  static Color textColorFor(
    List<Color> colors, {
    Color fallback = Colors.white,
  }) {
    if (colors.isEmpty) return fallback;

    // Un dégradé entièrement transparent ne permet pas de déterminer
    // le contraste réel avec la surface située derrière le composant.
    if (colors.every((color) => color.a == 0.0)) {
      return fallback;
    }

    final double blackContrast = _minimumContrast(
      Colors.black,
      colors,
    );

    final double whiteContrast = _minimumContrast(
      Colors.white,
      colors,
    );

    return blackContrast >= whiteContrast
        ? Colors.black
        : Colors.white;
  }

  // ===========================================================================
  // COULEURS COMPLÉMENTAIRES
  // ===========================================================================

  static Color _mostChromaticColor(
    List<Color> colors, {
    Color fallback = Colors.white,
  }) {
    if (colors.isEmpty) return fallback;

    Color selected = colors.first;
    double highestSaturation = -1.0;

    for (final Color color in colors) {
      final HSLColor hsl = HSLColor.fromColor(color);

      if (hsl.saturation > highestSaturation) {
        highestSaturation = hsl.saturation;
        selected = color;
      }
    }

    return selected;
  }

  static Color _complementaryColor(
    Color source, {
    double hueOffset = 180.0,
    double saturationFactor = 0.85,
    double lightness = 0.55,
  }) {
    final HSLColor sourceHsl = HSLColor.fromColor(source);

    final double hue = (sourceHsl.hue + hueOffset) % 360.0;

    final double saturation =
        (sourceHsl.saturation * saturationFactor)
            .clamp(0.55, 0.95)
            .toDouble();

    return HSLColor.fromAHSL(
      1.0,
      hue,
      saturation,
      lightness.clamp(0.35, 0.68).toDouble(),
    ).toColor();
  }

  // ===========================================================================
  // ICÔNE PRINCIPALE
  // ===========================================================================

  static Color iconColorFor(
    List<Color> colors, {
    Color? fallback,
  }) {
    if (colors.isEmpty ||
        colors.every((color) => color.a == 0.0)) {
      return fallback ?? Colors.white;
    }

    final Color reference = _mostChromaticColor(
      colors,
      fallback: fallback ?? Colors.white,
    );

    return _complementaryColor(
      reference,
      hueOffset: 180.0,
      saturationFactor: 0.90,
      lightness: 0.58,
    );
  }

  // ===========================================================================
  // BUBBLE COLORS
  // ===========================================================================

  static Color bubbleBackgroundFor(
    List<Color> colors, {
    double opacity = 0.20,
    Color? fallback,
  }) {
    final Color foreground = textColorFor(
      colors,
      fallback: fallback ?? Colors.white,
    );

    final Color background = foreground == Colors.white
        ? Colors.black
        : Colors.white;

    return background.withValues(
      alpha: opacity.clamp(0.0, 1.0).toDouble(),
    );
  }

  static Color bubbleIconColorFor(
    List<Color> colors, {
    Color? fallback,
  }) {
    return textColorFor(
      colors,
      fallback: fallback ?? Colors.white,
    );
  }

  static Color bubbleBorderColorFor(
    List<Color> colors, {
    double opacity = 0.24,
    Color? fallback,
  }) {
    final Color foreground = textColorFor(
      colors,
      fallback: fallback ?? Colors.white,
    );

    return foreground.withValues(
      alpha: opacity.clamp(0.0, 1.0).toDouble(),
    );
  }

  // ===========================================================================
  // SPINNER
  // ===========================================================================

  static Color spinnerColorFor(
    List<Color> colors, {
    Color? fallback,
  }) {
    if (colors.isEmpty ||
        colors.every((color) => color.a == 0.0)) {
      return fallback ?? Colors.white;
    }

    final Color reference = _mostChromaticColor(
      colors,
      fallback: fallback ?? Colors.white,
    );

    return _complementaryColor(
      reference,
      hueOffset: 120.0,
      saturationFactor: 0.95,
      lightness: 0.62,
    );
  }

  // ===========================================================================
  // TEXT STYLES
  // ===========================================================================

  static TextStyle textStyleFor(
    List<Color> colors, {
    TextStyle baseStyle = const TextStyle(),
    Color fallback = Colors.white,
  }) {
    return baseStyle.copyWith(
      color: textColorFor(
        colors,
        fallback: fallback,
      ),
    );
  }
}

