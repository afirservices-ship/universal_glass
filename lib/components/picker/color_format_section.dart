import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/components/inputs/glass_dropdown_text_field.dart';
import 'package:universal_glass/components/picker/widgets/color_value_badge.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/provider/glass_theme_provider.dart';

class ColorFormatSection extends ConsumerWidget {
  final String selectedFormat;
  final Color pickerColor;
  final String formattedValue;
  final ValueChanged<String> onFormatChanged;

  const ColorFormatSection({
    super.key,
    required this.selectedFormat,
    required this.pickerColor,
    required this.formattedValue,
    required this.onFormatChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = ref.watch(glassThemeProvider).defaultInputStyle;

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isSmall = constraints.maxWidth < 380;

        if (isSmall) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 4.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GlassDropdownTextField<String>(
                  style: style,
                  label: 'Format',
                  hintText: 'Format...',
                  items: const ['HEX', 'ARGB', 'RGB'],
                  value: selectedFormat,
                  itemLabelExtractor: (e) => e,
                  prefixIcon: Icons.code_rounded,
                  displayMode: GlassDropdownDisplayMode.drop,
                  enableSearch: false,
                  closeOnSelect: true,
                  allowClear: false,
                  showItemNumbers: false,
                  animationType: GlassDropdownAnimType.fadeScale,
                  onChanged: (v) { if (v != null) onFormatChanged(v); },
                ),
                const SizedBox(height: 10.0),
                ColorValueBadge(color: pickerColor, value: formattedValue, format: selectedFormat),
              ],
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(20.0, 14.0, 20.0, 4.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: GlassDropdownTextField<String>(
                  style: style,
                  label: 'Format',
                  hintText: 'Choisissez un format...',
                  items: const ['HEX', 'ARGB', 'RGB'],
                  value: selectedFormat,
                  itemLabelExtractor: (e) => e,
                  prefixIcon: Icons.code_rounded,
                  displayMode: GlassDropdownDisplayMode.drop,
                  enableSearch: false,
                  closeOnSelect: true,
                  allowClear: false,
                  showItemNumbers: false,
                  animationType: GlassDropdownAnimType.fadeScale,
                  onChanged: (v) { if (v != null) onFormatChanged(v); },
                ),
              ),
              const SizedBox(width: 12.0),
              Expanded(child: ColorValueBadge(color: pickerColor, value: formattedValue, format: selectedFormat)),
            ],
          ),
        );
      },
    );
  }
}