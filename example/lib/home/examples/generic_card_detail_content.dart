
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/core/card_detail/card_detail_bullet_icon_resolver.dart';
import 'package:universal_glass_example/features/favorites/models/favorite_detail.dart';
import 'package:universal_glass_example/features/favorites/models/favorite_item.dart';
import 'package:universal_glass_example/features/favorites/providers/favorite_providers.dart';
import 'package:universal_glass_example/models/villa_spec_model.dart';
import 'package:universal_glass_example/real_estate/mappers/villa_card_detail_mapper.dart';
import 'package:universal_glass_example/services/villa_service.dart';

/// ============================================================================
/// GENERIC CARD DETAIL CONTENT
/// ============================================================================
///
/// Fiche détaillée dynamique d'une villa.
///
/// Sources :
/// - VillaService : chargement du catalogue JSON.
/// - VillaSpecModel : modèle du catalogue.
/// - VillaCardDetailMapper : conversion en CardDetailConfig.
/// - FavoriteItem : affichage d'un favori existant.
///
/// Le widget reste intégré au scaffold parent grâce à embedded: true.
///
/// Fichier :
/// example/lib/home/examples/generic_card_detail_content.dart
/// ============================================================================

class GenericCardDetailContent extends ConsumerStatefulWidget {
  const GenericCardDetailContent({
    super.key,
    this.favorite,
    this.villaCode = 'F4_STANDARD',
  });

  /// Favori transmis par la navigation.
  ///
  /// Lorsqu'il est fourni, la fiche est construite à partir du favori et
  /// le catalogue n'est pas nécessaire pour afficher ses données.
  final FavoriteItem? favorite;

  /// Code du type de villa à afficher depuis le catalogue.
  ///
  /// Exemples :
  /// - F2_SOCIAL
  /// - F3_SOCIAL
  /// - F3_STANDARD
  /// - F4_STANDARD
  /// - F3_LUXE
  /// - F4_LUXE
  final String villaCode;

  @override
  ConsumerState<GenericCardDetailContent> createState() =>
      _GenericCardDetailContentState();
}

