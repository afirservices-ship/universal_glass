import 'package:flutter/material.dart';

import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/utils/glass_luminous_separator.dart';

/// ============================================================================
/// GLASS FORM SECTION
/// ============================================================================
///
/// Section visuelle d'un formulaire Glass.
///
/// Une section peut afficher :
///
/// - un titre ;
/// - une description ;
/// - une icône ;
/// - une action à droite (trailing) ;
/// - un séparateur visuel unique (optionnel) ;
/// - plusieurs champs ou widgets.
///
/// --------------------------------------------------------------------------
/// RESPONSABILITÉS
/// --------------------------------------------------------------------------
///
/// [GlassFormSection] est uniquement responsable de la structure visuelle
/// interne d'une section.
///
/// Elle ne gère pas :
///
/// - la validation du formulaire ;
/// - la gestion des champs ;
/// - la disposition responsive globale ;
/// - les actions du formulaire.
///
/// Le séparateur est affiché une seule fois entre le header et le contenu.
///
/// Les dimensions visuelles et les couleurs sont récupérées depuis
/// [GlassLayoutContext].
///
/// ============================================================================

class GlassFormSection extends StatelessWidget {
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

  const GlassFormSection({
    super.key,
    this.title,
    this.subtitle,
    this.icon,
    this.trailing,
    this.showSeparator = true,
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

    final bool hasHeader =
        title != null || subtitle != null || icon != null || trailing != null;

    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: crossAxisAlignment,
        children: [
          // --------------------------------------------------------------------
          // HEADER
          // --------------------------------------------------------------------
          if (hasHeader) ...[
            _buildHeader(glass),

            if (showSeparator) ...[
              SizedBox(height: glass.spacing(spacing)),

              // ------------------------------------------------------------------
              // SEPARATOR UNIQUE
              // ------------------------------------------------------------------
              const GlassLuminousSeparator(),
            ],

            SizedBox(height: glass.spacing(spacing)),
          ],

          // --------------------------------------------------------------------
          // CONTENT
          // --------------------------------------------------------------------
          ..._buildChildren(glass),
        ],
      ),
    );
  }

  // ==========================================================================
  // HEADER
  // ==========================================================================

  Widget _buildHeader(GlassLayoutContext glass) {
    return Row(
      // Utilisation de center pour équilibrer l'icône, le texte et le trailing
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // ----------------------------------------------------------------------
        // ICON
        // ----------------------------------------------------------------------
        if (icon != null) ...[
          Icon(icon, color: glass.focusColor, size: glass.fontSize(21)),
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
                    fontSize: glass.fontSize(16),
                    fontWeight: FontWeight.w700,
                  ),
                ),

              if (subtitle != null) ...[
                SizedBox(height: glass.spacing(3)),
                Text(
                  subtitle!,
                  style: TextStyle(
                    color: glass.palette.textSecondary,
                    fontSize: glass.fontSize(12),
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

  Iterable<Widget> _buildChildren(GlassLayoutContext glass) sync* {
    final int length = children.length;

    for (int i = 0; i < length; i++) {
      yield children[i];

      // Ajoute l'espace uniquement entre les éléments (pas après le dernier)
      if (i < length - 1) {
        yield SizedBox(height: glass.spacing(spacing));
      }
    }
  }
}
