
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/components/carousel/glass_carousel_controller.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/provider/glass_theme_provider.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';

import 'glass_carousel.dart';
import 'glass_carousel_animation.dart';
import 'glass_carousel_indicator.dart';
import 'glass_carousel_item.dart';
import 'glass_carousel_navigation.dart';

/// État du [GlassCarousel].
///
/// Cette classe gère exclusivement la mécanique du carousel :
///
/// - [PageController] ;
/// - navigation ;
/// - autoplay ;
/// - loop virtuel ;
/// - synchronisation de l'index logique ;
/// - contrôleur externe ;
/// - gestion des interactions ;
/// - cycle de vie.
///
/// Les effets visuels sont délégués à :
///
/// - [GlassCarouselAnimation] pour les transitions ;
/// - [GlassCarouselParallax] pour le parallaxe ;
/// - [GlassCarouselItem] pour la surface et les effets individuels.
///
/// Le [GlassCarouselState] ne contient donc aucune logique de rendu
/// visuel spécifique.
class GlassCarouselState extends ConsumerState<GlassCarousel> {
  // ===========================================================================
  // CONSTANTES
  // ===========================================================================

  /// Nombre de pages physiques utilisées pour simuler le loop.
  static const int _loopPageCount = 201;

  /// Distance maximale autour du centre avant recentrage.
  static const int _loopSafeZone = 40;

  // ===========================================================================
  // CONTRÔLEURS
  // ===========================================================================

  late PageController _pageController;

  Timer? _autoPlayTimer;

  GlassCarouselController? _attachedController;

  // ===========================================================================
  // ÉTAT
  // ===========================================================================

  int _currentIndex = 0;
  int _physicalPage = 0;

  bool _isPlaying = false;
  bool _isDragging = false;
  bool _disposed = false;


  /// Indique qu'une recréation du [PageController] est déjà planifiée.
bool _pageControllerRecreationScheduled = false;

/// Empêche plusieurs recréations lors d'un resize très rapide.
bool _pageControllerRecreationPending = false;

  /// Indique si l'autoplay était actif avant une interaction.
  ///
  /// Permet à [pauseOnInteraction] de suspendre temporairement
  /// l'autoplay puis de le reprendre automatiquement.
  bool _resumeAfterInteraction = false;

  /// Génération courante de l'autoplay.
  ///
  /// Toute ancienne séquence devient invalide lorsqu'une nouvelle
  /// génération est créée.
  int _autoPlayGeneration = 0;

  // ===========================================================================
  // GETTERS
  // ===========================================================================

  /// Contrôleur de pagination interne.
  PageController get pageController => _pageController;

  /// Index logique actuellement affiché.
  int get currentIndex => _currentIndex;

  /// Page physique actuellement utilisée.
  int get physicalPage => _physicalPage;

  /// Indique si l'autoplay est actif.
  bool get isPlaying => _isPlaying;

  /// Indique si le carousel peut utiliser le loop virtuel.
  bool get canLoop {
    return widget.loop && widget.children.length > 1;
  }

  /// Nombre total de pages physiques.
  int get pageCount {
    if (!canLoop) {
      return widget.children.length;
    }

    return _loopPageCount;
  }

  /// Fraction de viewport sécurisée.
  double get safeViewportFraction {
    return widget.viewportFraction
        .clamp(0.1, 1.0)
        .toDouble();
  }

  /// Page physique centrale utilisée pour le loop.
  int get initialLoopPage {
    final int count = widget.children.length;

    if (count <= 1) {
      return 0;
    }

    const int center = _loopPageCount ~/ 2;

    return center - (center % count);
  }


  // ===========================================================================
  // LIFECYCLE
  // ===========================================================================

  @override
  void initState() {
    super.initState();

    _createPageController();

    _isPlaying = _canAutoPlay;

    _attachController();
    _restartAutoPlay();
  }

  @override
  void didUpdateWidget(
    covariant GlassCarousel oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    _updateExternalController(oldWidget);
    _updateCarouselStructure(oldWidget);
    _updateAutoPlay(oldWidget);

    _notifyControllerState();
  }

