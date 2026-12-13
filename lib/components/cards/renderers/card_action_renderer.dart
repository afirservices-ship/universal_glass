
import 'package:flutter/material.dart';

import 'package:universal_glass/components/cards/effects/card_overlay_effect.dart';
import 'package:universal_glass/components/cards/renderers/card_overlay_renderer.dart';

// ============================================================================
// CARD ACTION RENDERER
// ============================================================================

/// Responsable du rendu visuel des actions et des badges de [GenericCard].
///
/// Ce renderer ne gère ni l'état métier ni les interactions persistantes.
/// Les callbacks, les icônes, les couleurs, les dimensions et les styles
/// sont fournis par le composant parent.
///
/// Les éléments pris en charge sont :
/// - le bouton principal ;
/// - l'action de suivi ;
/// - le badge de découverte ;
/// - les badges animés ;
/// - le bouton de lecture superposé.
///
/// Chaque méthode retourne un widget positionné, prêt à être utilisé
/// dans le Stack de la carte.
abstract final class CardActionRenderer {
  CardActionRenderer._();

  // --------------------------------------------------------------------------
  // PLAY BUTTON
  // --------------------------------------------------------------------------

  /// Construit le bouton principal de la carte.
  static Widget playButton({
    required VoidCallback? onTap,
    IconData icon = Icons.play_arrow_rounded,
    Color iconColor = Colors.white,
    Color backgroundColor = const Color(0x4D000000),
    Color borderColor = const Color(0xCCFFFFFF),
    double buttonSize = 44,
    double iconSize = 30,
    double borderWidth = 1.4,
  }) {
    return Positioned.fill(
      child: Center(
        child: Material(
          color: backgroundColor,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Container(
              width: buttonSize,
              height: buttonSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: borderColor,
                  width: borderWidth,
                ),
              ),
              child: Icon(
                icon,
                size: iconSize,
                color: iconColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------------------------------
  // FOLLOW BUTTON
  // --------------------------------------------------------------------------

  /// Construit le bouton de suivi.
  ///
  /// L'état [isFollowing] et sa modification restent gérés par le parent.
  static Widget followButton({
    required bool isFollowing,
    required String tooltip,
    required VoidCallback? onTap,
    IconData followIcon = Icons.notifications_none_rounded,
    IconData followingIcon = Icons.notifications_active_rounded,
    Color backgroundColor = const Color(0x73000000),
    Color iconColor = Colors.white,
    Color followingIconColor = Colors.amber,
    double buttonSize = 38,
    double iconSize = 21,
    double right = 10,
    double bottom = 10,
  }) {
    return Positioned(
      right: right,
      bottom: bottom,
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: backgroundColor,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: buttonSize,
              height: buttonSize,
              child: Icon(
                isFollowing ? followingIcon : followIcon,
                color: isFollowing ? followingIconColor : iconColor,
                size: iconSize,
              ),
            ),
          ),
        ),
      ),
    );
  }

// --------------------------------------------------------------------------
// FAVORITE BUTTON
// --------------------------------------------------------------------------

/// Construit le bouton d'ajout ou de retrait des favoris.
///
/// L'état [isFavorite] et sa modification restent gérés par le parent.
/// Le renderer ne gère ni la persistance ni les données métier.
static Widget favoriteButton({
required bool isFavorite,
required String tooltip,
required VoidCallback? onTap,
IconData favoriteIcon = Icons.favorite_border_rounded,
IconData favoritedIcon = Icons.favorite_rounded,
Color backgroundColor = const Color(0x73000000),
Color iconColor = Colors.white,
Color favoritedIconColor = Colors.redAccent,
double buttonSize = 38,
double iconSize = 21,
double right = 10,
double top = 10,
}) {
return Positioned(
right: right,
top: top,
child: Tooltip(
message: tooltip,
child: Material(
color: backgroundColor,
shape: const CircleBorder(),
child: InkWell(
customBorder: const CircleBorder(),
onTap: onTap,
child: SizedBox(
width: buttonSize,
height: buttonSize,
child: Icon(
isFavorite ? favoritedIcon : favoriteIcon,
color: isFavorite ? favoritedIconColor : iconColor,
size: iconSize,
),
),
),
),
),
);
}

  // --------------------------------------------------------------------------
  // DISCOVER BADGE
  // --------------------------------------------------------------------------

