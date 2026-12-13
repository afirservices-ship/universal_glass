import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';
import 'package:universal_glass_example/settings/widgets/appearance/widgets/glass_section_card.dart';

import '../appearance_component_settings_section.dart';

class SectionFactory {
  static Widget get gap => const SizedBox(height: 12.0);

  static Widget activation({
    required String title,
    required bool value,
    required GlassColorPalette p,
    required ValueChanged<bool> onChanged,
    Widget? extra,
  }) {
    return GlassSectionCard(
      title: 'Activation',
      icon: Icons.power_settings_new_rounded,
      style: GlassStyle.opaqueMat,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchRow(
            title: title,
            value: value,
            palette: p,
            onChanged: onChanged,
          ),
          if (extra != null) ...[const SizedBox(height: 4.0), extra],
        ],
      ),
    );
  }

  static Widget surface({
    required bool e,
    required bool eb,
    required double b,
    required double bg,
    required GlassColorPalette p,
    required ValueChanged<bool> onEb,
    required ValueChanged<double> onB,
    required ValueChanged<double> onBg,
  }) {
    return GlassSectionCard(
      title: 'Surface',
      icon: Icons.layers_outlined,
      style: GlassStyle.opaqueMat,
      child: Column(
        children: [
          SwitchRow(
            title: 'Enable blur',
            value: eb,
            palette: p,
            enabled: e,
            onChanged: onEb,
          ),
          SliderRow(
            label: 'Blur',
            value: b,
            min: 0.0,
            max: 40.0,
            step: 0.5,
            enabled: e && eb,
            onChanged: onB,
          ),
          SliderRow(
            label: 'Background opacity',
            value: bg,
            min: 0.0,
            max: 1.0,
            step: 0.01,
            enabled: e,
            onChanged: onBg,
          ),
        ],
      ),
    );
  }

  static Widget border({
    required bool e,
    required bool eb,
    required double op,
    required double w,
    required double r,
    required GlassColorPalette p,
    required ValueChanged<bool> onT,
    required ValueChanged<double> onOp,
    required ValueChanged<double> onW,
    required ValueChanged<double> onR,
  }) {
    return GlassSectionCard(
      title: 'Border',
      icon: Icons.crop_square_rounded,
      style: GlassStyle.opaqueMat,
      child: Column(
        children: [
          SwitchRow(
            title: 'Enable border',
            value: eb,
            palette: p,
            enabled: e,
            onChanged: onT,
          ),
          SliderRow(
            label: 'Border opacity',
            value: op,
            min: 0.0,
            max: 1.0,
            step: 0.01,
            enabled: e && eb,
            onChanged: onOp,
          ),
          SliderRow(
            label: 'Border width',
            value: w,
            min: 0.0,
            max: 4.0,
            step: 0.05,
            enabled: e && eb,
            onChanged: onW,
          ),
          SliderRow(
            label: 'Border radius',
            value: r,
            min: 0.0,
            max: 48.0,
            step: 0.5,
            enabled: e,
            onChanged: onR,
          ),
        ],
      ),
    );
  }

  static Widget shadow({
    required bool e,
    required bool es,
    required double op,
    required double blur,
    required double off,
    required GlassColorPalette p,
    required ValueChanged<bool> onT,
    required ValueChanged<double> onOp,
    required ValueChanged<double> onB,
    required ValueChanged<double> onOff,
  }) {
    return GlassSectionCard(
      title: 'Shadow',
      icon: Icons.blur_on_rounded,
      style: GlassStyle.opaqueMat,
      child: Column(
        children: [
          SwitchRow(
            title: 'Enable shadow',
            value: es,
            palette: p,
            enabled: e,
            onChanged: onT,
          ),
          SliderRow(
            label: 'Shadow opacity',
            value: op,
            min: 0.0,
            max: 1.0,
            step: 0.01,
            enabled: e && es,
            onChanged: onOp,
          ),
          SliderRow(
            label: 'Shadow blur',
            value: blur,
            min: 0.0,
            max: 40.0,
            step: 0.5,
            enabled: e && es,
            onChanged: onB,
          ),
          SliderRow(
            label: 'Shadow offset Y',
            value: off,
            min: -30.0,
            max: 30.0,
            step: 0.5,
            enabled: e && es,
            onChanged: onOff,
          ),
        ],
      ),
    );
  }

  static Widget hover({
    required bool e,
    required bool eh,
    required double lift,
    required GlassColorPalette p,
    required ValueChanged<bool> onT,
    required ValueChanged<double> onLift,
  }) {
    return GlassSectionCard(
      title: 'Interaction',
      icon: Icons.touch_app_outlined,
      style: GlassStyle.opaqueMat,
      child: Column(
        children: [
          SwitchRow(
            title: 'Enable hover',
            value: eh,
            palette: p,
            enabled: e,
            onChanged: onT,
          ),
          SliderRow(
            label: 'Hover lift',
            value: lift,
            min: 0.0,
            max: 12.0,
            step: 0.25,
            enabled: e && eh,
            onChanged: onLift,
          ),
        ],
      ),
    );
  }
}
