import 'package:flutter/material.dart';
import 'package:universal_glass/core/app_bar/glass_app_bar_menu_action.dart';

import 'package:universal_glass/core/app_bar/universal_tab_item.dart';
import 'package:universal_glass/core/app_bar/widgets/glass_app_bar_mobile_menu.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_extensions.dart';
import 'package:universal_glass/enums/glass_enums.dart';

/// ============================================================================
/// CONTENU DE L'APP BAR
/// ============================================================================
///
/// Responsable uniquement du contenu visuel :
///
/// - bouton retour
/// - logo
/// - titre
/// - sous-titre
/// - navigation
/// - actions
///
/// Le background, le blur et la décoration globale sont gérés par :
///
///     UniversalAppBar
///     UniversalAppBarDecorator
///     GlassSurfaceContainer
///
/// Le responsive est fourni exclusivement par GlassLayoutContext.
/// ============================================================================


class UniversalAppBarContent extends StatelessWidget {
  // --------------------------------------------------------------------------
  // CONTENU
  // --------------------------------------------------------------------------

  final String? title;
  final String? subtitle;

  final bool showLogo;

  final bool showBackButton;
  final VoidCallback? onBack;

  /// Actions affichées directement dans l'AppBar.
  final List<Widget>? actions;

  // --------------------------------------------------------------------------
  // MENU RESPONSIVE
  // --------------------------------------------------------------------------

  /// Actions regroupées dans le menu des petits écrans.
  final List<GlassAppBarMenuAction>? mobileMenuActions;

  /// Largeur sous laquelle les actions sont regroupées.
  final double mobileActionsBreakpoint;

  // --------------------------------------------------------------------------
  // NAVIGATION
  // --------------------------------------------------------------------------

  final List<UniversalTabItem> tabs;
  final String currentRoute;

  // --------------------------------------------------------------------------
  // APP BAR
  // --------------------------------------------------------------------------

  final double appBarHeight;
  final ThemeData theme;

  final Color iconColor;
  final Color accentColor;
  final Color shadowColor;

  final BoxDecoration actionDecoration;

  // --------------------------------------------------------------------------
  // APPARENCE DU MENU MOBILE
  // --------------------------------------------------------------------------

  /// Couleur de fond globale du menu mobile.
  final Color? mobileMenuBackgroundColor;

  /// Dégradé global du menu mobile.
  final Gradient? mobileMenuGradient;

  /// Opacité du fond global.
  final double mobileMenuBackgroundOpacity;

  /// Rayon des coins du menu.
  final double mobileMenuBorderRadius;

  /// Élévation du menu.
  final double mobileMenuElevation;

  /// Style Glass facultatif du menu.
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

  /// Action déclenchée par le bouton de navigation principal.
/// Permet notamment d'ouvrir ou de fermer le menu latéral de l'application.
final VoidCallback? onNavigationPressed;

/// Affiche le bouton permettant d'ouvrir ou de fermer le menu latéral.
final bool showNavigationButton;

