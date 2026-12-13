import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

class AppearanceColorPicker extends StatelessWidget {
  final List<Color> colors;
  final ValueChanged<int> onTap;
  final int? selectedIndex;

  const AppearanceColorPicker({
    super.key,
    required this.colors,
    required this.onTap,
    this.selectedIndex,
  });

  @override
  Widget build(BuildContext context) {
    return GlassColorListPicker(
      colors: colors,
      selectedIndex: selectedIndex,
      onTap: onTap,
    );
  }

  static Future<Color?> show(
    BuildContext context, {
    required Color initialColor,
  }) {
    return AppearanceColorDialog.show(
      context,
      initialColor: initialColor,
    );
  }
}