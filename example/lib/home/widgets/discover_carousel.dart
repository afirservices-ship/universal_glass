
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';

import '../../features/favorites/models/favorite_item.dart';
import '../../features/favorites/providers/favorite_providers.dart';

// ============================================================================
// DISCOVER CAROUSEL
// ============================================================================

/// Carrousel de découverte de contenus.
///
/// Présente des contenus culturels, touristiques et éditoriaux à l'aide de
/// GenericCarousel et GenericCard.
///
/// La fiche détaillée utilise GenericCardDetail.
///
/// Les favoris sont gérés par FavoriteController et persistés par le
/// repository existant.
class DiscoverCarousel extends ConsumerWidget {
  const DiscoverCarousel({super.key});

  // ==========================================================================
  // CONTENTS
  // ==========================================================================

  static const List<Map<String, String>> _contents =
      <Map<String, String>>[
    <String, String>{
      'id': 'discover_burkina',
      'title': 'Découverte du Burkina',
      'subtitle': 'Culture et traditions',
      'category': 'Culture',
      'duration': '12 min',
      'location': 'Ouagadougou',
      'availability': 'Disponible',
      'views': '1 250 vues',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTd8D_ZeQAI5CVDmDbVyyL575jnt-NMKm-G5J8_rso7ng&s=10',
      'metadataLayout': 'chips',
      'description':
          'Partez à la découverte du Burkina Faso, de ses traditions, '
              'de son patrimoine culturel et de ses richesses humaines.',
    },
    <String, String>{
      'id': 'discover_nature',
      'title': 'Les merveilles de la nature',
      'subtitle': 'Voyage et paysages',
      'category': 'Nature',
      'duration': '18 min',
      'location': 'Sites naturels',
      'availability': 'Disponible',
      'views': '860 vues',
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTd8D_ZeQAI5CVDmDbVyyL575jnt-NMKm-G5J8_rso7ng&s=12',
      'metadataLayout': 'inline',
      'description':
          'Explorez les paysages naturels, les espaces préservés et '
              'les sites qui font la richesse de notre environnement.',
    },
    <String, String>{
      'id': 'discover_portraits',
      'title': 'Portraits inspirants',
      'subtitle': 'Rencontres et témoignages',
      'category': 'Portrait',
      'duration': '2 min',
      'location': 'Burkina Faso',
      'availability': 'Disponible',
      'views': '2 400 vues',
      'image': 'assets/images/home/glass_controls.jpeg',
      'metadataLayout': 'list',
      'description':
          'Découvrez les parcours de personnes inspirantes, leurs expériences, '
              'leurs idées et les projets qui contribuent à leur communauté.',
    },
    <String, String>{
      'id': 'discover_components',
      'title': 'Explorer les composants',
      'subtitle': 'Présentation des composants visuels',
      'category': 'Technologie',
      'duration': '8 min',
      'location': 'Espace numérique',
      'availability': 'Disponible',
      'views': '540 vues',
      'image': 'assets/images/home/glass_components.jpeg',
      'metadataLayout': 'grid',
      'description':
          'Explorez les composants visuels, leurs possibilités de personnalisation '
              'et les principes de conception de l’interface.',
    },
  ];

  // ==========================================================================
  // FAVORITES
  // ==========================================================================

  /// Identifiant stable, distinct des favoris d'autres catégories.
  String _favoriteId(Map<String, String> item) {
    return 'discover:${item['id']!}';
  }

  /// Convertit un contenu en élément persistant.
  FavoriteItem _toFavoriteItem(Map<String, String> item) {
    return FavoriteItem(
      id: _favoriteId(item),
      title: item['title'] ?? 'Sans titre',
      type: 'discover',
      subtitle: item['subtitle'],
      imageUrl: item['image'],
      routeName: null,
    );
  }

  /// Vérifie si un contenu figure dans les favoris.
  bool _isFavorite(
    List<FavoriteItem> favorites,
    Map<String, String> item,
  ) {
    final String id = _favoriteId(item);

    return favorites.any(
      (FavoriteItem favorite) => favorite.id == id,
    );
  }

