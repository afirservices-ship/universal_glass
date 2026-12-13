import 'package:flutter/material.dart';

import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';

/// ============================================================================
/// GLASS LUMINOUS SEPARATOR
/// ============================================================================
///
/// Séparateur lumineux réutilisable et à très haute performance pour Universal Glass.
///
/// Intègre :
/// - Un [IgnorePointer] pour optimiser l'arbre des interactions tactiles (HitTesting).
/// - Un [RepaintBoundary] pour isoler et mettre en cache le calque de rendu.
/// - Des calculs géométriques stricts évitant le hachage visuel sous Impeller.
///
/// ============================================================================

class GlassLuminousSeparator extends StatelessWidget {
  // ==========================================================================
  // APPARENCE
  // ==========================================================================

  /// Couleur principale du séparateur.
  final Color? color;

  /// Opacité maximale de la ligne lumineuse centrale.
  final double opacity;

  /// Épaisseur physique de la ligne (Hauteur de la ligne de dégradé).
  final double height;

  /// Intensité du halo lumineux (BoxShadow).
  final double glowOpacity;

  /// Rayon du halo lumineux (effet de flou).
  final double glowBlur;

  /// Étendue du halo.
  final double glowSpread;

  /// Permet de désactiver complètement le halo.
  final bool enableGlow;

  /// Permet de désactiver le dégradé latéral.
  final bool enableGradient;

  /// Largeur de la zone centrale lumineuse [0.15 - 0.85].
  final double centerStop;

  /// Marge horizontale du séparateur.
  final double horizontalPadding;

  // ==========================================================================
  // CONSTRUCTEUR
  // ==========================================================================

  const GlassLuminousSeparator({
    super.key,
    this.color,
    this.opacity = 0.72,
    this.height =
        1.0, // <-- L'utilisateur peut passer une valeur personnalisée (ex: 2.0, 3.0)
    this.glowOpacity = 0.28,
    this.glowBlur = 8.0,
    this.glowSpread = 0.0,
    this.enableGlow = true,
    this.enableGradient = true,
    this.centerStop = 0.50,
    this.horizontalPadding = 0.0,
  });

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final GlassLayoutContext? layout = GlassLayoutScope.maybeOf(context);

    final Color separatorColor =
        color ??
        layout?.palette.primaryForStyle(layout.theme.useAquaStyle) ??
        Theme.of(context).colorScheme.primary;

    final double safeOpacity = opacity.clamp(0.0, 1.0);
    final double safeGlowOpacity = glowOpacity.clamp(0.0, 1.0);
    final double safeCenterStop = centerStop.clamp(0.15, 0.85);

    // Marge de sécurité pour empêcher le clipping de l'ombre sur les bords verticaux
    // On additionne l'épaisseur physique (`height`) au flou pour avoir la boîte de rendu exacte.
    final double verticalGlowPadding = enableGlow
        ? (glowBlur + glowSpread)
        : 0.0;
    final double totalBoxHeight = height + verticalGlowPadding;

    return IgnorePointer(
      ignoring: true,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        child: SizedBox(
          height: totalBoxHeight, // La boîte parente s'adapte dynamiquement
          child: Center(
            child: SizedBox(
              height: height, // La ligne prend l'épaisseur physique configurée
              width: double.infinity,
              child: RepaintBoundary(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: enableGradient
                        ? _buildGradient(
                            separatorColor,
                            safeOpacity,
                            safeCenterStop,
                          )
                        : null,
                    color: enableGradient
                        ? null
                        : separatorColor.withValues(alpha: safeOpacity),
                    boxShadow: enableGlow
                        ? [
                            BoxShadow(
                              color: separatorColor.withValues(
                                alpha: safeGlowOpacity,
                              ),
                              blurRadius: glowBlur,
                              spreadRadius: glowSpread,
                              blurStyle: BlurStyle.normal,
                            ),
                          ]
                        : null,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // GRADIENT GENERATOR
  // ==========================================================================

  Gradient _buildGradient(Color color, double opacity, double centerStop) {
    final double sideStop = (centerStop * 0.36).clamp(0.01, 0.20);
    final double centerStart = (centerStop - 0.15).clamp(sideStop + 0.01, 0.49);
    final double centerEnd = (centerStop + 0.15).clamp(
      0.51,
      1.0 - sideStop - 0.01,
    );
    final double rightSideStop = 1.0 - sideStop;

    return LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: <Color>[
        Colors.transparent,
        color.withValues(alpha: opacity * 0.18),
        color.withValues(alpha: opacity * 0.62),
        color.withValues(alpha: opacity),
        color.withValues(alpha: opacity * 0.62),
        color.withValues(alpha: opacity * 0.18),
        Colors.transparent,
      ],
      stops: <double>[
        0.0,
        sideStop,
        centerStart,
        centerStop,
        centerEnd,
        rightSideStop,
        1.0,
      ],
    );
  }
}
