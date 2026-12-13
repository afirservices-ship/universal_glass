import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

class ColorPickerSection extends StatelessWidget {
  final Color pickerColor;
  final double pickerWidth;
  final ValueChanged<Color> onColorChanged;

  const ColorPickerSection({
    super.key,
    required this.pickerColor,
    required this.pickerWidth,
    required this.onColorChanged,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxW = constraints.maxWidth.isFinite? constraints.maxWidth : 320;
        
        // Ton dialog fait 378px, il faut portrait jusqu'à 700px
        // Sinon le package fait Row(340+340) = overflow
        final double effectiveWidth = maxW.clamp(200.0, 360.0);

        return Padding(
          padding: const EdgeInsets.fromLTRB(16.0, 14.0, 16.0, 8.0),
          child: Theme(
            data: Theme.of(context).copyWith(
              brightness: Brightness.dark,
              colorScheme: ColorScheme.dark(
                primary: pickerColor,
                secondary: pickerColor,
                surface: const Color(0xFF20262D),
              ),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.055),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                  borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                  borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                  borderSide: BorderSide(color: pickerColor.withValues(alpha: 0.75)),
                ),
                labelStyle: const TextStyle(color: Colors.white70),
                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.40)),
              ),
            ),
            child: ColorPicker(
              pickerColor: pickerColor,
              onColorChanged: onColorChanged,
              enableAlpha: true,
              colorPickerWidth: effectiveWidth,
              pickerAreaHeightPercent: 0.6,
              hexInputBar: false,
              // ignore: deprecated_member_use
              showLabel: false,
              labelTypes: const [],
              portraitOnly: true, // FIX: toujours vertical dans ce dialog
            ),
          ),
        );
      },
    );
  }
}