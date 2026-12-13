
import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

// ============================================================================
// CONTENT DETAIL PAGE
// ============================================================================

/// Page de présentation détaillée d'un contenu.
///
/// Cette classe conserve l'ancienne API de ContentDetailPage tout en déléguant
/// l'affichage à GenericCardDetail.
///
/// Elle peut présenter :
/// - un contenu culturel ;
/// - une découverte touristique ;
/// - un reportage ou un portrait ;
/// - une démonstration technique ;
/// - un contenu éditorial ;
// ignore: unintended_html_in_doc_comment
/// - tout autre contenu représenté par une Map<String, String>.
///
/// Exemple d'ouverture :
///
/// ```dart
/// Navigator.of(context).push(
///   MaterialPageRoute<void>(
///     builder: (_) => ContentDetailPage(
///       content: item,
///       onShare: () {
///         // Implémenter le partage.
///       },
///       onFavorite: () {
///         // Gérer les favoris.
///       },
///     ),
///   ),
/// );
/// ```
///
/// Clés reconnues :
/// - title
/// - subtitle
/// - category
/// - duration
/// - image
/// - location
/// - availability
/// - views
/// - description
///
/// Les autres clés sont facultatives.
class ContentDetailPage extends StatelessWidget {
  const ContentDetailPage({
    super.key,
    required this.content,
    this.metadataLayout = CardMetadataLayout.grid,
    this.onShare,
    this.onFavorite,
    this.onBack,
    this.isFavorite = false,
  });

  // ==========================================================================
  // PARAMETERS
  // ==========================================================================

  /// Données du contenu sélectionné.
  final Map<String, String> content;

  /// Disposition des métadonnées.
  ///
  /// Valeurs disponibles :
  /// - [CardMetadataLayout.inline]
  /// - [CardMetadataLayout.list]
  /// - [CardMetadataLayout.chips]
  /// - [CardMetadataLayout.grid]
  final CardMetadataLayout metadataLayout;

  /// Action facultative de partage.
  final VoidCallback? onShare;

  /// Action facultative de changement de favori.
  final VoidCallback? onFavorite;

  /// Action facultative de retour.
  final VoidCallback? onBack;

  /// État du favori.
  final bool isFavorite;

  // ==========================================================================
  // DATA HELPERS
  // ==========================================================================

  /// Retourne une valeur nettoyée ou une valeur de remplacement.
  String _value(
    String key, [
    String fallback = 'Non renseigné',
  ]) {
    final String? value = content[key];

    if (value == null || value.trim().isEmpty) {
      return fallback;
    }

    return value.trim();
  }

  /// Titre principal.
  String get _title => _value('title', 'Contenu sans titre');

  /// Sous-titre.
  String get _subtitle => _value(
        'subtitle',
        'Découvrez ce contenu.',
      );

  /// Catégorie.
  String get _category => _value('category', 'Découverte');

  /// Description.
  ///
  /// Si aucune description n'est fournie, le sous-titre est utilisé comme
  /// solution de remplacement.
  String get _description => _value('description', _subtitle);

  /// Source de l'image principale.
  String? get _imageSource {
    final String? source = content['image']?.trim();

    if (source == null || source.isEmpty) {
      return null;
    }

    return source;
  }

  /// Vérifie si le contenu est disponible.
  bool get _isAvailable {
    final String status = _value('availability', '').toLowerCase();

    return status == 'disponible' ||
        status == 'available' ||
        status == 'actif';
  }

  // ==========================================================================
  // CATEGORY
  // ==========================================================================

  /// Associe une icône à la catégorie.
  IconData get _categoryIcon {
    switch (_category.toLowerCase()) {
      case 'culture':
        return Icons.museum_outlined;

      case 'nature':
        return Icons.landscape_outlined;

      case 'portrait':
        return Icons.person_outline_rounded;

      case 'technologie':
        return Icons.devices_outlined;

      default:
        return Icons.explore_outlined;
    }
  }

  // ==========================================================================
  // METADATA
  // ==========================================================================

  /// Construit les métadonnées du contenu.
  List<CardMetadata> _buildMetadata() {
    return <CardMetadata>[
      CardMetadata(
        icon: Icons.location_on_outlined,
        label: 'Lieu',
        value: _value('location'),
      ),
      CardMetadata(
        icon: Icons.visibility_outlined,
        label: 'Vues',
        value: _value('views', '0 vue'),
      ),
      CardMetadata(
        icon: Icons.schedule_outlined,
        label: 'Durée',
        value: _value('duration', 'Durée non renseignée'),
      ),
      CardMetadata(
        icon: _isAvailable
            ? Icons.check_circle_outline_rounded
            : Icons.info_outline_rounded,
        label: 'Disponibilité',
        value: _value('availability'),
        valueColor: _isAvailable
            ? Colors.green.shade700
            : Colors.orange.shade800,
        isBadge: true,
      ),
    ];
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final String? imageSource = _imageSource;

    return GenericCardDetail(
      // ----------------------------------------------------------------------
      // HEADER
      // ----------------------------------------------------------------------

      appBarTitle: 'Détails du contenu',
      title: _title,
      subtitle: _subtitle,
      category: _category,
      categoryIcon: _categoryIcon,
      supportingText: _value('duration', ''),
      description: _description,

      // ----------------------------------------------------------------------
      // GALLERY
      // ----------------------------------------------------------------------

      images: imageSource == null
          ? const <CardDetailImage>[]
          : <CardDetailImage>[
              CardDetailImage(
                source: imageSource,
                caption: _title,
                description: _subtitle,
                semanticLabel: _title,
              ),
            ],

      showGallery: true,
      galleryHeight: 360,
      showGalleryNavigation: true,
      showGalleryCounter: true,
      showGalleryCaption: true,

      // ----------------------------------------------------------------------
      // METADATA
      // ----------------------------------------------------------------------

      metadata: _buildMetadata(),
      metadataLayout: metadataLayout,
      showMetadata: true,
      showMetadataTitle: true,

      // ----------------------------------------------------------------------
      // ACTIONS
      // ----------------------------------------------------------------------

      onShare: onShare,
      onFavorite: onFavorite,
      onBack: onBack,
      isFavorite: isFavorite,

      showActions: true,
      showShare: true,
      showFavorite: true,
      showBack: true,

      // ----------------------------------------------------------------------
      // LAYOUT
      // ----------------------------------------------------------------------

      showAppBar: true,
      showHeader: true,
      showDescription: true,
      maxContentWidth: 1100,
      contentPadding: const EdgeInsets.fromLTRB(
        20,
        24,
        20,
        36,
      ),
    );
  }
}

