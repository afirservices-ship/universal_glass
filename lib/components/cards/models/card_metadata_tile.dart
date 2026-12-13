import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

/// ============================================================================
/// CARD METADATA TILE
/// ============================================================================
///
/// Carte individuelle représentant une métadonnée.
///
/// Chaque métadonnée dispose de sa propre surface Universal Glass.
///
/// Fonctionnalités :
/// - surface Glass indépendante ;
/// - bulle circulaire avec relief 3D convexe ;
/// - couleurs issues de la palette active ;
/// - icône facultative ;
/// - valeur mise en évidence ;
/// - badge de disponibilité ;
/// - adaptation aux petits écrans.
class CardMetadataTile extends StatelessWidget {
const CardMetadataTile({
super.key,
required this.metadata,
this.minHeight = 60.0,
});

/// Informations affichées dans cette carte.
final CardMetadata metadata;

/// Hauteur minimale de la carte.
final double minHeight;

/// Transformation convexe identique à celle de HomeActionCard.
static const GlassControlTransform _bubbleTransform =
GlassControlTransform.convex(
depth: 5,
bevel: 3,
);

@override
Widget build(BuildContext context) {
final GlassLayoutContext glass = GlassLayoutScope.of(context);


final theme = glass.theme;
final palette = glass.palette;

final bool compact = glass.isSmallMobile;

final Color accentColor = palette.accent;

final Color labelColor =
    metadata.labelColor ?? palette.textSecondary;

final Color valueColor = metadata.valueColor ??
    (metadata.isHighlighted ? accentColor : palette.textPrimary);

final double padding = compact ? 12.0 : 16.0;
final double iconSize = compact ? 18.0 : 20.0;
final double bubbleSize = compact ? 36.0 : 40.0;

// La couleur personnalisée est utilisée uniquement pour le badge.
final Color? badgeBackground =
    metadata.isBadge ? metadata.backgroundColor : null;

// -----------------------------------------------------------------------
// BULLE CONVEXE
// -----------------------------------------------------------------------

final Color bubbleBackground =
    accentColor.withValues(alpha: metadata.isHighlighted ? 0.18 : 0.15);

final BoxDecoration bubbleDecoration = _bubbleTransform.decorate(
  BoxDecoration(
    color: bubbleBackground,
    shape: BoxShape.circle,
  ),
  accentColor,
  bubbleBackground,
);

// -----------------------------------------------------------------------
// CONTENU
// -----------------------------------------------------------------------

final Widget content = Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    // -------------------------------------------------------------------
    // BULLE, ICÔNE ET LIBELLÉ
    // -------------------------------------------------------------------
    Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (metadata.icon != null) ...[
          Container(
            width: bubbleSize,
            height: bubbleSize,
            decoration: bubbleDecoration,
            alignment: Alignment.center,
            child: Icon(
              metadata.icon,
              size: iconSize,
              color: accentColor,
            ),
          ),
          const SizedBox(width: 10.0),
        ],
        Expanded(
          child: GlassText(
            metadata.label??"",
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            fontSize: compact ? 11.0 : 12.0,
            fontWeight: FontWeight.w500,
            color: labelColor,
          ),
        ),
      ],
    ),

    const SizedBox(height: 12.0),

    // -------------------------------------------------------------------
    // VALEUR OU BADGE
    // -------------------------------------------------------------------
    if (metadata.isBadge)
      Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 10.0,
            vertical: 6.0,
          ),
          decoration: BoxDecoration(
            color: badgeBackground ??
                accentColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20.0),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                metadata.icon ?? Icons.check_circle_rounded,
                size: 14.0,
                color: metadata.valueColor ??
                    (badgeBackground != null
                        ? Colors.white
                        : accentColor),
              ),
              const SizedBox(width: 5.0),
              Flexible(
                child: Text(
                  metadata.value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: metadata.valueColor ??
                        (badgeBackground != null
                            ? Colors.white
                            : accentColor),
                    fontSize: compact ? 11.0 : 12.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      )
    else
      GlassText(
        metadata.value,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        fontSize: metadata.isHighlighted
            ? (compact ? 15.0 : 18.0)
            : (compact ? 12.0 : 14.0),
        fontWeight: metadata.isHighlighted
            ? FontWeight.bold
            : FontWeight.w600,
        color: valueColor,
      ),
  ],
);

// -----------------------------------------------------------------------
// SURFACE UNIVERSAL GLASS
// -----------------------------------------------------------------------

return GlassSurfaceContainer(
  role: GlassSurfaceRole.card,
  style: theme.glassStyle,
  effects: glass.effects,
  width: double.infinity,
  constraints: BoxConstraints(
    minHeight: minHeight,
  ),
  padding: EdgeInsets.all(padding),
  borderRadius: BorderRadius.circular(compact ? 12.0 : 16.0),
  liftOnHover: theme.enableHover,
  child: content,
);


}
}
