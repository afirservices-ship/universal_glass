import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/provider/glass_theme_provider.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';

import 'glass_style_switch_indicator.dart';

/// Switch compact utilisé dans les panneaux de configuration du style Glass.
///
/// Le transform visuel est automatiquement récupéré depuis le thème via
/// [glassThemeProvider], sauf si un [transform] explicite est fourni.
///
/// Exemple :
///
/// ```dart
/// GlassStyleSwitch(
///   label: 'Blur',
///   value: theme.enableBlur,
///   accentColor: accentColor,
///   textColor: textColor,
///   onChanged: notifier.setEnableBlur,
/// )
/// ```
///
/// Avec un transform local :
///
/// ```dart
/// GlassStyleSwitch(
///   label: 'Glow',
///   value: theme.enableGlow,
///   accentColor: accentColor,
///   textColor: textColor,
///   onChanged: notifier.setEnableGlow,
///   transform: const GlassControlTransform.neon(depth: 5),
/// )
/// ```
class GlassStyleSwitch extends ConsumerWidget {
  static const double height = 38;
  static const double radius = 10;

  static const Duration animationDuration = Duration(milliseconds: 180);
  static const Curve animationCurve = Curves.easeOutCubic;

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  final Color textColor;
  final Color accentColor;

  /// Transform local optionnel.
  ///
  /// Si `null`, le transform par défaut du thème est utilisé automatiquement.
  final GlassControlTransform? transform;

  const GlassStyleSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.textColor,
    required this.accentColor,
    this.transform,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(glassThemeProvider);

    // Même logique que UniversalGlassSlider :
    // transform local > transform automatique du thème.
    final GlassControlTransform effectiveTransform =
        transform ?? themeState.defaultTransform;

    final Color backgroundColor = value
        ? accentColor.withValues(alpha: 0.075)
        : textColor.withValues(alpha: 0.025);

    final Color borderColor = value
        ? accentColor.withValues(alpha: 0.18)
        : textColor.withValues(alpha: 0.065);

    final BoxDecoration baseDecoration = BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      color: backgroundColor,
      border: Border.all(
        color: borderColor,
        width: 0.7,
      ),
    );

    final BoxDecoration decoration = effectiveTransform.decorate(
      baseDecoration,
      accentColor,
      backgroundColor,
    );

    return SizedBox(
      height: height,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: () => onChanged(!value),
          child: AnimatedContainer(
            duration: animationDuration,
            curve: animationCurve,
            padding: const EdgeInsets.symmetric(
              horizontal: 9,
              vertical: 5,
            ),
            decoration: decoration,
            child: Row(
              children: [
                _SwitchIcon(
                  icon: _switchIcon(label),
                  value: value,
                  accentColor: accentColor,
                  textColor: textColor,
                  transform: effectiveTransform,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SwitchLabel(
                    label: label,
                    value: value,
                    textColor: textColor,
                  ),
                ),
                const SizedBox(width: 6),
                GlassStyleSwitchIndicator(
                  value: value,
                  accentColor: accentColor,
                  textColor: textColor,
                  transform: effectiveTransform,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static IconData _switchIcon(String label) {
    switch (label) {
      case 'Breaker':
        return Icons.power_settings_new_rounded;

      case 'Blur':
        return Icons.blur_on_rounded;

      case 'Noise':
        return Icons.grain_rounded;

      case 'Glow':
        return Icons.wb_sunny_rounded;

      case 'Shadow':
        return Icons.layers_rounded;

      case 'Border':
        return Icons.border_style_rounded;

      case 'Gradient':
        return Icons.gradient_rounded;

      case 'Hover':
        return Icons.mouse_rounded;

      default:
        return Icons.tune_rounded;
    }
  }
}

/// Icône du switch.
///
/// Séparée du widget principal afin de garder [GlassStyleSwitch] léger
/// et facilement maintenable.
class _SwitchIcon extends StatelessWidget {
  final IconData icon;
  final bool value;
  final Color accentColor;
  final Color textColor;
  final GlassControlTransform transform;

  const _SwitchIcon({
    required this.icon,
    required this.value,
    required this.accentColor,
    required this.textColor,
    required this.transform,
  });

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = value
        ? accentColor.withValues(alpha: 0.13)
        : textColor.withValues(alpha: 0.045);

    final Color iconColor = value
        ? accentColor
        : textColor.withValues(alpha: 0.40);

    final BoxDecoration baseDecoration = BoxDecoration(
      borderRadius: BorderRadius.circular(8),
      color: backgroundColor,
    );

    final BoxDecoration decoration = transform.decorate(
      baseDecoration,
      accentColor,
      backgroundColor,
    );

    return AnimatedContainer(
      duration: GlassStyleSwitch.animationDuration,
      curve: GlassStyleSwitch.animationCurve,
      width: 25,
      height: 25,
      decoration: decoration,
      child: Icon(
        icon,
        size: 13,
        color: iconColor,
      ),
    );
  }
}

/// Libellé du switch.
class _SwitchLabel extends StatelessWidget {
  final String label;
  final bool value;
  final Color textColor;

  const _SwitchLabel({
    required this.label,
    required this.value,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedDefaultTextStyle(
      duration: GlassStyleSwitch.animationDuration,
      curve: GlassStyleSwitch.animationCurve,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: value
            ? textColor.withValues(alpha: 0.92)
            : textColor.withValues(alpha: 0.58),
        fontSize: 11,
        fontWeight: value ? FontWeight.w600 : FontWeight.w500,
      ),
      child: Text(label),
    );
  }
}