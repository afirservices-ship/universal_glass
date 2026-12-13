
/// Catégories de largeur utilisées par GenericCarousel.
enum GenericCarouselBreakpoint {
  mobile,
  tablet,
  desktop,
  tv,
}

/// Informations de layout calculées pour un carousel.
class GenericCarouselLayout {
  final GenericCarouselBreakpoint breakpoint;
  final double screenWidth;
  final double height;
  final double cardWidth;

  const GenericCarouselLayout({
    required this.breakpoint,
    required this.screenWidth,
    required this.height,
    required this.cardWidth,
  });

  bool get isMobile =>
      breakpoint == GenericCarouselBreakpoint.mobile;

  bool get isTablet =>
      breakpoint == GenericCarouselBreakpoint.tablet;

  bool get isDesktop =>
      breakpoint == GenericCarouselBreakpoint.desktop;

  bool get isTv =>
      breakpoint == GenericCarouselBreakpoint.tv;

  bool get usesHorizontalList => !isMobile;
}

