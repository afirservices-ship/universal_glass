import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/components/menus/core/glass_menu_config.dart';
import 'package:universal_glass/components/menus/core/glass_menu_item.dart';
import 'package:universal_glass/components/menus/core/glass_menu_types.dart';
import 'package:universal_glass/components/menus/sidebar/glass_sidebar_menu.dart';
import 'package:universal_glass/components/menus/sidebar/glass_sidebar_menu_controller.dart';

import 'package:universal_glass/components/surface/glass_surface_container.dart';
import 'package:universal_glass/core/app_bar/glass_app_bar_menu_action.dart';
import 'package:universal_glass/core/app_bar/universal_app_bar.dart';
import 'package:universal_glass/core/layout/glass_layout_extensions.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/provider/glass_theme_provider.dart';
import 'package:universal_glass/provider/glass_theme_state.dart';
import 'package:universal_glass/theme/glass_effects.dart';
import 'package:universal_glass/theme/glass_scale_engine.dart';
import 'package:universal_glass/theme/glass_scale_scope.dart';

import 'glass_background.dart';

/// ============================================================================
/// GLASS SCAFFOLD
/// ============================================================================
///
/// Scaffold principal de Universal Glass.
///
/// Architecture :
///
/// GlassScaffold
/// └── GlassScaleScope
///     └── GlassLayoutScope
///         └── _GlassScaffoldContent
///             └── Scaffold
///                 ├── GlassSurfaceContainer
///                 │   └── UniversalAppBar
///                 └── Body
///                     ├── GlassBackground
///                     ├── Contenu responsive
///                     └── GlassSidebarMenu (optionnel)
///
/// RESPONSABILITÉS
/// ============================================================================
///
/// GlassScaleScope
/// → zoom global
///
/// GlassLayoutScope
/// → responsive
/// → breakpoints
/// → densité
/// → paddings
/// → largeur maximale
/// → GlassStyle effectif
///
/// GlassScaffold
/// → structure générale
/// → AppBar
/// → arrière-plan
/// → scroll
/// → intégration du menu latéral
///
/// GlassSurfaceContainer
/// → surface visuelle
///
/// UniversalAppBar
/// → contenu visuel de l'AppBar
///
/// GlassSidebarMenu
/// → navigation latérale
/// → voile arrière
/// → animation d'ouverture et de fermeture
///
/// IMPORTANT
/// ============================================================================
///
/// Le menu latéral est rendu dans le body du Scaffold.
/// Il ne recouvre donc pas l'AppBar.
///
/// Pour le contrôler depuis une page, fournir un
/// [GlassSidebarMenuController] externe.
///
/// Exemple :
///
/// final controller = GlassSidebarMenuController();
///
/// GlassScaffold(
///   sidebarMenuEnabled: true,
///   sidebarMenuController: controller,
///   sidebarMenuItems: [...],
///   child: ElevatedButton(
///     onPressed: controller.toggle,
///     child: const Text('Ouvrir le menu'),
///   ),
/// );
class GlassScaffold extends ConsumerWidget {
  // ==========================================================================
  // CONTENU
  // ==========================================================================

  /// Contenu principal de la page.
  final Widget child;

  // ==========================================================================
  // APP BAR
  // ==========================================================================

  final String? title;
  final String? subtitle;

  final bool showLogo;
  final bool showBackButton;

  /// Active ou désactive complètement l'AppBar.
  ///
  /// Cette propriété est distincte de [hideNavigation].
  final bool appBarEnabled;

  /// Indique si un rendu de type gradient est souhaité par l'AppBar.
  ///
  /// Cette propriété ne choisit pas le GlassStyle global.
  final bool? useGradientBackground;

  /// Mode compact de l'AppBar.
  ///
  /// Si null, le comportement par défaut est utilisé.
  final bool? compactMode;

  /// Hauteur personnalisée de l'AppBar.
  ///
  /// La valeur est limitée entre kToolbarHeight et 200.
  final double? appBarHeight;

  /// Contrôle la navigation interne de l'AppBar.
  final bool hideNavigation;

  final bool showNavigationButton;

  final VoidCallback? onNavigationPressed;

  /// Actions personnalisées de l'AppBar.
  final List<Widget>? actions;

  /// Actions regroupées dans un menu sur les petits écrans.
  final List<GlassAppBarMenuAction>? mobileMenuActions;

