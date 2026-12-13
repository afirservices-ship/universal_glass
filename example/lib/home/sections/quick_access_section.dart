import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';
import 'package:universal_glass_example/core/routing/app_routes.dart';

class QuickAccessSection extends ConsumerStatefulWidget {
  const QuickAccessSection({super.key});

  @override
  ConsumerState<QuickAccessSection> createState() =>
      _QuickAccessSectionState();
}

class _QuickAccessSectionState extends ConsumerState<QuickAccessSection> {
  // Transformation appliquée aux bulles d'icônes.
  static const GlassControlTransform _bubbleTransform =
      GlassControlTransform.convex(
    depth: 5,
    bevel: 3,
  );

  // Transformation appliquée aux chevrons.
  static const GlassControlTransform _chevronTransform =
      GlassControlTransform.busseau(
    depth: 2,
  );

  @override
  Widget build(BuildContext context) {
    final GlassLayoutContext glass = GlassLayoutScope.of(context);

    return GlassSurfaceContainer(
      style: glass.theme.glassStyle,
      effects: glass.effects,
      borderRadius: BorderRadius.circular(16),
      padding: const EdgeInsets.all(20),
      liftOnHover: glass.theme.enableHover,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassSectionHeader(
            title: 'QUICK ACCESS',
            subtitle:
                'Style: ${glass.theme.glassStyle.name}, Effets dynamiques',
            icon: Icons.layers_outlined,
          ),
          const SizedBox(height: 16),
          GlassResponsiveGrid(
            spacing: 12,
            runSpacing: 12,
            mobileColumns: 1,
            tabletColumns: 2,
            desktopColumns: 4,
            children: [
              _buildActionCard(
                icon: Icons.tune_rounded,
                title: 'Control Panel',
                subtitle: 'Contrôler les\ncomposants',
                onTap: () => Navigator.of(context)
                    .pushNamed(AppRoutes.controlPanel),
              ),
              _buildActionCard(
                icon: Icons.settings_rounded,
                title: 'Settings',
                subtitle: 'Configurer\nl’application',
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.settings),
              ),
              _buildActionCard(
                icon: Icons.toggle_on_rounded,
                title: 'Physical Toggles',
                subtitle: 'Tester les\ninterrupteurs',
                onTap: () => Navigator.of(context)
                    .pushNamed(AppRoutes.physicalToggles),
              ),
              _buildActionCard(
                icon: Icons.palette_rounded,
                title: 'Appearance',
                subtitle: 'Personnaliser\nle style',
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.appearance),
              ),
              _buildActionCard(
                icon: Icons.layers_rounded,
                title: 'Style Gallery',
                subtitle: 'Tester les ${GlassStyle.values.length} presets',
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.styleGallery),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final GlassLayoutContext glass = GlassLayoutScope.of(context);
    final Color accentColor = glass.palette.accent;

    final BoxDecoration bubbleBaseDecoration = BoxDecoration(
      color: accentColor.withValues(alpha: 0.15),
      shape: BoxShape.circle,
    );

    final BoxDecoration bubbleDecoration =
        _bubbleTransform.decorate(
      bubbleBaseDecoration,
      accentColor,
      accentColor.withValues(alpha: 0.15),
    );

    final BoxDecoration chevronBaseDecoration = BoxDecoration(
      color: accentColor.withValues(alpha: 0.08),
      shape: BoxShape.circle,
    );

    final BoxDecoration chevronDecoration =
        _chevronTransform.decorate(
      chevronBaseDecoration,
      accentColor,
      glass.palette.surface,
    );

    return GlassSurfaceContainer(
      style: glass.theme.glassStyle,
      effects: glass.effects,
      borderRadius: BorderRadius.circular(14),
      padding: const EdgeInsets.all(14),
      liftOnHover: glass.theme.enableHover,
      onTap: onTap,
      child: Row(
        children: [
          // ---------------------------------------------------------------
          // ICON BUBBLE : relief convexe
          // ---------------------------------------------------------------
          Container(
            width: 40,
            height: 40,
            decoration: bubbleDecoration,
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 20,
              color: accentColor,
            ),
          ),

          const SizedBox(width: 12),

          // ---------------------------------------------------------------
          // TEXT
          // ---------------------------------------------------------------
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: glass.palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: glass.palette.textSecondary
                        .withValues(alpha: 0.75),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // ---------------------------------------------------------------
          // CHEVRON : relief discret
          // ---------------------------------------------------------------
          Container(
            width: 28,
            height: 28,
            decoration: chevronDecoration,
            alignment: Alignment.center,
            child: Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: accentColor.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}