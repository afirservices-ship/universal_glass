import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_glass_example/utils/gradient_presets.dart';

void main() {
  group('GlassGradientPresets', () {
    test('chooses a dark text color for light gradients', () {
      expect(
        GradientPresets.textColorFor(GradientPresets.gold),
        Colors.black,
      );
    });

    test('chooses a light text color for dark gradients', () {
      expect(
        GradientPresets.textColorFor(GradientPresets.deepEmerald),
        Colors.white,
      );
    });

    test('uses the fallback for an empty gradient', () {
      expect(
        GradientPresets.textColorFor(
          const <Color>[],
          fallback: Colors.red,
        ),
        Colors.red,
      );
    });

    test('preserves typography when resolving text color', () {
      const TextStyle baseStyle = TextStyle(
        fontFamily: 'Trebuchet MS',
        fontSize: 14,
        fontWeight: FontWeight.w600,
      );

      final TextStyle resolved = GradientPresets.textStyleFor(
        GradientPresets.gold,
        baseStyle: baseStyle,
      );

      expect(resolved.color, Colors.black);
      expect(resolved.fontFamily, baseStyle.fontFamily);
      expect(resolved.fontSize, baseStyle.fontSize);
      expect(resolved.fontWeight, baseStyle.fontWeight);
    });
  });
}