  /// Largeur sous laquelle les actions sont regroupées dans un menu.
  final double mobileActionsBreakpoint;

  // ==========================================================================
  // APP BAR — APPARENCE DES ACTIONS
  // ==========================================================================

  final double? actionBackgroundOpacity;
  final double? actionAccentOpacity;
  final double? actionBorderOpacity;
  final double? actionBorderWidth;
  final double? actionShadowOpacity;
  final double? actionShadowBlur;
  final double? actionShadowOffsetY;

  /// Opacité de l'ombre générale de l'AppBar.
  final double? shadowOpacity;

  // ==========================================================================
  // AFFICHAGE
  // ==========================================================================

  /// Largeur maximale locale.
  ///
  /// Si null, utilise la largeur définie par le thème.
  final double? maxWidth;

  /// Padding local du contenu.
  ///
  /// Si null, utilise le padding responsive.
  final EdgeInsetsGeometry? padding;

  /// Zoom local.
  ///
  /// Si null, utilise le zoom défini par le thème.
  final double? zoom;

  /// Adapte automatiquement le zoom sur les petits écrans.
  final bool adaptiveZoom;

  /// Breakpoint tablette local.
  final double? tabletBreakpoint;

  /// Breakpoint desktop local.
  final double? desktopBreakpoint;

  /// Padding horizontal desktop.
  final double? desktopHorizontalPadding;

  /// Padding horizontal tablette.
  final double? tabletHorizontalPadding;

  /// Padding horizontal mobile.
  final double? mobileHorizontalPadding;

  /// Padding horizontal petit mobile.
  final double? smallMobileHorizontalPadding;

  // ==========================================================================
  // SCROLL
  // ==========================================================================

  /// Active le défilement vertical du contenu.
  final bool enableScroll;

  // ==========================================================================
  // APP BAR — EFFETS
  // ==========================================================================

  /// Flou de l'AppBar.
  ///
  /// Si null, utilise theme.effectiveBlur.
  final double? blur;

  /// Noise de l'AppBar.
  ///
  /// Si null, utilise theme.effectiveNoise.
  final double? noise;

  /// Ajoute un espace au-dessus du contenu pour tenir compte de l'AppBar.
  ///
  /// Mettre false pour désactiver cet espacement automatique.
  final bool includeAppBarSpacing;

  // ==========================================================================
  // APP BAR — MENU MOBILE
  // ==========================================================================

  /// Couleur de fond du menu mobile.
  final Color? mobileMenuBackgroundColor;

  /// Dégradé du fond du menu mobile.
  final Gradient? mobileMenuGradient;

  /// Opacité du fond du menu mobile.
  final double mobileMenuBackgroundOpacity;

  /// Rayon des coins du menu mobile.
  final double mobileMenuBorderRadius;

  /// Élévation du menu mobile.
  final double mobileMenuElevation;

  /// Style Glass facultatif du menu mobile.
  final GlassStyle? mobileMenuGlassStyle;

  /// Padding intérieur du menu mobile.
  final EdgeInsetsGeometry mobileMenuPadding;

  /// Largeur minimale du menu mobile.
  final double mobileMenuMinWidth;

  /// Largeur maximale du menu mobile.
  final double mobileMenuMaxWidth;

  /// Désactive les effets d'arrière-plan du menu mobile.
  final bool mobileMenuDisableBackdropEffects;

  /// Désactive l'ombre du menu mobile.
  final bool mobileMenuDisableShadow;

  // ==========================================================================
  // MENU LATÉRAL
  // ==========================================================================

  /// Active ou désactive le menu latéral.
  ///
  /// Désactivé par défaut pour préserver le comportement des pages existantes.
  final bool sidebarMenuEnabled;

  /// Contrôleur externe facultatif du menu latéral.
  ///
  /// Il permet de commander le menu depuis n'importe quel widget ayant accès
  /// à cette instance.
  ///
  /// Si null, le menu utilise son propre contrôleur.
  final GlassSidebarMenuController? sidebarMenuController;

  /// Éléments affichés dans le menu latéral.
  final List<GlassMenuItem> sidebarMenuItems;

  /// Titre du menu latéral.
  final String? sidebarMenuTitle;

  /// En-tête personnalisé du menu latéral.
  final Widget? sidebarMenuHeader;

