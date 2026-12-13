import 'dart:async';

import 'package:flutter/material.dart';

import 'package:universal_glass/components/carousel/generic_carousel_config.dart';
import 'package:universal_glass/components/carousel/generic_carousel_header.dart';
import 'package:universal_glass/components/carousel/generic_carousel_horizontal.dart';
import 'package:universal_glass/components/carousel/generic_carousel_indicators.dart';
import 'package:universal_glass/components/carousel/generic_carousel_layout.dart';
import 'package:universal_glass/components/carousel/generic_carousel_mobile.dart';
import 'package:universal_glass/components/carousel/generic_carousel_navigation.dart';
import 'package:universal_glass/components/carousel/generic_carousel_responsive.dart';
import 'package:universal_glass/components/surface/glass_surface_container.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';

/// ============================================================================
/// GENERIC CAROUSEL
/// ============================================================================
///
/// Carrousel générique et responsive.
///
/// Responsabilités :
/// - afficher les éléments d'une liste ;
/// - choisir le layout adapté à la largeur disponible ;
/// - gérer la navigation horizontale et mobile ;
/// - synchroniser la page active et les indicateurs ;
/// - gérer la lecture automatique ;
/// - transmettre la transformation visuelle aux composants concernés.
/// ============================================================================
class GenericCarousel<T> extends StatefulWidget {
const GenericCarousel({
super.key,
required this.items,
required this.itemBuilder,
this.config = GenericCarouselConfig.standard,
this.title,
this.header,
this.headerTrailing,
this.showHeader = true,
this.onPageChanged,
this.onItemTap,
this.headerPadding = const EdgeInsets.fromLTRB(20, 12, 20, 8),
this.titleStyle,
this.showNavigation = true,
this.showNavigationForSingleItem = false,
this.transform,
});

/// Éléments affichés dans le carrousel.
final List<T> items;

/// Construit un élément du carrousel.
final Widget Function(
BuildContext context,
T item,
int index,
) itemBuilder;

/// Configuration visuelle et comportementale.
final GenericCarouselConfig config;

/// Titre du carrousel.
final String? title;

/// Widget personnalisé pour l'en-tête.
final Widget? header;

/// Widget affiché à droite de l'en-tête.
final Widget? headerTrailing;

/// Indique si l'en-tête doit être affiché.
final bool showHeader;

/// Callback appelé lorsque la page active change.
final ValueChanged<int>? onPageChanged;

/// Callback appelé lorsqu'un élément est sélectionné.
final void Function(T item, int index)? onItemTap;

/// Espacement intérieur de l'en-tête.
final EdgeInsetsGeometry headerPadding;

/// Style personnalisé du titre.
final TextStyle? titleStyle;

/// Affiche les boutons précédent et suivant.
final bool showNavigation;

/// Affiche les boutons même si le carrousel ne contient qu'un élément.
final bool showNavigationForSingleItem;

/// Transformation visuelle transmise aux composants compatibles.
///
/// Si cette valeur est nulle, chaque composant peut utiliser
/// sa transformation par défaut ou celle du thème Universal Glass.
final GlassControlTransform? transform;

@override
State<GenericCarousel<T>> createState() => _GenericCarouselState<T>();
}

