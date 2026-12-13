import 'package:flutter/material.dart';

class GlassSettingTitle extends StatelessWidget {
  const GlassSettingTitle(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      color: Colors.white,
      fontSize: 13,
      fontWeight: FontWeight.w600,
    ),
  );
}

class GlassSwitchSlider extends StatelessWidget {
  const GlassSwitchSlider({
    super.key,
    required this.label,
    required this.enabled,
    required this.value,
    required this.min,
    required this.max,
    required this.onToggle,
    required this.onChanged,
    this.saving = false,
  });
  final String label;
  final bool enabled;
  final double value;
  final double min;
  final double max;
  final ValueChanged<bool> onToggle;
  final ValueChanged<double> onChanged;
  final bool saving;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Switch(value: enabled, onChanged: saving ? null : onToggle),
        ],
      ),
      Opacity(
        opacity: enabled ? 1 : .4,
        child: Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          onChanged: enabled && !saving ? onChanged : null,
        ),
      ),
    ],
  );
}

class GlassSettingSlider extends StatelessWidget {
  const GlassSettingSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.divisions,
    this.saving = false,
  });
  final String label;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double> onChanged;
  final bool saving;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
      Slider(
        value: value.clamp(min, max),
        min: min,
        max: max,
        divisions: divisions,
        onChanged: saving ? null : onChanged,
      ),
    ],
  );
}