  /// Pied de page personnalisé du menu latéral.
  final Widget? sidebarMenuFooter;

  /// Configuration visuelle et comportementale du menu latéral.
  final GlassMenuConfig sidebarMenuConfig;

  /// Couleur du voile arrière lorsque le menu est ouvert.
  final Color sidebarMenuScrimColor;

  // ==========================================================================
  // MENU LATÉRAL — SÉPARATEUR DE GROUPES
  // ==========================================================================

  /// Index du premier élément du second groupe, parmi les éléments visibles.
  ///
  /// Exemple : 8 affiche le séparateur avant le neuvième élément visible.
  /// null désactive la position du séparateur.
  final int? sidebarMenuSeparatorBeforeIndex;

  /// Active ou désactive le séparateur lumineux.
  final bool sidebarMenuShowGroupSeparator;

  /// Couleur du séparateur.
  ///
  /// Si null, la couleur principale du thème Flutter est utilisée.
  final Color? sidebarMenuSeparatorColor;

  /// Épaisseur du séparateur lumineux.
  final double sidebarMenuSeparatorThickness;

  /// Marge verticale autour du séparateur.
  final double sidebarMenuSeparatorVerticalMargin;

  /// Marge horizontale du séparateur.
  final double sidebarMenuSeparatorHorizontalMargin;

  /// Intensité de la lueur, comprise entre 0 et 1.
  final double sidebarMenuSeparatorGlow;

  // ==========================================================================
  // CONSTRUCTEUR
  // ==========================================================================

  const GlassScaffold({
    super.key,
    required this.child,

    // AppBar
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
    this.mobileMenuActions,
    this.mobileActionsBreakpoint = 700.0,
    // AppBar — apparence des actions
    this.actionBackgroundOpacity,
    this.actionAccentOpacity,
    this.actionBorderOpacity,
    this.actionBorderWidth,
    this.actionShadowOpacity,
    this.actionShadowBlur,
    this.actionShadowOffsetY,
    this.shadowOpacity,

    // Affichage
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

    // Scroll
    this.enableScroll = true,

    // AppBar — effets
    this.blur,
    this.noise,
    this.includeAppBarSpacing = true,

    // AppBar — menu mobile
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

    // Menu latéral
    this.sidebarMenuEnabled = false,
    this.sidebarMenuController,
    this.sidebarMenuItems = const <GlassMenuItem>[],
    this.sidebarMenuTitle,
    this.sidebarMenuHeader,
    this.sidebarMenuFooter,
    this.sidebarMenuConfig = const GlassMenuConfig(type: GlassMenuType.sidebar),
    this.sidebarMenuScrimColor = const Color(0x66000000),

    // Menu latéral — séparateur de groupes
    this.sidebarMenuSeparatorBeforeIndex,
    this.sidebarMenuShowGroupSeparator = true,
    this.sidebarMenuSeparatorColor,
    this.sidebarMenuSeparatorThickness = 1.0,
    this.sidebarMenuSeparatorVerticalMargin = 8.0,
    this.sidebarMenuSeparatorHorizontalMargin = 16.0,
    this.sidebarMenuSeparatorGlow = 0.65,
  });

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ------------------------------------------------------------------------
    // THÈME
    // ------------------------------------------------------------------------

    final GlassThemeState theme = ref.watch(glassThemeProvider);
    final display = theme.display.normalized();

    // ------------------------------------------------------------------------
    // DIMENSIONS ÉCRAN
    // ------------------------------------------------------------------------

    final Size screenSize = MediaQuery.sizeOf(context);
    final double screenWidth = screenSize.width;

    // ------------------------------------------------------------------------
    // BREAKPOINT TABLETTE
    // ------------------------------------------------------------------------

    final double effectiveTabletBreakpoint =
        (tabletBreakpoint ?? display.tabletBreakpoint)
            .clamp(400.0, 1200.0)
            .toDouble();

    // ------------------------------------------------------------------------
    // ADAPTATION DU ZOOM
    // ------------------------------------------------------------------------

    final bool isVerySmallMobile = screenWidth < 375.0;
    final bool isMobile = screenWidth < effectiveTabletBreakpoint;

    double effectiveZoom = (zoom ?? display.zoom)
        .clamp(GlassScaleEngine.minScale, GlassScaleEngine.maxScale)
        .toDouble();

