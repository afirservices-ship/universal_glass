
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/provider/glass_theme_provider.dart';
import 'package:universal_glass/provider/glass_theme_state.dart';
import 'package:universal_glass/theme/glass_color_palette.dart';

/// ============================================================================
/// GLASS ACTION ICON
/// ============================================================================
///
/// Bulle d'action réutilisable par les composants Glass.
///
/// Responsabilités :
///
/// - afficher une icône ou un Widget enfant dans une bubble circulaire ;
/// - gérer l'état actif / hover ;
/// - gérer le glow ;
/// - appliquer la palette Glass active ;
/// - permettre la personnalisation indépendante du fond, de la bordure,
///   de l'icône et du glow ;
/// - gérer l'interaction souris / tactile.
///
/// DIMENSIONNEMENT
///
/// `size` représente toujours la taille de la BUBBLE.
///
///   bubble = size
///   icon   = bubble × 0.66
///
/// MODE INPUT
///
/// Lorsque [isInputFieldStyle] est actif :
///
/// - seul [isActive] déclenche le glow ;
/// - le hover ne modifie pas l'état visuel ;
/// - aucun déplacement vertical n'est appliqué ;
/// - l'icône utilise le même ratio que les Input.
///
/// MODE ACTION
///
/// Pour une action classique :
///
/// - hover OU active déclenche l'état visuel ;
/// - un léger déplacement vertical peut être appliqué.
///
/// PRIORITÉ DES COULEURS
///
/// Les couleurs personnalisées sont prioritaires sur les couleurs calculées
/// depuis la palette Glass.
///
/// - [color]                 : couleur de l'icône ;
/// - [bubbleBackgroundColor] : couleur du fond ;
/// - [bubbleBorderColor]     : couleur de la bordure ;
/// - [glowColor]             : couleur du glow.
///
/// Une propriété non renseignée conserve le comportement automatique.
///
class GlassActionIcon extends ConsumerWidget {
  // ==========================================================================
  // PROPRIÉTÉS
  // ==========================================================================

  final Widget? child;
  final IconData? icon;

  final bool isHovered;
  final bool isActive;
  final bool enabled;

  final VoidCallback? onTap;

  final GlassColorPalette? palette;

  final bool useAquaStyle;

  /// Taille réelle de la bubble.
  final double size;

  /// Utilise la couleur d'accent de la palette pour l'icône.
  final bool useTintedIcon;

  /// Active le comportement spécifique aux Input.
  final bool isInputFieldStyle;

  /// Couleur de l'icône.
  final Color? color;

  /// Couleur personnalisée du fond de la bubble.
  ///
  /// Lorsqu'elle est renseignée, elle remplace le fond calculé depuis
  /// la palette Glass.
  final Color? bubbleBackgroundColor;

  /// Couleur personnalisée de la bordure.
  ///
  /// Lorsqu'elle est renseignée, elle remplace la couleur de bordure
  /// calculée depuis la palette Glass.
  final Color? bubbleBorderColor;

  /// Épaisseur personnalisée de la bordure.
  final double? bubbleBorderWidth;

  /// Couleur du glow.
  final Color? glowColor;

  // ==========================================================================
  // CONSTRUCTEUR
  // ==========================================================================

  const GlassActionIcon({
    super.key,
    this.child,
    this.icon,
    this.isHovered = false,
    this.isActive = false,
    this.enabled = true,
    this.onTap,
    this.palette,
    this.useAquaStyle = true,
    this.size = 44.0,
    this.useTintedIcon = true,
    this.isInputFieldStyle = false,
    this.color,
    this.bubbleBackgroundColor,
    this.bubbleBorderColor,
    this.bubbleBorderWidth,
    this.glowColor,
  });

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GlassThemeState theme = ref.watch(glassThemeProvider);

    final bool useAqua = theme.useAquaStyle;

    // -------------------------------------------------------------------------
    // PALETTE
    // -------------------------------------------------------------------------

    final GlassColorPalette effectivePalette =
        palette ??
        (useAqua
            ? GlassColorPalette.aquaPreset()
            : GlassColorPalette.classicPreset());

    final Color primary = effectivePalette.primaryForStyle(useAqua);
    final Color light = effectivePalette.lightForStyle(useAqua);
    final Color dark = effectivePalette.darkForStyle(useAqua);

    // -------------------------------------------------------------------------
    // ÉTAT VISUEL
    // -------------------------------------------------------------------------

    final bool shouldGlow = isInputFieldStyle
        ? isActive
        : (isHovered || isActive);

    // -------------------------------------------------------------------------
    // FOND DE LA BUBBLE
    // -------------------------------------------------------------------------

    final double surfaceAlpha = shouldGlow ? 0.34 : 0.20;

