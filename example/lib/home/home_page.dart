import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/core/app_bar/mobile_menu/app_mobile_menu_controller.dart';
import 'package:universal_glass_example/core/layout/app_glass_scaffold.dart';
import 'package:universal_glass_example/core/sidebar/app_sidebar_menu.dart';

import 'package:universal_glass_example/home/home_widgets_exports.dart';
import 'package:universal_glass_example/home/widgets/discover_carousel.dart';
import 'package:universal_glass_example/previews/form/afir_button.dart';

// =============================================================================
// HOME PAGE
// =============================================================================

/// Page d'accueil de la démonstration Universal Glass.
///
/// Responsabilités :
/// - écouter les changements du thème Glass ;
/// - configurer le menu latéral et ses groupes ;
/// - configurer les actions desktop spécifiques à la page ;
/// - construire le contenu principal.
///
/// La façade AppGlassScaffold centralise la navigation de l'AppBar et le
/// regroupement des actions dans le menu mobile.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  // ===========================================================================
  // CONTRÔLEUR DU MENU LATÉRAL
  // ===========================================================================
  //
  // Le contrôleur reste partagé entre AppGlassScaffold et les éléments
  // du menu afin que chaque élément puisse fermer le panneau après sélection.
  //
  // Si AppGlassScaffold crée son propre contrôleur interne, il faut lui
  // transmettre celui-ci explicitement pour éviter deux contrôleurs distincts.
  // ===========================================================================

  late final GlassSidebarMenuController _sidebarController;

  @override
  void initState() {
    super.initState();
    _sidebarController = GlassSidebarMenuController();
  }

  @override
  void dispose() {
    _sidebarController.dispose();
    super.dispose();
  }

  /// Ouvre les paramètres.
  ///
  /// La navigation est centralisée dans AppMobileMenuController.
  void _openSettings() {
    AppMobileMenuController.instance.openSettings(context);
  }

  /// Déclenche le signal de rafraîchissement partagé.
  ///
  /// Les widgets concernés doivent écouter refreshSignal pour réagir
  /// à cette modification.
  void _refresh() {
    AppMobileMenuController.instance.refresh();
  }

  // ===========================================================================
  // ÉLÉMENTS DU MENU LATÉRAL
  // ===========================================================================

  /// Construit les éléments du menu latéral.
  ///
  /// Groupe 1 : Navigation
  /// - Accueil
  /// - Composants
  /// - Découverte
  /// - Formulaires
  /// - Menus & navigation
  /// - Dialogues
  /// - Téléphone
  /// - Paramètres
  ///
  /// Groupe 2 : Compte
  /// - Mon profil
  /// - Connexion
  /// - Créer un compte
  ///

  // ===========================================================================
  // ACTIONS APPBAR DESKTOP / TABLETTE
  // ===========================================================================

  /// Construit un bouton d'action Glass circulaire.
  Widget _buildAppBarAction({
    required GlassThemeState theme,
    required IconData icon,
    required String title,
    required String body,
    required VoidCallback onTap,
  }) {
    return GlassButton(
      effects: theme.effects,
      shape: GlassShapeType.circle,
      height: 42,
      width: 42,
      onlyIcon: true,
      leadingIcon: icon,
      tooltipTitle: title,
      tooltipBody: body,
      onTap: onTap,
    );
  }

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    final GlassThemeState theme = ref.watch(glassThemeProvider);

    return AppGlassScaffold(
      // =========================================================================
      // APPBAR
      // =========================================================================
      title: 'Glass',
      subtitle: 'CONTROL CENTER',
      showLogo: true,
      showBackButton: false,
      compactMode: false,
      hideNavigation: true,
      noise: theme.effectiveNoise,

      // Le bouton de navigation est fourni par la façade.
      showNavigationButton: true,
      onNavigationPressed: _sidebarController.toggle,

      // =========================================================================
      // ACTIONS DESKTOP ET TABLETTE
      // =========================================================================
      //
      // La navigation latérale est gérée séparément par AppGlassScaffold.
      // Seules les actions propres à cette page restent ici.
      // =========================================================================
      actions: <Widget>[
        HomeThemeIndicator(theme: theme),

        const SizedBox(width: 8),

        _buildAppBarAction(
          theme: theme,
          icon: Icons.refresh_rounded,
          title: 'Actualiser',
          body: 'Actualiser les composants de démonstration',
          onTap: _refresh,
        ),

        const SizedBox(width: 8),

        _buildAppBarAction(
          theme: theme,
          icon: Icons.settings_outlined,
          title: 'Paramètres',
          body: 'Ouvrir les paramètres',
          onTap: _openSettings,
        ),
      ],

      // =========================================================================
      // MENU MOBILE
      // =========================================================================
      //
      // Les actions Navigation, Actualiser et Paramètres sont construites
      // par AppMobileMenu à l'intérieur de AppGlassScaffold.
      // =========================================================================
      mobileActionsBreakpoint: 700,

      mobileMenuBackgroundOpacity: 1,
      mobileMenuBorderRadius: 5,
      mobileMenuElevation: 12,
      mobileMenuPadding: const EdgeInsets.all(8),
      mobileMenuGradient: null,
      mobileMenuGlassStyle: theme.glassStyle,
      mobileMenuDisableBackdropEffects: true,
      mobileMenuDisableShadow: false,

      // =========================================================================
      // MENU LATÉRAL
      // =========================================================================
      sidebarMenuEnabled: true,
      sidebarMenuController: _sidebarController,
      sidebarMenuTitle: 'Navigation',

      sidebarMenuConfig: GlassMenuConfig(
        type: GlassMenuType.sidebar,

        // Dimensions.
        width: 300,
        maxWidth: 360,

        // Apparence.
        glassStyle: theme.glassStyle,
        backgroundColor: null,
        gradient: null,

        // Géométrie.
        borderRadius: 0,
        elevation: 12,

        // Comportement.
        enableAnimation: true,
        closeOnItemTap: true,
        closeOnOutsideTap: true,

        // Effets.
        disableBackdropEffects: true,
        disableShadow: false,
      ),

      sidebarMenuItems: AppSidebarMenu.build(
        onClose: _sidebarController.close,
        onOpenSettings: _openSettings,
      ),

      // =========================================================================
      // SÉPARATEUR LUMINEUX : NAVIGATION / COMPTE
      // =========================================================================
      sidebarMenuSeparatorBeforeIndex: AppSidebarMenu.separatorBeforeIndex,
      sidebarMenuShowGroupSeparator: true,
      sidebarMenuSeparatorColor: theme.palette.accent,
      sidebarMenuSeparatorThickness: 1,
      sidebarMenuSeparatorVerticalMargin: 10,
      sidebarMenuSeparatorHorizontalMargin: 18,
      sidebarMenuSeparatorGlow: 0.35,

      // =========================================================================
      // LAYOUT
      // =========================================================================
      maxWidth: 1200,
      enableScroll: true,

      // =========================================================================
      // CONTENU
      // =========================================================================
      child: const _HomePageContent(),
    );
  }
}

