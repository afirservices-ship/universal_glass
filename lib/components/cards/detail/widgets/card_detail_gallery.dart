import 'package:flutter/material.dart';
import 'package:universal_glass/components/cards/detail/widgets/card_detail_gallery_fullscreen.dart';

import '../models/card_detail_image.dart';

// ============================================================================
// CARD DETAIL GALLERY
// ============================================================================

/// Galerie d'images destinée à [GenericCardDetail].
///
/// Fonctionnalités :
/// - images locales et distantes ;
/// - navigation entre les images ;
/// - compteur de position ;
/// - légende et description facultatives ;
/// - gestion du chargement et des erreurs ;
/// - navigation tactile configurable.
///
/// Exemple :
///
/// `dart
/// CardDetailGallery(
// ignore: unintended_html_in_doc_comment
///   images: const <CardDetailImage>[
///     CardDetailImage(
///       source: 'assets/images/villa_1.jpg',
///       caption: 'Façade principale',
///     ),
///     CardDetailImage(
///       source: 'assets/images/villa_2.jpg',
///       caption: 'Salon',
///     ),
///     CardDetailImage(
///       source: 'https://example.com/villa_3.jpg',
///       caption: 'Jardin',
///     ),
///   ],
///   height: 360,
///   fit: BoxFit.cover,
///   onImageChanged: (int index) {
///     debugPrint('Image sélectionnée : $index');
///   },
/// )
/// `
///
/// Les assets locaux doivent être déclarés dans le `pubspec.yaml`
/// de l'application cliente.
class CardDetailGallery extends StatefulWidget {
  const CardDetailGallery({
    super.key,
    required this.images,
    this.height = 360,
    this.borderRadius = 24,
    this.showNavigation = true,
    this.showCounter = true,
    this.showCaption = true,
    this.showDescription = false,
    this.enableSwipe = true,
    this.fit = BoxFit.cover,
    this.backgroundColor,
    this.onImageChanged,
  }) : assert(height > 0),
       assert(borderRadius >= 0);

  /// Liste des images à afficher.
  final List<CardDetailImage> images;

  /// Hauteur de la galerie en pixels logiques.
  final double height;

  /// Rayon des coins de la galerie.
  final double borderRadius;

  /// Affiche les boutons précédent et suivant.
  final bool showNavigation;

  /// Affiche le compteur de position.
  final bool showCounter;

  /// Affiche la légende de l'image courante.
  final bool showCaption;

  /// Affiche la description de l'image courante.
  final bool showDescription;

  /// Autorise la navigation par balayage horizontal.
  final bool enableSwipe;

  /// Ajustement par défaut des images.
  ///
  /// La propriété [CardDetailImage.fit] est prioritaire lorsqu'elle
  /// définit un ajustement spécifique.
  final BoxFit fit;

  /// Couleur de fond pendant le chargement ou en cas d'erreur.
  final Color? backgroundColor;

  /// Appelé lorsque l'index de l'image change.
  ///
  /// L'index transmis commence à zéro.
  final ValueChanged<int>? onImageChanged;

  @override
  State<CardDetailGallery> createState() => _CardDetailGalleryState();
}

class _CardDetailGalleryState extends State<CardDetailGallery> {
  late final PageController _pageController;

  int _currentIndex = 0;

  /// Images dont la source est exploitable.
  List<CardDetailImage> get _validImages {
    return widget.images
        .where((CardDetailImage image) => !image.isEmpty)
        .toList(growable: false);
  }

