
import 'package:flutter/material.dart';

import 'package:universal_glass/components/surface/glass_surface_container.dart';
import 'package:universal_glass/core/app_bar/glass_app_bar_menu_action.dart';
import 'package:universal_glass/enums/glass_enums.dart';

/// ============================================================================
/// GLASS APP BAR MOBILE MENU ITEM
/// ============================================================================
///
/// Affiche une action individuelle du menu responsive de l'AppBar.
///
/// Responsabilités :
/// - afficher l'icône et le libellé ;
/// - appliquer les couleurs personnalisées ;
/// - appliquer un gradient personnalisé ;
/// - déléguer le rendu au système Glass si un style est défini ;
/// - respecter l'état activé ou désactivé.
///
/// La gestion du clic reste confiée au menu parent.
class GlassAppBarMobileMenuItem extends StatelessWidget {
  const GlassAppBarMobileMenuItem({
    super.key,
    required this.action,
    this.borderRadius = 8.0,
    this.iconSize = 20.0,
    this.contentPadding = const EdgeInsets.symmetric(
      horizontal: 10.0,
      vertical: 9.0,
    ),
  });

  /// Configuration de l'action.
  final GlassAppBarMenuAction action;

  /// Rayon des coins du fond.
  final double borderRadius;

  /// Taille de l'icône.
  final double iconSize;

  /// Espacement intérieur du contenu.
  final EdgeInsetsGeometry contentPadding;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool enabled = action.enabled;

    final Color defaultColor = theme.colorScheme.onSurface;
    final Color disabledColor = theme.disabledColor;

    final Color textColor = enabled
        ? action.color ?? defaultColor
        : disabledColor;

    final Color resolvedIconColor = enabled
        ? action.iconColor ?? action.color ?? defaultColor
        : disabledColor;

    final Widget content = Padding(
      padding: contentPadding,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            action.icon,
            size: iconSize,
            color: resolvedIconColor,
          ),
          const SizedBox(width: 12.0),
          Flexible(
            child: Text(
              action.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );

    // Un style Glass explicite délègue le rendu au moteur de surface.
    if (action.glassStyle != null) {
      return GlassSurfaceContainer(
        style: action.glassStyle,
        role: GlassSurfaceRole.card,
        width: double.infinity,
        padding: EdgeInsets.zero,
        borderRadius: BorderRadius.circular(borderRadius),
        liftOnHover: false,
        disableShadow: true,
        enabled: enabled,
        backgroundColor: action.backgroundColor,
        child: content,
      );
    }

    // Sans style Glass explicite, appliquer le fond personnalisé.
    return DecoratedBox(
      decoration: BoxDecoration(
        color: action.gradient == null
            ? action.backgroundColor
            : null,
        gradient: action.gradient,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: SizedBox(
        width: double.infinity,
        child: content,
      ),
    );
  }
}

