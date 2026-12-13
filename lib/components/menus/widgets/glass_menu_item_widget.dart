import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/components/surface/glass_surface_container.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/provider/glass_theme_provider.dart';

import '../core/glass_menu_config.dart';
import '../core/glass_menu_item.dart';
import '../core/glass_menu_resolver.dart';

/// ============================================================================
/// GLASS MENU ITEM WIDGET
/// ============================================================================
///
/// Widget de rendu d'une ligne de menu Glass.
///
/// Ce composant est partagé par les menus popup et sidebar.
///
/// Fonctionnalités :
/// - rendu cohérent avec le thème Glass actif ;
/// - icône classique ou icône entourée d'une bulle personnalisable ;
/// - affichage de l'icône seule, sans bulle ;
/// - sous-titre, badge et widget complémentaire ;
/// - couleurs, dégradés et style Glass individuels ;
/// - prise en charge des éléments désactivés et sélectionnés.
///
/// Priorité de résolution :
///
/// - Texte : foregroundColor > couleur destructive > style global.
/// - Icône classique : iconColor > foregroundColor.
/// - Fond de bulle : iconBubbleColor > couleur accent calculée.
/// - Bordure de bulle : iconBubbleBorderColor > couleur accent calculée.
/// - Icône dans la bulle : iconBubbleIconColor > iconColor > accent Glass.
/// - Fond de l'élément : gradient > backgroundColor > sélection > transparent.
/// - Style : style individuel de l'élément > style global du menu.
///
/// Priorité des options d'icône :
///
/// - onlyIcon = true : affiche l'icône sans bulle.
/// - iconBubble = true : affiche l'icône dans une bulle.
/// - Les deux options sont indépendantes ; onlyIcon est prioritaire.
///
/// La bulle d'icône est construite directement par ce widget.
/// GenericBubble reste un composant indépendant.
class GlassMenuItemWidget extends ConsumerWidget {
const GlassMenuItemWidget({
super.key,
required this.item,
required this.config,
this.onSelected,
});

/// Modèle de l'élément.
final GlassMenuItem item;

/// Configuration partagée du menu.
final GlassMenuConfig config;

/// Callback de sélection fourni par le menu parent.
///
/// Lorsqu'il est absent, [GlassMenuItem.onPressed] est utilisé.
final VoidCallback? onSelected;

// ===========================================================================
// UTILITAIRES DE COULEUR
// ===========================================================================

/// Retourne une couleur lisible sur la couleur d'arrière-plan du badge.
static Color _contrastColor(Color background) {
return background.computeLuminance() > 0.45
? const Color(0xFF17212B)
: Colors.white;
}

/// Applique une transparence lorsque l'élément est désactivé.
static Color _disabledColor(Color color, bool enabled) {
return enabled ? color : color.withValues(alpha: 0.45);
}

// ===========================================================================
// ICÔNE PRINCIPALE
// ===========================================================================

/// Construit l'icône principale de l'élément.
///
/// Priorités :
/// - Aucune icône : aucun widget.
/// - onlyIcon : icône classique sans bulle.
/// - iconBubble : icône dans une bulle personnalisée.
/// - Sinon : icône classique.
///
/// La taille de l'icône s'adapte automatiquement à la taille
/// de la bulle et à son padding.
/// 

Widget? _buildLeadingIcon({
  required BuildContext context,
  required bool enabled,
  required Color effectiveIconForeground,
  required Color accent,
}) {
  final IconData? icon = item.icon;

  if (icon == null) {
    return null;
  }

  // ------------------------------------------------------------------------
  // ICÔNE CLASSIQUE SANS BULLE
  // ------------------------------------------------------------------------

  if (item.onlyIcon || !item.iconBubble) {
    return Icon(
      icon,
      size: 20,
      color: effectiveIconForeground,
    );
  }

  // ------------------------------------------------------------------------
  // DIMENSIONS DE LA BULLE
  // ------------------------------------------------------------------------

  final double bubbleSize = item.iconBubbleSize;

  final EdgeInsets resolvedPadding = item.iconBubblePadding.resolve(
    Directionality.of(context),
  );

  final double horizontalPadding =
      resolvedPadding.left + resolvedPadding.right;

  final double verticalPadding =
      resolvedPadding.top + resolvedPadding.bottom;

  // Espace disponible à l'intérieur de la bulle.
  final double availableWidth = (bubbleSize - horizontalPadding)
      .clamp(0.0, bubbleSize)
      .toDouble();

  final double availableHeight = (bubbleSize - verticalPadding)
      .clamp(0.0, bubbleSize)
      .toDouble();

  // Espace intérieur disponible dans la bulle.
  final double availableSize = availableWidth < availableHeight
      ? availableWidth
      : availableHeight;

  // Icône adaptée aux dimensions de la bulle.
  final double iconSize = (bubbleSize * 0.85)
      .clamp(0.0, availableSize)
      .toDouble();

  // ------------------------------------------------------------------------
  // COULEURS DE LA BULLE
  // ------------------------------------------------------------------------

  final Color iconColor = item.iconBubbleIconColor ??
      item.iconColor ??
      accent;

  final Color effectiveBubbleIconColor = _disabledColor(
    iconColor,
    enabled,
  );

  final Color bubbleBackground = item.iconBubbleColor ??
      accent.withValues(alpha: 0.08);

  final Color bubbleBorderColor = item.iconBubbleBorderColor ??
      accent.withValues(alpha: 0.18);

  // ------------------------------------------------------------------------
  // DÉCORATION DE BASE
  // ------------------------------------------------------------------------

  final BoxDecoration baseDecoration = BoxDecoration(
    color: bubbleBackground,
    shape: item.iconBubbleCircle
        ? BoxShape.circle
        : BoxShape.rectangle,
    borderRadius: item.iconBubbleCircle
        ? null
        : BorderRadius.circular(item.iconBubbleRadius),
    border: item.iconBubbleBorderWidth > 0
        ? Border.all(
            color: bubbleBorderColor,
            width: item.iconBubbleBorderWidth,
          )
        : null,
  );

  // ------------------------------------------------------------------------
  // TRANSFORMATION VISUELLE
  // ------------------------------------------------------------------------
  //
  // Si item.transform est défini, applique l'effet à la décoration de la
  // bulle. Sinon, conserve exactement la décoration de base.
  //
  // La couleur accent et la couleur de fond sont transmises au transform
  // pour permettre de calculer les effets de relief, de biseau ou de néon.
  //

  final BoxDecoration decoration = item.transform?.decorate(
        baseDecoration,
        accent,
        bubbleBackground,
      ) ??
      baseDecoration;

  // ------------------------------------------------------------------------
  // RENDU DE LA BULLE
  // ------------------------------------------------------------------------

  return SizedBox(
    width: bubbleSize,
    height: bubbleSize,
    child: DecoratedBox(
      decoration: decoration,
      child: Padding(
        padding: resolvedPadding,
        child: Center(
          child: Icon(
            icon,
            size: iconSize,
            color: effectiveBubbleIconColor,
          ),
        ),
      ),
    ),
  );
}

// ===========================================================================
// CONSTRUCTION PRINCIPALE
// ===========================================================================



@override
Widget build(BuildContext context, WidgetRef ref) {
// Un élément invisible ne participe pas à la disposition du menu.
if (!item.visible) {
return const SizedBox.shrink();
}

final ResolvedGlassMenuStyle resolvedStyle =
    GlassMenuResolver.resolve(context, config);

final ThemeData theme = Theme.of(context);

// Palette provenant du moteur Glass.
// Le widget est reconstruit lorsque le thème change.
final glassTheme = ref.watch(glassThemeProvider);
final palette = glassTheme.palette;

final bool enabled = item.isEnabled;
final bool selected = item.isSelected;

// ------------------------------------------------------------------------
// COULEURS DU TEXTE ET DE L'ICÔNE CLASSIQUE
// ------------------------------------------------------------------------

final Color foreground = item.foregroundColor ??
    config.foregroundColor ??
    (item.isDestructive
        ? palette.error
        : resolvedStyle.foregroundColor);

final Color effectiveForeground = _disabledColor(
  foreground,
  enabled,
);

final Color iconForeground = item.iconColor ?? foreground;

final Color effectiveIconForeground = _disabledColor(
  iconForeground,
  enabled,
);

// ------------------------------------------------------------------------
// FOND DE L'ÉLÉMENT
// ------------------------------------------------------------------------

final Color selectedBackground = palette.accent.withValues(
  alpha: 0.16,
);

final Color background = item.backgroundColor ??
    (selected ? selectedBackground : Colors.transparent);

// ------------------------------------------------------------------------
// TYPOGRAPHIE
// ------------------------------------------------------------------------

final TextStyle titleStyle =
    (theme.textTheme.bodyMedium ?? const TextStyle()).copyWith(
  color: effectiveForeground,
  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
);

final TextStyle subtitleStyle =
    (theme.textTheme.bodySmall ?? const TextStyle()).copyWith(
  color: foreground.withValues(
    alpha: enabled ? 0.75 : 0.4,
  ),
);

// ------------------------------------------------------------------------
// BADGE
// ------------------------------------------------------------------------

final Color badgeBackground = palette.accent.withValues(
  alpha: enabled ? 0.22 : 0.10,
);

final Color badgeBaseForeground = _contrastColor(
  badgeBackground,
);

final Color badgeForeground = _disabledColor(
  badgeBaseForeground,
  enabled,
);

final TextStyle badgeStyle =
    (theme.textTheme.labelSmall ?? const TextStyle()).copyWith(
  color: badgeForeground,
  fontWeight: FontWeight.w600,
);

// ------------------------------------------------------------------------
// ICÔNE PRINCIPALE
// ------------------------------------------------------------------------

final Widget? leadingWidget = _buildLeadingIcon(
  context: context,
  enabled: enabled,
  effectiveIconForeground: effectiveIconForeground,
  accent: palette.accent,
);

// ------------------------------------------------------------------------
// CONTENU
// ------------------------------------------------------------------------

final Widget content = Padding(
  padding: resolvedStyle.itemPadding,
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      if (leadingWidget != null) ...[
        leadingWidget,
        const SizedBox(width: 12),
      ],

      // Titre et sous-titre.
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              item.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: titleStyle,
            ),
            if (item.subtitle != null && item.subtitle!.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                item.subtitle!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: subtitleStyle,
              ),
            ],
          ],
        ),
      ),

      // Badge.
      if (item.badge != null && item.badge!.isNotEmpty) ...[
        const SizedBox(width: 8),
        Flexible(
          flex: 0,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: badgeBackground,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 7,
                vertical: 3,
              ),
              child: Text(
                item.badge!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: badgeStyle,
              ),
            ),
          ),
        ),
      ],

      // Widget complémentaire : flèche, compteur, bouton, etc.
      if (item.trailing != null) ...[
        const SizedBox(width: 8),
        item.trailing!,
      ],
    ],
  ),
);