  /// Image actuellement sélectionnée.
  CardDetailImage? get _currentImage {
    final List<CardDetailImage> images = _validImages;

    if (images.isEmpty || _currentIndex < 0 || _currentIndex >= images.length) {
      return null;
    }

    return images[_currentIndex];
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void didUpdateWidget(covariant CardDetailGallery oldWidget) {
    super.didUpdateWidget(oldWidget);

    final List<CardDetailImage> oldImages = oldWidget.images
        .where((CardDetailImage image) => !image.isEmpty)
        .toList(growable: false);

    final List<CardDetailImage> newImages = _validImages;

    if (oldImages.length == newImages.length &&
        identical(oldWidget.images, widget.images)) {
      return;
    }

    // Si possible, conserver la source de l'image actuellement affichée.
    final String? currentSource =
        oldImages.isNotEmpty &&
            _currentIndex >= 0 &&
            _currentIndex < oldImages.length
        ? oldImages[_currentIndex].source
        : null;

    int nextIndex = 0;

    if (currentSource != null && newImages.isNotEmpty) {
      final int matchingIndex = newImages.indexWhere(
        (CardDetailImage image) => image.source == currentSource,
      );

      if (matchingIndex >= 0) {
        nextIndex = matchingIndex;
      } else {
        nextIndex = _currentIndex.clamp(0, newImages.length - 1).toInt();
      }
    }

    _currentIndex = nextIndex;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_pageController.hasClients) {
        return;
      }

      final int count = _validImages.length;

      if (count == 0) {
        return;
      }

      final int safeIndex = _currentIndex.clamp(0, count - 1).toInt();

      if (_pageController.page?.round() != safeIndex) {
        _pageController.jumpToPage(safeIndex);
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // ==========================================================================
  // NAVIGATION
  // ==========================================================================

  /// Affiche l'image précédente.
  void _showPrevious() {
    if (_currentIndex <= 0 || !_pageController.hasClients) {
      return;
    }

    _pageController.previousPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeInOut,
    );
  }

  /// Affiche l'image suivante.
  void _showNext() {
    if (_currentIndex >= _validImages.length - 1 ||
        !_pageController.hasClients) {
      return;
    }

    _pageController.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeInOut,
    );
  }

  /// Met à jour l'index après le changement de page.
  void _handlePageChanged(int index) {
    if (index == _currentIndex) {
      return;
    }

    setState(() {
      _currentIndex = index;
    });

    widget.onImageChanged?.call(index);
  }



/// Ouvre la galerie en plein écran à partir de l'image sélectionnée.
///
/// Au retour, conserve la dernière image consultée dans la galerie intégrée.
Future<void> _openFullscreen(int index) async {
  final List<CardDetailImage> images = _validImages;

  if (images.isEmpty || index < 0 || index >= images.length) {
    return;
  }

  final int? selectedIndex = await Navigator.of(context).push<int>(
    MaterialPageRoute<int>(
      builder: (BuildContext context) {
        return CardDetailGalleryFullscreen(
          images: images,
          initialIndex: index,
          fit: widget.fit,
          showCounter: widget.showCounter,
          showCaption: widget.showCaption,
          showDescription: widget.showDescription,
        );
      },
    ),
  );

  if (!mounted || selectedIndex == null) {
    return;
  }

  final int safeIndex = selectedIndex.clamp(0, images.length - 1).toInt();

  setState(() {
    _currentIndex = safeIndex;
  });

  if (_pageController.hasClients) {
    _pageController.jumpToPage(safeIndex);
  }

  widget.onImageChanged?.call(safeIndex);
}


  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final List<CardDetailImage> images = _validImages;
    final CardDetailImage? currentImage = _currentImage;

    return SizedBox(
      width: double.infinity,
      height: widget.height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            // ----------------------------------------------------------------
            // GALERIE
            // ----------------------------------------------------------------
            if (images.isEmpty)
              _buildPlaceholder(context)
            else
              PageView.builder(
                controller: _pageController,
                physics: widget.enableSwipe
                    ? const PageScrollPhysics()
                    : const NeverScrollableScrollPhysics(),
                itemCount: images.length,
                onPageChanged: _handlePageChanged,
                itemBuilder: (BuildContext context, int index) {
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _openFullscreen(index),
                    child: _buildImage(context, images[index]),
                  );
                },
              ),

