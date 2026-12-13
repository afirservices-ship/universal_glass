// file: src/theme/glass_action_style_helper.dart
import 'package:flutter/material.dart';
import 'package:universal_glass/theme/glass_color_palette.dart';
import 'package:universal_glass/theme/glass_effects.dart';

abstract class GlassActionStyleHelper {
  static GlassEffects buildEffects({
    required bool isPrimary,
    required bool isDestructive,
  }) {
    const List<Color> transparentGradient = <Color>[
      Colors.transparent,
      Colors.transparent,
    ];

    if (isDestructive) {
      return const GlassEffects(
        bgGradient: transparentGradient,
        borderGradient: transparentGradient,
        blur: 10,
        bgBlur: 10,
        borderOpacity: 0.24,
        borderWidth: 0.8,
        shadowOpacity: 0.12,
        shadowBlur: 8,
        shadowOffsetY: 3,
      );
    }

    return GlassEffects(
      bgGradient: transparentGradient,
      borderGradient: transparentGradient,
      blur: 10,
      bgBlur: 10,
      borderOpacity: isPrimary ? 0.24 : 0.16,
      borderWidth: 0.8,
      shadowOpacity: isPrimary ? 0.16 : 0.10,
      shadowBlur: 8,
      shadowOffsetY: 3,
    );
  }

  static Color resolveForegroundColor({
    required bool enabled,
    required Color? customColor,
    required bool isDestructive,
    required GlassColorPalette palette,
  }) {
    if (!enabled) return palette.textSecondary.withValues(alpha: 0.45);
    if (customColor != null) return customColor;
    if (isDestructive) return palette.error;
    return palette.textPrimary;
  }
}
