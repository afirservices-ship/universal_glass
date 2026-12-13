
import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

import '../app_bar/mobile_menu/app_mobile_menu.dart';

/// ============================================================================
/// APP GLASS SCAFFOLD
/// ============================================================================
///
/// Façade applicative de GlassScaffold.
///
/// Responsabilités :
/// - centraliser le menu mobile commun à l'application ;
/// - gérer le cycle de vie du contrôleur du menu latéral interne ;
/// - permettre l'utilisation d'un contrôleur externe facultatif ;
/// - centraliser les actions mobiles sans les redéclarer dans chaque page ;
/// - conserver les possibilités de personnalisation de GlassScaffold.
///
/// Le rendu du menu popup, les surfaces et les effets visuels restent gérés
/// par le package Universal Glass.
///
/// Exemple :
///
/// AppGlassScaffold(
///   title: 'Accueil',
///   sidebarMenuEnabled: true,
///   sidebarMenuItems: menuItems,
///   child: const HomeContent(),
/// )
///
/// ============================================================================
class AppGlassScaffold extends StatefulWidget {
  const AppGlassScaffold({
    super.key,
    required this.child,

    // AppBar.
    this.title,
    this.subtitle,
    this.showLogo = true,
    this.showBackButton = false,
    this.appBarEnabled = true,
    this.useGradientBackground,
    this.compactMode,
    this.appBarHeight,
    this.hideNavigation = true,
    this.showNavigationButton = false,
    this.onNavigationPressed,
    this.actions,
    this.mobileActionsBreakpoint = 700.0,

    // Menu latéral.
    this.sidebarMenuEnabled = false,
    this.sidebarMenuController,
    this.sidebarMenuItems = const <GlassMenuItem>[],
    this.sidebarMenuTitle,
    this.sidebarMenuHeader,
    this.sidebarMenuFooter,
    this.sidebarMenuConfig = const GlassMenuConfig(
      type: GlassMenuType.sidebar,
    ),
    this.sidebarMenuScrimColor = const Color(0x66000000),

    // Apparence du menu mobile.
    this.mobileMenuBackgroundColor,
    this.mobileMenuGradient,
    this.mobileMenuBackgroundOpacity = 1.0,
    this.mobileMenuBorderRadius = 14.0,
    this.mobileMenuElevation = 8.0,
    this.mobileMenuGlassStyle,
    this.mobileMenuPadding = const EdgeInsets.all(6.0),
    this.mobileMenuMinWidth = 180.0,
    this.mobileMenuMaxWidth = 280.0,
    this.mobileMenuDisableBackdropEffects = false,
    this.mobileMenuDisableShadow = false,

    // Mise en page.
    this.enableScroll = true,
    this.includeAppBarSpacing = true,
    this.maxWidth,
    this.padding,
    this.zoom,
    this.adaptiveZoom = false,
    this.tabletBreakpoint,
    this.desktopBreakpoint,
    this.desktopHorizontalPadding,
    this.tabletHorizontalPadding,
    this.mobileHorizontalPadding,
    this.smallMobileHorizontalPadding,

    // Effets.
    this.blur,
    this.noise,

    // Séparateur du menu latéral.
    this.sidebarMenuSeparatorBeforeIndex,
    this.sidebarMenuShowGroupSeparator = true,
    this.sidebarMenuSeparatorColor,
    this.sidebarMenuSeparatorThickness = 1.0,
    this.sidebarMenuSeparatorVerticalMargin = 8.0,
    this.sidebarMenuSeparatorHorizontalMargin = 16.0,
    this.sidebarMenuSeparatorGlow = 0.65,
    this.additionalMobileMenuActions =
    const <GlassAppBarMenuAction>[],
  });

  /// Contenu principal de la page.
  final Widget child;

  // ===========================================================================
  // APP BAR
  // ===========================================================================

  final String? title;
  final String? subtitle;

  final bool showLogo;
  final bool showBackButton;
  final bool appBarEnabled;

  final bool? useGradientBackground;
  final bool? compactMode;
  final double? appBarHeight;

  final bool hideNavigation;

final bool showNavigationButton;
    /// Callback personnalisé du bouton Navigation.
  ///
  /// Si aucun callback n'est fourni, le menu latéral de cette instance
  /// est ouvert ou fermé avec son contrôleur effectif.
  final VoidCallback? onNavigationPressed;

  final List<Widget>? actions;

