import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/settings/sections/display_slider.dart';
import 'package:universal_glass_example/settings/widgets/appearance/widgets/glass_section_card.dart';

// ============================================================================
// DISPLAY SECTION
// ============================================================================
//
// RESPONSABILITÉ
// -----------------------------------------------------------------------------
//
// Gestion des paramètres globaux d'affichage de Universal Glass.
//
// Paramètres :
//
//   • Zoom
//   • Largeur maximale
//   • Breakpoint tablette
//   • Breakpoint desktop
//   • Padding desktop
//   • Padding tablette
//   • Padding mobile
//   • Padding petit mobile
//   • Densité
//
// Les sliders sont délégués à DisplaySlider afin d'isoler la gestion locale
// des interactions de la logique globale de GlassThemeState.
//
// ============================================================================

class DisplaySection extends ConsumerWidget {
  const DisplaySection({super.key});

  String _formatPx(double value) {
    return '${value.round()} px';
  }

  String _formatZoom(double value) {
    return '${(value * 100.0).round()} %';
  }

  double? _parseZoom(String text) {
    final String normalized = text
        .trim()
        .replaceAll('%', '')
        .replaceAll(',', '.');

    final double? percent = double.tryParse(normalized);

    if (percent == null || !percent.isFinite) {
      return null;
    }

    return percent / 100.0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GlassDisplaySettings display = ref.watch(
      glassThemeProvider.select(
        (GlassThemeState theme) => theme.display,
      ),
    );

    final GlassLayoutContext glass = context.glassLayout;

    return GlassSectionCard(
      title: 'Display',
      subtitle: 'Configuration globale de l’affichage',
      icon: Icons.display_settings_outlined,
      style: GlassStyle.opaqueMat,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // -----------------------------------------------------------------
          // ZOOM
          // -----------------------------------------------------------------
          DisplaySlider(
            glass: glass,
            title: 'Zoom',
            value: display.zoom,
            min: GlassScaleEngine.minScale,
            max: GlassScaleEngine.maxScale,
            step:
                (GlassScaleEngine.maxScale - GlassScaleEngine.minScale) / 30.0,
            description: 'Ajuste la taille générale de l’interface.',
            valueFormatter: _formatZoom,
            valueParser: _parseZoom,
            onChanged: (double value) {
              ref
                  .read(glassThemeProvider.notifier)
                  .updateDisplayZoom(value);
            },
          ),

          SizedBox(height: glass.spacing(18.0)),

          // -----------------------------------------------------------------
          // LARGEUR MAXIMALE
          // -----------------------------------------------------------------
          DisplaySlider(
            glass: glass,
            title: 'Largeur maximale',
            value: display.maxWidth <= 0.0
                ? 1440.0
                : display.maxWidth,
            min: 600.0,
            max: 3000.0,
            step: 100.0,
            description:
                'Largeur maximale du contenu sur les grands écrans.',
            valueFormatter: _formatPx,
            onChanged: (double value) {
              ref
                  .read(glassThemeProvider.notifier)
                  .updateDisplayMaxWidth(value);
            },
          ),

          SizedBox(height: glass.spacing(18.0)),

          // -----------------------------------------------------------------
          // BREAKPOINT TABLETTE
          // -----------------------------------------------------------------
          DisplaySlider(
            glass: glass,
            title: 'Breakpoint tablette',
            value: display.tabletBreakpoint,
            min: 400.0,
            max: 1200.0,
            step: 10.0,
            description:
                'Largeur à partir de laquelle le layout passe en mode tablette.',
            valueFormatter: _formatPx,
            onChanged: (double value) {
              final double desktop =
                  display.desktopBreakpoint <= value
                      ? value + 100.0
                      : display.desktopBreakpoint;

              ref
                  .read(glassThemeProvider.notifier)
                  .updateDisplaySettings(
                    display.copyWith(
                      tabletBreakpoint: value,
                      desktopBreakpoint: desktop,
                    ),
                  );
            },
          ),

          SizedBox(height: glass.spacing(18.0)),

          // -----------------------------------------------------------------
          // BREAKPOINT DESKTOP
          // -----------------------------------------------------------------
          DisplaySlider(
            glass: glass,
            title: 'Breakpoint desktop',
            value: display.desktopBreakpoint,
            min: 800.0,
            max: 2000.0,
            step: 10.0,
            description:
                'Largeur à partir de laquelle le layout passe en mode desktop.',
            valueFormatter: _formatPx,
            onChanged: (double value) {
              ref
                  .read(glassThemeProvider.notifier)
                  .updateDisplaySettings(
                    display.copyWith(
                      desktopBreakpoint:
                          value <= display.tabletBreakpoint
                              ? display.tabletBreakpoint + 100.0
                              : value,
                    ),
                  );
            },
          ),

          SizedBox(height: glass.spacing(18.0)),

          // -----------------------------------------------------------------
          // PADDING DESKTOP
          // -----------------------------------------------------------------
          DisplaySlider(
            glass: glass,
            title: 'Padding desktop',
            value: display.desktopPadding,
            min: 0.0,
            max: 50.0,
            step: 1.0,
            description:
                'Marge horizontale utilisée sur les écrans desktop.',
            valueFormatter: _formatPx,
            onChanged: (double value) {
              ref
                  .read(glassThemeProvider.notifier)
                  .updateDisplaySettings(
                    display.copyWith(
                      desktopPadding: value,
                    ),
                  );
            },
          ),

          SizedBox(height: glass.spacing(18.0)),

          // -----------------------------------------------------------------
          // PADDING TABLETTE
          // -----------------------------------------------------------------
          DisplaySlider(
            glass: glass,
            title: 'Padding tablette',
            value: display.tabletPadding,
            min: 0.0,
            max: 50.0,
            step: 1.0,
            description:
                'Marge horizontale utilisée sur les tablettes.',
            valueFormatter: _formatPx,
            onChanged: (double value) {
              ref
                  .read(glassThemeProvider.notifier)
                  .updateDisplaySettings(
                    display.copyWith(
                      tabletPadding: value,
                    ),
                  );
            },
          ),

          SizedBox(height: glass.spacing(18.0)),

          // -----------------------------------------------------------------
          // PADDING MOBILE
          // -----------------------------------------------------------------
          DisplaySlider(
            glass: glass,
            title: 'Padding mobile',
            value: display.mobilePadding,
            min: 0.0,
            max: 40.0,
            step: 1.0,
            description:
                'Marge horizontale utilisée sur les mobiles.',
            valueFormatter: _formatPx,
            onChanged: (double value) {
              ref
                  .read(glassThemeProvider.notifier)
                  .updateDisplaySettings(
                    display.copyWith(
                      mobilePadding: value,
                    ),
                  );
            },
          ),

          SizedBox(height: glass.spacing(18.0)),

          // -----------------------------------------------------------------
          // PADDING PETIT MOBILE
          // -----------------------------------------------------------------
          DisplaySlider(
            glass: glass,
            title: 'Padding petit mobile',
            value: display.smallMobilePadding,
            min: 0.0,
            max: 30.0,
            step: 1.0,
            description:
                'Marge horizontale utilisée sur les très petits écrans.',
            valueFormatter: _formatPx,
            onChanged: (double value) {
              ref
                  .read(glassThemeProvider.notifier)
                  .updateDisplaySettings(
                    display.copyWith(
                      smallMobilePadding: value,
                    ),
                  );
            },
          ),

          SizedBox(height: glass.spacing(18.0)),

          // -----------------------------------------------------------------
          // DENSITÉ
          // -----------------------------------------------------------------
          _DisplayDensitySelector(
            glass: glass,
            density: display.density,
            onChanged: (GlassDensity value) {
              ref
                  .read(glassThemeProvider.notifier)
                  .updateDisplayDensity(value);
            },
          ),

          SizedBox(height: glass.spacing(18.0)),

          // -----------------------------------------------------------------
          // RESET
          // -----------------------------------------------------------------
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                ref
                    .read(glassThemeProvider.notifier)
                    .resetDisplaySettings();
              },
              icon: const Icon(Icons.restore),
              label: const Text('Réinitialiser l’affichage'),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// DISPLAY DENSITY
// ============================================================================

class _DisplayDensitySelector extends StatelessWidget {
  const _DisplayDensitySelector({
    required this.glass,
    required this.density,
    required this.onChanged,
  });

  final GlassLayoutContext glass;
  final GlassDensity density;
  final ValueChanged<GlassDensity> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Densité',
          style: TextStyle(
            color: Colors.white,
            fontSize: glass.fontSize(14.0),
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: glass.spacing(4.0)),
        Text(
          'Contrôle l’espacement, la hauteur des contrôles, '
          'les rayons et les tailles de texte.',
          style: TextStyle(
            color: Colors.white54,
            fontSize: glass.fontSize(11.0),
            height: 1.35,
          ),
        ),
        SizedBox(height: glass.spacing(10.0)),
        GlassDensitySegmentedControl(
          value: density,
          onChanged: onChanged,
        ),
      ],
    );
  }
}