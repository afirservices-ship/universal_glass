import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';
import 'package:universal_glass_example/previews/form/afir_slider.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_component_settings_section.dart';
import 'package:universal_glass_example/settings/widgets/appearance/glass_style_adapter.dart';

import 'appearance_settings.dart';
import 'widgets/appearance_color_picker.dart';
import 'widgets/appearance_live_preview.dart';
import 'widgets/glass_section_card.dart';
import 'widgets/glass_setting_widgets.dart';

class AppearanceSectionBuilders {
  const AppearanceSectionBuilders({
    required this.saving,
    required this.error,
    required this.activeMode,
    required this.selectedAppearance,
    required this.selectedVisual,
    required this.onPreset,
    required this.onThemeMode,
    required this.onVisualStyle,
    required this.onSelectAppearance,
    required this.onPickColor,
    required this.onUpdate,
    required this.onGlassStyle,
    required this.onReset,
    required this.onImport,
    required this.onExport,
  });

  final bool saving;
  final String? error;
  final AppThemeMode activeMode;
  final AppThemeMode selectedAppearance;
  final GlassVisualStyle selectedVisual;

  final Future<void> Function(GlassPreset) onPreset;
  final Future<void> Function(AppThemeMode) onThemeMode;
  final Future<void> Function(GlassVisualStyle) onVisualStyle;

  final void Function(AppThemeMode) onSelectAppearance;

  final Future<void> Function(BuildContext, int, bool) onPickColor;

  final Future<void> Function(AppearanceSettings Function(AppearanceSettings))
      onUpdate;

  final Future<void> Function(GlassStyle) onGlassStyle;

  final Future<void> Function() onReset;
  final Future<void> Function() onImport;
  final Future<void> Function() onExport;

  GlassStyle _parse(String v) {
    final String cleaned = v.toLowerCase().trim();

    if (cleaned.isEmpty) {
      return GlassStyle.opaqueMat;
    }

    for (final GlassStyle style in GlassStyle.values) {
      if (style.name.toLowerCase() == cleaned) {
        return style;
      }
    }

    final String noSep = cleaned.replaceAll(RegExp(r'[_\-\s]'), '');

    for (final GlassStyle style in GlassStyle.values) {
      if (style.name.toLowerCase() == noSep) {
        return style;
      }
    }

    final String lettersOnly = cleaned.replaceAll(RegExp(r'[^a-z]'), '');

    for (final GlassStyle style in GlassStyle.values) {
      final String styleLetters = style.name.toLowerCase().replaceAll(
            RegExp(r'[^a-z]'),
            '',
          );

      if (styleLetters == lettersOnly) {
        return style;
      }
    }

    return GlassStyle.opaqueMat;
  }

  IconData _reliefIcon(GlassRelief r) {
    switch (r) {
      case GlassRelief.flat:
        return Icons.crop_square_rounded;
      case GlassRelief.relief:
        return Icons.layers_rounded;
      case GlassRelief.embossed:
        return Icons.filter_none_rounded;
      case GlassRelief.threeD:
        return Icons.view_in_ar_rounded;
      case GlassRelief.busseau:
        return Icons.invert_colors_rounded;
      case GlassRelief.pressed:
        return Icons.compress_rounded;
      case GlassRelief.concave:
        return Icons.circle_outlined;
      case GlassRelief.convex:
        return Icons.bubble_chart_rounded;
      case GlassRelief.softNeumorph:
        return Icons.blur_on_rounded;
      case GlassRelief.hardNeumorph:
        return Icons.blur_circular_rounded;
      case GlassRelief.neon:
        return Icons.lightbulb_rounded;
      case GlassRelief.chamfer:
        return Icons.cut_rounded;
      case GlassRelief.extrudedLong:
        return Icons.view_day_rounded;
    }
  }