  /// Largeur à partir de laquelle les actions mobiles sont remplacées
  /// par le menu centralisé.
  final double mobileActionsBreakpoint;

  // ===========================================================================
  // MENU LATÉRAL
  // ===========================================================================

  final bool sidebarMenuEnabled;

  /// Contrôleur facultatif fourni par l'appelant.
  ///
  /// Si aucune instance n'est fournie, le scaffold crée et gère son propre
  /// contrôleur.
  ///
  /// Le contrôleur externe reste la propriété de l'appelant.
  final GlassSidebarMenuController? sidebarMenuController;

  final List<GlassMenuItem> sidebarMenuItems;

  final String? sidebarMenuTitle;
  final Widget? sidebarMenuHeader;
  final Widget? sidebarMenuFooter;

  final GlassMenuConfig sidebarMenuConfig;
  final Color sidebarMenuScrimColor;

  // ===========================================================================
  // APPARENCE DU MENU MOBILE
  // ===========================================================================

  final Color? mobileMenuBackgroundColor;
  final Gradient? mobileMenuGradient;

  final double mobileMenuBackgroundOpacity;
  final double mobileMenuBorderRadius;
  final double mobileMenuElevation;

  final GlassStyle? mobileMenuGlassStyle;

  final EdgeInsetsGeometry mobileMenuPadding;

  final double mobileMenuMinWidth;
  final double mobileMenuMaxWidth;

  final bool mobileMenuDisableBackdropEffects;
  final bool mobileMenuDisableShadow;

  // ===========================================================================
  // MISE EN PAGE
  // ===========================================================================

  final bool enableScroll;
  final bool includeAppBarSpacing;

  final double? maxWidth;
  final EdgeInsetsGeometry? padding;

  final double? zoom;
  final bool adaptiveZoom;

  final double? tabletBreakpoint;
  final double? desktopBreakpoint;

  final double? desktopHorizontalPadding;
  final double? tabletHorizontalPadding;
  final double? mobileHorizontalPadding;
  final double? smallMobileHorizontalPadding;

  // ===========================================================================
  // EFFETS
  // ===========================================================================

  final double? blur;
  final double? noise;

  // ===========================================================================
  // SÉPARATEUR DU MENU LATÉRAL
  // ===========================================================================

  final int? sidebarMenuSeparatorBeforeIndex;

  final bool sidebarMenuShowGroupSeparator;

  final Color? sidebarMenuSeparatorColor;

  final double sidebarMenuSeparatorThickness;
  final double sidebarMenuSeparatorVerticalMargin;
  final double sidebarMenuSeparatorHorizontalMargin;
  final double sidebarMenuSeparatorGlow;

  final List<GlassAppBarMenuAction> additionalMobileMenuActions;

  @override
  State<AppGlassScaffold> createState() => _AppGlassScaffoldState();
}

class _AppGlassScaffoldState extends State<AppGlassScaffold> {
  /// Contrôleur créé et possédé par cette instance du scaffold.
  ///
  /// Il est toujours libéré par ce State, contrairement à un éventuel
  /// contrôleur externe fourni dans [AppGlassScaffold.sidebarMenuController].
  late final GlassSidebarMenuController _internalSidebarController;

  /// Contrôleur effectif du menu latéral.
  ///
  /// Chaque instance de AppGlassScaffold conserve ainsi son propre contrôleur
  /// par défaut, sans écraser celui d'une autre route.
  GlassSidebarMenuController get _effectiveSidebarController {
    return widget.sidebarMenuController ?? _internalSidebarController;
  }

  /// Gère la navigation en utilisant le contrôleur de cette instance.
///
/// Un callback personnalisé peut remplacer le comportement par défaut.
void _handleNavigationPressed() {
  final VoidCallback? callback = widget.onNavigationPressed;

  if (callback != null) {
    callback();
    return;
  }

  _effectiveSidebarController.toggle();
}

  @override
  void initState() {
    super.initState();

    _internalSidebarController = GlassSidebarMenuController();
  }

