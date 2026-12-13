
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/card_detail_image.dart';

/// ============================================================================
/// CARD DETAIL GALLERY FULLSCREEN
/// ============================================================================
///
/// Galerie d'images plein écran pour GenericCardDetail.
///
/// Fonctionnalités :
/// - affichage plein écran sur fond noir ;
/// - prise en charge des images locales et réseau ;
/// - navigation horizontale entre les images ;
/// - zoom par pincement sur mobile ;
/// - déplacement de l'image zoomée avec le doigt ;
/// - zoom et dézoom par double toucher ;
/// - réinitialisation du zoom lors du changement d'image ;
/// - boutons précédent et suivant ;
/// - compteur d'images ;
/// - légende et description ;
/// - fermeture avec conservation de l'index sélectionné.
///
/// Chaque image possède son propre contrôleur de transformation afin
/// d'éviter de partager le zoom entre plusieurs pages.
class CardDetailGalleryFullscreen extends StatefulWidget {
  const CardDetailGalleryFullscreen({
    super.key,
    required this.images,
    this.initialIndex = 0,
    this.fit = BoxFit.contain,
    this.showCounter = true,
    this.showCaption = true,
    this.showDescription = false,
  }) : assert(initialIndex >= 0);

  /// Images à afficher.
  final List<CardDetailImage> images;

  /// Index de l'image affichée à l'ouverture.
  final int initialIndex;

  /// Ajustement par défaut des images.
  ///
  /// Une valeur définie dans [CardDetailImage.fit] reste prioritaire.
  final BoxFit fit;

  /// Affiche ou masque le compteur.
  final bool showCounter;

  /// Affiche ou masque les légendes.
  final bool showCaption;

  /// Affiche ou masque les descriptions.
  final bool showDescription;

  @override
  State<CardDetailGalleryFullscreen> createState() =>
      _CardDetailGalleryFullscreenState();
}

class _CardDetailGalleryFullscreenState
    extends State<CardDetailGalleryFullscreen> {
  late final PageController _pageController;

  late int _currentIndex;

  @override
  void initState() {
    super.initState();

    _currentIndex = widget.images.isEmpty
        ? 0
        : widget.initialIndex.clamp(0, widget.images.length - 1).toInt();

    _pageController = PageController(
      initialPage: _currentIndex,
    );

    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersiveSticky,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();

    // Restaure l'affichage normal de l'application.
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
    );

    super.dispose();
  }

  /// Ferme la galerie en renvoyant l'index sélectionné.
  void _close() {
    Navigator.of(context).pop(_currentIndex);
  }

  /// Affiche l'image précédente.
  void _showPrevious() {
    if (_currentIndex <= 0) return;

    _pageController.previousPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  /// Affiche l'image suivante.
  void _showNext() {
    if (_currentIndex >= widget.images.length - 1) return;

    _pageController.nextPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  /// Appelé après un changement de page.
  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final int total = widget.images.length;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            // ----------------------------------------------------------------
            // IMAGES
            // ----------------------------------------------------------------
            if (total > 0)
              PageView.builder(
                controller: _pageController,
                itemCount: total,
                onPageChanged: _onPageChanged,
                itemBuilder: (
                  BuildContext context,
                  int index,
                ) {
                  return _GalleryZoomableImage(
                    key: ValueKey<int>(index),
                    image: widget.images[index],
                    fit: widget.fit,
                  );
                },
              )
            else
              const Center(
                child: Icon(
                  Icons.image_not_supported_outlined,
                  color: Colors.white54,
                  size: 56,
                ),
              ),

            // ----------------------------------------------------------------
            // DÉGRADÉ SUPÉRIEUR
            // ----------------------------------------------------------------
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 120,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        Color(0x99000000),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ----------------------------------------------------------------
            // DÉGRADÉ INFÉRIEUR
            // ----------------------------------------------------------------
            const Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 180,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: <Color>[
                        Color(0xCC000000),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ----------------------------------------------------------------
            // FERMETURE
            // ----------------------------------------------------------------
            Positioned(
              top: 8,
              left: 8,
              child: _buildControl(
                icon: Icons.close_rounded,
                tooltip: 'Fermer la galerie',
                onPressed: _close,
              ),
            ),

            // ----------------------------------------------------------------
            // COMPTEUR
            // ----------------------------------------------------------------
            if (widget.showCounter && total > 0)
              Positioned(
                top: 18,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white24,
                    ),
                  ),
                  child: Text(
                    '${_currentIndex + 1} / $total',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

            // ----------------------------------------------------------------
            // IMAGE PRÉCÉDENTE
            // ----------------------------------------------------------------
            if (_currentIndex > 0)
              Positioned(
                left: 12,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _buildControl(
                    icon: Icons.chevron_left_rounded,
                    tooltip: 'Image précédente',
                    onPressed: _showPrevious,
                    large: true,
                  ),
                ),
              ),

            // ----------------------------------------------------------------
            // IMAGE SUIVANTE
            // ----------------------------------------------------------------
            if (_currentIndex < total - 1)
              Positioned(
                right: 12,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _buildControl(
                    icon: Icons.chevron_right_rounded,
                    tooltip: 'Image suivante',
                    onPressed: _showNext,
                    large: true,
                  ),
                ),
              ),

            // ----------------------------------------------------------------
            // LÉGENDE ET DESCRIPTION
            // ----------------------------------------------------------------
            if (total > 0 &&
                (widget.showCaption || widget.showDescription))
              Positioned(
                left: 24,
                right: 24,
                bottom: 24,
                child: _buildImageInformation(
                  widget.images[_currentIndex],
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Construit un bouton circulaire de contrôle.
  Widget _buildControl({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
    bool large = false,
  }) {
    return Material(
      color: Colors.black54,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon),
        color: Colors.white,
        iconSize: large ? 38 : 26,
        constraints: BoxConstraints.tightFor(
          width: large ? 52 : 44,
          height: large ? 52 : 44,
        ),
      ),
    );
  }

  /// Affiche les informations associées à l'image.
  Widget _buildImageInformation(CardDetailImage image) {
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
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              shadows: <Shadow>[
                Shadow(
                  color: Colors.black54,
                  blurRadius: 8,
                ),
              ],
            ),
          ),
        if (widget.showDescription && description.isNotEmpty) ...<Widget>[
          if (widget.showCaption && caption.isNotEmpty)
            const SizedBox(height: 6),
          Text(
            description,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ],
      ],
    );
  }
}