class _GenericCarouselState<T> extends State<GenericCarousel<T>> {
// ===========================================================================
// CONSTANTES
// ===========================================================================

static const Duration _navigationDuration = Duration(milliseconds: 300);

static const Curve _navigationCurve = Curves.easeOutCubic;

// ===========================================================================
// CONTRÔLEURS ET ÉTAT
// ===========================================================================

late GenericCarouselNavigation _navigation;

final ScrollController _horizontalController = ScrollController();

GenericCarouselLayout? _currentLayout;

Timer? _autoPlayTimer;

/// Dernière page communiquée au parent.
int? _lastReportedPage;

// ===========================================================================
// GETTERS
// ===========================================================================

bool get _canNavigate {
return widget.items.length > 1 || widget.showNavigationForSingleItem;
}

bool get _canAutoPlay {
return widget.config.autoPlay &&
widget.items.length > 1 &&
widget.config.autoPlayInterval.inMicroseconds > 0;
}

bool get _usesMobilePageView {
final GenericCarouselLayout? layout = _currentLayout;


return layout != null &&
    layout.isMobile &&
    widget.config.usePageViewOnMobile;

}

// ===========================================================================
// INITIALISATION
// ===========================================================================

@override
void initState() {
super.initState();


_navigation = GenericCarouselNavigation(
  viewportFraction: widget.config.viewportFraction,
  transform: widget.transform,
);

_horizontalController.addListener(_handleHorizontalScroll);

_configureAutoPlay();


}

// ===========================================================================
// MISE À JOUR DU WIDGET
// ===========================================================================

@override
void didUpdateWidget(covariant GenericCarousel<T> oldWidget) {
super.didUpdateWidget(oldWidget);


final bool viewportFractionChanged =
    oldWidget.config.viewportFraction !=
        widget.config.viewportFraction;

final bool itemsChanged =
    !identical(oldWidget.items, widget.items) ||
    oldWidget.items.length != widget.items.length;

// -------------------------------------------------------------------------
// Mise à jour de la transformation
// -------------------------------------------------------------------------

if (!_sameTransform(oldWidget.transform, widget.transform)) {
  _navigation.updateTransform(widget.transform);
}

// -------------------------------------------------------------------------
// Mise à jour du contrôleur de page
// -------------------------------------------------------------------------

if (viewportFractionChanged) {
  final int previousPage = _navigation.currentPage;

  _navigation.dispose();

  _navigation = GenericCarouselNavigation(
    viewportFraction: widget.config.viewportFraction,
    initialPage: previousPage,
    transform: widget.transform,
  );

  _navigation.clampCurrentPage(widget.items.length);
} else {
  _navigation.clampCurrentPage(widget.items.length);
}

// -------------------------------------------------------------------------
// Synchronisation des callbacks
// -------------------------------------------------------------------------

if (itemsChanged) {
  _lastReportedPage = null;
}

// -------------------------------------------------------------------------
// Configuration de l'autoplay
// -------------------------------------------------------------------------

final bool autoPlayConfigurationChanged =
    oldWidget.config.autoPlay != widget.config.autoPlay ||
        oldWidget.config.autoPlayInterval !=
            widget.config.autoPlayInterval ||
        oldWidget.items.length != widget.items.length;

if (autoPlayConfigurationChanged) {
  _configureAutoPlay();
}


}

/// Compare deux transformations par leurs propriétés.
bool _sameTransform(
GlassControlTransform? first,
GlassControlTransform? second,
) {
if (identical(first, second)) {
return true;
}


if (first == null || second == null) {
  return false;
}

return first.relief == second.relief &&
    first.depth == second.depth &&
    first.bevel == second.bevel &&
    first.isPressed == second.isPressed;


}

// ===========================================================================
// LIBÉRATION DES RESSOURCES
// ===========================================================================

@override
void dispose() {
_autoPlayTimer?.cancel();


_horizontalController.removeListener(_handleHorizontalScroll);
_horizontalController.dispose();

_navigation.dispose();

super.dispose();


}

// ===========================================================================
// AUTOPLAY
// ===========================================================================

/// Configure ou réinitialise le timer d'autoplay.
void _configureAutoPlay() {
_autoPlayTimer?.cancel();
_autoPlayTimer = null;


if (!_canAutoPlay) {
  return;
}

_autoPlayTimer = Timer.periodic(
  widget.config.autoPlayInterval,
  (_) => _advanceAutoPlay(),
);


}

/// Passe automatiquement à l'élément suivant.
///
/// Si le contrôleur n'est pas encore attaché, le tick est ignoré.
void _advanceAutoPlay() {
if (!mounted || !_canAutoPlay || widget.items.length < 2) {
return;
}


final int itemCount = widget.items.length;

final int currentIndex =
    _navigation.currentPage.clamp(0, itemCount - 1).toInt();

final int nextIndex = (currentIndex + 1) % itemCount;

if (_usesMobilePageView) {
  if (!_navigation.hasClients) {
    return;
  }

  _navigation.animateToPage(
    index: nextIndex,
    itemCount: itemCount,
    duration: _navigationDuration,
    curve: _navigationCurve,
  );

  return;
}

if (!_horizontalController.hasClients) {
  return;
}

_goToPage(nextIndex);


}

// ===========================================================================
// CHANGEMENTS DE PAGE
// ===========================================================================

/// Informe le parent uniquement lorsqu'un nouvel index est sélectionné.
void _reportPageChanged(int index) {
if (_lastReportedPage == index) {
return;
}


_lastReportedPage = index;
widget.onPageChanged?.call(index);


}

/// Synchronise l'index actif avec le défilement horizontal.
void _handleHorizontalScroll() {
if (!mounted || !_horizontalController.hasClients) {
return;
}


final GenericCarouselLayout? layout = _currentLayout;

if (layout == null ||
    (layout.isMobile && widget.config.usePageViewOnMobile)) {
  return;
}

if (widget.items.isEmpty) {
  return;
}

final ScrollPosition position = _horizontalController.position;

final double itemExtent = layout.cardWidth + widget.config.spacing;

if (itemExtent <= 0 || !itemExtent.isFinite) {
  return;
}

final double relativeOffset =
    position.pixels - position.minScrollExtent;

final int index = (relativeOffset / itemExtent)
    .round()
    .clamp(0, widget.items.length - 1)
    .toInt();

_setCurrentPage(index);


}

/// Traite la sélection d'un élément.
void _handleItemTap(int index) {
if (index < 0 || index >= widget.items.length) {
return;
}


widget.onItemTap?.call(widget.items[index], index);


}

// ===========================================================================
// NAVIGATION
// ===========================================================================

/// Navigue vers l'élément précédent.
void _goToPrevious() {
if (widget.items.isEmpty) {
return;
}


final int target = (_navigation.currentPage - 1)
    .clamp(0, widget.items.length - 1)
    .toInt();

_goToPage(target);


}

/// Navigue vers l'élément suivant.
void _goToNext() {
if (widget.items.isEmpty) {
return;
}


final int target = (_navigation.currentPage + 1)
    .clamp(0, widget.items.length - 1)
    .toInt();

_goToPage(target);


}

/// Navigue vers un index précis.
///
/// Le PageController est utilisé sur mobile lorsque le PageView est actif.
/// Sinon, le ScrollController horizontal est utilisé.
void _goToPage(int index) {
if (!mounted || widget.items.isEmpty) {
return;
}


final int targetIndex =
    index.clamp(0, widget.items.length - 1).toInt();

if (_usesMobilePageView) {
  _navigation.animateToPage(
    index: targetIndex,
    itemCount: widget.items.length,
    duration: _navigationDuration,
    curve: _navigationCurve,
  );

  return;
}

if (!_horizontalController.hasClients || _currentLayout == null) {
  return;
}

final ScrollPosition position = _horizontalController.position;

final double itemExtent =
    _currentLayout!.cardWidth + widget.config.spacing;

final double targetOffset = (
  position.minScrollExtent + targetIndex * itemExtent
).clamp(
  position.minScrollExtent,
  position.maxScrollExtent,
);

_horizontalController.animateTo(
  targetOffset,
  duration: _navigationDuration,
  curve: _navigationCurve,
);

_setCurrentPage(targetIndex);


}

/// Traite la sélection d'un indicateur.
void _handleIndicatorSelected(int index) {
if (!mounted || index < 0 || index >= widget.items.length) {
return;
}


_goToPage(index);


}

// ===========================================================================
// SYNCHRONISATION DE LA PAGE ACTIVE
// ===========================================================================

/// Traite le changement de page provenant du PageView mobile.
void _handlePageChanged(int index) {
_setCurrentPage(index);
}

/// Synchronise la navigation et l'affichage des indicateurs.
///
/// Reconstruit le widget uniquement lorsque la page change réellement.
void _setCurrentPage(int index) {
if (!mounted || widget.items.isEmpty) {
return;
}


final int safeIndex =
    index.clamp(0, widget.items.length - 1).toInt();

if (_navigation.currentPage == safeIndex) {
  return;
}

_navigation.updateCurrentPage(safeIndex);

setState(() {});

_reportPageChanged(safeIndex);


}

// ===========================================================================
// BUILD
// ===========================================================================

@override
Widget build(BuildContext context) {
if (widget.items.isEmpty) {
return const SizedBox.shrink();
}


final GenericCarouselConfig config = widget.config;

final double screenWidth = MediaQuery.sizeOf(context).width;

final GenericCarouselLayout layout =
    GenericCarouselResponsive.resolve(
  screenWidth: screenWidth,
  config: config,
);

_currentLayout = layout;

final Widget carousel = _buildCarousel(layout, config);

return Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: <Widget>[
    if (_shouldShowHeader) _buildHeader(),
    if (config.backgroundColor != null)
      DecoratedBox(
        decoration: BoxDecoration(
          color: config.backgroundColor,
          borderRadius: BorderRadius.circular(config.borderRadius),
        ),
        child: _clipContent(carousel, config),
      )
    else
      _clipContent(carousel, config),
    if (_shouldShowIndicators(config))
      GenericCarouselIndicators(
        itemCount: widget.items.length,
        currentPage: _navigation.currentPage,
        activeColor: config.activeIndicatorColor,
        verticalPadding: config.dotsVerticalPadding,
        glass: GlassLayoutScope.maybeOf(context),
        transform: widget.transform,
        onPageSelected: _handleIndicatorSelected,
      ),
  ],
);


}

