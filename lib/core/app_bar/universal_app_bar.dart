import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/components/surface/glass_surface_container.dart';
import 'package:universal_glass/constants/app_constants.dart';
import 'package:universal_glass/core/app_bar/glass_app_bar_menu_action.dart';

import 'package:universal_glass/core/app_bar/universal_app_bar_content.dart';
import 'package:universal_glass/core/app_bar/universal_app_bar_decorator.dart';
import 'package:universal_glass/core/app_bar/universal_tab_item.dart';
import 'package:universal_glass/core/layout/glass_layout_extensions.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/provider/glass_theme_provider.dart';

/// ============================================================================
/// UNIVERSAL APP BAR
/// ============================================================================
///
/// AppBar principal de Universal Glass.
///
/// Architecture :
///
/// GlassScaffold
///   └── GlassSurfaceContainer (style = effectiveGlassStyle)
///        └── UniversalAppBar (contenu uniquement)
///
/// En mode preview (selfContained = true) :
///
/// GlassSurfaceContainer (style local)
///   └── UniversalAppBar
///
/// Le style visuel est toujours résolu par GlassSurfaceContainer.
///
/// UniversalAppBar ne choisit jamais de gradient lui-même.
/// Il construit uniquement le contenu : logo, titre, actions, tabs.
///



class UniversalAppBar extends ConsumerWidget implements PreferredSizeWidget {
  // ==========================================================================
  // CONTENU
  // ==========================================================================

  final bool showLogo;
  final String? title;
  final String? subtitle;

  final bool showBackButton;
  final VoidCallback? onBack;

  /// Actions individuelles affichées sur les écrans suffisamment larges.
  final List<Widget>? actions;

  final List<UniversalTabItem>? tabs;
  final bool hideNavigation;
  final bool showNavigationButton;
    /// Callback exécuté lorsque l'utilisateur demande l'ouverture
/// ou la fermeture du menu de navigation.
  final VoidCallback? onNavigationPressed;
  final bool useGradientBackground;
  final bool compactMode;
  final double? height;

  // ==========================================================================
  // MENU MOBILE
  // ==========================================================================

  /// Actions affichées dans le menu sur les écrans de petite largeur.
  final List<GlassAppBarMenuAction>? mobileMenuActions;

  /// Largeur sous laquelle les actions individuelles sont remplacées
  /// par le bouton du menu mobile.
  final double mobileActionsBreakpoint;

  /// Couleur de fond globale du menu mobile.
  final Color? mobileMenuBackgroundColor;

  /// Dégradé global du menu mobile.
  final Gradient? mobileMenuGradient;

  /// Opacité du fond global, comprise entre 0 et 1.
  final double mobileMenuBackgroundOpacity;

  /// Rayon des coins du menu.
  final double mobileMenuBorderRadius;

  /// Élévation du menu.
  final double mobileMenuElevation;

  /// Style Glass facultatif du fond global.
  final GlassStyle? mobileMenuGlassStyle;

  /// Espacement intérieur du menu.
  final EdgeInsetsGeometry mobileMenuPadding;

  /// Largeur minimale du menu.
  final double mobileMenuMinWidth;

  /// Largeur maximale du menu.
  final double mobileMenuMaxWidth;

  /// Désactive les effets d'arrière-plan Glass.
  final bool mobileMenuDisableBackdropEffects;

  /// Désactive l'ombre du menu.
  final bool mobileMenuDisableShadow;

  // ==========================================================================
  // APP BAR APPEARANCE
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
  // PREVIEW ONLY
  // ==========================================================================

  /// Utilisé notamment par AppearanceLivePreview pour conserver
  /// le même rendu que GlassScaffold.
  final GlassStyle? style;
  final List<Color>? customGradient;
  final double? backgroundOpacity;
  final bool selfContained;
  // ==========================================================================
  // CONSTRUCTEUR
  // ==========================================================================

