import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';

/// Carte de raccourci utilisée dans la section Quick Access.
///
/// Fonctionnalités :
/// - couleurs issues de la palette active Universal Glass ;
/// - adaptation aux petits écrans ;
/// - titre et sous-titre tronqués proprement ;
/// - surface interactive avec effet de survol ;
/// - hauteur minimale adaptable ;
/// - transformation 3D appliquée uniquement à la bulle et au chevron ;
/// - navigation déclenchée par [onTap].
class HomeActionCard extends ConsumerWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const HomeActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  // Transformation de la bulle de l'icône.
  static const GlassControlTransform _bubbleTransform =
      GlassControlTransform.convex(
    depth: 5,
    bevel: 3,
  );

  // Transformation légère du chevron.
  static const GlassControlTransform _chevronTransform =
      GlassControlTransform.relief(
    depth: 2,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GlassLayoutContext glass = GlassLayoutScope.of(context);

    final theme = glass.theme;
    final palette = glass.palette;

    final bool isSmallMobile = glass.isSmallMobile;

    final Color accentColor = palette.accent;

    final double horizontalPadding = isSmallMobile ? 12.0 : 16.0;
    final double iconSize = isSmallMobile ? 36.0 : 40.0;
    final double iconGlyphSize = isSmallMobile ? 18.0 : 20.0;
    final double cardMinHeight = isSmallMobile ? 86.0 : 102.0;

    // -----------------------------------------------------------------------
    // BULLE DE L'ICÔNE
    // -----------------------------------------------------------------------

    final Color bubbleBackground =
        accentColor.withValues(alpha: 0.15);

    final BoxDecoration bubbleDecoration = _bubbleTransform.decorate(
      BoxDecoration(
        color: bubbleBackground,
        shape: BoxShape.circle,
      ),
      accentColor,
      bubbleBackground,
    );

    // -----------------------------------------------------------------------
    // CHEVRON
    // -----------------------------------------------------------------------

    final Color chevronBackground =
        palette.surface.withValues(alpha: 0.35);

    final BoxDecoration chevronDecoration = _chevronTransform.decorate(
      BoxDecoration(
        color: chevronBackground,
        shape: BoxShape.circle,
      ),
      accentColor,
      palette.surface,
    );

    return GlassSurfaceContainer(
      // La surface conserve son comportement Universal Glass.
      style: theme.glassStyle,
      effects: glass.effects,
      width: double.infinity,
      constraints: BoxConstraints(
        minHeight: cardMinHeight,
      ),
      padding: EdgeInsets.all(horizontalPadding),
      borderRadius: BorderRadius.circular(
        isSmallMobile ? 12.0 : 18.0,
      ),
      liftOnHover: theme.enableHover,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // -----------------------------------------------------------------
          // BULLE : transformation convexe.
          // -----------------------------------------------------------------
          Container(
            width: iconSize,
            height: iconSize,
            decoration: bubbleDecoration,
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: iconGlyphSize,
              color: accentColor,
            ),
          ),

          SizedBox(
            width: isSmallMobile ? 10.0 : 14.0,
          ),

          // -----------------------------------------------------------------
          // TITRE ET SOUS-TITRE.
          // -----------------------------------------------------------------
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GlassText(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  fontSize: isSmallMobile ? 13.0 : 14.0,
                  fontWeight: FontWeight.bold,
                ),
                const SizedBox(height: 4.0),
                GlassText(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  fontSize: isSmallMobile ? 10.0 : 11.0,
                  height: 1.25,
                  alpha: 0.7,
                ),
              ],
            ),
          ),

          const SizedBox(width: 4.0),

          // -----------------------------------------------------------------
          // CHEVRON : relief léger, sans modifier la surface principale.
          // -----------------------------------------------------------------
          Container(
            width: isSmallMobile ? 26.0 : 30.0,
            height: isSmallMobile ? 26.0 : 30.0,
            decoration: chevronDecoration,
            alignment: Alignment.center,
            child: Icon(
              Icons.chevron_right_rounded,
              size: isSmallMobile ? 18.0 : 20.0,
              color: palette.textSecondary.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );
  }
}