  @override
  void dispose() {
    // On libère uniquement le contrôleur créé par cette instance.
    //
    // Si un contrôleur externe a été fourni, son cycle de vie reste géré
    // par l'appelant.
    _internalSidebarController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sidebarController = _effectiveSidebarController;

    return GlassScaffold(
      // ======================================================================
      // APP BAR
      // ======================================================================

      title: widget.title,
      subtitle: widget.subtitle,
      showLogo: widget.showLogo,
      showBackButton: widget.showBackButton,
      appBarEnabled: widget.appBarEnabled,
      useGradientBackground: widget.useGradientBackground,
      compactMode: widget.compactMode,
      appBarHeight: widget.appBarHeight,
      hideNavigation: widget.hideNavigation,
      onNavigationPressed: _handleNavigationPressed,
      actions: widget.actions,

      // ======================================================================
      // MENU MOBILE CENTRALISÉ
      // ======================================================================
      //
      // Les actions sont déclarées une seule fois dans AppMobileMenu.
      // L'action Navigation reçoit directement le contrôleur de cette
      // instance de AppGlassScaffold.
      //
      // AppMobileMenu.build doit accepter le paramètre nommé
      // sidebarController, comme dans la version indiquée ci-dessous.
      // ======================================================================
      mobileMenuActions: AppMobileMenu.build(
        context,
        sidebarController: sidebarController,
        additionalActions: widget.additionalMobileMenuActions,
      ),
      mobileActionsBreakpoint: widget.mobileActionsBreakpoint,

      // ======================================================================
      // APPARENCE DU MENU MOBILE
      // ======================================================================
      mobileMenuBackgroundColor: widget.mobileMenuBackgroundColor,
      mobileMenuGradient: widget.mobileMenuGradient,
      mobileMenuBackgroundOpacity: widget.mobileMenuBackgroundOpacity,
      mobileMenuBorderRadius: widget.mobileMenuBorderRadius,
      mobileMenuElevation: widget.mobileMenuElevation,
      mobileMenuGlassStyle: widget.mobileMenuGlassStyle,
      mobileMenuPadding: widget.mobileMenuPadding,
      mobileMenuMinWidth: widget.mobileMenuMinWidth,
      mobileMenuMaxWidth: widget.mobileMenuMaxWidth,
      mobileMenuDisableBackdropEffects: widget.mobileMenuDisableBackdropEffects,
      mobileMenuDisableShadow: widget.mobileMenuDisableShadow,

      // ======================================================================
      // MENU LATÉRAL
      // ======================================================================

      sidebarMenuEnabled: widget.sidebarMenuEnabled,
      sidebarMenuController: sidebarController,
      sidebarMenuItems: widget.sidebarMenuItems,
      sidebarMenuTitle: widget.sidebarMenuTitle,
      sidebarMenuHeader: widget.sidebarMenuHeader,
      sidebarMenuFooter: widget.sidebarMenuFooter,
      sidebarMenuConfig: widget.sidebarMenuConfig,
      sidebarMenuScrimColor: widget.sidebarMenuScrimColor,

      // ======================================================================
      // SÉPARATEUR DU MENU LATÉRAL
      // ======================================================================

      sidebarMenuSeparatorBeforeIndex:
          widget.sidebarMenuSeparatorBeforeIndex,
      sidebarMenuShowGroupSeparator: widget.sidebarMenuShowGroupSeparator,
      sidebarMenuSeparatorColor: widget.sidebarMenuSeparatorColor,
      sidebarMenuSeparatorThickness:
          widget.sidebarMenuSeparatorThickness,
      sidebarMenuSeparatorVerticalMargin:
          widget.sidebarMenuSeparatorVerticalMargin,
      sidebarMenuSeparatorHorizontalMargin:
          widget.sidebarMenuSeparatorHorizontalMargin,
      sidebarMenuSeparatorGlow: widget.sidebarMenuSeparatorGlow,

      // ======================================================================
      // MISE EN PAGE
      // ======================================================================

      enableScroll: widget.enableScroll,
      includeAppBarSpacing: widget.includeAppBarSpacing,
      maxWidth: widget.maxWidth,
      padding: widget.padding,
      zoom: widget.zoom,
      adaptiveZoom: widget.adaptiveZoom,
      tabletBreakpoint: widget.tabletBreakpoint,
      desktopBreakpoint: widget.desktopBreakpoint,
      desktopHorizontalPadding: widget.desktopHorizontalPadding,
      tabletHorizontalPadding: widget.tabletHorizontalPadding,
      mobileHorizontalPadding: widget.mobileHorizontalPadding,
      smallMobileHorizontalPadding: widget.smallMobileHorizontalPadding,

      // ======================================================================
      // EFFETS
      // ======================================================================

      blur: widget.blur,
      noise: widget.noise,

      // ======================================================================
      // CONTENU
      // ======================================================================

      child: widget.child,
    );
  }
}

