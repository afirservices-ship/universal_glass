
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/provider/glass_theme_provider.dart';

import 'glass_menu_config.dart';

/// ============================================================================
/// RESOLVED GLASS MENU STYLE
/// ============================================================================
///
/// Valeurs visuelles résolues à partir de [GlassMenuConfig] et du thème Glass.
///
/// Les renderers popup et sidebar utilisent cette classe pour obtenir une
/// configuration cohérente sans résoudre eux-mêmes les couleurs, dimensions
/// et effets.
@immutable
class ResolvedGlassMenuStyle {
  const ResolvedGlassMenuStyle({
    required this.backgroundColor,
    required this.foregroundColor,
    required this.borderColor,
    required this.borderWidth,
    required this.borderRadius,
    required this.elevation,
    required this.padding,
    required this.itemPadding,
    required this.minWidth,
    required this.maxWidth,
    required this.width,
    required this.maxHeight,
    required this.gradient,
    required this.backgroundOpacity,
    required this.disableShadow,
    required this.disableBackdropEffects,
    required this.itemSpacing,
    required this.showDividers,
    required this.glassStyle,
  });

  /// Couleur de fond résolue.
  final Color backgroundColor;

  /// Couleur principale du contenu.
  final Color foregroundColor;

  /// Couleur de la bordure.
  final Color borderColor;

  /// Épaisseur de la bordure.
  final double borderWidth;

  /// Rayon des coins.
  final double borderRadius;

  /// Élévation du conteneur.
  final double elevation;

  /// Espacement intérieur du conteneur.
  final EdgeInsetsGeometry padding;

  /// Espacement intérieur des actions.
  final EdgeInsetsGeometry itemPadding;

  /// Largeur minimale effective.
  final double minWidth;

  /// Largeur maximale effective.
  final double maxWidth;

  /// Largeur explicite éventuelle.
  ///
  /// Le renderer reste responsable de l'application des contraintes.
  final double? width;

  /// Hauteur maximale éventuelle.
  final double? maxHeight;

  /// Dégradé personnalisé.
  final Gradient? gradient;

  /// Opacité du fond, comprise entre 0 et 1.
  final double backgroundOpacity;

  /// Indique si l'ombre doit être désactivée.
  final bool disableShadow;

  /// Indique si les effets d'arrière-plan Glass doivent être désactivés.
  final bool disableBackdropEffects;

  /// Espacement entre les actions.
  final double itemSpacing;

  /// Indique si des séparateurs doivent être affichés.
  final bool showDividers;

  /// Style Glass explicite.
  final GlassStyle? glassStyle;
}

/// ============================================================================
/// GLASS MENU RESOLVER
/// ============================================================================
///
/// Résout les paramètres visuels du menu à partir de sa configuration et du
/// thème Glass.
///
/// Priorités :
/// 1. valeurs explicites de [GlassMenuConfig] ;
/// 2. palette Glass active ;
/// 3. valeurs de secours du thème Material.
///
/// Les couleurs personnalisées restent prioritaires afin de préserver les
/// menus utilisant notamment un fond sombre ou un dégradé.
class GlassMenuResolver {
  const GlassMenuResolver._();

  /// Résout les valeurs utilisées par les renderers.
  ///
  /// Attention : cette méthode effectue une lecture ponctuelle du provider.
  /// Elle ne s'abonne pas aux changements du thème Glass.
  static ResolvedGlassMenuStyle resolve(
    BuildContext context, [
    GlassMenuConfig config = const GlassMenuConfig(),
  ]) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    // -----------------------------------------------------------------------
    // PALETTE GLASS
    // -----------------------------------------------------------------------

    final container = ProviderScope.containerOf(
      context,
      listen: false,
    );

    final glassTheme = container.read(glassThemeProvider);
    final palette = glassTheme.palette;

    // -----------------------------------------------------------------------
    // DIMENSIONS
    // -----------------------------------------------------------------------

    double nonNegative(double value) {
      if (!value.isFinite || value < 0) {
        return 0;
      }

      return value;
    }

    final double minWidth = nonNegative(config.minWidth);
    final double configuredMaxWidth = nonNegative(config.maxWidth);

    final double maxWidth = configuredMaxWidth < minWidth
        ? minWidth
        : configuredMaxWidth;

    final double? width = config.width == null
        ? null
        : nonNegative(config.width!);

    final double? maxHeight = config.maxHeight == null
        ? null
        : nonNegative(config.maxHeight!);

    final double borderWidth = nonNegative(config.borderWidth);
    final double borderRadius = nonNegative(config.borderRadius);
    final double elevation = nonNegative(config.elevation);
    final double itemSpacing = nonNegative(config.itemSpacing);

    final double backgroundOpacity = config.backgroundOpacity.isFinite
        ? config.backgroundOpacity.clamp(0.0, 1.0).toDouble()
        : 1.0;

    // -----------------------------------------------------------------------
    // COULEURS
    // -----------------------------------------------------------------------

    final Color backgroundColor =
        config.backgroundColor ?? palette.surface;

    final Color foregroundColor =
        config.foregroundColor ?? palette.textPrimary;

    final Color borderColor =
        config.borderColor ?? scheme.outlineVariant;

    // -----------------------------------------------------------------------
    // RÉSULTAT
    // -----------------------------------------------------------------------

    return ResolvedGlassMenuStyle(
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      borderColor: borderColor,
      borderWidth: borderWidth,
      borderRadius: borderRadius,
      elevation: elevation,
      padding: config.padding,
      itemPadding: config.itemPadding,
      minWidth: minWidth,
      maxWidth: maxWidth,
      width: width,
      maxHeight: maxHeight,
      gradient: config.gradient,
      backgroundOpacity: backgroundOpacity,
      disableShadow: config.disableShadow,
      disableBackdropEffects: config.disableBackdropEffects,
      itemSpacing: itemSpacing,
      showDividers: config.showDividers,
      glassStyle: config.glassStyle,
    );
  }
}