    if (adaptiveZoom) {
      if (isVerySmallMobile) {
        effectiveZoom *= 0.90;
      } else if (isMobile) {
        effectiveZoom *= 0.95;
      }

      effectiveZoom = effectiveZoom
          .clamp(GlassScaleEngine.minScale, GlassScaleEngine.maxScale)
          .toDouble();
    }

    // ------------------------------------------------------------------------
    // EFFETS
    // ------------------------------------------------------------------------

    final double currentBlur = blur ?? theme.effectiveBlur;
    final double currentNoise = noise ?? theme.effectiveNoise;

    // Le body ne reçoit pas le blur de l'AppBar.
    const double bodyBlur = 0.0;

    // ------------------------------------------------------------------------
    // MODE COMPACT EFFECTIF
    // ------------------------------------------------------------------------

    final bool effectiveCompactMode = compactMode ?? false;

    // ------------------------------------------------------------------------
    // HAUTEUR APP BAR
    // ------------------------------------------------------------------------

    final double? normalizedAppBarHeight =
        appBarHeight != null && appBarHeight!.isFinite
        ? appBarHeight!.clamp(kToolbarHeight, 200.0).toDouble()
        : null;

    final double effectiveAppBarHeight =
        normalizedAppBarHeight ??
        (effectiveCompactMode
            ? kToolbarHeight
            : UniversalAppBar.getAppBarHeight(screenWidth));

    // ------------------------------------------------------------------------
    // ARBRE PRINCIPAL
    // ------------------------------------------------------------------------

    return GlassScaleScope(
      scale: effectiveZoom,
      child: GlassLayoutScope(
        maxWidth: maxWidth,
        desktopBreakpoint: desktopBreakpoint,
        tabletBreakpoint: tabletBreakpoint,
        desktopPadding: desktopHorizontalPadding,
        tabletPadding: tabletHorizontalPadding,
        mobilePadding: mobileHorizontalPadding,
        smallMobilePadding: smallMobileHorizontalPadding,
        child: _GlassScaffoldContent(
          // AppBar
          title: title,
          subtitle: subtitle,
          showLogo: showLogo,
          showBackButton: showBackButton,
          appBarEnabled: appBarEnabled,
          useGradientBackground: useGradientBackground,
          currentBlur: currentBlur,
          currentNoise: currentNoise,
          compactMode: effectiveCompactMode,
          hideNavigation: hideNavigation,
          showNavigationButton: showNavigationButton,
          onNavigationPressed: onNavigationPressed,
          actions: actions,
          mobileMenuActions: mobileMenuActions,
          mobileActionsBreakpoint: mobileActionsBreakpoint,

          // AppBar — menu mobile
          mobileMenuBackgroundColor: mobileMenuBackgroundColor,
          mobileMenuGradient: mobileMenuGradient,
          mobileMenuBackgroundOpacity: mobileMenuBackgroundOpacity,
          mobileMenuBorderRadius: mobileMenuBorderRadius,
          mobileMenuElevation: mobileMenuElevation,
          mobileMenuGlassStyle: mobileMenuGlassStyle,
          mobileMenuPadding: mobileMenuPadding,
          mobileMenuMinWidth: mobileMenuMinWidth,
          mobileMenuMaxWidth: mobileMenuMaxWidth,
          mobileMenuDisableBackdropEffects: mobileMenuDisableBackdropEffects,
          mobileMenuDisableShadow: mobileMenuDisableShadow,

          // AppBar — apparence
          actionBackgroundOpacity: actionBackgroundOpacity,
          actionAccentOpacity: actionAccentOpacity,
          actionBorderOpacity: actionBorderOpacity,
          actionBorderWidth: actionBorderWidth,
          actionShadowOpacity: actionShadowOpacity,
          actionShadowBlur: actionShadowBlur,
          actionShadowOffsetY: actionShadowOffsetY,
          shadowOpacity: shadowOpacity,

          // Affichage
          padding: padding,
          enableScroll: enableScroll,
          bodyBlur: bodyBlur,
          appBarHeight: effectiveAppBarHeight,
          effectiveZoom: effectiveZoom,
          includeAppBarSpacing: includeAppBarSpacing,

          // Menu latéral
          sidebarMenuEnabled: sidebarMenuEnabled,
          sidebarMenuController: sidebarMenuController,
          sidebarMenuItems: sidebarMenuItems,
          sidebarMenuTitle: sidebarMenuTitle,
          sidebarMenuHeader: sidebarMenuHeader,
          sidebarMenuFooter: sidebarMenuFooter,
          sidebarMenuConfig: sidebarMenuConfig,
          sidebarMenuScrimColor: sidebarMenuScrimColor,

          // Menu latéral — séparateur de groupes
          sidebarMenuSeparatorBeforeIndex: sidebarMenuSeparatorBeforeIndex,
          sidebarMenuShowGroupSeparator: sidebarMenuShowGroupSeparator,
          sidebarMenuSeparatorColor: sidebarMenuSeparatorColor,
          sidebarMenuSeparatorThickness: sidebarMenuSeparatorThickness,
          sidebarMenuSeparatorVerticalMargin:
              sidebarMenuSeparatorVerticalMargin,
          sidebarMenuSeparatorHorizontalMargin:
              sidebarMenuSeparatorHorizontalMargin,
          sidebarMenuSeparatorGlow: sidebarMenuSeparatorGlow,

          child: child,
        ),
      ),
    );
  }
}