/// ============================================================================
/// GALERIE D'IMAGE ZOOMABLE
/// ============================================================================
///
/// Widget indépendant pour chaque image.
///
/// Gestes pris en charge :
/// - pincement à deux doigts pour zoomer ou dézoomer ;
/// - déplacement de l'image lorsque le zoom est actif ;
/// - double toucher pour alterner entre zoom et affichage normal.
///
/// Le contrôleur est propre à chaque image : le zoom d'une image ne doit
/// pas être conservé lorsqu'on passe à la suivante.
class _GalleryZoomableImage extends StatefulWidget {
  const _GalleryZoomableImage({
    super.key,
    required this.image,
    required this.fit,
  });

  final CardDetailImage image;
  final BoxFit fit;

  @override
  State<_GalleryZoomableImage> createState() =>
      _GalleryZoomableImageState();
}

class _GalleryZoomableImageState extends State<_GalleryZoomableImage> {
  late final TransformationController _transformationController;

  bool _isZoomed = false;

  static const double _minScale = 1.0;
  static const double _maxScale = 5.0;
  static const double _doubleTapScale = 2.5;

  @override
  void initState() {
    super.initState();

    _transformationController = TransformationController();
  }

  @override
  void dispose() {
    _transformationController.dispose();

    super.dispose();
  }

  /// Réinitialise le zoom et replace l'image dans son état initial.
  void _resetZoom() {
    _transformationController.value = Matrix4.identity();

    if (mounted && _isZoomed) {
      setState(() {
        _isZoomed = false;
      });
    }
  }

  /// Alterne entre l'affichage normal et un zoom centré.
  void _toggleZoom() {
    if (_isZoomed) {
      _resetZoom();
      return;
    }

    final RenderBox? renderBox =
        context.findRenderObject() as RenderBox?;

    if (renderBox == null || !renderBox.hasSize) return;

    final Size size = renderBox.size;

    // Centre le zoom autour du milieu de la zone d'affichage.
    final Matrix4 matrix = Matrix4.identity()
      ..translate(
        size.width * (1 - _doubleTapScale) / 2,
        size.height * (1 - _doubleTapScale) / 2,
      )
      ..scale(_doubleTapScale);

    _transformationController.value = matrix;

    setState(() {
      _isZoomed = true;
    });
  }

