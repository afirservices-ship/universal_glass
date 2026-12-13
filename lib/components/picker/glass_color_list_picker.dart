import 'package:flutter/material.dart';

class GlassColorListPicker extends StatelessWidget {
  final List<Color> colors;
  final ValueChanged<int> onTap;
  final int? selectedIndex;

  final double size;
  final double spacing;
  final double runSpacing;
  final double borderRadius;
  final Color borderColor;
  final double borderWidth;
  final IconData icon;
  final double iconSize;
  final Color iconColor;

  const GlassColorListPicker({
    super.key,
    required this.colors,
    required this.onTap,
    this.selectedIndex,
    this.size = 44,
    this.spacing = 10,
    this.runSpacing = 10,
    this.borderRadius = 12,
    this.borderColor = Colors.white24,
    this.borderWidth = 1.2,
    this.icon = Icons.color_lens_rounded,
    this.iconSize = 18,
    this.iconColor = Colors.white,
  });

  Color _foreground(Color bg) => bg.computeLuminance() > 0.55? Colors.black : Colors.white;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxWidth = constraints.maxWidth;
        final bool isSmall = maxWidth < 360;
        final bool isVerySmall = maxWidth < 300;

        // taille adaptative
        final double effectiveSize = isVerySmall? 36 : isSmall? 40 : size;
        final double effectiveSpacing = isVerySmall? 8 : spacing;
        final double effectiveIconSize = isVerySmall? 16 : iconSize;

        return Wrap(
          spacing: effectiveSpacing,
          runSpacing: effectiveSpacing,
          children: List.generate(colors.length, (index) {
            final Color c = colors[index];
            final bool isSelected = selectedIndex == index;
            final Color fg = _foreground(c);

            return Semantics(
              button: true,
              label: 'Couleur ${index + 1}',
              child: Tooltip(
                message: 'Couleur ${index + 1}',
                child: GestureDetector(
                  onTap: () => onTap(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: effectiveSize,
                    height: effectiveSize,
                    decoration: BoxDecoration(
                      color: c,
                      borderRadius: BorderRadius.circular(isSmall? 10 : borderRadius),
                      border: Border.all(
                        color: isSelected? Colors.white : borderColor,
                        width: isSelected? 2.2 : borderWidth,
                      ),
                      boxShadow: [
                        if (isSelected)
                          BoxShadow(
                            color: c.withValues(alpha: 0.45),
                            blurRadius: 12,
                            spreadRadius: 1,
                          ),
                      ],
                    ),
                    child: isSelected
                       ? Icon(Icons.check_rounded, size: effectiveIconSize, color: fg)
                        : Icon(icon, size: effectiveIconSize, color: fg.withValues(alpha: 0.85)),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}