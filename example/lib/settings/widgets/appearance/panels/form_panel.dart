part of '../appearance_component_settings_section.dart';

class _FormPanel extends ConsumerWidget {
  const _FormPanel({
    required this.mode,
    required this.settings,
    required this.palette,
  });

  final AppThemeMode mode;
  final AppearanceFormSettings settings;
  final GlassColorPalette palette;

  Future<void> _u(
    WidgetRef ref,
    AppearanceFormSettings Function(AppearanceFormSettings) f,
  ) {
    return ref
        .read(appearanceProfilesProvider.notifier)
        .updateForModeSilently(
          mode,
          (s) => s.copyWith(form: f(s.form)),
        );
  }

  String _formatPercent(double value) {
    return '${(value * 100).round()}%';
  }

  double? _parsePercent(String text) {
    final String cleaned = text
        .trim()
        .replaceAll('%', '')
        .replaceAll(',', '.');

    final double? parsed = double.tryParse(cleaned);

    if (parsed == null || !parsed.isFinite) {
      return null;
    }

    return (parsed / 100).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ComponentLayout(
      controls: [
        // =====================================================================
        // ACTIVATION
        // =====================================================================
        ControlSection(
          title: 'Activation',
          icon: Icons.power_settings_new_rounded,
          child: SwitchRow(
            title: 'Enable form',
            subtitle: 'Cliquez sur switch pour activer/désactiver',
            value: settings.enabled,
            palette: palette,
            onChanged: (bool value) {
              _u(ref, (AppearanceFormSettings current) {
                return current.copyWith(enabled: value);
              });
            },
          ),
        ),

        const SizedBox(height: 12.0),

        // =====================================================================
        // SURFACE
        // =====================================================================
        ControlSection(
          title: 'Surface',
          icon: Icons.layers_outlined,
          child: Column(
            children: [
              SwitchRow(
                title: 'Enable blur',
                value: settings.enableBlur,
                palette: palette,
                enabled: settings.enabled,
                onChanged: (bool value) {
                  _u(ref, (AppearanceFormSettings current) {
                    return current.copyWith(enableBlur: value);
                  });
                },
              ),
              SliderRow(
                label: 'Blur',
                value: settings.blur,
                min: 0.0,
                max: 40.0,
                step: 0.5,
                enabled: settings.enabled && settings.enableBlur,
                onChanged: (double value) {
                  _u(ref, (AppearanceFormSettings current) {
                    return current.copyWith(blur: value);
                  });
                },
              ),
              SliderRow(
                label: 'Background opacity',
                value: settings.backgroundOpacity,
                min: 0.0,
                max: 1.0,
                step: 0.01,
                enabled: settings.enabled,
                showValueInput: true,
                valueFormatter: _formatPercent,
                valueParser: _parsePercent,
                onChanged: (double value) {
                  _u(ref, (AppearanceFormSettings current) {
                    return current.copyWith(
                      backgroundOpacity: value,
                    );
                  });
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 12.0),

        // =====================================================================
        // BORDER
        // =====================================================================
        ControlSection(
          title: 'Border',
          icon: Icons.crop_square_rounded,
          child: Column(
            children: [
              SwitchRow(
                title: 'Enable border',
                value: settings.enableBorder,
                palette: palette,
                enabled: settings.enabled,
                onChanged: (bool value) {
                  _u(ref, (AppearanceFormSettings current) {
                    return current.copyWith(enableBorder: value);
                  });
                },
              ),
              SliderRow(
                label: 'Border opacity',
                value: settings.borderOpacity,
                min: 0.0,
                max: 1.0,
                step: 0.01,
                enabled: settings.enabled && settings.enableBorder,
                showValueInput: true,
                valueFormatter: _formatPercent,
                valueParser: _parsePercent,
                onChanged: (double value) {
                  _u(ref, (AppearanceFormSettings current) {
                    return current.copyWith(
                      borderOpacity: value,
                    );
                  });
                },
              ),
              SliderRow(
                label: 'Border width',
                value: settings.borderWidth,
                min: 0.0,
                max: 4.0,
                step: 0.05,
                enabled: settings.enabled && settings.enableBorder,
                onChanged: (double value) {
                  _u(ref, (AppearanceFormSettings current) {
                    return current.copyWith(borderWidth: value);
                  });
                },
              ),
              SliderRow(
                label: 'Border radius',
                value: settings.borderRadius,
                min: 0.0,
                max: 48.0,
                step: 1.0,
                enabled: settings.enabled,
                onChanged: (double value) {
                  _u(ref, (AppearanceFormSettings current) {
                    return current.copyWith(borderRadius: value);
                  });
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 12.0),

        // =====================================================================
        // SHADOW
        // =====================================================================
        ControlSection(
          title: 'Shadow',
          icon: Icons.blur_on_rounded,
          child: Column(
            children: [
              SwitchRow(
                title: 'Enable shadow',
                value: settings.enableShadow,
                palette: palette,
                enabled: settings.enabled,
                onChanged: (bool value) {
                  _u(ref, (AppearanceFormSettings current) {
                    return current.copyWith(enableShadow: value);
                  });
                },
              ),
              SliderRow(
                label: 'Shadow opacity',
                value: settings.shadowOpacity,
                min: 0.0,
                max: 1.0,
                step: 0.01,
                enabled: settings.enabled && settings.enableShadow,
                showValueInput: true,
                valueFormatter: _formatPercent,
                valueParser: _parsePercent,
                onChanged: (double value) {
                  _u(ref, (AppearanceFormSettings current) {
                    return current.copyWith(
                      shadowOpacity: value,
                    );
                  });
                },
              ),
              SliderRow(
                label: 'Shadow blur',
                value: settings.shadowBlur,
                min: 0.0,
                max: 40.0,
                step: 0.5,
                enabled: settings.enabled && settings.enableShadow,
                onChanged: (double value) {
                  _u(ref, (AppearanceFormSettings current) {
                    return current.copyWith(shadowBlur: value);
                  });
                },
              ),
              SliderRow(
                label: 'Shadow offset Y',
                value: settings.shadowOffsetY,
                min: -30.0,
                max: 30.0,
                step: 0.5,
                enabled: settings.enabled && settings.enableShadow,
                onChanged: (double value) {
                  _u(ref, (AppearanceFormSettings current) {
                    return current.copyWith(shadowOffsetY: value);
                  });
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 12.0),

        // =====================================================================
        // LAYOUT
        // =====================================================================
        ControlSection(
          title: 'Layout',
          icon: Icons.space_bar_rounded,
          child: Column(
            children: [
              SliderRow(
                label: 'Field spacing',
                value: settings.fieldSpacing,
                min: 0.0,
                max: 40.0,
                step: 0.5,
                enabled: settings.enabled,
                onChanged: (double value) {
                  _u(ref, (AppearanceFormSettings current) {
                    return current.copyWith(fieldSpacing: value);
                  });
                },
              ),
              SliderRow(
                label: 'Section spacing',
                value: settings.sectionSpacing,
                min: 0.0,
                max: 60.0,
                step: 0.5,
                enabled: settings.enabled,
                onChanged: (double value) {
                  _u(ref, (AppearanceFormSettings current) {
                    return current.copyWith(sectionSpacing: value);
                  });
                },
              ),
              SliderRow(
                label: 'Actions spacing',
                value: settings.actionsSpacing,
                min: 0.0,
                max: 40.0,
                step: 0.5,
                enabled: settings.enabled,
                onChanged: (double value) {
                  _u(ref, (AppearanceFormSettings current) {
                    return current.copyWith(actionsSpacing: value);
                  });
                },
              ),
              SliderRow(
                label: 'Horizontal padding',
                value: settings.horizontalPadding,
                min: 0.0,
                max: 40.0,
                step: 0.5,
                enabled: settings.enabled,
                onChanged: (double value) {
                  _u(ref, (AppearanceFormSettings current) {
                    return current.copyWith(
                      horizontalPadding: value,
                    );
                  });
                },
              ),
              SliderRow(
                label: 'Vertical padding',
                value: settings.verticalPadding,
                min: 0.0,
                max: 40.0,
                step: 0.5,
                enabled: settings.enabled,
                onChanged: (double value) {
                  _u(ref, (AppearanceFormSettings current) {
                    return current.copyWith(
                      verticalPadding: value,
                    );
                  });
                },
              ),
            ],
          ),
        ),
      ],
      preview: _FormPreview(
        mode: mode,
        settings: settings,
        palette: palette,
      ),
    );
  }
}