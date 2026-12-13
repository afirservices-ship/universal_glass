import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

class GlassStyleControls {
  const GlassStyleControls._();

  static Widget buildSwitches({
    required GlassThemeState theme,
    required GlassThemeNotifier notifier,
    required Color textColor,
    required Color accentColor,
  }) {
    return GlassResponsiveGrid(
      mobileColumns: 1,
      tabletColumns: 2,
      desktopColumns: 4,
      spacing: 8,
      runSpacing: 8,
      expandItems: true,
      children: [
        GlassStyleSwitch(
          label: 'Breaker',
          value: theme.breakerOn,
          onChanged: notifier.setBreakerOn,
          textColor: textColor,
          accentColor: accentColor,
        ),
        GlassStyleSwitch(
          label: 'Blur',
          value: theme.enableBlur,
          onChanged: notifier.setEnableBlur,
          textColor: textColor,
          accentColor: accentColor,
        ),
        GlassStyleSwitch(
          label: 'Noise',
          value: theme.enableNoise,
          onChanged: notifier.setEnableNoise,
          textColor: textColor,
          accentColor: accentColor,
        ),
        GlassStyleSwitch(
          label: 'Glow',
          value: theme.enableGlow,
          onChanged: notifier.setEnableGlow,
          textColor: textColor,
          accentColor: accentColor,
        ),
        GlassStyleSwitch(
          label: 'Shadow',
          value: theme.enableShadow,
          onChanged: notifier.setEnableShadow,
          textColor: textColor,
          accentColor: accentColor,
        ),
        GlassStyleSwitch(
          label: 'Border',
          value: theme.enableBorder,
          onChanged: notifier.setEnableBorder,
          textColor: textColor,
          accentColor: accentColor,
        ),
        GlassStyleSwitch(
          label: 'Gradient',
          value: theme.enableGradient,
          onChanged: notifier.setEnableGradient,
          textColor: textColor,
          accentColor: accentColor,
        ),
        GlassStyleSwitch(
          label: 'Hover',
          value: theme.enableHover,
          onChanged: notifier.setEnableHover,
          textColor: textColor,
          accentColor: accentColor,
        ),
      ],
    );
  }

}