// ===========================================================================
// HEADER
// ===========================================================================

bool get _shouldShowHeader {
return widget.showHeader &&
(widget.header != null ||
(widget.title != null && widget.title!.trim().isNotEmpty) ||
widget.headerTrailing != null ||
(widget.showNavigation && _canNavigate));
}

Widget _buildHeader() {
final Widget? navigationButtons =
widget.showNavigation && _canNavigate
? Row(
mainAxisSize: MainAxisSize.min,
children: <Widget>[
_buildNavigationButton(
icon: Icons.chevron_left_rounded,
tooltip: 'Élément précédent',
onPressed: _goToPrevious,
),
const SizedBox(width: 8),
_buildNavigationButton(
icon: Icons.chevron_right_rounded,
tooltip: 'Élément suivant',
onPressed: _goToNext,
),
],
)
: null;


final Widget? trailing = _combineTrailing(
  widget.headerTrailing,
  navigationButtons,
);

return GenericCarouselHeader(
  title: widget.title,
  header: widget.header,
  trailing: trailing,
  padding: widget.headerPadding,
  titleStyle: widget.titleStyle,
);


}

/// Combine le widget personnalisé et les boutons de navigation.
Widget? _combineTrailing(
Widget? custom,
Widget? navigation,
) {
if (custom == null) {
return navigation;
}


if (navigation == null) {
  return custom;
}

return Row(
  mainAxisSize: MainAxisSize.min,
  children: <Widget>[
    custom,
    const SizedBox(width: 12),
    navigation,
  ],
);


}

