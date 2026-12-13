
import 'package:universal_glass/components/carousel/generic_carousel_config.dart';
import 'package:universal_glass/components/carousel/generic_carousel_layout.dart';

/// Résout les dimensions et le breakpoint du carrousel.
///
/// Responsabilités :
/// - déterminer le breakpoint à partir de la largeur disponible ;
/// - appliquer le breakpoint mobile forcé, si nécessaire ;
/// - déterminer la hauteur adaptée au breakpoint effectif ;
/// - résoudre la largeur de référence des cartes.
///
/// Cette classe ne contient aucune logique de rendu.
///
/// Exemple :
/// ```dart
/// final GenericCarouselLayout layout =
///     GenericCarouselResponsive.resolve(
///   screenWidth: 390,
///   config: GenericCarouselConfig.standard,
/// );
///
/// print(layout.breakpoint);
/// print(layout.height);
/// print(layout.cardWidth);
/// ```
class GenericCarouselResponsive {
  const GenericCarouselResponsive._();

  /// Résout la disposition du carrousel.
  ///
  /// [screenWidth] correspond à la largeur utilisée pour déterminer
  /// le breakpoint responsive.
  ///
  /// [config] contient les dimensions et les options de configuration.
  static GenericCarouselLayout resolve({
    required double screenWidth,
    required GenericCarouselConfig config,
  }) {
    // Détermine le breakpoint naturel.
    final GenericCarouselBreakpoint detectedBreakpoint;

    if (screenWidth < 650) {
      detectedBreakpoint = GenericCarouselBreakpoint.mobile;
    } else if (screenWidth < 1050) {
      detectedBreakpoint = GenericCarouselBreakpoint.tablet;
    } else if (screenWidth < 1600) {
      detectedBreakpoint = GenericCarouselBreakpoint.desktop;
    } else {
      detectedBreakpoint = GenericCarouselBreakpoint.tv;
    }

    // Applique éventuellement la disposition mobile forcée.
    final GenericCarouselBreakpoint breakpoint =
        config.forceMobileLayout == true
            ? GenericCarouselBreakpoint.mobile
            : detectedBreakpoint;

    // Résout la hauteur selon le breakpoint effectif.
    final double height = config.height ??
        switch (breakpoint) {
          GenericCarouselBreakpoint.mobile => config.mobileHeight,
          GenericCarouselBreakpoint.tablet => config.tabletHeight,
          GenericCarouselBreakpoint.desktop => config.desktopHeight,
          GenericCarouselBreakpoint.tv => config.tvHeight,
        };

    // Largeur de référence pour les cartes des dispositions larges.
    final double defaultCardWidth = switch (breakpoint) {
      GenericCarouselBreakpoint.mobile => screenWidth,
      GenericCarouselBreakpoint.tablet => 250,
      GenericCarouselBreakpoint.desktop => 230,
      GenericCarouselBreakpoint.tv => 210,
    };

    final double cardWidth =
        config.desktopCardWidth ?? defaultCardWidth;

    return GenericCarouselLayout(
      breakpoint: breakpoint,
      screenWidth: screenWidth,
      height: height,
      cardWidth: cardWidth,
    );
  }
}