  Widget build(BuildContext context, AppearanceSettings s) {
    final GlassColorPalette palette = GlassColorPalette.fromCombined(
      activeMode,
      selectedVisual,
    );

    final bool isAqua = selectedVisual == GlassVisualStyle.aqua;

    final List<Color> activeColors = (isAqua ? s.aquaColors : s.classicColors)
        .map(Color.new)
        .toList();

    final GlassStyle currentStyle = _parse(s.glassStyle);

    final bool isClassicSb = currentStyle == GlassStyle.classicSb;

    const GlassStyle leftCardStyle = GlassStyle.opaqueMat;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassSectionCard(
          title: 'Presets Rapides',
          icon: Icons.auto_awesome_rounded,
          style: leftCardStyle,
          children: [_presets(palette, s)],
        ),
        const SizedBox(height: 16),
        GlassSectionCard(
          title: 'Mode Actif',
          icon: Icons.brightness_6_rounded,
          style: leftCardStyle,
          children: [_modes(palette)],
        ),
        const SizedBox(height: 16),
        GlassSectionCard(
          title: 'Style Visuel',
          icon: Icons.palette_rounded,
          style: leftCardStyle,
          children: [_visuals()],
        ),
        const SizedBox(height: 16),
        GlassSectionCard(
          title: 'Relief & 3D Global',
          subtitle: 'S\'applique à toutes les surfaces',
          icon: Icons.view_in_ar_rounded,
          style: leftCardStyle,
          children: <Widget>[
            AfirSlider(
              value: s.transform.depth,
              min: 0.0,
              max: 20.0,
              step: 0.5,
              showTicks: false,
              showValueInput: true,
              label: 'Depth',
              deferChanges: true,
              onChanged: saving
                  ? (_) {}
                  : (double value) => onUpdate(
                      (c) => c.copyWith(
                        transform: c.transform.copyWith(depth: value),
                      ),
                    ),
              onChangeEnd: saving
                  ? null
                  : (double value) => onUpdate(
                      (c) => c.copyWith(
                        transform: c.transform.copyWith(depth: value),
                      ),
                    ),
            ),

            const SizedBox(height: 12),

            GlassResponsiveGrid(
              spacing: 10,
              desktopColumns: 3,
              children: GlassRelief.values
                  .map(
                    (r) => GlassModeChip<GlassRelief>(
                      mode: r,
                      selected: s.transform.relief,
                      icon: _reliefIcon(r),
                      label: r.name,
                      accent: Colors.white,
                      onSelected: (GlassRelief x) {
                        if (saving) {
                          return;
                        }

                        onUpdate(
                          (c) => c.copyWith(
                    transform: GlassControlTransform(
                      relief: x,
                      depth: c.transform.depth,
                      bevel: c.transform.bevel,
                    ),
                  ),
                );
              },
            ),
          )
          .toList(),
    ),
  ],
),
        const SizedBox(height: 16),
        _importExport(context),
        const SizedBox(height: 16),
      GlassSectionCard(
  title: 'Couleurs — ${isAqua ? "Aqua" : "Classic"}',
  icon: Icons.color_lens_rounded,
  style: leftCardStyle,
  children: isClassicSb
      ? <Widget>[
          _classicSbInfo(palette),
        ]
      : <Widget>[
          const GlassSettingTitle('Couleurs Gradient'),

          AppearanceColorPicker(
            colors: activeColors,
            onTap: (int index) =>
                onPickColor(context, index, isAqua),
          ),

          const SizedBox(height: 8),

          AfirSlider(
            value: s.gradientOpacity,
            min: 0.0,
            max: 1.0,
            step: 0.01,
            showTicks: false,
            showValueInput: true,
            label: 'Opacité gradient',
            deferChanges: true,
            onChanged: saving
                ? (_) {}
                : (double value) =>
                    onUpdate(
                      (c) => c.copyWith(
                        gradientOpacity: value,
                      ),
                    ),
            onChangeEnd: saving
                ? null
                : (double value) =>
                    onUpdate(
                      (c) => c.copyWith(
                        gradientOpacity: value,
                      ),
                    ),
          ),

          const SizedBox(height: 8),

          AfirSlider(
            value: s.gradientDensity.toDouble(),
            min: 2.0,
            max: 4.0,
            step: 1.0,
            showTicks: false,
            showValueInput: true,
            label: 'Densité',
            deferChanges: true,
            onChanged: saving
                ? (_) {}
                : (double value) =>
                    onUpdate(
                      (c) => c.copyWith(
                        gradientDensity: value,
                      ),
                    ),
            onChangeEnd: saving
                ? null
                : (double value) =>
                    onUpdate(
                      (c) => c.copyWith(
                        gradientDensity: value,
                      ),
                    ),
          ),
        ],
),
        const SizedBox(height: 16),
        GlassSectionCard(
          title: 'Style de Surface',
          icon: Icons.layers_rounded,
          style: leftCardStyle,
          children: [
            GlassDropdownTextField<GlassStyle>(
              style: s.input.toGlassStyle().copyWith(enabled: !saving),
              value: currentStyle,
              items: GlassStyle.values,
              itemLabelExtractor: (GlassStyle e) => e.name,
              label: 'Style',
              hintText: 'Choisir...',
              onChanged: saving
                  ? null
                  : (GlassStyle? v) async {
                      if (v != null) {
                        await onGlassStyle(v);
                        await onUpdate(
                          (c) => c.copyWith(glassStyle: v.name),
                        );
                      }
                    },
              prefixIcon: Icons.layers_rounded,
            ),
          ],
        ),
        const SizedBox(height: 16),

        GlassSectionCard(
  title: 'Bordure & Ombre',
  icon: Icons.border_outer_rounded,
  style: leftCardStyle,
  children: <Widget>[
    SwitchRow(
      title: 'Bordure',
      value: s.enableBorder,
      palette: palette,
      enabled: !saving,
      onChanged: (bool value) =>
          onUpdate((c) => c.copyWith(enableBorder: value)),
    ),

    const SizedBox(height: 8),

    IgnorePointer(
      ignoring: saving || !s.enableBorder,
      child: AfirSlider(
        value: s.borderWidth.clamp(0.0, 5.0),
        min: 0.0,
        max: 5.0,
        step: 0.05,
        showTicks: false,
        showValueInput: true,
        label: 'Largeur',
        deferChanges: true,
        onChanged: (double value) =>
            onUpdate((c) => c.copyWith(borderWidth: value)),
        onChangeEnd: (double value) =>
            onUpdate((c) => c.copyWith(borderWidth: value)),
      ),
    ),

    const SizedBox(height: 8),

    IgnorePointer(
      ignoring: saving || !s.enableBorder,
      child: AfirSlider(
        value: s.borderOpacity.clamp(0.0, 1.0),
        min: 0.0,
        max: 1.0,
        step: 0.01,
        showTicks: false,
        showValueInput: true,
        label: 'Opacité',
        deferChanges: true,
        onChanged: (double value) =>
            onUpdate((c) => c.copyWith(borderOpacity: value)),
        onChangeEnd: (double value) =>
            onUpdate((c) => c.copyWith(borderOpacity: value)),
      ),
    ),
  ],
),
        
        const SizedBox(height: 16),
        GlassSectionCard(
          title: 'Aperçu en direct',
          subtitle: 'Voilà à quoi ressemblera ton thème',
          icon: Icons.remove_red_eye_rounded,
          style: leftCardStyle,
          padding: const EdgeInsets.all(16),
          child: AppearanceLivePreview(
            mode: activeMode,
            palette: palette,
            aquaColors: s.aquaColors.map(Color.new).toList(),
            classicColors: s.classicColors.map(Color.new).toList(),
          ),
        ),
      ],
    );
  }

  Widget _presets(GlassColorPalette p, AppearanceSettings s) {
    return GlassResponsiveGrid(
      spacing: 10,
      desktopColumns: 4,
      children: [
        for (final GlassPreset pr in [
          GlassPreset.aquaFrost,
          GlassPreset.classicDark,
          GlassPreset.classicSb,
          GlassPreset.light,
          GlassPreset.dark,
        ])
          GlassModeChip<GlassPreset>(
            mode: pr,
            selected: GlassPreset.classicDark,
            icon: Icons.layers_outlined,
            label: pr.name,
            accent: p.accent,
            onSelected: (GlassPreset x) {
              if (saving) {
                return;
              }

              onPreset(x);
            },
          ),
      ],
    );
  }

  Widget _modes(GlassColorPalette p) {
    return GlassResponsiveGrid(
      spacing: 10,
      desktopColumns: 3,
      children: AppThemeMode.values
          .map(
            (AppThemeMode m) => GlassModeChip<AppThemeMode>(
              mode: m,
              selected: activeMode,
              icon: Icons.brightness_auto,
              label: m.name,
              accent: p.accent,
              onSelected: (AppThemeMode x) {
                if (saving) {
                  return;
                }

                onThemeMode(x);
              },
            ),
          )
          .toList(),
    );
  }

  Widget _visuals() {
    return GlassResponsiveGrid(
      spacing: 10,
      desktopColumns: 2,
      children: GlassVisualStyle.values
          .map(
            (GlassVisualStyle v) => GlassModeChip<GlassVisualStyle>(
              mode: v,
              selected: selectedVisual,
              icon: v == GlassVisualStyle.aqua
                  ? Icons.water_drop
                  : Icons.layers,
              label: v.name,
              accent: Colors.white,
              onSelected: (GlassVisualStyle x) {
                if (saving) {
                  return;
                }

                onVisualStyle(x);
              },
            ),
          )
          .toList(),
    );
  }

  Widget _importExport(BuildContext context) {
    final GlassLayoutContext glass = GlassLayoutScope.of(context);

    return GlassSectionCard(
      title: 'Importer / Exporter',
      icon: Icons.import_export_rounded,
      style: GlassStyle.opaqueMat,
      children: [
        GlassResponsiveGrid(
          spacing: 10,
          desktopColumns: 2,
          children: [
            UniversalGlassButton(
              buttonId: 'appearance_import_config',
              height: 48,
              effects: glass.effects,
              shape: GlassShapeType.pill,
              style: GlassStyle.transparentGreen,
              label: 'Importer',
              icon: Icons.file_upload_outlined,
              enabled: !saving,
              futureOnTap: onImport,
            ),
            UniversalGlassButton(
              buttonId: 'appearance_export_config',
              height: 48,
              effects: glass.effects,
              shape: GlassShapeType.pill,
              style: GlassStyle.transparentAqua,
              label: 'Exporter',
              icon: Icons.file_download_outlined,
              enabled: !saving,
              futureOnTap: onExport,
            ),
          ],
        ),
        if (saving) ...[
          const SizedBox(height: 8),
          const LinearProgressIndicator(minHeight: 2),
        ],
        if (error != null) ...[
          const SizedBox(height: 8),
          Text(
            error!,
            style: const TextStyle(
              color: Colors.red,
              fontSize: 11,
            ),
          ),
        ],
      ],
    );
  }

  Widget _classicSbInfo(GlassColorPalette p) {
    return Text(
      'Mode Classic Subtle : Gradient fixe #1A1A1A → #121212',
      style: TextStyle(
        color: p.textSecondary,
        fontSize: 12,
      ),
    );
  }

  static Widget buildError({
    required String? error,
    required VoidCallback onRetry,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.orange,
              size: 32,
            ),
            const SizedBox(height: 12),
            const Text(
              'Impossible de charger les réglages',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(
                error,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 11,
                ),
              ),
            ],
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }
}