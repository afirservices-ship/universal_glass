
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/glass.dart';
import 'package:universal_glass_example/home/widgets/glass_style_gallery/glass_style_grid_item.dart';
import 'package:universal_glass_example/home/widgets/glass_style_gallery/glass_style_live_preview.dart';

import 'glass_style_gallery_helpers.dart';
import 'glass_style_settings_panel.dart';

class GlassStyleGallery extends ConsumerWidget {
  const GlassStyleGallery({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GlassThemeState theme = ref.watch(glassThemeProvider);

    final GlassColorProvider colorProvider = ref.watch(glassColorProvider);

    final GlassColorPalette palette = colorProvider.palette;

    final GlassThemeNotifier notifier = ref.read(glassThemeProvider.notifier);

    return GlassScaffold(
      // ------------------------------------------------------------------
      // Important :
      // Le GlassScaffold ne gère pas le scroll de cette page.
      //
      // Cela permet à la Gallery de gérer elle-même :
      //   - le preview fixe ;
      //   - la zone centrale scrollable ;
      //   - le bouton reset fixe.
      //
      // GlassScaffold lui-même reste inchangé.
      // ------------------------------------------------------------------
      enableScroll: false,

      includeAppBarSpacing: false,

      title: 'Glass Style Gallery',
      subtitle: 'GLASS STYLE SYSTEM',
      showLogo: true,
      showBackButton: true,
      hideNavigation: true,
      blur: theme.effectiveBlur,
      noise: theme.effectiveNoise,
      maxWidth: 1400.0,
      child: Builder(
        builder: (BuildContext context) {
          final GlassLayoutContext glass = GlassLayoutScope.of(context);

          // ==============================================================
          // COULEURS
          // ==============================================================

          final Color textColor = palette.textPrimary;

          final Color accentColor = palette.aqua;

          // ==============================================================
          // RESPONSIVE
          // ==============================================================

          final bool isMobile = glass.isSmallMobile || glass.isMobile;

          final int columns;

          if (glass.isDesktop || glass.isLargeDesktop) {
            columns = 3;
          } else if (glass.isTablet) {
            columns = 2;
          } else {
            columns = 1;
          }

          // ==============================================================
          // PAGE
          // ==============================================================
          //
          // Structure :
          //
          //   Column
          //   ├── Live Preview       FIXE
          //   ├── Divider             FIXE
          //   ├── Expanded
          //   │   └── ScrollView      SCROLLABLE
          //   │       ├── Titre
          //   │       ├── Grid
          //   │       └── Settings
          //   └── Reset               FIXE
          //
          // ==============================================================
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ============================================================
              // LIVE PREVIEW — FIXE
              // ============================================================

              _buildLivePreview(
                glass: glass,
                theme: theme,
                isMobile: isMobile,
              ),

              SizedBox(height: glass.spacing(16.0)),

              // ============================================================
              // DIVIDER — FIXE
              // ============================================================

              Divider(
                color: palette.border.withValues(alpha: 0.20),
                height: glass.size(1.0),
                thickness: glass.size(1.0),
              ),

              // ============================================================
              // ZONE CENTRALE SCROLLABLE
              // ============================================================

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: glass.dynamicPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: glass.spacing(16.0)),

                      // ==================================================
                      // TITRE
                      // ==================================================

                      Text(
                        'Styles disponibles',
                        style: TextStyle(
                          fontSize: glass.fontSize(18.0),
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary,
                        ),
                      ),

                      SizedBox(height: glass.spacing(6.0)),

                      Text(
                        'Sélectionnez un style pour modifier '
                        'le rendu Glass en temps réel.',
                        style: TextStyle(
                          fontSize: glass.fontSize(13.0),
                          color: palette.textSecondary,
                        ),
                      ),

                      SizedBox(height: glass.spacing(16.0)),

                      // ==================================================
                      // STYLE GRID
                      // ==================================================

                      _buildPresetGrid(
                        glass: glass,
                        theme: theme,
                        palette: palette,
                        notifier: notifier,
                        columns: columns,
                      ),

                      SizedBox(height: glass.spacing(28.0)),

                      // ==================================================
                      // SETTINGS PANEL
                      // ==================================================

                      GlassStyleSettingsPanel(
                        theme: theme,
                        notifier: notifier,
                        textColor: textColor,
                        accentColor: accentColor,
                        isMobile: isMobile,
                      ),

                      SizedBox(height: glass.spacing(28.0)),
                    ],
                  ),
                ),
              ),

