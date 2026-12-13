import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

class ColorDialogActions extends StatelessWidget {
  final Color pickerColor;
  final VoidCallback onCancel;
  final VoidCallback onValidate;

  const ColorDialogActions({
    super.key,
    required this.pickerColor,
    required this.onCancel,
    required this.onValidate,
  });

  Color _foreground(Color c) => c.computeLuminance() > 0.55? Colors.black : Colors.white;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isSmall = constraints.maxWidth < 360;

        if (isSmall) {
          return Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GlassButton(
                  effects: GlassEffects.green,
                  shape: GlassShapeType.pill,
                  height: 44,
                  onTap: onValidate,
                  label: 'Valider',
                  leadingIcon: Icons.check_rounded,
                  backgroundColor: pickerColor,
                  textColor: _foreground(pickerColor),
                  fontSize: 14,
                ),
                const SizedBox(height: 8),
                GlassButton(
                  effects: GlassEffects.red,
                  shape: GlassShapeType.pill,
                  height: 42,
                  onTap: onCancel,
                  label: 'Annuler',
                  textColor: Colors.white70,
                  fontSize: 13,
                ),
              ],
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(14.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              GlassButton(
                effects: GlassEffects.red,
                shape: GlassShapeType.pill,
                height: 42,
                width: 110,
                onTap: onCancel,
                label: 'Annuler',
                textColor: Colors.white70,
              ),
              const SizedBox(width: 10),
              GlassButton(
                effects: GlassEffects.green,
                shape: GlassShapeType.pill,
                height: 42,
                width: 130,
                onTap: onValidate,
                label: 'Valider',
                leadingIcon: Icons.check_rounded,
                backgroundColor: pickerColor,
                textColor: _foreground(pickerColor),
              ),
            ],
          ),
        );
      },
    );
  }
}