  // ===========================================================================
  // CONDITIONS
  // ===========================================================================

  bool get _canAutoPlay {
    return widget.autoPlay &&
        widget.children.length > 1;
  }

  // ===========================================================================
  // MISE À JOUR DU WIDGET
  // ===========================================================================

  void _updateExternalController(
    GlassCarousel oldWidget,
  ) {
    if (oldWidget.controller == widget.controller) {
      return;
    }

    _detachController();
    _attachController();
  }

 void _updateCarouselStructure(
  GlassCarousel oldWidget,
) {
  final bool childrenChanged =
      oldWidget.children.length !=
          widget.children.length;

  final bool loopChanged =
      oldWidget.loop != widget.loop;

  final bool viewportChanged =
      oldWidget.viewportFraction !=
          widget.viewportFraction;

  if (childrenChanged) {
    _handleItemCountChanged();
    return;
  }

  if (loopChanged || viewportChanged) {
    _schedulePageControllerRecreation();
  }
}

  void _updateAutoPlay(
    GlassCarousel oldWidget,
  ) {
    final bool wasPlayable =
        oldWidget.autoPlay &&
            oldWidget.children.length > 1;

    final bool isPlayable = _canAutoPlay;

    final bool autoPlayChanged =
        oldWidget.autoPlay != widget.autoPlay;

    final bool durationChanged =
        oldWidget.autoPlayDuration !=
            widget.autoPlayDuration;

    final bool childrenChanged =
        oldWidget.children.length !=
            widget.children.length;

    if (!isPlayable) {
      _isPlaying = false;
      _stopAutoPlay();
      return;
    }

    if (autoPlayChanged) {
      _isPlaying = widget.autoPlay;

      if (_isPlaying) {
        _restartAutoPlay();
      } else {
        _stopAutoPlay();
      }

      return;
    }

    if (childrenChanged && !wasPlayable) {
      _isPlaying = true;
      _restartAutoPlay();
      return;
    }

    if (childrenChanged || durationChanged) {
      if (_isPlaying) {
        _restartAutoPlay();
      } else {
        _stopAutoPlay();
      }
    }
  }

  // ===========================================================================
  // PAGE CONTROLLER
  // ===========================================================================

  void _createPageController() {
    final int initialPage =
        canLoop ? initialLoopPage : 0;

    _physicalPage = initialPage;

    _pageController = PageController(
      initialPage: initialPage,
      viewportFraction: safeViewportFraction,
    );
  }

 void _schedulePageControllerRecreation() {
  if (_disposed ||
      _pageControllerRecreationScheduled) {
    return;
  }

  _pageControllerRecreationScheduled = true;
  _pageControllerRecreationPending = true;

  WidgetsBinding.instance.addPostFrameCallback((_) {
    _pageControllerRecreationScheduled = false;

    if (_disposed ||
        !mounted ||
        !_pageControllerRecreationPending) {
      return;
    }

    _pageControllerRecreationPending = false;

    _recreatePageController();
  });
}

void _recreatePageController() {
  if (_disposed || !mounted || widget.children.isEmpty) return;

  final logicalIndex = _clampCurrentIndex();
  final targetPage = canLoop ? initialLoopPage + logicalIndex : logicalIndex;
  if (!_isValidPhysicalPage(targetPage)) return;

  final old = _pageController;
  _pageController = PageController(
    initialPage: targetPage,
    viewportFraction: safeViewportFraction,
    keepPage: false,
  );
  _physicalPage = targetPage;

  // dispose ancien après le frame, pas pendant attach
  WidgetsBinding.instance.addPostFrameCallback((_) {
    try { old.dispose(); } catch (_) {}
  });

  if (mounted) setState(() {});
}

  void _handleItemCountChanged() {
    final int count =
        widget.children.length;

    if (count == 0) {
      _currentIndex = 0;
      _physicalPage = 0;
      _isPlaying = false;

      _stopAutoPlay();
      _notifyControllerState();

      return;
    }

    _currentIndex = _currentIndex.clamp(
      0,
      count - 1,
    );

    _physicalPage = canLoop
        ? initialLoopPage + _currentIndex
        : _currentIndex;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_disposed ||
          !_pageController.hasClients) {
        return;
      }