  const UniversalAppBar({
    super.key,
    this.showLogo = true,
    this.title,
    this.subtitle,
    this.showBackButton = false,
    this.onBack,
    this.actions,
    this.tabs,
    this.hideNavigation = false,

    this.showNavigationButton = false,
    // Navigation
    this.onNavigationPressed,

    this.useGradientBackground = true,
    this.compactMode = false,
    this.height,

    // Menu mobile
    this.mobileMenuActions,
    this.mobileActionsBreakpoint = 700.0,

    // Apparence globale du menu mobile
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

    // Apparence des actions de l'AppBar
    this.actionBackgroundOpacity,
    this.actionAccentOpacity,
    this.actionBorderOpacity,
    this.actionBorderWidth,
    this.actionShadowOpacity,
    this.actionShadowBlur,
    this.actionShadowOffsetY,
    this.shadowOpacity,

    // Preview
    this.style,
    this.customGradient,
    this.backgroundOpacity,
    this.selfContained = false,

  });

  // ==========================================================================
  // HAUTEUR RESPONSIVE
  // ==========================================================================

  static double getAppBarHeight(double width) {
    if (width >= 1600.0) return 100.0;
    if (width >= 1200.0) return 90.0;
    if (width >= 950.0) return 80.0;
    return kToolbarHeight;
  }

  @override
  Size get preferredSize {
    if (height != null && height!.isFinite) {
      return Size.fromHeight(
        height!
            .clamp(AppConstants.minAppBarHeight, AppConstants.maxAppBarHeight)
            .toDouble(),
      );
    }
    final views = WidgetsBinding.instance.platformDispatcher.views;
    if (views.isEmpty) return Size.fromHeight(AppConstants.minAppBarHeight);
    final view = views.first;
    if (view.devicePixelRatio <= 0.0)
      // ignore: curly_braces_in_flow_control_structures
      return Size.fromHeight(AppConstants.minAppBarHeight);
    final width = view.physicalSize.width / view.devicePixelRatio;
    final calculatedHeight = compactMode
        ? AppConstants.minAppBarHeight
        : getAppBarHeight(width);
    return Size.fromHeight(
      calculatedHeight.clamp(
        AppConstants.minAppBarHeight,
        AppConstants.maxAppBarHeight,
      ),
    );
  }

  // ==========================================================================
  // NORMALIZE
  // ==========================================================================

  double _normalizeOpacity(double? v, double f) => (v ?? f).clamp(
    AppConstants.minBorderOpacity,
    AppConstants.maxBorderOpacity,
  );
  double _normalizeBorderWidth(double? v) =>
      (v ?? AppConstants.appBarDefaultActionBorderWidth).clamp(
        AppConstants.minAppBarActionBorderWidth,
        AppConstants.maxAppBarActionBorderWidth,
      );
  double _normalizeShadowBlur(double? v) =>
      (v ?? AppConstants.appBarDefaultActionShadowBlur).clamp(
        AppConstants.minAppBarActionShadowBlur,
        AppConstants.maxAppBarActionShadowBlur,
      );
  double _normalizeShadowOffsetY(double? v) =>
      (v ?? AppConstants.appBarDefaultActionShadowOffsetY).clamp(
        AppConstants.minAppBarActionShadowOffsetY,
        AppConstants.maxAppBarActionShadowOffsetY,
      );

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final glassTheme = ref.watch(glassThemeProvider);
    final theme = Theme.of(context);
    final layout = context.glassLayout;

    final double appBarHeight = height != null && height!.isFinite
        ? height!
              .clamp(AppConstants.minAppBarHeight, AppConstants.maxAppBarHeight)
              .toDouble()
        : (compactMode
              ? AppConstants.minAppBarHeight
              : getAppBarHeight(layout.screenWidth));

    // =========================================================================
    // MODE CLASSIC vs AQUA
    // =========================================================================
    //
    // SOURCE DE VERITE :
    //
    // - Si style explicite (preview) -> on utilise le style
    // - Sinon -> on utilise le theme global useAquaStyle
    //
    final bool isClassicStyle =
        style == GlassStyle.opaqueMat ||
        style == GlassStyle.solidClassic ||
        style == GlassStyle.classicSb ||
        style == GlassStyle.opaqueHeavy ||
        !glassTheme.useAquaStyle;

    // =========================================================================
    // COULEURS - ORANGE EN CLASSIC
    // =========================================================================
    //
    // Exigence :
    // - logo et sa bubble : bordure orange + icone orange en classic
    // - bubble retour : bordure orange + icone orange en classic
    //
    // En aqua : bordure blanche + icone aqua
    //
    final Color orange = AppConstants.classicAccent;