  /// Ajoute ou retire un contenu des favoris.
  ///
  /// FavoriteController se charge de la persistance et de la mise à jour
  /// de l'état observé par Riverpod.
  Future<void> _toggleFavorite(
    WidgetRef ref,
    Map<String, String> item,
  ) async {
    try {
      await ref.read(favoriteProvider.notifier).toggle(
            _toFavoriteItem(item),
          );
    } catch (error, stackTrace) {
      debugPrint(
        'DiscoverCarousel : erreur lors de la mise à jour des favoris : $error',
      );
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  // ==========================================================================
  // CAROUSEL CONFIGURATION
  // ==========================================================================

  GenericCarouselConfig _buildConfig() {
    return GenericCarouselConfig.spacious.copyWith(
      height: 300,
      viewportFraction: 0.96,
      cardWidthFactor: 1.0,
      desktopCardWidth: 500,
      horizontalPadding: 0,
      spacing: 2,
      mobileItemMargin: EdgeInsets.zero,
      inactiveScale: 1.0,
      showDots: true,
      autoPlay: true,
    );
  }

  // ==========================================================================
  // CARD EFFECTS
  // ==========================================================================

  /// Conserve les effets visuels de la version originale.
  CardEffects _buildCardEffects() {
    return CardEffectsPreset.minimal.copyWith(
      hover: const CardHoverEffect(
        enabled: true,
        scale: 1.025,
        translateY: -4,
        tilt: 0.008,
        elevation: 8,
      ),
      glow: const CardGlowEffect(
        enabled: true,
        intensity: 0.18,
        blurRadius: 18,
        spreadRadius: 1,
      ),
      shadow: const CardShadowEffect(
        enabled: true,
        blurRadius: 16,
        spreadRadius: 0,
        offset: Offset(0, 6),
        elevation: 5,
      ),
      animation: CardAnimationConfig.expressive.copyWith(
        hover: CardAnimationSpec.slow,
        scale: CardAnimationSpec.standard,
        translation: CardAnimationSpec.standard,
        tilt: CardAnimationSpec.fast,
        glow: CardAnimationSpec.standard,
        shadow: CardAnimationSpec.standard,
        border: CardAnimationSpec.fast,
      ),
    );
  }

  // ==========================================================================
  // CATEGORY
  // ==========================================================================

  IconData _resolveCategoryIcon(String? category) {
    switch (category?.toLowerCase()) {
      case 'culture':
        return Icons.museum_outlined;

      case 'nature':
        return Icons.landscape_outlined;

      case 'portrait':
        return Icons.person_outline_rounded;

      case 'technologie':
        return Icons.devices_outlined;

      default:
        return Icons.article_outlined;
    }
  }

  // ==========================================================================
  // METADATA LAYOUT
  // ==========================================================================

  CardMetadataLayout _resolveMetadataLayout(String? value) {
    switch (value) {
      case 'list':
        return CardMetadataLayout.list;

      case 'chips':
        return CardMetadataLayout.chips;

      case 'grid':
        return CardMetadataLayout.grid;

      case 'inline':
      default:
        return CardMetadataLayout.inline;
    }
  }

  // ==========================================================================
  // METADATA
  // ==========================================================================

  List<CardMetadata> _buildMetadata(Map<String, String> item) {
    final List<CardMetadata> metadata = <CardMetadata>[];

    void addMetadata({
      required String key,
      required String label,
      required IconData icon,
    }) {
      final String? value = item[key];

      if (value == null || value.trim().isEmpty) {
        return;
      }

      metadata.add(
        CardMetadata(
          label: label,
          value: value,
          icon: icon,
        ),
      );
    }

    addMetadata(
      key: 'duration',
      label: 'Durée',
      icon: Icons.schedule_outlined,
    );

    addMetadata(
      key: 'location',
      label: 'Lieu',
      icon: Icons.location_on_outlined,
    );

    addMetadata(
      key: 'availability',
      label: 'Disponibilité',
      icon: Icons.check_circle_outline_rounded,
    );

    addMetadata(
      key: 'views',
      label: 'Vues',
      icon: Icons.visibility_outlined,
    );

    return metadata;
  }

  // ==========================================================================
  // DETAIL SECTIONS
  // ==========================================================================

  List<CardDetailSection> _buildDetailSections(
    Map<String, String> item,
  ) {
    final List<CardDetailSection> sections = <CardDetailSection>[];

    final String? location = item['location'];
    final String? availability = item['availability'];

    if (location != null && location.trim().isNotEmpty) {
      sections.add(
        CardDetailSection(
          title: 'Localisation',
          icon: Icons.location_on_outlined,
          description: location,
          initiallyExpanded: true,
        ),
      );
    }

    if (availability != null && availability.trim().isNotEmpty) {
      sections.add(
        CardDetailSection(
          title: 'Disponibilité',
          icon: Icons.event_available_outlined,
          description: availability,
          initiallyExpanded: true,
        ),
      );
    }

    return sections;
  }

  // ==========================================================================
  // DETAIL NAVIGATION
  // ==========================================================================

  void _openDetail(
    BuildContext context,
    WidgetRef ref,
    Map<String, String> item,
  ) {
    final String title = item['title'] ?? 'Sans titre';
    final String image = item['image'] ?? '';

    // Lit l'état actuel au moment de l'ouverture de la fiche.
    final List<FavoriteItem> favorites = ref.read(favoriteProvider);
    final bool isFavorite = _isFavorite(favorites, item);

    final List<CardDetailImage> images = image.trim().isEmpty
        ? const <CardDetailImage>[]
        : <CardDetailImage>[
            CardDetailImage(
              source: image,
              caption: title,
              description: item['subtitle'],
              fit: BoxFit.cover,
              alignment: Alignment.center,
              semanticLabel: title,
            ),
          ];

    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext routeContext) {
          return GenericCardDetail(
            appBarTitle: 'Détails du contenu',
            title: title,
            subtitle: item['subtitle'],
            category: item['category'],
            categoryIcon: _resolveCategoryIcon(item['category']),
            supportingText: item['duration'],
            description: item['description'],
            images: images,
            metadata: _buildMetadata(item),
            metadataLayout: _resolveMetadataLayout(
              item['metadataLayout'],
            ),
            sections: _buildDetailSections(item),

            // Actions de la fiche.
            onShare: () => _shareContent(item),
            onFavorite: () => _toggleFavorite(ref, item),
            isFavorite: isFavorite,

            // Affichage.
            showGallery: true,
            showHeader: true,
            showMetadata: true,
            showMetadataTitle: true,
            showDescription: true,
            showActions: true,
            showShare: true,
            showFavorite: true,
            showBack: true,
            showGalleryNavigation: true,
            showGalleryCounter: true,
            showGalleryCaption: true,
            galleryHeight: 360,
            maxContentWidth: 1100,
          );
        },
      ),
    );
  }

  // ==========================================================================
  // BUBBLE ACTIONS
  // ==========================================================================

  List<CardBubbleAction> _buildBubbleActions(
    BuildContext context,
    WidgetRef ref,
    Map<String, String> item,
    bool isFavorite,
  ) {
    return <CardBubbleAction>[
      CardBubbleAction(
        icon: isFavorite
            ? Icons.favorite_rounded
            : Icons.favorite_border_rounded,
        tooltip: isFavorite
            ? 'Retirer des favoris'
            : 'Ajouter aux favoris',
        semanticLabel: isFavorite
            ? 'Retirer des favoris'
            : 'Ajouter aux favoris',
        onPressed: () => _toggleFavorite(ref, item),
      ),
      CardBubbleAction(
        icon: Icons.visibility_rounded,
        tooltip: 'Aperçu',
        semanticLabel: 'Aperçu du contenu',
        onPressed: () => _openDetail(context, ref, item),
      ),
      CardBubbleAction(
        icon: Icons.more_horiz_rounded,
        tooltip: 'Plus d’options',
        semanticLabel: 'Plus d’options',
        onPressed: () => _showMoreOptions(context, ref, item),
      ),
    ];
  }

  // ==========================================================================
  // MORE OPTIONS
  // ==========================================================================

  void _showMoreOptions(
    BuildContext context,
    WidgetRef ref,
    Map<String, String> item,
  ) {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        final List<FavoriteItem> favorites = ref.read(favoriteProvider);
        final bool isFavorite = _isFavorite(favorites, item);

        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.info_outline_rounded),
                title: const Text('Voir les détails'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _openDetail(context, ref, item);
                },
              ),
              ListTile(
                leading: Icon(
                  isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                ),
                title: Text(
                  isFavorite
                      ? 'Retirer des favoris'
                      : 'Ajouter aux favoris',
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _toggleFavorite(ref, item);
                },
              ),
              ListTile(
                leading: const Icon(Icons.share_outlined),
                title: const Text('Partager'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _shareContent(item);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // ==========================================================================
  // ACTION HANDLERS
  // ==========================================================================

  /// Point d'intégration pour le partage.
  ///
  /// À connecter au service de partage de l'application.
  void _shareContent(Map<String, String> item) {
    debugPrint('Partager : ${item['title']}');
  }

  // ==========================================================================
  // CARD BUILDER
  // ==========================================================================

  Widget _buildCard(
    BuildContext context,
    WidgetRef ref,
    Map<String, String> item,
    CardEffects cardEffects,
    List<FavoriteItem> favorites,
  ) {
    final bool isFavorite = _isFavorite(favorites, item);

    return GenericCard(
      imageUrl: item['image'],
      title: item['title'] ?? 'Sans titre',
      subtitle: item['subtitle'],
      category: item['category'],
      duration: item['duration'],
      effects: cardEffects,

      // Les métadonnées complètes sont affichées dans la fiche.
      showMetadata: false,
      metadata: const <CardMetadata>[],

      // Les actions flottantes utilisent l'état réel des favoris.
      bubbleActions: _buildBubbleActions(
        context,
        ref,
        item,
        isFavorite,
      ),

      // Ouverture de la fiche détaillée.
      onTap: () => _openDetail(context, ref, item),
    );
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(
    BuildContext context,
    WidgetRef ref,
  ) {
    // L'écoute de Riverpod actualise les icônes après une modification
    // des favoris, y compris lorsque la modification vient d'une autre page.
    final List<FavoriteItem> favorites = ref.watch(favoriteProvider);

    final CardEffects cardEffects = _buildCardEffects();

    return GenericCarousel<Map<String, String>>(
      title: 'À découvrir',
      items: _contents,
      config: _buildConfig(),
      showNavigationForSingleItem: true,
      transform: GlassControlTransform.busseau(),

      // La signature attend deux paramètres : l'élément et son index.
      onItemTap: (Map<String, String> item, int index) {
        _openDetail(context, ref, item);
      },

      // Construction des cartes.
      itemBuilder: (
        BuildContext context,
        Map<String, String> item,
        int index,
      ) {
        return _buildCard(
          context,
          ref,
          item,
          cardEffects,
          favorites,
        );
      },
    );
  }
}

