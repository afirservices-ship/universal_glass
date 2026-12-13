import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/components/chips/glass_style_switch.dart';
import 'package:universal_glass/components/sliders/glass_style_slider.dart';

import 'package:universal_glass/components/surface/glass_surface_container.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/provider/glass_theme_provider.dart';
import 'package:universal_glass/provider/glass_theme_state.dart';
import 'package:universal_glass/theme/glass_effects.dart';
import 'package:universal_glass/theme/glass_scaffold.dart';

class GlassGlobalSettingsPage extends ConsumerWidget {
  const GlassGlobalSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GlassThemeState theme = ref.watch(glassThemeProvider);
    final GlassThemeNotifier notifier = ref.read(glassThemeProvider.notifier);

    final Color textColor =
        theme.useAquaStyle ? Colors.cyanAccent : Colors.white;

    final Color accentColor =
        theme.useAquaStyle ? Colors.cyanAccent : Colors.blueAccent;

    return GlassScaffold(
      title: 'Glass Configuration',
      subtitle: 'GLOBAL SETTINGS',
      showLogo: true,
      showBackButton: true,
      actions: [
        IconButton(
          icon: Icon(
            Icons.restart_alt,
            color: textColor,
          ),
          onPressed: notifier.reset,
          tooltip: 'Reset to Default',
        ),
      ],
      blur: theme.enableBlur ? theme.blur : 0,
      noise: theme.enableNoise ? theme.noise : 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLivePreview(
            theme,
            textColor,
          ),
          const SizedBox(height: 24),
          _buildResponsiveWrap(
            theme,
            notifier,
            textColor,
            accentColor,
          ),
          const SizedBox(height: 36),
        ],
      ),
    );
  }

  // ==========================================================================
  // LIVE PREVIEW
  // ==========================================================================

  Widget _buildLivePreview(
    GlassThemeState theme,
    Color textColor,
  ) {
    final bool isOff = theme.breakerOn;

    final GlassEffects effects = GlassEffects(
      bgGradient: isOff || !theme.enableGradient
          ? []
          : theme.activeGradient,
      bgBlur: isOff || !theme.enableBlur
          ? 0
          : theme.blur,
      bgNoise: isOff || !theme.enableNoise
          ? 0
          : theme.noise,
      borderRadius: theme.borderRadius,
      borderOpacity: isOff || !theme.enableBorder
          ? 0
          : theme.borderOpacity,
      borderWidth: isOff || !theme.enableBorder
          ? 0
          : theme.borderWidth,
      glowOpacity: isOff || !theme.enableGlow
          ? 0
          : theme.glowOpacity,
      glowBlur: isOff || !theme.enableGlow
          ? 0
          : theme.glowBlur,
      shadowOpacity: isOff || !theme.enableShadow
          ? 0
          : theme.shadowOpacity,
      shadowBlur: isOff || !theme.enableShadow
          ? 0
          : theme.shadowBlur,
      shadowOffsetY: isOff || !theme.enableShadow
          ? 0
          : theme.shadowOffsetY,
      surfaceOpacity: isOff
          ? 0.95
          : theme.surfaceOpacity.clamp(0.05, 0.4),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // ------------------------------------------------------------------
          // Background used to make blur visible.
          // ------------------------------------------------------------------
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: 160,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(
                theme.borderRadius + 10,
              ),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFE91E63),
                  Color(0xFF2196F3),
                  Color(0xFF9C27B0),
                ],
              ),
            ),
          ),

          // ------------------------------------------------------------------
          // Glass surface.
          // ------------------------------------------------------------------
          GlassSurfaceContainer(
            key: ValueKey(
              '${theme.blur}_'
              '${theme.noise}_'
              '${theme.surfaceOpacity}_'
              '${theme.borderRadius}_'
              '${theme.glowOpacity}',
            ),
            style: GlassStyle.custom,
            effects: effects,
            height: 160,
            width: double.infinity,
            liftOnHover: theme.enableHover,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isOff
                        ? Icons.power_off
                        : Icons.visibility_rounded,
                    size: 32,
                    color: textColor,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isOff ? 'BREAKER ON' : 'Live Preview',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'B:${theme.blur.toInt()} '
                    'O:${theme.surfaceOpacity.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 11,
                      color: textColor.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // RESPONSIVE LAYOUT
  // ==========================================================================

  Widget _buildResponsiveWrap(
    GlassThemeState theme,
    GlassThemeNotifier notifier,
    Color textColor,
    Color accentColor,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;

        double cardWidth = width;

        if (width >= 1200) {
          cardWidth = (width - 32) / 3;
        } else if (width >= 800) {
          cardWidth = (width - 16) / 2;
        }

        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            SizedBox(
              width: cardWidth,
              child: _buildGeneralCard(
                theme,
                notifier,
                textColor,
                accentColor,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _buildBlurCard(
                theme,
                notifier,
                textColor,
                accentColor,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _buildSurfaceCard(
                theme,
                notifier,
                textColor,
                accentColor,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _buildGradientCard(
                theme,
                notifier,
                textColor,
                accentColor,
              ),
            ),
          ],
        );
      },
    );
  }

  // ==========================================================================
  // CARD
  // ==========================================================================

  Widget _buildCard(
    String title,
    List<Widget> children,
    GlassThemeState theme,
  ) {
    return GlassSurfaceContainer(
      style: theme.breakerOn
          ? GlassStyle.opaqueHeavy
          : GlassStyle.transparentAqua,
      padding: const EdgeInsets.all(18),
      borderRadius: BorderRadius.circular(20),
      liftOnHover: theme.enableHover,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: theme.useAquaStyle
                  ? Colors.cyanAccent
                  : Colors.white,
            ),
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  // ==========================================================================
  // GENERAL
  // ==========================================================================

  Widget _buildGeneralCard(
    GlassThemeState theme,
    GlassThemeNotifier notifier,
    Color textColor,
    Color accentColor,
  ) {
    return _buildCard(
      'General',
      [
        GlassStyleSwitch(
          label: 'Breaker Mode',
          value: theme.breakerOn,
          onChanged: notifier.setBreakerOn,
          textColor: textColor,
          accentColor: accentColor,
        ),
        GlassStyleSwitch(
          label: 'Enable Blur',
          value: theme.enableBlur,
          onChanged: notifier.setEnableBlur,
          textColor: textColor,
          accentColor: accentColor,
        ),
        GlassStyleSwitch(
          label: 'Enable Noise',
          value: theme.enableNoise,
          onChanged: notifier.setEnableNoise,
          textColor: textColor,
          accentColor: accentColor,
        ),
        GlassStyleSwitch(
          label: 'Enable Glow',
          value: theme.enableGlow,
          onChanged: notifier.setEnableGlow,
          textColor: textColor,
          accentColor: accentColor,
        ),
        GlassStyleSwitch(
          label: 'Enable Shadow',
          value: theme.enableShadow,
          onChanged: notifier.setEnableShadow,
          textColor: textColor,
          accentColor: accentColor,
        ),
        GlassStyleSwitch(
          label: 'Enable Border',
          value: theme.enableBorder,
          onChanged: notifier.setEnableBorder,
          textColor: textColor,
          accentColor: accentColor,
        ),
        GlassStyleSwitch(
          label: 'Enable Gradient',
          value: theme.enableGradient,
          onChanged: notifier.setEnableGradient,
          textColor: textColor,
          accentColor: accentColor,
        ),
        GlassStyleSwitch(
          label: 'Enable Hover',
          value: theme.enableHover,
          onChanged: notifier.setEnableHover,
          textColor: textColor,
          accentColor: accentColor,
        ),
      ],
      theme,
    );
  }

  // ==========================================================================
  // BLUR & EFFECTS
  // ==========================================================================

  Widget _buildBlurCard(
    GlassThemeState theme,
    GlassThemeNotifier notifier,
    Color textColor,
    Color accentColor,
  ) {
    return _buildCard(
      'Blur & Effects',
      [
        GlassStyleSlider(
          label: 'Blur',
          value: theme.blur,
          min: 0,
          max: 100,
          onChanged: notifier.setBlur,
          textColor: textColor,
          accentColor: accentColor,
          enabled: theme.enableBlur,
          decimals: 0,
        ),
        GlassStyleSlider(
          label: 'Noise',
          value: theme.noise,
          min: 0,
          max: 1,
          onChanged: notifier.setNoise,
          textColor: textColor,
          accentColor: accentColor,
          enabled: theme.enableNoise,
          decimals: 2,
        ),
        GlassStyleSlider(
          label: 'Glow Blur',
          value: theme.glowBlur,
          min: 0,
          max: 100,
          onChanged: notifier.setGlowBlur,
          textColor: textColor,
          accentColor: accentColor,
          enabled: theme.enableGlow,
          decimals: 0,
          suffix: 'px',
        ),
        GlassStyleSlider(
          label: 'Glow Opacity',
          value: theme.glowOpacity,
          min: 0,
          max: 1,
          onChanged: notifier.setGlowOpacity,
          textColor: textColor,
          accentColor: accentColor,
          enabled: theme.enableGlow,
          decimals: 0,
          displayMultiplier: 100,
          suffix: '%',
        ),
        GlassStyleSlider(
          label: 'Shadow Blur',
          value: theme.shadowBlur,
          min: 0,
          max: 100,
          onChanged: notifier.setShadowBlur,
          textColor: textColor,
          accentColor: accentColor,
          enabled: theme.enableShadow,
          decimals: 0,
          suffix: 'px',
        ),
        GlassStyleSlider(
          label: 'Shadow Opacity',
          value: theme.shadowOpacity,
          min: 0,
          max: 1,
          onChanged: notifier.setShadowOpacity,
          textColor: textColor,
          accentColor: accentColor,
          enabled: theme.enableShadow,
          decimals: 0,
          displayMultiplier: 100,
          suffix: '%',
        ),
        GlassStyleSlider(
          label: 'Shadow Offset Y',
          value: theme.shadowOffsetY,
          min: 0,
          max: 30,
          onChanged: notifier.setShadowOffsetY,
          textColor: textColor,
          accentColor: accentColor,
          enabled: theme.enableShadow,
          decimals: 0,
          suffix: 'px',
        ),
        GlassStyleSlider(
          label: 'Hover Lift',
          value: theme.hoverLift,
          min: 0,
          max: 30,
          onChanged: notifier.setHoverLift,
          textColor: textColor,
          accentColor: accentColor,
          enabled: theme.enableHover,
          decimals: 0,
          suffix: 'px',
        ),
      ],
      theme,
    );
  }

  // ==========================================================================
  // SURFACE
  // ==========================================================================

  Widget _buildSurfaceCard(
    GlassThemeState theme,
    GlassThemeNotifier notifier,
    Color textColor,
    Color accentColor,
  ) {
    return _buildCard(
      'Surface',
      [
        GlassStyleSlider(
          label: 'Border Radius',
          value: theme.borderRadius,
          min: 0,
          max: 160,
          onChanged: notifier.setBorderRadius,
          textColor: textColor,
          accentColor: accentColor,
          decimals: 0,
          suffix: 'px',
        ),
        GlassStyleSlider(
          label: 'Border Width',
          value: theme.borderWidth,
          min: 0,
          max: 12,
          onChanged: notifier.setBorderWidth,
          textColor: textColor,
          accentColor: accentColor,
          enabled: theme.enableBorder,
          decimals: 1,
          suffix: 'px',
        ),
        GlassStyleSlider(
          label: 'Border Opacity',
          value: theme.borderOpacity,
          min: 0,
          max: 1,
          onChanged: notifier.setBorderOpacity,
          textColor: textColor,
          accentColor: accentColor,
          enabled: theme.enableBorder,
          decimals: 0,
          displayMultiplier: 100,
          suffix: '%',
        ),
        GlassStyleSlider(
          label: 'Surface Opacity',
          value: theme.surfaceOpacity,
          min: 0,
          max: 1,
          onChanged: notifier.setSurfaceOpacity,
          textColor: textColor,
          accentColor: accentColor,
          decimals: 0,
          displayMultiplier: 100,
          suffix: '%',
        ),
      ],
      theme,
    );
  }

  // ==========================================================================
  // GRADIENT
  // ==========================================================================

  Widget _buildGradientCard(
    GlassThemeState theme,
    GlassThemeNotifier notifier,
    Color textColor,
    Color accentColor,
  ) {
    return _buildCard(
      'Gradient',
      [
        GlassStyleSlider(
          label: 'Gradient Density',
          value: theme.gradientDensity,
          min: 2.0,
          max: 4.0,
          divisions: 2,
          onChanged: notifier.setGradientDensity,
          textColor: textColor,
          accentColor: accentColor,
          enabled: theme.enableGradient,
          decimals: 0,
        ),
        GlassStyleSlider(
          label: 'Gradient Opacity',
          value: theme.gradientOpacity,
          min: 0.0,
          max: 1.0,
          onChanged: notifier.setGradientOpacity,
          textColor: textColor,
          accentColor: accentColor,
          enabled: theme.enableGradient,
          decimals: 0,
          displayMultiplier: 100,
          suffix: '%',
        ),
      ],
      theme,
    );
  }
}