class _GenericCardDetailContentState
    extends ConsumerState<GenericCardDetailContent> {
  // ==========================================================================
  // CHARGEMENT DU CATALOGUE
  // ==========================================================================

  late Future<VillaSpecModel> _catalogFuture;

  @override
  void initState() {
    super.initState();
    _catalogFuture = VillaService.loadLocal();
  }

  @override
  void didUpdateWidget(covariant GenericCardDetailContent oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Le catalogue n'est pas rechargé lorsque seul le code de villa change :
    // le même catalogue permet de sélectionner un autre type.
    //
    // Le changement de favori ne nécessite pas non plus de rechargement.
  }

  /// Relance le chargement du catalogue.
  void _reloadCatalog() {
    setState(() {
      _catalogFuture = VillaService.loadLocal();
    });
  }

  // ==========================================================================
  // RÉSOLUTION DES ICÔNES
  // ==========================================================================

  final CardDetailBulletIconResolver _bulletIconResolver =
      CardDetailBulletIconResolver(
    customRules: <CardDetailBulletIconRule>[
      CardDetailBulletIconRule(
        keywords: <String>['chambre', 'chambres'],
        icon: Icons.bedroom_parent,
      ),
      CardDetailBulletIconRule(
        keywords: <String>['salon', 'salle à manger'],
        icon: Icons.weekend,
      ),
      CardDetailBulletIconRule(
        keywords: <String>['cuisine'],
        icon: Icons.kitchen,
      ),
      CardDetailBulletIconRule(
        keywords: <String>[
          'toilette',
          'toilettes',
          'salle d’eau',
          'salle d eau',
        ],
        icon: Icons.bathtub,
      ),
      CardDetailBulletIconRule(
        keywords: <String>['cour extérieure', 'cour exterieure'],
        icon: Icons.yard,
      ),
      CardDetailBulletIconRule(
        keywords: <String>[
          'paiement',
          'échéancier',
          'echeancier',
          'contrat',
          'crédit bancaire',
          'credit bancaire',
          'apport',
          'cash',
          'remise',
        ],
        icon: Icons.payments,
      ),
      CardDetailBulletIconRule(
        keywords: <String>['document', 'documents'],
        icon: Icons.description,
      ),
      CardDetailBulletIconRule(
        keywords: <String>['disponible', 'disponibilité'],
        icon: Icons.check_circle,
      ),
      CardDetailBulletIconRule(
        keywords: <String>[
          'carrelage',
          'dallage',
          'plafond',
          'peinture',
          'ouverture',
          'clôture',
          'cloture',
          'plomberie',
          'électrique',
        ],
        icon: Icons.construction,
      ),
      CardDetailBulletIconRule(
        keywords: <String>['zone', 'bassem', 'bassinko', 'saaba'],
        icon: Icons.location_on,
      ),
    ],
  );

  // ==========================================================================
  // IDENTITÉ DU FAVORI
  // ==========================================================================

  static const String _favoriteType = 'property';

  /// Construit un identifiant stable à partir du code du catalogue.
  ///
  /// La normalisation évite de créer plusieurs favoris pour un même modèle
  /// lorsque son code varie uniquement par la casse ou les espaces externes.
  String _favoriteIdFor(VillaType villa) {
    return 'property:${villa.code.trim().toLowerCase()}';
  }

  /// Convertit la configuration de la villa en favori.
  FavoriteItem _buildVillaFavorite({
    required VillaType villa,
    required CardDetailConfig config,
  }) {
    final List<FavoriteDetail> details = config.metadata
        .where((metadata) => metadata.hasLabel && metadata.hasValue)
        .map(
          (metadata) => FavoriteDetail(
            label: metadata.label!.trim(),
            value: metadata.value.trim(),
            icon: metadata.resolvedIcon,
            color: metadata.valueColor ??
                metadata.backgroundColor ??
                metadata.labelColor,
          ),
        )
        .toList(growable: false);

    final String? image = villa.image?.trim();

    final String? imagePath = image == null || image.isEmpty
        ? null
        : image.startsWith('asset:')
            ? image.substring('asset:'.length)
            : image;

    return FavoriteItem(
      id: _favoriteIdFor(villa),
      title: villa.label,
      type: _favoriteType,
      subtitle: villa.category,
      imageUrl: imagePath,
      details: details,
    );
  }

  // ==========================================================================
  // ACTIONS
  // ==========================================================================

  /// Déclenche le partage.
  ///
  /// À connecter ultérieurement à la fonctionnalité de partage réelle.
  void _shareItem(String title) {
    _showMessage('Partage de « $title » à connecter.');
  }

  /// Ajoute ou retire un élément des favoris.
  Future<void> _toggleFavorite(FavoriteItem favorite) async {
    final List<FavoriteItem> currentFavorites = ref.read(favoriteProvider);

    final bool wasFavorite = currentFavorites.any(
      (FavoriteItem item) => item.id == favorite.id,
    );

    try {
      await ref.read(favoriteProvider.notifier).toggle(favorite);

      if (!mounted) return;

      _showMessage(
        wasFavorite
            ? 'Élément retiré des favoris.'
            : 'Élément ajouté aux favoris.',
      );
    } catch (error, stackTrace) {
      debugPrint('Erreur lors de la modification des favoris : $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      _showMessage('Impossible de modifier les favoris. Réessayez.');
    }
  }

  /// Affiche un message dans le scaffold parent.
  void _showMessage(String message) {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // ==========================================================================
  // CONFIGURATION DES FAVORIS EXISTANTS
  // ==========================================================================

  /// Convertit un favori existant en configuration de fiche détaillée.
  CardDetailConfig _buildFavoriteConfig(FavoriteItem favorite) {
    final List<CardDetailMetadataConfig> metadata = favorite.details
        .map(
          (FavoriteDetail detail) => CardDetailMetadataConfig(
            label: detail.label,
            value: detail.value,
            valueColor: detail.color,
          ),
        )
        .toList(growable: false);

    final String? imagePath = favorite.imageUrl?.trim();

    final List<CardDetailImage> images =
        imagePath != null && imagePath.isNotEmpty
            ? <CardDetailImage>[
                CardDetailImage(
                  source: imagePath,
                  caption: favorite.title,
                  semanticLabel: favorite.title,
                  fit: BoxFit.cover,
                ),
              ]
            : const <CardDetailImage>[];

    return CardDetailConfig(
      title: favorite.title,
      appBarTitle: 'Détails',
      subtitle: favorite.subtitle,
      showAppBar: false,
      showGallery: images.isNotEmpty,
      showHeader: true,
      showMetadata: metadata.isNotEmpty,
      showMetadataTitle: metadata.isNotEmpty,
      showDescription: false,
      showActions: true,
      showShare: true,
      showFavorite: true,
      showBack: false,
      showGalleryNavigation: images.length > 1,
      showGalleryCounter: images.length > 1,
      showGalleryCaption: true,
      showGalleryDescription: false,
      images: images,
      metadata: metadata,
    );
  }

  // ==========================================================================
  // AFFICHAGE DES ÉTATS ASYNCHRONES
  // ==========================================================================

  /// Affiche l'indicateur de chargement.
  Widget _buildLoading() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: CircularProgressIndicator(),
      ),
    );
  }

  /// Affiche une erreur de chargement avec possibilité de réessayer.
  Widget _buildError(Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.cloud_off_rounded, size: 42),
            const SizedBox(height: 12),
            const Text(
              'Impossible de charger le catalogue des villas.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _reloadCatalog,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }

  /// Affiche un message si le code de villa demandé est introuvable.
  Widget _buildVillaNotFound() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.home_work_outlined, size: 42),
            const SizedBox(height: 12),
            Text(
              'Villa introuvable : ${widget.villaCode}',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Vérifiez le code fourni et sa présence dans assets/json/villas.json.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _reloadCatalog,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Recharger le catalogue'),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // CONSTRUCTION DE LA FICHE
  // ==========================================================================

  /// Construit la fiche d'un favori transmis par la navigation.
  Widget _buildFavoriteDetail(FavoriteItem favorite) {
    final CardDetailConfig config = _buildFavoriteConfig(favorite);

    final List<FavoriteItem> favorites = ref.watch(favoriteProvider);

    final bool isFavorite = favorites.any(
      (FavoriteItem item) => item.id == favorite.id,
    );

    return GenericCardDetail(
      title: config.title,
      config: config,
      bulletIconResolver: _bulletIconResolver.resolve,
      embedded: true,
      showAppBar: false,
      isFavorite: isFavorite,
      onFavorite: () => _toggleFavorite(favorite),
      onShare: () => _shareItem(favorite.title),
      contentPadding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
    );
  }

  /// Construit la fiche à partir du catalogue et du modèle de villa sélectionné.
  Widget _buildVillaDetail({
    required VillaSpecModel catalog,
    required VillaType villa,
  }) {
    final CardDetailConfig config = VillaCardDetailMapper.toConfig(
      catalog: catalog,
      villa: villa,
    );

    final FavoriteItem villaFavorite = _buildVillaFavorite(
      villa: villa,
      config: config,
    );

    final List<FavoriteItem> favorites = ref.watch(favoriteProvider);

    final bool isFavorite = favorites.any(
      (FavoriteItem item) => item.id == villaFavorite.id,
    );

    return GenericCardDetail(
      title: config.title,
      config: config,
      bulletIconResolver: _bulletIconResolver.resolve,
      embedded: true,
      showAppBar: false,
      isFavorite: isFavorite,
      onFavorite: () => _toggleFavorite(villaFavorite),
      onShare: () => _shareItem(villa.label),
      contentPadding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
    );
  }

  // ==========================================================================
  // CONSTRUCTION PRINCIPALE
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    // Si un favori a été transmis par la navigation, il reste prioritaire.
    final FavoriteItem? selectedFavorite = widget.favorite;

    if (selectedFavorite != null) {
      return _buildFavoriteDetail(selectedFavorite);
    }

    return FutureBuilder<VillaSpecModel>(
      future: _catalogFuture,
      builder: (BuildContext context, AsyncSnapshot<VillaSpecModel> snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return _buildLoading();
        }

        if (snapshot.hasError) {
          return _buildError(snapshot.error!);
        }

        final VillaSpecModel? catalog = snapshot.data;

        if (catalog == null) {
          return _buildError(
            StateError('Le service a retourné un catalogue vide.'),
          );
        }

        final VillaType? villa = VillaCardDetailMapper.findVillaByCode(
          catalog: catalog,
          code: widget.villaCode,
        );

        if (villa == null) {
          return _buildVillaNotFound();
        }

        return _buildVillaDetail(
          catalog: catalog,
          villa: villa,
        );
      },
    );
  }
}