// =============================================================================
// GLASS SCAFFOLD CONTENT
// =============================================================================

class _GlassScaffoldContent extends ConsumerWidget {
  // ==========================================================================
  // CONTENU ET APP BAR
  // ==========================================================================

  final Widget child;

  final String? title;
  final String? subtitle;

  final bool showLogo;
  final bool showBackButton;
  final bool appBarEnabled;

  final bool? useGradientBackground;

  final double currentBlur;
  final double currentNoise;

  final bool compactMode;
  final bool hideNavigation;
final bool showNavigationButton;
  final VoidCallback? onNavigationPressed;

  final List<Widget>? actions;

  final List<GlassAppBarMenuAction>? mobileMenuActions;
  final double mobileActionsBreakpoint;

  // ==========================================================================
  // APP BAR — MENU MOBILE
  // ==========================================================================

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

  // ==========================================================================
  // APP BAR — APPARENCE
  // ==========================================================================

  final double? actionBackgroundOpacity;
  final double? actionAccentOpacity;
  final double? actionBorderOpacity;
  final double? actionBorderWidth;
  final double? actionShadowOpacity;
  final double? actionShadowBlur;
  final double? actionShadowOffsetY;
  final double? shadowOpacity;

  // ==========================================================================
  // AFFICHAGE ET SCROLL
  // ==========================================================================

  final EdgeInsetsGeometry? padding;
  final bool enableScroll;

  final double bodyBlur;
  final double appBarHeight;
  final double effectiveZoom;

  final bool includeAppBarSpacing;

  // ==========================================================================
  // MENU LATÉRAL
  // ==========================================================================

  final bool sidebarMenuEnabled;
  final GlassSidebarMenuController? sidebarMenuController;
  final List<GlassMenuItem> sidebarMenuItems;
  final String? sidebarMenuTitle;
  final Widget? sidebarMenuHeader;
  final Widget? sidebarMenuFooter;
  final GlassMenuConfig sidebarMenuConfig;
  final Color sidebarMenuScrimColor;
  // ==========================================================================
  // MENU LATÉRAL — SÉPARATEUR DE GROUPES
  // ==========================================================================

  final int? sidebarMenuSeparatorBeforeIndex;
  final bool sidebarMenuShowGroupSeparator;
  final Color? sidebarMenuSeparatorColor;
  final double sidebarMenuSeparatorThickness;
  final double sidebarMenuSeparatorVerticalMargin;
  final double sidebarMenuSeparatorHorizontalMargin;
  final double sidebarMenuSeparatorGlow;

  // ==========================================================================
  // CONSTRUCTEUR
  // ==========================================================================