  /// Suit les changements de transformation.
  ///
  /// Le geste de pincement peut activer ou désactiver le zoom sans passer
  /// par le double toucher.
  void _onInteractionUpdate(ScaleUpdateDetails details) {
    final double scale = _transformationController.value
        .getMaxScaleOnAxis();

    final bool zoomed = scale > _minScale + 0.01;

    if (_isZoomed != zoomed && mounted) {
      setState(() {
        _isZoomed = zoomed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (
        BuildContext context,
        BoxConstraints constraints,
      ) {
        final Size viewportSize = Size(
          constraints.maxWidth,
          constraints.maxHeight,
        );

        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            // --------------------------------------------------------------
            // IMAGE AVEC ZOOM ET DÉPLACEMENT
            // --------------------------------------------------------------
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onDoubleTap: _toggleZoom,
              child: InteractiveViewer(
                transformationController: _transformationController,
                minScale: _minScale,
                maxScale: _maxScale,
                panEnabled: true,
                scaleEnabled: true,
                constrained: true,
                boundaryMargin: EdgeInsets.zero,
                clipBehavior: Clip.hardEdge,
                onInteractionUpdate: _onInteractionUpdate,
                onInteractionEnd: (_) {
                  final double scale = _transformationController.value
                      .getMaxScaleOnAxis();

                  final bool zoomed = scale > _minScale + 0.01;

                  if (_isZoomed != zoomed && mounted) {
                    setState(() {
                      _isZoomed = zoomed;
                    });
                  }
                },
                child: SizedBox(
                  width: viewportSize.width,
                  height: viewportSize.height,
                  child: Center(
                    child: _buildImage(),
                  ),
                ),
              ),
            ),

            // --------------------------------------------------------------
            // INDICATION DE ZOOM
            // --------------------------------------------------------------
            Positioned(
              right: 16,
              bottom: 16,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: _isZoomed ? 0.0 : 0.75,
                  duration: const Duration(milliseconds: 250),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.pinch,
                          color: Colors.white,
                          size: 18,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Pincer pour zoomer',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

/// Charge l'image en conservant toutes ses proportions.
///
/// IMPORTANT :
/// - BoxFit.contain affiche l'image entière dans la zone disponible.
/// - Les images panoramiques ne sont plus recadrées sur mobile.
/// - Le zoom et le déplacement restent gérés par InteractiveViewer.
/// - Le fit éventuellement défini dans CardDetailImage est volontairement
///   ignoré dans la galerie plein écran.
Widget _buildImage() {
  final CardDetailImage image = widget.image;

  if (image.isNetworkImage) {
    return Image.network(
      image.source,
      fit: BoxFit.contain,
      alignment: Alignment.center,
      semanticLabel: image.semanticLabel,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (
        BuildContext context,
        Widget child,
        ImageChunkEvent? progress,
      ) {
        if (progress == null) return child;

        return const Center(
          child: CircularProgressIndicator(
            color: Colors.white,
          ),
        );
      },
      errorBuilder: (
        BuildContext context,
        Object error,
        StackTrace? stackTrace,
      ) {
        debugPrint(
          '[CardDetailGalleryFullscreen] Erreur réseau : '
          '${image.source} — $error',
        );

        return _buildImageError(image.source);
      },
    );
  }

  return Image.asset(
    image.source,
    fit: BoxFit.contain,
    alignment: Alignment.center,
    semanticLabel: image.semanticLabel,
    width: double.infinity,
    height: double.infinity,
    errorBuilder: (
      BuildContext context,
      Object error,
      StackTrace? stackTrace,
    ) {
      debugPrint(
        '[CardDetailGalleryFullscreen] Erreur asset : '
        '${image.source} — $error',
      );

      return _buildImageError(image.source);
    },
  );
}



/*
  /// Charge une image locale ou distante.
  Widget _buildImage() {
    final CardDetailImage image = widget.image;
    final BoxFit imageFit = image.fit ?? widget.fit;

    if (image.isNetworkImage) {
      return Image.network(
        image.source,
        fit: imageFit,
        alignment: image.alignment,
        semanticLabel: image.semanticLabel,
        width: double.infinity,
        height: double.infinity,
        loadingBuilder: (
          BuildContext context,
          Widget child,
          ImageChunkEvent? progress,
        ) {
          if (progress == null) return child;

          return const Center(
            child: CircularProgressIndicator(
              color: Colors.white,
            ),
          );
        },
        errorBuilder: (
          BuildContext context,
          Object error,
          StackTrace? stackTrace,
        ) {
          debugPrint(
            '[CardDetailGalleryFullscreen] Erreur réseau : '
            '${image.source} — $error',
          );

          return _buildImageError(image.source);
        },
      );
    }

    return Image.asset(
      image.source,
      fit: imageFit,
      alignment: image.alignment,
      semanticLabel: image.semanticLabel,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (
        BuildContext context,
        Object error,
        StackTrace? stackTrace,
      ) {
        debugPrint(
          '[CardDetailGalleryFullscreen] Erreur asset : '
          '${image.source} — $error',
        );

        return _buildImageError(image.source);
      },
    );
  }
*/
  /// Affiche un message lorsqu'une image ne peut pas être chargée.
  Widget _buildImageError(String source) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(
              Icons.broken_image_outlined,
              color: Colors.white54,
              size: 56,
            ),
            const SizedBox(height: 16),
            const Text(
              'Impossible de charger cette image.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            SelectableText(
              source,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