    final Color effectiveBubbleBackground =
        bubbleBackgroundColor ??
        primary.withValues(alpha: surfaceAlpha);

    final Color gradientHighlight =
        bubbleBackgroundColor == null
            ? effectivePalette.white.withValues(alpha: surfaceAlpha)
            : Color.lerp(
                bubbleBackgroundColor!,
                effectivePalette.white,
                0.16,
              )!;

    final List<Color> backgroundColors = <Color>[
      gradientHighlight,
      effectiveBubbleBackground.withValues(
        alpha: bubbleBackgroundColor?.a ?? surfaceAlpha * 0.65,
      ),
    ];

    // -------------------------------------------------------------------------
    // BORDURE
    // -------------------------------------------------------------------------

    final Color effectiveBorderColor =
        bubbleBorderColor ??
        (shouldGlow
            ? light.withValues(alpha: 0.50)
            : primary.withValues(alpha: 0.20));

    final double effectiveBorderWidth =
        (bubbleBorderWidth ?? (shouldGlow ? 0.95 : 0.72))
            .clamp(0.0, 10.0);

    // -------------------------------------------------------------------------
    // GLOW
    // -------------------------------------------------------------------------

    final Color effectiveGlowColor = glowColor ?? primary;

    final bool hasEffectiveGlow =
        shouldGlow && enabled && effectiveGlowColor.a > 0.0;

    // -------------------------------------------------------------------------
    // OMBRES
    // -------------------------------------------------------------------------

    final List<BoxShadow> shadows;

    if (hasEffectiveGlow) {
      shadows = <BoxShadow>[
        BoxShadow(
          color: effectiveGlowColor.withValues(
            alpha: isInputFieldStyle ? 0.40 : (useAqua ? 0.30 : 0.36),
          ),
          blurRadius: isInputFieldStyle ? 22.0 : 20.0,
          spreadRadius: isInputFieldStyle ? 1.0 : 0.0,
          offset: Offset.zero,
        ),
        BoxShadow(
          color: effectiveGlowColor.withValues(
            alpha: isInputFieldStyle ? 0.18 : (useAqua ? 0.12 : 0.16),
          ),
          blurRadius: isInputFieldStyle ? 10.0 : 8.0,
          spreadRadius: isInputFieldStyle ? 2.0 : 1.0,
          offset: Offset.zero,
        ),
        BoxShadow(
          color: dark.withValues(alpha: 0.15),
          blurRadius: 14.0,
          spreadRadius: 0.0,
          offset: const Offset(0.0, 5.0),
        ),
      ];
    } else {
      shadows = <BoxShadow>[
        BoxShadow(
          color: effectivePalette.black.withValues(alpha: 0.14),
          blurRadius: 12.0,
          spreadRadius: 0.0,
          offset: const Offset(0.0, 5.0),
        ),
      ];
    }

    // -------------------------------------------------------------------------
    // COULEUR DE L'ICÔNE
    // -------------------------------------------------------------------------

    final Color effectiveIconColor;

    if (!enabled) {
      effectiveIconColor =
          effectivePalette.textPrimary.withValues(alpha: 0.40);
    } else if (color != null) {
      effectiveIconColor = color!;
    } else if (useTintedIcon) {
      effectiveIconColor = shouldGlow ? light : primary;
    } else {
      effectiveIconColor = effectivePalette.textPrimary;
    }

    // -------------------------------------------------------------------------
    // DIMENSIONS
    // -------------------------------------------------------------------------

    final double effectiveSize = size.clamp(1.0, 200.0);
    final double effectiveIconSize = effectiveSize * 0.66;

    // -------------------------------------------------------------------------
    // MOUVEMENT
    // -------------------------------------------------------------------------

    final double verticalOffset =
        shouldGlow && !isInputFieldStyle ? -2.0 : 0.0;

    // -------------------------------------------------------------------------
    // INTERACTION
    // -------------------------------------------------------------------------

    final bool canTap = enabled && onTap != null;

    // -------------------------------------------------------------------------
    // RENDU
    // -------------------------------------------------------------------------

    return MouseRegion(
      cursor: canTap ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: canTap ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          width: effectiveSize,
          height: effectiveSize,
          transform: Matrix4.translationValues(
            0.0,
            verticalOffset,
            0.0,
          ),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: backgroundColors,
            ),
            border: Border.all(
              color: effectiveBorderColor,
              width: effectiveBorderWidth,
            ),
            boxShadow: shadows,
          ),
          child: Center(
            child: child ??
                Icon(
                  icon,
                  size: effectiveIconSize,
                  color: effectiveIconColor,
                  weight: isInputFieldStyle ? 150.0 : null,
                ),
          ),
        ),
      ),
    );
  }
}

