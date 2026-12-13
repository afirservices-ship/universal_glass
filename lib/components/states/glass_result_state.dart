import 'package:flutter/material.dart';
import 'package:universal_glass/components/glass_button.dart';

import '../../core/layout/glass_layout_scope.dart';

/// ============================================================================
/// GLASS RESULT STATE
/// ============================================================================
///
/// Composant générique d'affichage des états informatifs d'une page.
///
/// Cas d'utilisation :
/// - aucun résultat après une recherche ;
/// - aucun élément disponible ;
/// - erreur de chargement ;
/// - contenu indisponible ;
/// - état informatif personnalisé.
///
/// Responsabilités :
/// - afficher une illustration facultative ;
/// - afficher un titre et une description ;
/// - afficher un contenu complémentaire facultatif ;
/// - proposer une action facultative ;
/// - récupérer les couleurs depuis le contexte Glass ;
/// - s'adapter aux différentes tailles d'écran.
///
/// Indépendant de toute fonctionnalité métier.
class GlassResultState extends StatelessWidget {
const GlassResultState({
super.key,
required this.title,
required this.message,
this.icon = Icons.info_outline_rounded,
this.actionLabel,
this.actionIcon = Icons.refresh_rounded,
this.onAction,
this.iconColor,
this.maxWidth = 420,
this.iconContainerSize = 88,
this.iconSize = 44,
this.spacing = 20,
this.padding = const EdgeInsets.all(24),
this.showIllustration = true,
this.supportingContent,
});

// ===========================================================================
// CONTENT
// ===========================================================================

/// Titre de l'état.
final String title;

/// Description de l'état.
final String message;

/// Icône de l'illustration.
final IconData icon;

/// Contenu complémentaire facultatif.
///
/// Permet d'afficher une information, un conseil ou un widget personnalisé
/// entre la description et le bouton d'action.
final Widget? supportingContent;

// ===========================================================================
// ACTION
// ===========================================================================

/// Libellé du bouton d'action.
final String? actionLabel;

/// Icône du bouton d'action.
final IconData actionIcon;

/// Action facultative.
final VoidCallback? onAction;

// ===========================================================================
// APPEARANCE
// ===========================================================================

/// Couleur personnalisée de l'illustration.
///
/// Par défaut, utilise la couleur accent du contexte Glass.
final Color? iconColor;

/// Largeur maximale du contenu.
final double maxWidth;

/// Dimensions du cercle de l'illustration.
final double iconContainerSize;

/// Taille de l'icône.
final double iconSize;

/// Espacement entre les éléments.
final double spacing;

/// Espacement intérieur du composant.
final EdgeInsetsGeometry padding;

/// Affiche ou masque l'illustration.
final bool showIllustration;

// ===========================================================================
// BUILD
// ===========================================================================

@override
Widget build(BuildContext context) {
final glass = GlassLayoutScope.maybeOf(context);
final theme = Theme.of(context);
final colorScheme = theme.colorScheme;


final accent = iconColor ?? glass?.palette.accent ?? colorScheme.primary;

final textPrimary = glass?.palette.textPrimary ?? colorScheme.onSurface;

final textSecondary = glass?.palette.textSecondary ??
    colorScheme.onSurface.withValues(alpha: 0.70);

final showAction = actionLabel != null && onAction != null;

final effectiveMaxWidth = maxWidth > 0 ? maxWidth : 420.0;

return Center(
  child: SingleChildScrollView(
    padding: padding,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: effectiveMaxWidth,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ----------------------------------------------------------------
          // ILLUSTRATION
          // ----------------------------------------------------------------
          if (showIllustration) ...[
            Container(
              width: iconContainerSize,
              height: iconContainerSize,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                size: iconSize,
                color: accent,
              ),
            ),
            SizedBox(height: spacing),
          ],

          // ----------------------------------------------------------------
          // TITLE
          // ----------------------------------------------------------------
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              color: textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          // ----------------------------------------------------------------
          // DESCRIPTION
          // ----------------------------------------------------------------
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: textSecondary,
              height: 1.5,
            ),
          ),

          // ----------------------------------------------------------------
          // SUPPORTING CONTENT
          // ----------------------------------------------------------------
          if (supportingContent != null) ...[
            SizedBox(height: spacing),
            supportingContent!,
          ],

          // ----------------------------------------------------------------
          // ACTION
          // ----------------------------------------------------------------
          if (showAction) ...[
            SizedBox(height: spacing),
            GlassButton(
              minWidth: 160,
              maxWidth: 260,
              onTap: onAction!,
              label: actionLabel!,
              leadingIcon: actionIcon,
              showGlow: true,
              enabled: true,
            ),
          ],
        ],
      ),
    ),
  ),
);

}
}