  const UniversalAppBarContent({
    super.key,
    this.title,
    this.subtitle,
    required this.showLogo,
    required this.showBackButton,
    this.onBack,
    this.actions,
    this.mobileMenuActions,
    this.mobileActionsBreakpoint = 700.0,
    required this.tabs,
    required this.currentRoute,
    required this.appBarHeight,
    required this.theme,
    required this.iconColor,
    required this.accentColor,
    required this.shadowColor,
    required this.actionDecoration,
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

    // Navigation centralisée.
    this.onNavigationPressed,

    this.showNavigationButton = false,
  });

// ==========================================================================
// BUILD
// ==========================================================================

@override
Widget build(BuildContext context) {
  final GlassLayoutContext layout = context.glassLayout;

  // --------------------------------------------------------------------------
  // SOURCE DE VÉRITÉ RESPONSIVE
  // --------------------------------------------------------------------------

  final bool showNavigation = layout.isWideScreen && tabs.isNotEmpty;

  final bool useMobileActionsMenu =
      layout.screenWidth < mobileActionsBreakpoint &&
      mobileMenuActions != null &&
      mobileMenuActions!.isNotEmpty;

  return SizedBox(
    height: appBarHeight,
    width: double.infinity,
    child: Padding(
      padding: EdgeInsets.symmetric(
        horizontal: _horizontalPadding(layout),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ==================================================================
          // RETOUR
            // ==================================================================
            if (showBackButton) _buildBackButton(context, layout),

            // ==================================================================
            // NAVIGATION LATÉRALE
            // ==================================================================
            if (showNavigationButton) _buildNavigationButton(layout),

            // ==================================================================
            // LOGO
            // ==================================================================
            if (showLogo) _buildLogo(layout),

          // ==================================================================
          // TITRE
          // ==================================================================
          if (title != null)
            Expanded(child: _buildTitle(layout))
          else
            const Spacer(),

          // ==================================================================
          // NAVIGATION
          // ==================================================================
          if (showNavigation)
            Flexible(
              fit: FlexFit.loose,
              child: _buildNavigation(context, layout),
            ),

          // ==================================================================
          // ACTIONS RESPONSIVES
          // ==================================================================
           if (useMobileActionsMenu)
            GlassAppBarMobileMenu(
              actions: mobileMenuActions!,
              layout: layout,
              actionDecoration: actionDecoration,
              iconColor: iconColor,

              // Apparence globale du fond.
              backgroundColor: mobileMenuBackgroundColor,
              gradient: mobileMenuGradient,
              backgroundOpacity: mobileMenuBackgroundOpacity,
              borderRadius: mobileMenuBorderRadius,
              elevation: mobileMenuElevation,
              glassStyle: mobileMenuGlassStyle,

              // Dimensions.
              menuPadding: mobileMenuPadding,
              minMenuWidth: mobileMenuMinWidth,
              maxMenuWidth: mobileMenuMaxWidth,

              // Effets.
              disableBackdropEffects: mobileMenuDisableBackdropEffects,
              disableShadow: mobileMenuDisableShadow,
            )
          else if (actions != null && actions!.isNotEmpty)
            _buildActions(layout),
        ],
      ),
    ),
  );
}

  // ==========================================================================
  // PADDING HORIZONTAL
  // ==========================================================================

  double _horizontalPadding(GlassLayoutContext layout) {
    if (layout.isLargeDesktop) {
      return layout.spacing(28.0);
    }

    if (layout.isDesktop) {
      return layout.spacing(20.0);
    }

    if (layout.isTablet) {
      return layout.spacing(14.0);
    }

    if (layout.isSmallMobile) {
      return layout.spacing(8.0);
    }

    return layout.spacing(10.0);
  }

  // ==========================================================================
  // BOUTON RETOUR
  // ==========================================================================

  Widget _buildBackButton(BuildContext context, GlassLayoutContext layout) {
    final double iconSize = layout.size(20.0).clamp(16.0, 24.0);

    final double spacing = layout.spacing(10.0).clamp(6.0, 14.0);

    return Padding(
      padding: EdgeInsets.only(right: spacing),
      child: _GlassIconButton(
        decoration: actionDecoration,
        icon: Icons.arrow_back,
        color: iconColor,
        size: iconSize,
        onTap:
            onBack ??
            () {
              Navigator.of(context).maybePop();
            },
      ),
    );
  }

  // ==========================================================================
  // LOGO - CORRIGE MATTE / ORANGE CLASSIC
  // ==========================================================================

  Widget _buildLogo(GlassLayoutContext layout) {
    final double size = (appBarHeight * 0.62).clamp(34.0, 76.0);
    final double rightPadding = layout.spacing(14.0);

    return Padding(
      padding: EdgeInsets.only(right: rightPadding),
      child: SizedBox(
        width: size,
        height: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,

            // ------------------------------------------------------------------
            // GLASS - utilise accentColor qui est déjà orange en classic
            // ------------------------------------------------------------------
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: .20),
                accentColor.withValues(alpha: .14),
                Colors.black.withValues(alpha: .10),
              ],
            ),

            // ------------------------------------------------------------------
            // BORDURE - FIX : orange en classic, blanche en aqua
            // ------------------------------------------------------------------
            // actionDecoration contient déjà la bonne couleur de bordure
            // on reprend sa couleur pour rester synchro avec le bouton retour
            border: Border.all(
              color: (actionDecoration.border as Border).top.color,
              width: (actionDecoration.border as Border).top.width,
            ),

            // ------------------------------------------------------------------
            // OMBRES - orange en classic
            // ------------------------------------------------------------------
            boxShadow: [
              BoxShadow(
                color: accentColor.withValues(alpha: .16),
                blurRadius: 16,
                spreadRadius: .3,
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: .14),
                blurRadius: 7,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Icon(
              Icons.blur_on,
              size: size * .48,
              color: iconColor, // <- FIX : iconColor = orange en classic
              shadows: [
                Shadow(
                  color: accentColor.withValues(alpha: .30),
                  blurRadius: 7,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // TITRE
  // ==========================================================================

  Widget _buildTitle(GlassLayoutContext layout) {
    final double titleSize = layout.fontSize(25.0).clamp(16.0, 27.0);

    final double subtitleSize = layout.fontSize(14.0).clamp(10.0, 16.0);

    final double subtitleGap = layout.spacing(4.0);

    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: layout.spacing(2.0)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // ==================================================================
            // TITRE PRINCIPAL
            // ==================================================================
            Text(
              title!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: titleSize,
                fontWeight: FontWeight.w700,
                height: 1.0,
                letterSpacing: .10,
                shadows: [
                  Shadow(
                    color: Colors.black.withValues(alpha: .28),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                  Shadow(
                    color: shadowColor.withValues(alpha: .16),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),

            // ==================================================================
            // SOUS-TITRE
            // ==================================================================
            if (subtitle != null) ...[
              SizedBox(height: subtitleGap),
              Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: .76),
                  fontSize: subtitleSize,
                  fontWeight: FontWeight.w500,
                  letterSpacing: .55,
                  height: 1.0,
                  shadows: [
                    Shadow(
                      color: Colors.black.withValues(alpha: .30),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }



// ==========================================================================
// BOUTON DU MENU LATÉRAL
// ==========================================================================

Widget _buildNavigationButton(GlassLayoutContext layout) {
  final double iconSize = layout.size(20.0).clamp(16.0, 24.0);
  final double spacing = layout.spacing(8.0);

  return Padding(
    padding: EdgeInsets.only(right: spacing),
    child: _GlassIconButton(
      decoration: actionDecoration,
      icon: Icons.menu_rounded,
      color: iconColor,
      size: iconSize,
      onTap: () {
        onNavigationPressed?.call();
      },
    ),
  );
}
  // ==========================================================================
  // NAVIGATION
  // ==========================================================================

  Widget _buildNavigation(BuildContext context, GlassLayoutContext layout) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: layout.spacing(8.0)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final UniversalTabItem tab in tabs)
            _buildTab(context, layout, tab),
        ],
      ),
    );
  }

  // ==========================================================================
  // TAB
  // ==========================================================================

  Widget _buildTab(
    BuildContext context,
    GlassLayoutContext layout,
    UniversalTabItem tab,
  ) {
    final bool selected = currentRoute == tab.route;

    final Color textColor = selected
        ? Colors.white
        : Colors.white.withValues(alpha: .82);

    final Color tabIconColor = selected
        ? accentColor
        : Colors.white.withValues(alpha: .78);

    final double tabRadius = layout.radius(14.0);

    final double horizontalPadding = layout.spacing(12.0);

    final double verticalPadding = layout.spacing(7.0);

    final double iconSize = layout.size(16.0);

    final double iconLabelGap = layout.spacing(6.0);

    final double fontSize = layout.fontSize(12.0).clamp(11.0, 17.0);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: layout.spacing(4.0)),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(tabRadius),
          onTap: () {
            if (selected) {
              return;
            }

            Navigator.of(context).pushReplacementNamed(tab.route);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: verticalPadding,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(tabRadius),
              color: selected
                  ? accentColor.withValues(alpha: .14)
                  : Colors.black.withValues(alpha: .06),
              border: Border.all(
                color: selected
                    ? accentColor.withValues(alpha: .34)
                    : Colors.white.withValues(alpha: .12),
                width: selected ? 1.0 : .7,
              ),
              boxShadow: [
                if (selected)
                  BoxShadow(
                    color: accentColor.withValues(alpha: .12),
                    blurRadius: 10,
                    spreadRadius: .1,
                  ),
                if (!selected)
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .08),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (tab.icon != null) ...[
                  Icon(
                    tab.icon,
                    size: iconSize,
                    color: tabIconColor,
                    shadows: [
                      Shadow(
                        color: Colors.black.withValues(alpha: .25),
                        blurRadius: 2,
                      ),
                    ],
                  ),
                  SizedBox(width: iconLabelGap),
                ],

                Flexible(
                  child: Text(
                    tab.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: textColor,
                      fontSize: fontSize,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      letterSpacing: .10,
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: .28),
                          blurRadius: 2,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // ACTIONS
  // ==========================================================================

  Widget _buildActions(GlassLayoutContext layout) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final Widget action in actions!)
          Padding(
            padding: EdgeInsets.only(left: layout.spacing(8.0)),
            child: action,
          ),
      ],
    );
  }

}

// ============================================================================
// BOUTON GLASS INTERNE
// ============================================================================
//
// CORRECTION IMPORTANTE
// ----------------------------------------------------------------------------
//
// La zone interactive reste toujours 44 x 44.
//
// Le zoom ne doit pas réduire la zone de hit-test du bouton retour.
//
// Le rendu visuel interne peut cependant continuer à utiliser la taille
// calculée par GlassLayoutContext.
// ============================================================================

class _GlassIconButton extends StatelessWidget {
  final BoxDecoration decoration;

  final IconData icon;
  final Color color;
  final double size;

  final VoidCallback onTap;

  const _GlassIconButton({
    required this.decoration,
    required this.icon,
    required this.color,
    required this.size,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const double hitDimension = 44.0;

    final double visualDimension = (size + 20.0).clamp(32.0, 48.0);

    return SizedBox(
      width: hitDimension,
      height: hitDimension,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Center(
            child: Container(
              width: visualDimension,
              height: visualDimension,
              decoration: decoration.copyWith(shape: BoxShape.circle),
              alignment: Alignment.center,
              child: Icon(
                icon,
                size: size,
                color: color,
                shadows: [
                  Shadow(
                    color: Colors.black.withValues(alpha: .28),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
