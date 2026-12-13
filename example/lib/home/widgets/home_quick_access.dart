import 'package:flutter/material.dart';

import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/core/routing/app_route_definition.dart';
import 'package:universal_glass_example/core/routing/app_router.dart';
import 'package:universal_glass_example/home/widgets/home_action_card.dart';

/// Section des raccourcis de navigation de la page d'accueil.
///
/// Les raccourcis sont générés à partir de [AppRouter.quickAccessRoutes].
///
/// Responsabilités :
/// - récupérer les routes marquées comme accès rapides ;
/// - afficher les raccourcis dans une grille responsive ;
/// - appliquer le style Universal Glass ;
/// - naviguer vers la page sélectionnée.
///
/// Le nombre de colonnes s'adapte à la largeur disponible.
class HomeQuickAccess extends StatelessWidget {
  const HomeQuickAccess({super.key});

  static const double _spacing = 16.0;
  static const double _runSpacing = 12.0;
  static const double _minCardWidth = 190.0;
  static const double _smallMobileBreakpoint = 360.0;
  static const int _maxColumns = 5;

  @override
  Widget build(BuildContext context) {
    // =========================================================================
    // CONTEXTE GLASS
    // =========================================================================

    final GlassLayoutContext glass = GlassLayoutScope.of(context);

    // =========================================================================
    // ROUTES
    // =========================================================================

    final List<AppRouteDefinition> routes = AppRouter.quickAccessRoutes;

    if (routes.isEmpty) {
      return const SizedBox.shrink();
    }

    // =========================================================================
    // LAYOUT RESPONSIVE
    // =========================================================================

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double maxWidth = constraints.maxWidth;

        // En présence de contraintes non finies, on utilise une colonne.
        if (!maxWidth.isFinite) {
          return _buildContent(
            context: context,
            glass: glass,
            routes: routes,
            cardWidth: null,
          );
        }

        // Une largeur nulle ne permet pas de calculer une grille valide.
        if (maxWidth <= 0) {
          return const SizedBox.shrink();
        }

        final int crossAxisCount = _calculateCrossAxisCount(
          maxWidth: maxWidth,
          itemCount: routes.length,
        );

        final double cardWidth = _calculateCardWidth(
          maxWidth: maxWidth,
          crossAxisCount: crossAxisCount,
        );

        return _buildContent(
          context: context,
          glass: glass,
          routes: routes,
          cardWidth: cardWidth,
        );
      },
    );
  }

  // ===========================================================================
  // RESPONSIVE GRID
  // ===========================================================================

  /// Calcule le nombre de colonnes en fonction de la largeur disponible.
  ///
  /// Le nombre de colonnes est limité :
  /// - à une colonne sur les très petits écrans ;
  /// - à la capacité réelle de la largeur disponible ;
  /// - au nombre de raccourcis ;
  /// - à [_maxColumns] sur les grands écrans.
  int _calculateCrossAxisCount({
    required double maxWidth,
    required int itemCount,
  }) {
    if (maxWidth < _smallMobileBreakpoint) {
      return 1;
    }

    final int availableColumns =
        ((maxWidth + _spacing) / (_minCardWidth + _spacing)).floor();

    return availableColumns.clamp(
      1,
      itemCount.clamp(1, _maxColumns),
    );
  }

  /// Calcule la largeur d'une carte en tenant compte des espacements.
  double _calculateCardWidth({
    required double maxWidth,
    required int crossAxisCount,
  }) {
    final double totalSpacing = _spacing * (crossAxisCount - 1);

    return (maxWidth - totalSpacing) / crossAxisCount;
  }

  // ===========================================================================
  // CONTENT
  // ===========================================================================

  Widget _buildContent({
    required BuildContext context,
    required GlassLayoutContext glass,
    required List<AppRouteDefinition> routes,
    required double? cardWidth,
  }) {
    final double horizontalPadding = glass.isSmallMobile ? 14.0 : 20.0;

    return GlassSurfaceContainer(
      style: glass.theme.glassStyle,
      effects: glass.effects,
      borderRadius: BorderRadius.circular(
        glass.isSmallMobile ? 14.0 : 20.0,
      ),
      padding: EdgeInsets.all(horizontalPadding),
      liftOnHover: glass.theme.enableHover,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // -------------------------------------------------------------------
          // HEADER
          // -------------------------------------------------------------------

          GlassSectionHeader(
            title: 'Quick Access',
            subtitle: '${routes.length} raccourcis disponibles',
            icon: Icons.rocket_launch_rounded,
          ),

          SizedBox(
            height: glass.isSmallMobile ? 16.0 : 24.0,
          ),

          // -------------------------------------------------------------------
          // ACTION CARDS
          // -------------------------------------------------------------------

          Wrap(
            spacing: _spacing,
            runSpacing: _runSpacing,
            children: [
              for (final AppRouteDefinition route in routes)
                SizedBox(
                  width: cardWidth,
                  child: HomeActionCard(
                    icon: route.icon,
                    title: route.title,
                    subtitle: route.subtitle,
                    onTap: () {
                      Navigator.of(context).pushNamed(route.route);
                    },
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}