      if (!_isValidPhysicalPage(_physicalPage)) {
        return;
      }

      _pageController.jumpToPage(
        _physicalPage,
      );
    });
  }

  int _clampCurrentIndex() {
    if (widget.children.isEmpty) {
      return 0;
    }

    return _currentIndex.clamp(
      0,
      widget.children.length - 1,
    );
  }

  bool _isValidPhysicalPage(int page) {
    return page >= 0 && page < pageCount;
  }

  // ===========================================================================
  // CONTRÔLEUR EXTERNE
  // ===========================================================================

  void _attachController() {
    final GlassCarouselController? controller =
        widget.controller;

    if (controller == null) {
      return;
    }

    _attachedController = controller;

    controller.attach(
      itemCount: widget.children.length,
      currentIndex: _currentIndex,
      isPlaying: _isPlaying,
      onNext: next,
      onPrevious: previous,
      onGoTo: goTo,
      onPlay: play,
      onPause: pause,
    );
  }

  void _detachController() {
    final GlassCarouselController? controller =
        _attachedController;

    if (controller == null) {
      return;
    }

    controller.detach();
    _attachedController = null;
  }

  void _notifyControllerState() {
    if (_disposed) {
      return;
    }

    _attachedController?.updateState(
      currentIndex: _currentIndex,
      isPlaying: _isPlaying,
    );
  }

  // ===========================================================================
  // AUTOPLAY
  // ===========================================================================

  /// Redémarre proprement une séquence d'autoplay.
  ///
  /// Chaque cycle suit :
  ///
  /// ```text
  /// attente
  ///   ↓
  /// animation
  ///   ↓
  /// attente
  ///   ↓
  /// animation
  ///   ↓
  /// ...
  /// ```
  void _restartAutoPlay() {
    _stopAutoPlay();

    if (!_canAutoPlay ||
        _disposed ||
        !mounted ||
        !_isPlaying) {
      return;
    }

    _scheduleAutoPlay();
  }

  void _scheduleAutoPlay() {
    if (!_canAutoPlay ||
        _disposed ||
        !mounted ||
        !_isPlaying ||
        _isDragging) {
      return;
    }

    final int generation =
        _autoPlayGeneration;

    _autoPlayTimer = Timer(
      widget.autoPlayDuration,
      () => _runAutoPlay(generation),
    );
  }

  Future<void> _runAutoPlay(
    int generation,
  ) async {
    _autoPlayTimer = null;

    if (!_isAutoPlayGenerationValid(
      generation,
    )) {
      return;
    }

    if (_isDragging) {
      _scheduleAutoPlay();
      return;
    }

    await _animateAutoPlay();

    if (!_isAutoPlayGenerationValid(
      generation,
    )) {
      return;
    }

    if (_isDragging) {
      return;
    }

    _scheduleAutoPlay();
  }

  bool _isAutoPlayGenerationValid(
    int generation,
  ) {
    return !_disposed &&
        mounted &&
        _canAutoPlay &&
        _isPlaying &&
        generation == _autoPlayGeneration;
  }

  Future<void> _animateAutoPlay() async {
    final int count =
        widget.children.length;

    if (count <= 1) {
      return;
    }

    if (!canLoop &&
        _currentIndex >= count - 1) {
      return;
    }

    final int nextPage =
        _physicalPage + 1;

    if (canLoop &&
        nextPage >= pageCount) {
      _recenterAtCurrentIndex();

      await WidgetsBinding
          .instance
          .endOfFrame;

      if (_disposed ||
          !_pageController.hasClients) {
        return;
      }

      final int target =
          _physicalPage + 1;

      if (!_isValidPhysicalPage(target)) {
        return;
      }

      await animateToPage(
        target,
        fromAutoPlay: true,
      );

      return;
    }

    await animateToPage(
      nextPage,
      fromAutoPlay: true,
    );
  }

  void _stopAutoPlay() {
    _autoPlayGeneration++;

    _autoPlayTimer?.cancel();
    _autoPlayTimer = null;
  }

  /// Active l'autoplay.
  void play() {
    if (!_canAutoPlay ||
        _isPlaying) {
      return;
    }

    _isPlaying = true;

    _restartAutoPlay();
    _notifyControllerState();
  }

  /// Met l'autoplay en pause.
  void pause() {
    if (!_isPlaying) {
      return;
    }

    _isPlaying = false;

    _stopAutoPlay();
    _notifyControllerState();
  }

  // ===========================================================================
  // INTERACTION
  // ===========================================================================

  void _startInteraction() {
    if (_isDragging) {
      return;
    }

    _isDragging = true;

    if (widget.pauseOnInteraction) {
      _resumeAfterInteraction = _isPlaying;

      if (_isPlaying) {
        pause();
      }
    }
  }

  void _endInteraction() {
    if (!_isDragging) {
      return;
    }

    _isDragging = false;

    if (!widget.pauseOnInteraction) {
      return;
    }

    if (_resumeAfterInteraction &&
        _canAutoPlay) {
      _resumeAfterInteraction = false;
      play();
    } else {
      _resumeAfterInteraction = false;
    }
  }

  // ===========================================================================
  // NAVIGATION
  // ===========================================================================

  /// Passe à l'élément suivant.
  void next({
    bool fromAutoPlay = false,
  }) {
    final int count =
        widget.children.length;

    if (count <= 1) {
      return;
    }

    if (!canLoop &&
        _currentIndex >= count - 1) {
      return;
    }

    final int nextPage =
        _physicalPage + 1;

    if (canLoop &&
        nextPage >= pageCount) {
      _recenterAtCurrentIndex();

      WidgetsBinding.instance
          .addPostFrameCallback((_) {
        if (_disposed) {
          return;
        }

        final int target =
            _physicalPage + 1;

        if (!_isValidPhysicalPage(target)) {
          return;
        }

        animateToPage(
          target,
          fromAutoPlay: fromAutoPlay,
        );
      });

      return;
    }

    animateToPage(
      nextPage,
      fromAutoPlay: fromAutoPlay,
    );
  }

  /// Passe à l'élément précédent.
  void previous() {
    final int count =
        widget.children.length;

    if (count <= 1) {
      return;
    }

    if (!canLoop &&
        _currentIndex <= 0) {
      return;
    }

    final int previousPage =
        _physicalPage - 1;

    if (canLoop &&
        previousPage < 0) {
      _recenterAtCurrentIndex();

      WidgetsBinding.instance
          .addPostFrameCallback((_) {
        if (_disposed) {
          return;
        }

        final int target =
            _physicalPage - 1;

        if (!_isValidPhysicalPage(target)) {
          return;
        }

        animateToPage(target);
      });

      return;
    }

    animateToPage(previousPage);
  }

  /// Se déplace vers un index logique.
  void goTo(int index) {
    final int count =
        widget.children.length;

    if (index < 0 ||
        index >= count ||
        index == _currentIndex) {
      return;
    }

    if (!canLoop) {
      animateToPage(index);
      return;
    }

    final int forwardDistance =
        (index - _currentIndex + count) %
            count;

    final int backwardDistance =
        (_currentIndex - index + count) %
            count;

    final int targetPage;

    if (forwardDistance <=
        backwardDistance) {
      targetPage =
          _physicalPage + forwardDistance;
    } else {
      targetPage =
          _physicalPage - backwardDistance;
    }

    if (!_isValidPhysicalPage(targetPage)) {
      _recenterAtCurrentIndex();

      WidgetsBinding.instance
          .addPostFrameCallback((_) {
        if (_disposed) {
          return;
        }

        goTo(index);
      });

      return;
    }

    animateToPage(targetPage);
  }

  // ===========================================================================
  // ANIMATION DE NAVIGATION
  // ===========================================================================

  /// Anime le carousel vers une page physique.
  ///
  /// Une navigation issue de l'autoplay ne déclenche pas
  /// [pauseOnInteraction].
  Future<void> animateToPage(
    int page, {
    bool fromAutoPlay = false,
  }) async {
    if (_disposed ||
        !_pageController.hasClients ||
        !_isValidPhysicalPage(page)) {
      return;
    }

    if (!fromAutoPlay) {
      _startInteraction();
    }

    try {
      await _pageController.animateToPage(
        page,
        duration: widget.animationDuration,
        curve: widget.animationCurve,
      );
    } finally {
      if (!_disposed) {
        _physicalPage = page;
        _updateLogicalIndex(page);

        if (!fromAutoPlay) {
          _endInteraction();
        }
      }
    }
  }

  // ===========================================================================
  // PAGE CHANGED
  // ===========================================================================

  void handlePageChanged(int page) {
  if (_disposed || !mounted) {
    return;
  }

  _physicalPage = page;

  _updateLogicalIndex(page);

  if (canLoop) {
    _normalizePhysicalPage(page);
  }
}