  /// Construit un badge de découverte personnalisable.
  static Widget discoverBadge({
    required String label,
    IconData icon = Icons.explore_rounded,
    Color backgroundColor = Colors.deepPurple,
    Color foregroundColor = Colors.white,
    Color iconColor = Colors.white,
    TextStyle? textStyle,
    String? fontFamily,
    double fontSize = 9,
    double iconSize = 12,
    double maxWidth = 180,
    double borderRadius = 20,
    double iconSpacing = 4,
    EdgeInsetsGeometry padding = const EdgeInsets.symmetric(
      horizontal: 10,
      vertical: 5,
    ),
    bool showIcon = true,
    double left = 12,
    double bottom = 52,
  }) {
    final TextStyle effectiveTextStyle = TextStyle(
      color: foregroundColor,
      fontSize: fontSize,
      fontWeight: FontWeight.w900,
      letterSpacing: 0.4,
      fontFamily: fontFamily,
    ).merge(textStyle);

    return Positioned(
      left: left,
      bottom: bottom,
      child: Container(
        constraints: BoxConstraints(maxWidth: maxWidth),
        padding: padding,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: backgroundColor.withValues(alpha: 0.35),
              blurRadius: 8,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (showIcon) ...<Widget>[
              Icon(
                icon,
                color: iconColor,
                size: iconSize,
              ),
              SizedBox(width: iconSpacing),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: effectiveTextStyle,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------------------------------
  // ANIMATED BADGE
  // --------------------------------------------------------------------------

  /// Construit un badge pouvant utiliser une animation d'opacité.
  static Widget animatedBadge({
    required String label,
    required Color backgroundColor,
    required Animation<double>? opacityAnimation,
    IconData icon = Icons.play_arrow_rounded,
    Color foregroundColor = Colors.white,
    Color iconColor = Colors.white,
    TextStyle? textStyle,
    String? fontFamily,
    double fontSize = 10,
    double iconSize = 13,
    double maxWidth = 180,
    double borderRadius = 20,
    double iconSpacing = 3,
    EdgeInsetsGeometry padding = const EdgeInsets.symmetric(
      horizontal: 10,
      vertical: 6,
    ),
    bool showIcon = true,
    bool animate = true,
    double left = 12,
    double top = 12,
  }) {
    final TextStyle effectiveTextStyle = TextStyle(
      color: foregroundColor,
      fontSize: fontSize,
      fontWeight: FontWeight.w900,
      letterSpacing: 0.7,
      fontFamily: fontFamily,
    ).merge(textStyle);

    final Widget badge = Container(
      constraints: BoxConstraints(maxWidth: maxWidth),
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: backgroundColor.withValues(alpha: 0.35),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (showIcon) ...<Widget>[
            Icon(
              icon,
              color: iconColor,
              size: iconSize,
            ),
            SizedBox(width: iconSpacing),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: effectiveTextStyle,
            ),
          ),
        ],
      ),
    );

    final Widget animatedBadge = animate && opacityAnimation != null
        ? FadeTransition(
            opacity: opacityAnimation,
            child: badge,
          )
        : badge;

    return Positioned(
      top: top,
      left: left,
      child: animatedBadge,
    );
  }

  // --------------------------------------------------------------------------
  // WATCH OVERLAY
  // --------------------------------------------------------------------------

  /// Construit l'overlay de lecture affiché au survol.
  static Widget watchOverlay({
    required CardOverlayEffect overlay,
    required bool isHovered,
    required bool enabled,
    required BorderRadius borderRadius,
    required VoidCallback? onTap,
    required String label,
    IconData icon = Icons.play_arrow_rounded,
    Color? backgroundColor,
    Color iconColor = Colors.white,
    Color textColor = Colors.white,
    TextStyle? textStyle,
    String? fontFamily,
    double iconSize = 16,
    double fontSize = 11,
    double buttonRadius = 30,
    double iconSpacing = 4,
    EdgeInsetsGeometry padding = const EdgeInsets.symmetric(
      horizontal: 14,
      vertical: 8,
    ),
  }) {
    final TextStyle effectiveTextStyle = TextStyle(
      color: textColor,
      fontSize: fontSize,
      fontWeight: FontWeight.w900,
      letterSpacing: 0.8,
      fontFamily: fontFamily,
    ).merge(textStyle);

    return Positioned.fill(
      child: CardOverlayRenderer.build(
        effect: overlay,
        fallbackColor: overlay.color,
        isHovered: isHovered,
        enabled: enabled,
        borderRadius: borderRadius,
        child: Center(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(buttonRadius),
              child: Container(
                padding: padding,
                decoration: BoxDecoration(
                  color: backgroundColor ?? Colors.red,
                  borderRadius: BorderRadius.circular(buttonRadius),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      icon,
                      color: iconColor,
                      size: iconSize,
                    ),
                    SizedBox(width: iconSpacing),
                    Text(
                      label,
                      style: effectiveTextStyle,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