    final Color accentColor = isClassicStyle ? orange : AppConstants.aquaAccent;
    final Color iconColor = isClassicStyle ? orange : AppConstants.aquaAccent;
    final Color borderColor = isClassicStyle ? orange : AppConstants.white;

    // =========================================================================
    // EFFETS ACTIONS
    // =========================================================================

    final double effBg = _normalizeOpacity(
      actionBackgroundOpacity,
      AppConstants.appBarDefaultActionBackgroundOpacity,
    );
    final double effAccent = _normalizeOpacity(
      actionAccentOpacity,
      AppConstants.appBarDefaultActionAccentOpacity,
    );
    final double effBorder = _normalizeOpacity(
      actionBorderOpacity,
      AppConstants.appBarDefaultActionBorderOpacity,
    );
    final double effBorderW = _normalizeBorderWidth(actionBorderWidth);
    final double effShadow = _normalizeOpacity(
      actionShadowOpacity,
      AppConstants.appBarDefaultActionShadowOpacity,
    );
    final double effBlur = _normalizeShadowBlur(actionShadowBlur);
    final double effOffsetY = _normalizeShadowOffsetY(actionShadowOffsetY);
    final double effShadowOpacity = _normalizeOpacity(
      shadowOpacity,
      layout.isLargeDesktop
          ? AppConstants.appBarDefaultShadowOpacity
          : AppConstants.appBarDefaultNormalShadowOpacity,
    );

    // =========================================================================
    // DECORATION BUBBLE - ORANGE EN CLASSIC
    // =========================================================================

    final actionDecoration = BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(
        begin: AppConstants.gradientBegin,
        end: AppConstants.gradientEnd,
        colors: [
          AppConstants.white.withValues(alpha: effBg),
          accentColor.withValues(alpha: effAccent),
        ],
      ),
      border: Border.all(
        // Classic -> orange, Aqua -> blanc
        color: borderColor.withValues(alpha: isClassicStyle ? 0.95 : effBorder),
        width: effBorderW,
      ),
      boxShadow: [
        BoxShadow(
          color: accentColor.withValues(alpha: effShadow),
          blurRadius: effBlur,
          spreadRadius: AppConstants.transparentOpacity,
          offset: Offset(AppConstants.transparentOpacity, effOffsetY),
        ),
      ],
    );

    final currentRoute = ModalRoute.of(context)?.settings.name ?? '';
    final activeTabs = hideNavigation
        ? const <UniversalTabItem>[]
        : (tabs ?? const <UniversalTabItem>[]);
    final appBarShadowColor = AppConstants.black.withValues(
      alpha: effShadowOpacity,
    );



final Widget content = UniversalAppBarDecorator(
  height: appBarHeight,
  backgroundDecoration: const BoxDecoration(),
  child: UniversalAppBarContent(
    title: title,
    subtitle: subtitle,
    showLogo: showLogo,
    showBackButton: showBackButton,
    onBack: onBack,

    // Actions classiques
    actions: actions,

   
    // Menu d'actions mobiles
    mobileMenuActions: mobileMenuActions,
    mobileActionsBreakpoint: mobileActionsBreakpoint,

    // Apparence globale du menu mobile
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

    // Navigation
    tabs: activeTabs,
    currentRoute: currentRoute,

    showNavigationButton: showNavigationButton,

    onNavigationPressed: onNavigationPressed,

    // Dimensions et apparence
    appBarHeight: appBarHeight,
    theme: theme,
    iconColor: iconColor,
    accentColor: accentColor,
    shadowColor: appBarShadowColor,
    actionDecoration: actionDecoration,
  ),
);

    // =========================================================================
    // MODE SELF CONTAINED (PREVIEW)
    // =========================================================================

    if (!selfContained) return content;

    return GlassSurfaceContainer(
      style:
          style ??
          (isClassicStyle ? GlassStyle.opaqueMat : GlassStyle.solidAqua),
      role: GlassSurfaceRole.appBar,
      customGradient: customGradient,
      backgroundOpacity: backgroundOpacity ?? (isClassicStyle ? 0.92 : 0.78),
      borderRadius: BorderRadius.circular(14),
      padding: EdgeInsets.zero,
      child: content,
    );
  }
}
