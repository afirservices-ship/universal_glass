import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_component_settings_section.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_profiles_notifier.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_settings.dart';

typedef SettingsSelector<T extends AppearanceComponentSettings> =
    T Function(AppearanceSettings settings);

typedef SettingsUpdater<T extends AppearanceComponentSettings> =
    AppearanceSettings Function(AppearanceSettings settings, T value);

typedef PreviewBuilder<T extends AppearanceComponentSettings> =
    Widget Function(T settings, GlassColorPalette palette);

class BaseComponentPanel<T extends AppearanceComponentSettings>
    extends ConsumerWidget {
  const BaseComponentPanel({
    super.key,
    required this.mode,
    required this.selector,
    required this.updater,
    required this.previewBuilder,
    this.title = 'Component',
    this.showLayout = true,
    this.extraLayout,
  });

  final AppThemeMode mode;
  final SettingsSelector<T> selector;
  final SettingsUpdater<T> updater;
  final PreviewBuilder<T> previewBuilder;
  final String title;
  final bool showLayout;

  final Widget Function(
    T s,
    WidgetRef ref,
    void Function(T Function(T) fn) update,
  )?
  extraLayout;

  Future<void> _update(WidgetRef ref, T Function(T value) fn) {
    return ref.read(appearanceProfilesProvider.notifier).updateProfile(mode, (
      AppearanceSettings current,
    ) {
      final T currentValue = selector(current);
      final T newValue = fn(currentValue);
      return updater(current, newValue);
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppearanceSettings profile = ref.watch(
      appearanceProfileProvider(mode),
    );

    final T settings = selector(profile);

    final GlassColorPalette palette = GlassColorPalette.fromMode(mode);

    void handleUpdate(T Function(T) fn) {
      _update(ref, fn);
    }

    return ComponentLayout(
      controls: <Widget>[
        ControlSection(
          title: 'Activation',
          icon: Icons.power_settings_new_rounded,
          child: SwitchRow(
            title: 'Enable $title',
            value: settings.enabled,
            palette: palette,
            onChanged: (bool value) {
              handleUpdate((c) => c.copyWith(enabled: value) as T);
            },
          ),
        ),
        const SizedBox(height: 12.0),
        _buildSurfaceControls(settings, palette, handleUpdate),
        const SizedBox(height: 12.0),
        _buildBorderControls(settings, palette, handleUpdate),
        const SizedBox(height: 12.0),
        _buildShadowControls(settings, palette, handleUpdate),
        const SizedBox(height: 12.0),
        _buildInteractionControls(settings, palette, handleUpdate),
        if (showLayout) ...[
          const SizedBox(height: 12.0),
          _buildLayoutControls(settings, palette, handleUpdate),
        ],
        if (extraLayout != null) ...[
          const SizedBox(height: 12.0),
          extraLayout!(settings, ref, handleUpdate),
        ],
      ],
      preview: previewBuilder(settings, palette),
    );
  }

  Widget _buildSurfaceControls(
    T s,
    GlassColorPalette palette,
    void Function(T Function(T)) update,
  ) {
    return ControlSection(
      title: 'Surface',
      icon: Icons.layers_outlined,
      child: Column(
        children: <Widget>[
          SwitchRow(
            title: 'Enable blur',
            value: s.enableBlur,
            palette: palette,
            enabled: s.enabled,
            onChanged: (bool value) {
              update((c) => c.copyWith(enableBlur: value) as T);
            },
          ),
          SliderRow(
            label: 'Blur',
            value: s.blur,
            min: 0,
            max: 40,
            step: 0.5,
            enabled: s.enabled && s.enableBlur,
            onChanged: (double value) {
              update((c) => c.copyWith(blur: value) as T);
            },
          ),
          SliderRow(
            label: 'Background opacity',
            value: s.backgroundOpacity,
            min: 0,
            max: 1,
            step: 0.01,
            enabled: s.enabled,
            onChanged: (double value) {
              update((c) => c.copyWith(backgroundOpacity: value) as T);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBorderControls(
    T s,
    GlassColorPalette palette,
    void Function(T Function(T)) update,
  ) {
    return ControlSection(
      title: 'Border',
      icon: Icons.crop_square_rounded,
      child: Column(
        children: <Widget>[
          SwitchRow(
            title: 'Enable border',
            value: s.enableBorder,
            palette: palette,
            enabled: s.enabled,
            onChanged: (bool value) {
              update((c) => c.copyWith(enableBorder: value) as T);
            },
          ),
          SliderRow(
            label: 'Border opacity',
            value: s.borderOpacity,
            min: 0,
            max: 1,
            step: 0.01,
            enabled: s.enabled && s.enableBorder,
            onChanged: (double value) {
              update((c) => c.copyWith(borderOpacity: value) as T);
            },
          ),
          SliderRow(
            label: 'Border width',
            value: s.borderWidth,
            min: 0,
            max: 4,
            step: 0.05,
            enabled: s.enabled && s.enableBorder,
            onChanged: (double value) {
              update((c) => c.copyWith(borderWidth: value) as T);
            },
          ),
          SliderRow(
            label: 'Border radius',
            value: s.borderRadius,
            min: 0,
            max: 48,
            step: 0.5,
            enabled: s.enabled,
            onChanged: (double value) {
              update((c) => c.copyWith(borderRadius: value) as T);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildShadowControls(
    T s,
    GlassColorPalette palette,
    void Function(T Function(T)) update,
  ) {
    return ControlSection(
      title: 'Shadow',
      icon: Icons.blur_on_rounded,
      child: Column(
        children: <Widget>[
          SwitchRow(
            title: 'Enable shadow',
            value: s.enableShadow,
            palette: palette,
            enabled: s.enabled,
            onChanged: (bool value) {
              update((c) => c.copyWith(enableShadow: value) as T);
            },
          ),
          SliderRow(
            label: 'Shadow opacity',
            value: s.shadowOpacity,
            min: 0,
            max: 1,
            step: 0.01,
            enabled: s.enabled && s.enableShadow,
            onChanged: (double value) {
              update((c) => c.copyWith(shadowOpacity: value) as T);
            },
          ),
          SliderRow(
            label: 'Shadow blur',
            value: s.shadowBlur,
            min: 0,
            max: 40,
            step: 0.5,
            enabled: s.enabled && s.enableShadow,
            onChanged: (double value) {
              update((c) => c.copyWith(shadowBlur: value) as T);
            },
          ),
          SliderRow(
            label: 'Shadow offset Y',
            value: s.shadowOffsetY,
            min: -30,
            max: 30,
            step: 0.5,
            enabled: s.enabled && s.enableShadow,
            onChanged: (double value) {
              update((c) => c.copyWith(shadowOffsetY: value) as T);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInteractionControls(
    T s,
    GlassColorPalette palette,
    void Function(T Function(T)) update,
  ) {
    return ControlSection(
      title: 'Interaction',
      icon: Icons.touch_app_outlined,
      child: Column(
        children: <Widget>[
          SwitchRow(
            title: 'Enable hover',
            value: s.enableHover,
            palette: palette,
            enabled: s.enabled,
            onChanged: (bool value) {
              update((c) => c.copyWith(enableHover: value) as T);
            },
          ),
          SliderRow(
            label: 'Hover lift',
            value: s.hoverLift,
            min: 0,
            max: 12,
            step: 0.25,
            enabled: s.enabled && s.enableHover,
            onChanged: (double value) {
              update((c) => c.copyWith(hoverLift: value) as T);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLayoutControls(
    T s,
    GlassColorPalette palette,
    void Function(T Function(T)) update,
  ) {
    return ControlSection(
      title: 'Layout',
      icon: Icons.space_bar_rounded,
      child: Column(
        children: <Widget>[
          SliderRow(
            label: 'Horizontal padding',
            value: s.horizontalPadding,
            min: 0,
            max: 40,
            step: 0.5,
            enabled: s.enabled,
            onChanged: (double value) {
              update((c) => c.copyWith(horizontalPadding: value) as T);
            },
          ),
          SliderRow(
            label: 'Vertical padding',
            value: s.verticalPadding,
            min: 0,
            max: 32,
            step: 0.5,
            enabled: s.enabled,
            onChanged: (double value) {
              update((c) => c.copyWith(verticalPadding: value) as T);
            },
          ),
        ],
      ),
    );
  }
}
