import 'package:flutter/material.dart';

class GlassStyleValueBadge extends StatelessWidget {
  static const Duration animationDuration = Duration(milliseconds: 180);
  static const Curve animationCurve = Curves.easeOutCubic;

  final String valueText;
  final Color accentColor;
  final Color textColor;
  final bool enabled;

  const GlassStyleValueBadge({
    super.key,
    required this.valueText,
    required this.accentColor,
    required this.textColor,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: animationDuration,
      curve: animationCurve,
      padding: const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: enabled
            ? accentColor.withValues(alpha: 0.075)
            : textColor.withValues(alpha: 0.045),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: enabled
              ? accentColor.withValues(alpha: 0.12)
              : textColor.withValues(alpha: 0.06),
          width: 0.6,
        ),
      ),
      child: Text(
        valueText,
        style: TextStyle(
          color: enabled ? accentColor : textColor,
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.15,
        ),
      ),
    );
  }
}