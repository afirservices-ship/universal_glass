import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';
import '../appearance_mode_config.dart';

class AppearanceLivePreview extends StatelessWidget {
  final AppThemeMode mode;
  final GlassColorPalette palette;
  final List<Color> aquaColors;
  final List<Color> classicColors;

  const AppearanceLivePreview({
    super.key,
    required this.mode,
    required this.palette,
    required this.aquaColors,
    required this.classicColors,
  });

  AppearanceModeConfig get config => AppearanceModeConfig.fromMode(mode);
  GlassStyle get glassStyle => config.glassStyle;

  List<Color> get bg {
    switch (mode) {
      case AppThemeMode.light:
        return aquaColors.isNotEmpty ? aquaColors : config.defaultBackground;
      case AppThemeMode.dark:
        return classicColors.isNotEmpty
            ? classicColors
            : config.defaultBackground;
      case AppThemeMode.system:
        return config.defaultBackground;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Fond du preview = ton gradient aqua / sombre
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: bg,
          ),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _card(
              icon: Icons.arrow_back_rounded,
              label: 'Titre AppBar',
              isAppBar: true,
            ),
            const SizedBox(height: 12),
            _card(
              icon: Icons.search_rounded,
              label: 'Rechercher...',
              isSecondary: true,
            ),
            const SizedBox(height: 12),
            _card(icon: config.icon, label: 'Carte Glass — ${config.label}'),
          ],
        ),
      ),
    );
  }

  Widget _card({
    required IconData icon,
    required String label,
    bool isSecondary = false,
    bool isAppBar = false,
  }) {
    final bool isClassic =
        mode == AppThemeMode.dark || config.glassStyle == GlassStyle.opaqueMat;

    // Vraie AppBar = role appBar + opaqueMat en classic, gradient en aqua
    if (isAppBar) {
      return GlassSurfaceContainer(
        style: isClassic ? GlassStyle.opaqueMat : glassStyle,
        role: GlassSurfaceRole.appBar,
        customGradient: isClassic ? null : bg,
        borderRadius: BorderRadius.circular(14),
        backgroundOpacity: isClassic ? 0.92 : 0.88,
        disableBackdropEffects: false, // on garde le blur comme la vraie appBar
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: palette.textPrimary, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: palette.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Les 2 autres cartes = style normal, net
    return GlassSurfaceContainer(
      style: glassStyle,
      role: GlassSurfaceRole.card,
      customGradient: glassStyle.toString().contains('aqua') ? bg : null,
      borderRadius: BorderRadius.circular(14),
      backgroundOpacity: isClassic ? 0.55 : 0.88,
      disableBackdropEffects: true,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        children: [
          Icon(
            icon,
            color: isSecondary ? palette.textSecondary : palette.textPrimary,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: isSecondary
                    ? palette.textSecondary
                    : palette.textPrimary,
                fontSize: 13,
                fontWeight: isSecondary ? FontWeight.w400 : FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