// ------------------------------------------------------------------------
// INTERACTION
// ------------------------------------------------------------------------

// Le callback du parent est prioritaire.
// Si absent, le callback du modèle est utilisé.
final VoidCallback? tapCallback = enabled
    ? (onSelected ?? item.onPressed)
    : null;

// ------------------------------------------------------------------------
// RENDU GLASS INDIVIDUEL
// ------------------------------------------------------------------------

final Widget itemContent;

if (item.glassStyle != null) {
  final Widget glassItem = GlassSurfaceContainer(
    style: item.glassStyle!,
    role: GlassSurfaceRole.menu,
    backgroundColor: item.gradient == null ? background : null,
    borderRadius: BorderRadius.circular(8),
    padding: EdgeInsets.zero,
    enabled: enabled,
    disableBackdropEffects: config.disableBackdropEffects,
    disableShadow: config.disableShadow,
    child: Material(
      type: MaterialType.transparency,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: tapCallback,
        child: content,
      ),
    ),
  );

  // Le dégradé Flutter est conservé sans conversion en liste de couleurs.
  itemContent = item.gradient == null
      ? glassItem
      : DecoratedBox(
          decoration: BoxDecoration(
            gradient: item.gradient,
            borderRadius: BorderRadius.circular(8),
          ),
          child: glassItem,
        );
} else {
  final BoxDecoration decoration = BoxDecoration(
    color: item.gradient == null ? background : null,
    gradient: item.gradient,
    borderRadius: BorderRadius.circular(8),
  );

  itemContent = DecoratedBox(
    decoration: decoration,
    child: Material(
      type: MaterialType.transparency,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: tapCallback,
        child: content,
      ),
    ),
  );
}

// ------------------------------------------------------------------------
// SÉMANTIQUE
// ------------------------------------------------------------------------

return Semantics(
  button: true,
  enabled: enabled,
  selected: selected,
  label: item.label,
  child: itemContent,
);

}
}