void _updateLogicalIndex(int physicalPage) {
  final int count = widget.children.length;

  if (count <= 0) {
    return;
  }

  final int logicalIndex = _logicalIndexForPage(
    physicalPage,
    count,
  );

  if (_currentIndex == logicalIndex) {
    return;
  }

  setState(() {
    _currentIndex = logicalIndex;
  });

  _notifyControllerState();
}
  int _logicalIndexForPage(
    int page,
    int count,
  ) {
    if (count <= 0) {
      return 0;
    }

    return ((page % count) + count) % count;
  }

  // ===========================================================================
  // RECENTRAGE
  // ===========================================================================

  void _recenterAtCurrentIndex() {
    if (!canLoop ||
        !_pageController.hasClients) {
      return;
    }

    final int target =
        initialLoopPage + _currentIndex;

    if (!_isValidPhysicalPage(target)) {
      return;
    }

    _physicalPage = target;

    _pageController.jumpToPage(target);
  }

  void _normalizePhysicalPage(
    int page,
  ) {
    final int count =
        widget.children.length;

    if (count <= 1) {
      return;
    }

    final int center =
        initialLoopPage;

    final bool outsideSafeZone =
        page > center + _loopSafeZone ||
            page < center - _loopSafeZone;

    if (!outsideSafeZone) {
      return;
    }

    final int logicalIndex =
        _logicalIndexForPage(
      page,
      count,
    );

    final int normalized =
        center + logicalIndex;

    if (!_isValidPhysicalPage(normalized)) {
      return;
    }

    WidgetsBinding.instance
        .addPostFrameCallback((_) {
      if (_disposed ||
          !_pageController.hasClients) {
        return;
      }

      _physicalPage = normalized;

      _pageController.jumpToPage(
        normalized,
      );
    });
  }

  // ===========================================================================