// =============================================================================
// HOME PAGE CONTENT
// =============================================================================

/// Contenu principal de la page d'accueil.
///
/// Construit sous AppGlassScaffold, ce widget peut accéder au contexte
/// responsive via `context.glassLayout`.
class _HomePageContent extends StatelessWidget {
  const _HomePageContent();

  @override
  Widget build(BuildContext context) {
    final layout = context.glassLayout;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const HomeWelcomeCard(),

        SizedBox(height: layout.spacing(28)),

        const DiscoverCarousel(),

        SizedBox(height: layout.spacing(28)),

        AfirButton(
          label: 'Réinitialiser',

          effects: const GlassEffects(
            bgGradient: GlassGradientPresets.midnight,
          ),

          leadingIcon: Icons.refresh_rounded,
          onTap: () {},

          height: 46.0,

          textStyle: const TextStyle(
            fontFamily: 'Trebuchet MS',
            fontSize: 14.0,
            fontWeight: FontWeight.w600,
          ),

          showGlow: false,
          shape: GlassShapeType.pill,
          useIconBubble: false,
          showTooltip: false,
        ),

        SizedBox(height: layout.spacing(28)),

        GlassButton(
          label: 'Button',
          effects: const GlassEffects(
            bgGradient: GlassGradientPresets.midnight,
          ),
          minWidth: 120.0,
          maxWidth: 200.0,
          leadingIcon: Icons.refresh_rounded,
          onTap: () {},
          height: 46.0,
          textStyle: const TextStyle(
            fontFamily: 'Trebuchet MS',
            fontSize: 14.0,
            fontWeight: FontWeight.w600,
          ),
          showGlow: false,
          shape: GlassShapeType.pill,
          useIconBubble: false,
          showTooltip: false,
        ),

        SizedBox(height: layout.spacing(28)),

        const HomeQuickAccess(),

        SizedBox(height: layout.spacing(28)),

        const SystemSection(),

        SizedBox(height: layout.spacing(30)),
      ],
    );
  }
}