/// Construit un bouton de navigation dans l'en-tête.
Widget _buildNavigationButton({
required IconData icon,
required String tooltip,
required VoidCallback onPressed,
}) {
final ColorScheme colorScheme = Theme.of(context).colorScheme;

return Tooltip(
message: tooltip,
child: GlassSurfaceContainer(
transform: widget.transform,
width: 38,
height: 38,
borderRadius: BorderRadius.circular(999),
backgroundOpacity: 0.65,
liftOnHover: true,
enabled: true,
onTap: onPressed,
padding: EdgeInsets.zero,
child: Center(
child: Icon(
icon,
size: 24,
color: colorScheme.surface,
),
),
),
);
}

// ===========================================================================
// CAROUSEL LAYOUT
// ===========================================================================

Widget _buildCarousel(
GenericCarouselLayout layout,
GenericCarouselConfig config,
) {
if (layout.isMobile && config.usePageViewOnMobile) {
return GenericCarouselMobile<T>(
items: widget.items,
itemBuilder: widget.itemBuilder,
navigation: _navigation,
height: layout.height,
viewportFraction: config.viewportFraction,
cardWidthFactor: config.cardWidthFactor,
horizontalPadding: config.horizontalPadding,
itemMargin: config.mobileItemMargin,
inactiveScale: config.inactiveScale,
spacing: config.spacing,
scrollable: config.scrollable,
physics: config.physics,
animateActivePage: config.animateActivePage,
onPageChanged: _handlePageChanged,
onItemTap: _handleItemTap,
);
}


return GenericCarouselHorizontal<T>(
  items: widget.items,
  itemBuilder: widget.itemBuilder,
  height: layout.height,
  cardWidth: layout.cardWidth,
  horizontalPadding: config.horizontalPadding,
  spacing: config.spacing,
  scrollable: config.scrollable,
  physics: config.physics,
  controller: _horizontalController,
  onItemTap: _handleItemTap,
);


}

// ===========================================================================
// CLIPPING AND INDICATORS
// ===========================================================================

/// Applique le clipping si nécessaire.
Widget _clipContent(
Widget child,
GenericCarouselConfig config,
) {
if (!config.clipContent && config.borderRadius <= 0) {
return child;
}


return ClipRRect(
  borderRadius: BorderRadius.circular(config.borderRadius),
  child: child,
);


}

/// Indique si les indicateurs doivent être affichés.
bool _shouldShowIndicators(GenericCarouselConfig config) {
return config.showDots && widget.items.length > 1;
}
}