// BUILD
// ===========================================================================

@override
Widget build(BuildContext context) {
  if (widget.children.isEmpty) {
    return const SizedBox.shrink();
  }

  final GlassLayoutContext glass =
      GlassLayoutScope.of(context);

  final themeState =
      ref.watch(glassThemeProvider);

  final GlassControlTransform effectiveTransform =
      widget.transform ??
          themeState.defaultTransform;

  final double safeHeight =
      glass.size(widget.height);

  final bool hasMultipleItems =
      widget.children.length > 1;

  final bool hasNavigation =
      widget.showNavigation &&
          hasMultipleItems;

  final bool hasIndicators =
      widget.showIndicators &&
          hasMultipleItems;

  Widget pageView = _buildPageView(
    glass: glass,
    effectiveTransform: effectiveTransform,
  );

  pageView = _buildHoverPause(pageView);

  final Widget carouselViewport = SizedBox(
  width: double.infinity,
  height: safeHeight,
  child: ClipRect(
    clipBehavior: widget.clipBehavior,
    child: Stack(
      fit: StackFit.expand,
      children: <Widget>[
        pageView,

        if (hasNavigation)
          _buildNavigation(
            glass,
            effectiveTransform: effectiveTransform,
          ),
      ],
    ),
  ),
);

  if (!hasIndicators) {
    return carouselViewport;
  }

  return Column(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      carouselViewport,

      SizedBox(
        height: glass.spacing(
          widget.indicatorSpacing,
        ),
      ),

      _buildIndicators(glass),
    ],
  );
}
  // ===========================================================================
  // PAGE VIEW
  // ===========================================================================