              // ============================================================
              // ACTION RESET — FIXE
              // ============================================================

              Padding(
                padding: EdgeInsets.only(
                  top: glass.spacing(8.0),
                  bottom: glass.spacing(8.0),
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: UniversalGlassButton(
                    buttonId: 'glass_style_gallery_reset',
                    height: glass.controlHeight(44.0),
                    effects: glass.effects,
                    shape: GlassShapeType.pill,
                    style: GlassStyle.transparentAqua,
                    label: 'Réinitialiser',
                    icon: Icons.restart_alt_rounded,
                    iconSize: glass.size(20.0),
                    futureOnTap: () async {
                      await notifier.reset();
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ==========================================================================
// LIVE PREVIEW
// ==========================================================================

Widget _buildLivePreview({
  required GlassLayoutContext glass,
  required GlassThemeState theme,
  required bool isMobile,
}) {
  final GlassStyle style = theme.glassStyle;

  final String description =
      'Blur: ${theme.effectiveBlur.toInt()}'
      '  •  Opacité: '
      '${theme.surfaceOpacity.toStringAsFixed(2)}'
      '  •  '
      '${theme.enableBlur ? "Blur actif" : "Blur désactivé"}';

  final IconData icon = theme.breakerOn
      ? Icons.power_off_rounded
      : GlassStyleGalleryHelpers.getStyleIcon(style);

  return Padding(
    padding: EdgeInsets.only(
      left: isMobile ? glass.spacing(4.0) : glass.spacing(8.0),
      right: isMobile ? glass.spacing(4.0) : glass.spacing(8.0),
    ),
    child: GlassStyleLivePreview(
      theme: theme,
      isMobile: isMobile,
      title: GlassStyleGalleryHelpers.getStyleNameFormatted(style),
      description: description,
      icon: icon,
    ),
  );
}
// ==========================================================================
// STYLE GRID
// ==========================================================================

Widget _buildPresetGrid({
  required GlassLayoutContext glass,
  required GlassThemeState theme,
  required GlassColorPalette palette,
  required GlassThemeNotifier notifier,
  required int columns,
}) {
  final double itemHeight = glass.size(184.0);

  final double spacing = glass.spacing(16.0);

  return GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: GlassStyle.values.length,
    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: columns,
      crossAxisSpacing: spacing,
      mainAxisSpacing: spacing,
      mainAxisExtent: itemHeight,
    ),
    itemBuilder: (BuildContext context, int index) {
      final GlassStyle style = GlassStyle.values[index];

      final bool isActive = theme.glassStyle == style;

      final Color accentColor = _getStyleAccentColor(
        style: style,
        palette: palette,
      );

      return GlassStyleGridItem(
        style: style,
        isActive: isActive,
        enableHover: theme.enableHover,
        title: GlassStyleGalleryHelpers.getStyleNameFormatted(style),
        description: GlassStyleGalleryHelpers.getStyleDescription(style),
        icon: GlassStyleGalleryHelpers.getStyleIcon(style),
        index: index,
        accentColor: accentColor,
        textPrimary: palette.textPrimary,
        textSecondary: palette.textSecondary,
        textTertiary: palette.textTertiary,
        border: palette.border,
        onTap: () {
          if (isActive) {
            return;
          }

          notifier.setGlassStyle(style);
        },
      );
    },
  );
}

// ==========================================================================
// STYLE → PALETTE
// ==========================================================================

Color _getStyleAccentColor({
  required GlassStyle style,
  required GlassColorPalette palette,
}) {
  switch (style) {
    case GlassStyle.transparentAqua:
    case GlassStyle.solidAqua:
    case GlassStyle.gradientOpaque:
    case GlassStyle.customGradient:
      return palette.aqua;

    case GlassStyle.transparentRed:
      return palette.error;

    case GlassStyle.transparentGreen:
      return palette.success;

    case GlassStyle.classicSb:
    case GlassStyle.solidClassic:
    case GlassStyle.opaqueMat:
    case GlassStyle.opaqueHeavy:
    case GlassStyle.custom:
      return palette.classic;
  }
}

