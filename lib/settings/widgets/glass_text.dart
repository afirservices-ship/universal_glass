import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';

/// ============================================================================
/// GLASS TEXT
/// ============================================================================
///
/// Texte utilisant automatiquement la palette Glass active.
///
/// Comportement :
/// - avec un GlassLayoutScope, utilise la palette Glass et ses paramètres ;
/// - récupère automatiquement le GlassStyle actif ;
/// - permet de remplacer localement le GlassStyle ;
/// - sans GlassLayoutScope, utilise les couleurs du thème Flutter ;
/// - permet de personnaliser la couleur, la transparence et la typographie.
///
/// Le widget ne dépend pas de la persistance des paramètres d'apparence.
///
class GlassText extends ConsumerWidget {
  // ==========================================================================
  // PROPRIÉTÉS
  // ==========================================================================

  final String data;

  final double? fontSize;
  final FontWeight? fontWeight;
  final double? letterSpacing;

  /// Hauteur de ligne.
  final double? height;

  /// Couleur personnalisée prioritaire sur la palette Glass.
  final Color? color;

  /// Transparence appliquée à la couleur du texte.
  ///
  /// Valeur comprise entre 0.0 et 1.0.
  final double alpha;

  /// Style Glass local.
  ///
  /// Si null, le widget récupère automatiquement le style actif
  /// depuis GlassLayoutScope.
  final GlassStyle? glassStyle;

  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  // ==========================================================================
  // CONSTRUCTEUR
  // ==========================================================================

  const GlassText(
    this.data, {
    super.key,
    this.fontSize,
    this.fontWeight,
    this.letterSpacing,
    this.height,
    this.color,
    this.alpha = 1.0,
    this.glassStyle,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Le contexte Glass est facultatif.
    final GlassLayoutContext? glass = GlassLayoutScope.maybeOf(context);

    

    // La palette Glass reste la source principale des couleurs.
    final Color baseColor =
        color ??
        glass?.palette.textPrimary ??
        Theme.of(context).textTheme.bodyMedium?.color ??
        Theme.of(context).colorScheme.onSurface;

    final double effectiveAlpha = alpha.clamp(0.0, 1.0).toDouble();

    final Color finalColor = baseColor.withValues(
      alpha: baseColor.a * effectiveAlpha,
    );

    return Text(
      data,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      style: TextStyle(
        color: finalColor,
        fontSize: fontSize,
        fontWeight: fontWeight,
        letterSpacing: letterSpacing,
        height: height ?? 1.3,
      ),
    );
  }
}

// ============================================================================
// GLASS SUB TEXT
// ============================================================================

/// Variante secondaire de [GlassText].
///
/// Par défaut :
/// - alpha = 0.6 ;
/// - hérite automatiquement du GlassStyle actif.
///
/// Fonctionne également sans GlassLayoutScope.
class GlassSubText extends GlassText {
  const GlassSubText(
    super.data, {
    super.key,
    super.fontSize,
    super.fontWeight,
    super.letterSpacing,
    super.height,
    super.color,
    super.alpha = 0.6,
    super.glassStyle,
    super.textAlign,
    super.maxLines,
    super.overflow,
  });
}

// ============================================================================
// GLASS SECTION HEADER
// ============================================================================

/// En-tête de section Glass.
///
/// Affiche :
/// - une icône optionnelle avec un relief décoratif ;
/// - un titre ;
/// - un sous-titre optionnel.
///
/// La couleur d'accent provient du contexte Glass lorsqu'il est disponible.
/// Sinon, la couleur principale du thème Flutter est utilisée.
///
/// Le GlassStyle est automatiquement hérité par les textes.
///
class GlassSectionHeader extends ConsumerWidget {
  // ==========================================================================
  // PROPRIÉTÉS
  // ==========================================================================

  final String title;
  final String? subtitle;
  final IconData? icon;

  /// Remplacement local du style Glass.
  ///
  /// Si null, utilise le style actif du contexte.
  final GlassStyle? glassStyle;

  // ==========================================================================
  // TRANSFORMATION DÉCORATIVE
  // ==========================================================================

  /// Relief convexe appliqué uniquement à la bulle de l'icône.
  ///
  /// Le texte et la disposition générale ne sont pas transformés.
  static const GlassControlTransform _iconTransform =
      GlassControlTransform.convex(
    depth: 3,
    bevel: 2,
  );

  // ==========================================================================
  // CONSTRUCTEUR
  // ==========================================================================

  const GlassSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.glassStyle,
  });

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GlassLayoutContext? glass = GlassLayoutScope.maybeOf(context);

    final Color accent =
        glass?.focusColor ?? Theme.of(context).colorScheme.primary;

    final bool isSmallMobile = glass?.isSmallMobile ?? false;

    // Le style local est prioritaire sur le style hérité.
    final GlassStyle? effectiveGlassStyle =
        glassStyle ?? glass?.effectiveGlassStyle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ====================================================================
        // TITRE
        // ====================================================================

        Row(
          children: [
            if (icon != null) ...[
              _buildIcon(accent),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: GlassText(
                title,
                fontSize: isSmallMobile ? 16 : 18,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
                height: 1.2,
                glassStyle: effectiveGlassStyle,
              ),
            ),
          ],
        ),

        // ====================================================================
        // SOUS-TITRE
        // ====================================================================

        if (subtitle != null) ...[
          const SizedBox(height: 4),
          GlassSubText(
            subtitle!,
            fontSize: isSmallMobile ? 11 : 13,
            height: 1.25,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            glassStyle: effectiveGlassStyle,
          ),
        ],
      ],
    );
  }

  // ==========================================================================
  // ICÔNE AVEC RELIEF
  // ==========================================================================

  Widget _buildIcon(Color accent) {
    const double size = 36;

    final Color background = accent.withValues(alpha: 0.12);

    final BoxDecoration baseDecoration = BoxDecoration(
      color: background,
      shape: BoxShape.circle,
    );

    final BoxDecoration decoration = _iconTransform.decorate(
      baseDecoration,
      accent,
      background,
    );

    return Container(
      width: size,
      height: size,
      decoration: decoration,
      alignment: Alignment.center,
      child: Icon(
        icon,
        color: accent,
        size: 20,
      ),
    );
  }
}