Widget _buildPageView({
  required GlassLayoutContext glass,
  required GlassControlTransform effectiveTransform,
}) {
  return PageView.builder(
    controller: _pageController,
    itemCount: pageCount,
    physics: const BouncingScrollPhysics(),
    onPageChanged: handlePageChanged,
    itemBuilder: (context, index) {
      return _buildPageItem(
        glass: glass,
        effectiveTransform: effectiveTransform,
        index: index,
      );
    },
  );
}

  Widget _buildPageItem({
    required GlassLayoutContext glass,
    required GlassControlTransform effectiveTransform,
    required int index,
  }) {
    final int logicalIndex =
        _logicalIndexForPage(
      index,
      widget.children.length,
    );

    final double position =
        _getPagePosition(index);

    Widget carouselItem = GlassCarouselItem(
      glass: glass,
      transform: effectiveTransform,
      position: position,
      effects: widget.effects,
      accentColor: widget.accentColor,
      padding: widget.itemPadding,
      borderRadius: widget.itemBorderRadius,
      liftOnHover: widget.itemLiftOnHover,
      wrapSurface: widget.itemWrapSurface,
      child: widget.children[logicalIndex],
    );

    // -------------------------------------------------------------------------
    // PARALLAXE
    // -------------------------------------------------------------------------

    carouselItem = widget.parallax.build(
      child: carouselItem,
      position: position,
    );

    // -------------------------------------------------------------------------
    // TRANSITION
    // -------------------------------------------------------------------------

    return GlassCarouselAnimation.buildTransition(
      type: widget.animationType,
      position: position,
      child: carouselItem,
    );
  }

  // ===========================================================================
  // PAUSE AU SURVOL
  // ===========================================================================

  Widget _buildHoverPause(
    Widget child,
  ) {
    if (!widget.pauseOnHover) {
      return child;
    }

    return MouseRegion(
      onEnter: (_) {
        if (_isPlaying) {
          pause();
        }
      },
      onExit: (_) {
        if (_canAutoPlay && !_isPlaying) {
          play();
        }
      },
      child: child,
    );
  }

  // ===========================================================================
  // NAVIGATION
  // ===========================================================================

Widget _buildNavigation(
  GlassLayoutContext glass, {
  required GlassControlTransform effectiveTransform,
}) {
  return Positioned.fill(
    child: GlassCarouselNavigation(
      glass: glass,
      onPrevious: previous,
      onNext: next,
      canGoPrevious: widget.loop || _currentIndex > 0,
      canGoNext: widget.loop ||
          _currentIndex < widget.children.length - 1,
      horizontalPadding: widget.navigationHorizontalPadding,
      transform: effectiveTransform,
      buttonShape: widget.navigationButtonShape,
      backgroundOpacity: widget.navigationBackgroundOpacity,
      borderRadius: widget.navigationBorderRadius,
    ),
  );
}

  // ===========================================================================
  // INDICATEURS
  // ===========================================================================
Widget _buildIndicators(
  GlassLayoutContext glass,
) {
  return GlassCarouselIndicator(
    itemCount: widget.children.length,
    currentIndex: _currentIndex,
    onTap: goTo,
    glass: glass,
  );
}
  // ===========================================================================
  // POSITION VISUELLE
  // ===========================================================================

  /// Retourne la position relative d'une page.
  ///
  /// ```text
  ///  0.0  → page active
  /// -1.0  → page précédente
  /// +1.0  → page suivante
  /// ```
  ///
  /// La valeur provient directement de [PageController.page].
  /// Elle évolue donc continuellement pendant le swipe.
  double _getPagePosition(int index) {
    if (!_pageController.hasClients) {
      return index == _physicalPage
          ? 0.0
          : 1.0;
    }

    final double? page =
        _pageController.page;

    if (page == null) {
      return index == _physicalPage
          ? 0.0
          : 1.0;
    }

    return index - page;
  }

  // ===========================================================================
  // DISPOSE
  // ===========================================================================

  @override
  void dispose() {
    _disposed = true;

    _stopAutoPlay();
    _detachController();

    _pageController.dispose();

    super.dispose();
  }
}
