import 'package:flutter/material.dart';

import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/utils/glass_luminous_separator.dart';

/// ============================================================================
/// GLASS SECTION
/// ============================================================================
///
/// Section visuelle générique pour les interfaces Glass.
///
/// Utilisable au sein de formulaires, boîtes de dialogue (modals), panneaux
/// latéraux (panels) ou cartes (cards), une section peut afficher :
///
/// - un titre ;
/// - une description ;
/// - une icône ;
/// - une action à droite (trailing) ;
/// - un séparateur visuel unique (optionnel) ;
/// - plusieurs champs ou widgets enfants.
///
/// --------------------------------------------------------------------------
/// RESPONSABILITÉS
/// --------------------------------------------------------------------------
///
/// [GlassSection] est uniquement responsable de la structure visuelle
/// interne d'une section.
///
/// Les dimensions visuelles et les couleurs sont récupérées depuis
/// [GlassLayoutContext].
///
/// ============================================================================

class GlassSection extends StatelessWidget {
  // ==========================================================================
  // PROPRIÉTÉS
  // ==========================================================================

  /// Titre principal de la section.
  final String? title;

  /// Description secondaire affichée sous le titre.
  final String? subtitle;

  /// Icône affichée à gauche du titre.
  final IconData? icon;

  /// Widget optionnel affiché à l'extrême droite du header (ex: un bouton d'action).
  final Widget? trailing;

  /// Indique si le séparateur lumineux doit être affiché sous le header.
  final bool showSeparator;

  /// Épaisseur physique de la ligne du séparateur lumineux.
  final double separatorHeight;

  /// Alignement horizontal des widgets enfants dans la section.
  ///
  /// Par défaut [CrossAxisAlignment.start] pour éviter de déformer les petits
  /// composants (comme les Switchs), mais peut être configuré sur [.stretch].
  final CrossAxisAlignment crossAxisAlignment;

  /// Widgets composant le contenu de la section.
  final List<Widget> children;

  /// Espacement vertical entre les éléments de la section.
  final double spacing;

  /// Espacement externe autour de la section.
  final EdgeInsetsGeometry padding;

  // ==========================================================================
  // CONSTRUCTEUR
  // ==========================================================================

  const GlassSection({
    super.key,
    this.title,
    this.subtitle,
    this.icon,
    this.trailing,
    this.showSeparator = true,
    this.separatorHeight = 1.0,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    required this.children,
    this.spacing = 14,
    this.padding = EdgeInsets.zero,
  });

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final GlassLayoutContext glass = GlassLayoutScope.of(context);
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final bool isSmallMobile = screenWidth < 375;

    final bool hasHeader =
        title != null || subtitle != null || icon != null || trailing != null;

    // Calcul de l'espacement adaptatif basé sur la taille de l'écran
    final double currentSpacing = isSmallMobile ? (spacing * 0.8) : spacing;

    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: crossAxisAlignment,
        children: [
          // --------------------------------------------------------------------
          // HEADER
          // --------------------------------------------------------------------
          if (hasHeader) ...[
            _buildHeader(glass, isSmallMobile),

            if (showSeparator) ...[
              SizedBox(height: glass.spacing(currentSpacing)),

              // ------------------------------------------------------------------
              // SEPARATOR UNIQUE
              // ------------------------------------------------------------------
              GlassLuminousSeparator(height: separatorHeight),
            ],

            SizedBox(height: glass.spacing(currentSpacing)),
          ],

          // --------------------------------------------------------------------
          // CONTENT
          // --------------------------------------------------------------------
          ..._buildChildren(glass, currentSpacing),
        ],
      ),
    );
  }

  // ==========================================================================
  // HEADER
  // ==========================================================================

  Widget _buildHeader(GlassLayoutContext glass, bool isSmallMobile) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // ----------------------------------------------------------------------
        // ICON
        // ----------------------------------------------------------------------
        if (icon != null) ...[
          Icon(
            icon,
            color: glass.focusColor,
            size: glass.fontSize(isSmallMobile ? 18 : 21),
          ),
          SizedBox(width: glass.spacing(10)),
        ],

        // ----------------------------------------------------------------------
        // TITLE / SUBTITLE
        // ----------------------------------------------------------------------
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (title != null)
                Text(
                  title!,
                  style: TextStyle(
                    color: glass.palette.textPrimary,
                    fontSize: glass.fontSize(isSmallMobile ? 15 : 17),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),

              if (subtitle != null) ...[
                SizedBox(height: glass.spacing(3)),
                Text(
                  subtitle!,
                  style: TextStyle(
                    color: glass.palette.textSecondary,
                    fontSize: glass.fontSize(isSmallMobile ? 11 : 12),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ],
          ),
        ),

        // ----------------------------------------------------------------------
        // TRAILING ACTION
        // ----------------------------------------------------------------------
        if (trailing != null) ...[
          SizedBox(width: glass.spacing(10)),
          trailing!,
        ],
      ],
    );
  }

  // ==========================================================================
  // CHILDREN
  // ==========================================================================

  Iterable<Widget> _buildChildren(
    GlassLayoutContext glass,
    double calculatedSpacing,
  ) sync* {
    final int length = children.length;

    for (int i = 0; i < length; i++) {
      yield children[i];

      if (i < length - 1) {
        yield SizedBox(height: glass.spacing(calculatedSpacing));
      }
    }
  }
}
