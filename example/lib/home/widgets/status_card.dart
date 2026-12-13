import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';

// ============================================================================
// HOME STATUS CARD
// ============================================================================

class HomeStatusCard extends ConsumerWidget {
  final IconData icon;
  final String title;
  final String value;
  final bool active;
  final Color? iconColor;

  const HomeStatusCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.active,
    this.iconColor,
  });

  /// Transformation convexe de la bulle de l'icône.
  static const GlassControlTransform _iconBubbleTransform =
      GlassControlTransform.convex(
    depth: 5,
    bevel: 3,
  );

  /// Relief discret de l'indicateur d'état.
  static const GlassControlTransform _statusTransform =
      GlassControlTransform.convex(
    depth: 2,
    bevel: 1,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GlassLayoutContext glass = GlassLayoutScope.of(context);
    final palette = glass.palette;

    final bool isSmallMobile = glass.isSmallMobile;

    // Couleur personnalisée prioritaire, sinon accent de la palette active.
    final Color accent = iconColor ?? palette.accent;

    final Color iconBubbleBackground = active
        ? accent.withValues(alpha: 0.15)
        : palette.textSecondary.withValues(alpha: 0.08);

    final Color statusColor =
        active ? accent : palette.textDisabled;

    // ------------------------------------------------------------------------
    // BULLE DE L'ICÔNE
    // ------------------------------------------------------------------------

    final BoxDecoration iconBubbleDecoration =
        _iconBubbleTransform.decorate(
      BoxDecoration(
        shape: BoxShape.circle,
        color: iconBubbleBackground,
      ),
      accent,
      iconBubbleBackground,
    );

    // ------------------------------------------------------------------------
    // INDICATEUR D'ÉTAT
    // ------------------------------------------------------------------------

    final BoxDecoration statusDecoration = _statusTransform.decorate(
      BoxDecoration(
        shape: BoxShape.circle,
        color: statusColor,
      ),
      accent,
      statusColor,
    );

    return GlassSurfaceContainer(
      // Surface principale inchangée : Universal Glass gère son rendu.
      style: glass.effectiveGlassStyle,
      effects: glass.effects,
      borderRadius: BorderRadius.circular(isSmallMobile ? 14 : 16),
      padding: EdgeInsets.symmetric(
        horizontal: isSmallMobile ? 12 : 16,
        vertical: isSmallMobile ? 10 : 12,
      ),
      liftOnHover: glass.theme.enableHover,
      child: Row(
        children: [
          // ==================================================================
          // BULLE DE L'ICÔNE
          // ==================================================================

          Container(
            width: isSmallMobile ? 36 : 40,
            height: isSmallMobile ? 36 : 40,
            decoration: iconBubbleDecoration,
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: isSmallMobile ? 18 : 20,
              color: active ? accent : palette.textDisabled,
            ),
          ),

          SizedBox(width: isSmallMobile ? 10 : 12),

          // ==================================================================
          // TEXTE ET VALEUR
          // ==================================================================

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GlassText(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  fontSize: isSmallMobile ? 10 : 11,
                  alpha: 0.6,
                ),

                const SizedBox(height: 3),

                Row(
                  children: [
                    // --------------------------------------------------------
                    // INDICATEUR LUMINEUX
                    // --------------------------------------------------------

                    Container(
                      width: 7,
                      height: 7,
                      decoration: statusDecoration,
                    ),

                    const SizedBox(width: 6),

                    // --------------------------------------------------------
                    // VALEUR
                    // --------------------------------------------------------

                    Expanded(
                      child: GlassText(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        fontSize: isSmallMobile ? 11 : 12,
                        fontWeight: FontWeight.bold,
                        alpha: active ? 1.0 : 0.38,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}