  const _GlassScaffoldContent({
    required this.child,

    // AppBar
    required this.title,
    required this.subtitle,
    required this.showLogo,
    required this.showBackButton,
    required this.appBarEnabled,
    required this.useGradientBackground,
    required this.currentBlur,
    required this.currentNoise,
    required this.compactMode,
    required this.hideNavigation,
    required this.showNavigationButton,
    required this.onNavigationPressed,
    required this.actions,
    required this.mobileMenuActions,
    required this.mobileActionsBreakpoint,

    // AppBar — menu mobile
    required this.mobileMenuBackgroundColor,
    required this.mobileMenuGradient,
    required this.mobileMenuBackgroundOpacity,
    required this.mobileMenuBorderRadius,
    required this.mobileMenuElevation,
    required this.mobileMenuGlassStyle,
    required this.mobileMenuPadding,
    required this.mobileMenuMinWidth,
    required this.mobileMenuMaxWidth,
    required this.mobileMenuDisableBackdropEffects,
    required this.mobileMenuDisableShadow,

    // AppBar — apparence
    required this.actionBackgroundOpacity,
    required this.actionAccentOpacity,
    required this.actionBorderOpacity,
    required this.actionBorderWidth,
    required this.actionShadowOpacity,
    required this.actionShadowBlur,
    required this.actionShadowOffsetY,
    required this.shadowOpacity,

    // Affichage et scroll
    required this.padding,
    required this.enableScroll,
    required this.bodyBlur,
    required this.appBarHeight,
    required this.effectiveZoom,
    required this.includeAppBarSpacing,

    // Menu latéral
    required this.sidebarMenuEnabled,
    required this.sidebarMenuController,
    required this.sidebarMenuItems,
    required this.sidebarMenuTitle,
    required this.sidebarMenuHeader,
    required this.sidebarMenuFooter,
    required this.sidebarMenuConfig,
    required this.sidebarMenuScrimColor,

    // Menu latéral — séparateur de groupes
    required this.sidebarMenuSeparatorBeforeIndex,
    required this.sidebarMenuShowGroupSeparator,
    required this.sidebarMenuSeparatorColor,
    required this.sidebarMenuSeparatorThickness,
    required this.sidebarMenuSeparatorVerticalMargin,
    required this.sidebarMenuSeparatorHorizontalMargin,
    required this.sidebarMenuSeparatorGlow,
  });

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ------------------------------------------------------------------------
    // LAYOUT CENTRAL
    // ------------------------------------------------------------------------

    final layout = context.glassLayout;

    // ------------------------------------------------------------------------
    // STYLE GLOBAL
    // ------------------------------------------------------------------------

    final GlassStyle appBarStyle = layout.effectiveGlassStyle;

    // ------------------------------------------------------------------------
    // GRADIENT ACTIF DU THÈME
    // ------------------------------------------------------------------------

    final List<Color> activeGradient = List<Color>.unmodifiable(
      layout.theme.activeGradient,
    );

    // ------------------------------------------------------------------------
    // PADDING
    // ------------------------------------------------------------------------

    final EdgeInsetsGeometry basePadding = padding ?? layout.dynamicPadding;

    final double topSpacing = includeAppBarSpacing
        ? (appBarEnabled ? appBarHeight + 8.0 : 8.0)
        : 6.0;

    final EdgeInsetsGeometry contentPadding = basePadding.add(
      EdgeInsets.only(top: topSpacing),
    );

    // ------------------------------------------------------------------------
    // CONTENU PRINCIPAL
    // ------------------------------------------------------------------------

