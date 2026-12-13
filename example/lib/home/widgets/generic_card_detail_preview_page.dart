
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/features/favorites/models/favorite_item.dart';
import 'package:universal_glass_example/home/examples/generic_card_detail_content.dart';

/// ============================================================================
/// GENERIC CARD DETAIL PREVIEW PAGE
/// ============================================================================
///
/// Page de démonstration et de consultation de GenericCardDetail.
///
/// Fonctionnement :
/// - sans argument de navigation : affiche la démonstration de la villa ;
/// - avec un FavoriteItem : transmet le favori sélectionné à la fiche détail.
///
/// Architecture :
/// - GlassScaffold comme conteneur principal ;
/// - thème réactif via glassThemeProvider ;
/// - GlassLayoutScope pour les dimensions responsive ;
/// - SingleChildScrollView pour le défilement vertical ;
/// - GlassSurfaceContainer comme surface globale ;
/// - GenericCardDetailExample intégré sans Scaffold supplémentaire.
///
/// GenericCardDetailExample doit utiliser embedded: true afin d'éviter
/// un Scaffold imbriqué.
class GenericCardDetailPreviewPage extends ConsumerWidget {
  const GenericCardDetailPreviewPage({super.key});

  /// Récupère le favori transmis lors de l'ouverture de la route.
  ///
  /// Retourne null lorsque la page est ouverte depuis les accès rapides
  /// sans argument. Dans ce cas, la démonstration de la villa est affichée.
  FavoriteItem? _readFavorite(BuildContext context) {
    final Object? arguments = ModalRoute.of(context)?.settings.arguments;

    if (arguments is FavoriteItem) {
      return arguments;
    }

    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Écoute les changements de thème pour actualiser la page.
    final theme = ref.watch(glassThemeProvider);

    // Le favori est absent lorsque la page est ouverte comme démonstration.
    final FavoriteItem? favorite = _readFavorite(context);

    return GlassScaffold(
      title: 'Fiche détaillée',
      subtitle: favorite == null
          ? 'GENERIC CARD DETAIL'
          : favorite.title.toUpperCase(),
      showLogo: true,
      showBackButton: true,
      blur: theme.effectiveBlur,
      noise: theme.effectiveNoise,
      hideNavigation: false,
      maxWidth: 1200,
      child: Builder(
        builder: (ctx) {
          // Contexte responsive fourni par Universal Glass.
          final glass = GlassLayoutScope.of(ctx);

          final bool compact = glass.isSmallMobile || glass.isMobile;
          final double horizontalPadding = compact ? 12.0 : 24.0;

          return SingleChildScrollView(
            padding: EdgeInsets.only(
              top: glass.spacing(12.0),
              bottom: glass.spacing(24.0),
              left: glass.spacing(horizontalPadding),
              right: glass.spacing(horizontalPadding),
            ),
            child: GlassSurfaceContainer(
              role: GlassSurfaceRole.card,
              style: glass.effectiveGlassStyle,
              effects: glass.effects,
              borderRadius: BorderRadius.circular(
                glass.theme.borderRadius,
              ),
              padding: EdgeInsets.all(
                glass.spacing(compact ? 12.0 : 20.0),
              ),
              child: GenericCardDetailContent(
                favorite: favorite,
              ),
            ),
          );
        },
      ),
    );
  }
}