            // ----------------------------------------------------------------
            // DÉGRADÉ DE LISIBILITÉ
            // ----------------------------------------------------------------
            if (images.isNotEmpty)
              const Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[
                          Color(0x22000000),
                          Colors.transparent,
                          Color(0xB8000000),
                        ],
                        stops: <double>[0, 0.48, 1],
                      ),
                    ),
                  ),
                ),
              ),

            // ----------------------------------------------------------------
            // IMAGE PRÉCÉDENTE
            // ----------------------------------------------------------------
            if (widget.showNavigation && images.length > 1 && _currentIndex > 0)
              Positioned(
                left: 12,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _buildNavigationButton(
                    context,
                    icon: Icons.chevron_left_rounded,
                    tooltip: 'Image précédente',
                    onPressed: _showPrevious,
                  ),
                ),
              ),

            // ----------------------------------------------------------------
            // IMAGE SUIVANTE
            // ----------------------------------------------------------------
            if (widget.showNavigation &&
                images.length > 1 &&
                _currentIndex < images.length - 1)
              Positioned(
                right: 12,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _buildNavigationButton(
                    context,
                    icon: Icons.chevron_right_rounded,
                    tooltip: 'Image suivante',
                    onPressed: _showNext,
                  ),
                ),
              ),

            // ----------------------------------------------------------------
            // COMPTEUR
            // ----------------------------------------------------------------
            if (widget.showCounter && images.isNotEmpty)
              Positioned(
                top: 16,
                right: 16,
                child: _buildCounter(
                  current: _currentIndex + 1,
                  total: images.length,
                ),
              ),

            // ----------------------------------------------------------------
            // LÉGENDE ET DESCRIPTION
            // ----------------------------------------------------------------
            if (currentImage != null &&
                ((widget.showCaption &&
                        (currentImage.caption?.trim().isNotEmpty ?? false)) ||
                    (widget.showDescription &&
                        (currentImage.description?.trim().isNotEmpty ??
                            false))))
              Positioned(
                left: 20,
                right: 20,
                bottom: 20,
                child: _buildImageInformation(context, image: currentImage),
              ),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // IMAGE
  // ==========================================================================

  /// Construit l'image locale ou distante.
  ///
  /// Les erreurs de chargement sont signalées dans la console et affichées
  /// dans la galerie pour faciliter le diagnostic.
  Widget _buildImage(BuildContext context, CardDetailImage image) {
    final BoxFit effectiveFit = image.fit ?? widget.fit;

    final Widget placeholder = _buildPlaceholder(context);

    if (image.isNetworkImage) {
      return Image.network(
        image.source,
        fit: effectiveFit,
        alignment: image.alignment,
        semanticLabel: image.semanticLabel,
        width: double.infinity,
        height: double.infinity,
        loadingBuilder:
            (BuildContext context, Widget child, ImageChunkEvent? progress) {
              if (progress == null) {
                return child;
              }

              return Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  placeholder,
                  const Center(child: CircularProgressIndicator()),
                ],
              );
            },
        errorBuilder:
            (BuildContext context, Object error, StackTrace? stackTrace) {
              debugPrint(
                '[CardDetailGallery] Échec du chargement réseau : '
                '${image.source}\nErreur : $error',
              );

              return placeholder;
            },
      );
    }

    return Image.asset(
      image.source,
      fit: effectiveFit,
      alignment: image.alignment,
      semanticLabel: image.semanticLabel,
      width: double.infinity,
      height: double.infinity,
      errorBuilder:
          (BuildContext context, Object error, StackTrace? stackTrace) {
            debugPrint(
              '[CardDetailGallery] Échec du chargement de l’asset : '
              '${image.source}\nErreur : $error',
            );

            return ColoredBox(
              color:
                  widget.backgroundColor ??
                  Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(Icons.broken_image_outlined, size: 40),
                      const SizedBox(height: 12),
                      const Text(
                        'Impossible de charger cette image.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      SelectableText(
                        image.source,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
    );
  }

  // ==========================================================================
  // PLACEHOLDER
  // ==========================================================================

  Widget _buildPlaceholder(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return ColoredBox(
      color:
          widget.backgroundColor ?? theme.colorScheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 48,
          color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
        ),
      ),
    );
  }

  // ==========================================================================
  // BOUTONS DE NAVIGATION
  // ==========================================================================

  Widget _buildNavigationButton(
    BuildContext context, {
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: Colors.black.withValues(alpha: 0.48),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        color: Colors.white,
        iconSize: 30,
        icon: Icon(icon),
      ),
    );
  }

  // ==========================================================================
  // COMPTEUR
  // ==========================================================================

  Widget _buildCounter({required int current, required int total}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.58),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Text(
        '$current / $total',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // ==========================================================================
  // INFORMATIONS DE L'IMAGE
  // ==========================================================================

  Widget _buildImageInformation(
    BuildContext context, {
    required CardDetailImage image,
  }) {
    final String caption = image.caption?.trim() ?? '';
    final String description = image.description?.trim() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (widget.showCaption && caption.isNotEmpty)
          Text(
            caption,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              shadows: const <Shadow>[
                Shadow(color: Colors.black54, blurRadius: 8),
              ],
            ),
          ),
        if (widget.showDescription && description.isNotEmpty) ...<Widget>[
          if (widget.showCaption && caption.isNotEmpty)
            const SizedBox(height: 4),
          Text(
            description,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
              height: 1.4,
            ),
          ),
        ],
      ],
    );
  }
}