    Widget content = Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: layout.effectiveMaxWidth),
        child: child,
      ),
    );

    // ------------------------------------------------------------------------
    // SCROLL
    // ------------------------------------------------------------------------

    if (enableScroll) {
      content = SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: contentPadding,
        child: content,
      );
    } else {
      content = Padding(padding: contentPadding, child: content);
    }

    // ------------------------------------------------------------------------
    // APP BAR
    // ------------------------------------------------------------------------

    final PreferredSizeWidget? appBar = appBarEnabled
        ? PreferredSize(
            preferredSize: Size.fromHeight(appBarHeight),
            child: GlassSurfaceContainer(
              key: ValueKey(
                'preview_match_${appBarStyle.name}_'
                '${layout.theme.useAquaStyle}_'
                '$appBarHeight',
              ),
              style: GlassStyle.opaqueMat,
              role: GlassSurfaceRole.appBar,
              customGradient: null,
              customKey: null,
              backgroundOpacity: 1.0,
              disableBackdropEffects: true,
              effects: GlassEffects(
                bgGradient: activeGradient,
                bgBlur: 0,
                bgNoise: 0,
              ),
              borderRadius: BorderRadius.zero,
              width: double.infinity,
              height: appBarHeight,
              padding: EdgeInsets.zero,
              liftOnHover: false,
              clipBehavior: Clip.antiAlias,
              child: UniversalAppBar(
                height: appBarHeight,
                title: title,
                subtitle: subtitle,
                showLogo: showLogo,
                showBackButton: showBackButton,
                useGradientBackground:
                    useGradientBackground ??
                    _isGradientStyle(GlassStyle.opaqueMat),
                compactMode: compactMode,
                hideNavigation: hideNavigation,
                onNavigationPressed: onNavigationPressed,
                actions: actions,

                // ------------------------------------------------------------
                // MENU MOBILE — ACTIONS
                // ------------------------------------------------------------
                mobileMenuActions: mobileMenuActions,
                mobileActionsBreakpoint: mobileActionsBreakpoint,

                // ------------------------------------------------------------
                // MENU MOBILE — APPARENCE
                // ------------------------------------------------------------
                mobileMenuBackgroundColor: mobileMenuBackgroundColor,
                mobileMenuGradient: mobileMenuGradient,
                mobileMenuBackgroundOpacity: mobileMenuBackgroundOpacity,
                mobileMenuBorderRadius: mobileMenuBorderRadius,
                mobileMenuElevation: mobileMenuElevation,
                mobileMenuGlassStyle: mobileMenuGlassStyle,
                mobileMenuPadding: mobileMenuPadding,
                mobileMenuMinWidth: mobileMenuMinWidth,
                mobileMenuMaxWidth: mobileMenuMaxWidth,
                mobileMenuDisableBackdropEffects:
                    mobileMenuDisableBackdropEffects,
                mobileMenuDisableShadow: mobileMenuDisableShadow,

                // ------------------------------------------------------------
                // ACTIONS — STYLE
                // ------------------------------------------------------------
                actionBackgroundOpacity: actionBackgroundOpacity,
                actionAccentOpacity: actionAccentOpacity,
                actionBorderOpacity: actionBorderOpacity,
                actionBorderWidth: actionBorderWidth,
                actionShadowOpacity: actionShadowOpacity,
                actionShadowBlur: actionShadowBlur,
                actionShadowOffsetY: actionShadowOffsetY,

                // ------------------------------------------------------------
                // APP BAR
                // ------------------------------------------------------------
                shadowOpacity: shadowOpacity,
                selfContained: false,
              ),
            ),
          )
        : null;

    // ------------------------------------------------------------------------
    // SCAFFOLD
    // ------------------------------------------------------------------------

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: false,
      appBar: appBar,

      // ----------------------------------------------------------------------
      // BODY
      // ----------------------------------------------------------------------
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Arrière-plan Glass.
          GlassBackground(blur: bodyBlur, noise: currentNoise),

          // Contenu principal.
          SafeArea(top: false, child: content),

          // Menu latéral facultatif.
          //
          // Le menu est placé après le contenu afin de pouvoir le recouvrir.
          // Il reste dans le body : l'AppBar n'est pas recouverte.
          if (sidebarMenuEnabled)
            GlassSidebarMenu(
              controller: sidebarMenuController,
              items: sidebarMenuItems,
              config: sidebarMenuConfig,
              title: sidebarMenuTitle,
              header: sidebarMenuHeader,
              footer: sidebarMenuFooter,
              scrimColor: sidebarMenuScrimColor,

              // ------------------------------------------------------------------------
              // SÉPARATEUR DE GROUPES
              // ------------------------------------------------------------------------
              separatorBeforeIndex: sidebarMenuSeparatorBeforeIndex,
              showGroupSeparator: sidebarMenuShowGroupSeparator,
              separatorColor: sidebarMenuSeparatorColor,
              separatorThickness: sidebarMenuSeparatorThickness,
              separatorVerticalMargin: sidebarMenuSeparatorVerticalMargin,
              separatorHorizontalMargin: sidebarMenuSeparatorHorizontalMargin,
              separatorGlow: sidebarMenuSeparatorGlow,
            ),
        ],
      ),
    );
  }

  // ==========================================================================
  // GRADIENT STYLE
  // ==========================================================================

  bool _isGradientStyle(GlassStyle style) {
    switch (style) {
      case GlassStyle.gradientOpaque:
      case GlassStyle.customGradient:
      case GlassStyle.custom:
      case GlassStyle.classicSb:
        return true;

      default:
        return false;
    }
  }
}
