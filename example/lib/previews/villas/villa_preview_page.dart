import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/core/app_bar/mobile_menu/app_mobile_menu_controller.dart';
import 'package:universal_glass_example/core/layout/app_glass_scaffold.dart';
import 'package:universal_glass_example/core/sidebar/app_sidebar_menu.dart';
import 'package:universal_glass_example/home/widgets/home_theme_indicator.dart';
import 'package:universal_glass_example/models/villa_spec_model.dart';
import 'package:universal_glass_example/services/villa_service.dart';
import 'package:universal_glass_example/home/widgets/villa_spec_card.dart';

/// ============================================================================
/// PAGE DE PRÉVISUALISATION DES VILLAS
/// ============================================================================
///
/// Responsabilités :
/// - charger les données locales des villas ;
/// - actualiser les données ;
/// - présenter les erreurs et les états de chargement ;
/// - afficher les caractéristiques des villas ;
/// - fournir les actions propres à cette page.
///
/// Architecture :
///
/// AppGlassScaffold
/// ├── AppBar responsive
/// ├── Actions communes gérées par AppMobileMenu
/// ├── Actions spécifiques à la page
/// └── Contenu responsive
///
/// La navigation et les actions communes utilisent les services partagés
/// de l'application.
/// ============================================================================
class VillaPreviewPage extends ConsumerStatefulWidget {
  const VillaPreviewPage({super.key});

  @override
  ConsumerState<VillaPreviewPage> createState() => _VillaPreviewPageState();
}

class _VillaPreviewPageState extends ConsumerState<VillaPreviewPage> {
  late Future<VillaSpecModel> _future;

  // ==========================================================================
  // INITIALISATION
  // ==========================================================================

  late final GlassSidebarMenuController _sidebarController;

  @override
  void initState() {
    super.initState();
    _future = VillaService.loadLocal();
    _sidebarController = GlassSidebarMenuController();
  }

  @override
  void dispose() {
    _sidebarController.dispose();
    super.dispose();
  }

  // ==========================================================================
  // ACTIONS
  // ==========================================================================

  /// Recharge les données locales des villas.
  ///
  /// Le chargement reste propre à cette page : le signal global peut également
  /// être déclenché pour permettre aux autres composants de réagir.
  void _reload() {
    if (!mounted) return;

    setState(() {
      _future = VillaService.loadLocal();
    });

    AppMobileMenuController.instance.refresh();
  }

  /// Ouvre les paramètres via le contrôleur commun de l'application.
  void _openSettings() {
    AppMobileMenuController.instance.openSettings(context);
  }

  /// Affiche les informations de l'application.
  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'Universal Glass',
      applicationVersion: '1.0.0',
      applicationLegalese: 'Démonstration de gestion immobilière.',
    );
  }

  // ==========================================================================
  // ACTIONS APPBAR DESKTOP / TABLETTE
  // ==========================================================================

  /// Construit un bouton Glass circulaire.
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

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final GlassThemeState theme = ref.watch(glassThemeProvider);

    return AppGlassScaffold(
      // ======================================================================
      // APPBAR
      // ======================================================================
      title: 'Villas Sociales',
      subtitle: 'VILLA PREVIEW',
      showLogo: false,
      showBackButton: true,
      compactMode: false,
      hideNavigation: false,
      noise: theme.effectiveNoise,

      // Cette page conserve la navigation de retour.
      // Le menu latéral global n'est pas activé ici.

      // ======================================================================
      // ACTIONS DESKTOP ET TABLETTE
      // ======================================================================
      actions: <Widget>[
        _buildAppBarAction(
          theme: theme,
          icon: Icons.refresh_rounded,
          title: 'Actualiser',
          body: 'Recharger les données des villas',
          onTap: _reload,
        ),

        const SizedBox(width: 8),

        HomeThemeIndicator(theme: theme),

        const SizedBox(width: 8),

        _buildAppBarAction(
          theme: theme,
          icon: Icons.settings_outlined,
          title: 'Paramètres',
          body: 'Ouvrir les paramètres',
          onTap: _openSettings,
        ),

        const SizedBox(width: 8),

        _buildAppBarAction(
          theme: theme,
          icon: Icons.info_outline_rounded,
          title: 'À propos',
          body: 'Informations sur l’application',
          onTap: _showAbout,
        ),
      ],

      // ======================================================================
      // MENU MOBILE
      // ======================================================================
      mobileActionsBreakpoint: 700,

      // Le menu mobile commun est construit par AppGlassScaffold.
      // Les actions communes, notamment Actualiser et Paramètres, restent
      // centralisées dans AppMobileMenu.
      //
      // L'action À propos reste spécifique à cette page.
      // Si AppGlassScaffold expose un mécanisme d'actions mobiles additionnelles,
      // elle doit y être ajoutée sans remplacer les actions communes.
      sidebarMenuItems: AppSidebarMenu.build(
        onClose: _sidebarController.close,
        onOpenSettings: _openSettings,
      ),

      sidebarMenuEnabled: true,
      sidebarMenuController: _sidebarController,

      // =========================================================================
      // SÉPARATEUR LUMINEUX : NAVIGATION / COMPTE
      // =========================================================================
      sidebarMenuSeparatorBeforeIndex: AppSidebarMenu.separatorBeforeIndex,

      mobileMenuBackgroundOpacity: 1.0,
      mobileMenuBorderRadius: 5,
      mobileMenuElevation: 12,
      mobileMenuPadding: const EdgeInsets.all(8),
      mobileMenuGradient: null,
      mobileMenuGlassStyle: theme.glassStyle,
      mobileMenuDisableBackdropEffects: true,
      mobileMenuDisableShadow: false,

      // ======================================================================
      // LAYOUT
      // ======================================================================
      maxWidth: 1200,
      enableScroll: true,

      sidebarMenuConfig: GlassMenuConfig
      (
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

      // ======================================================================
      // CONTENU
      // ======================================================================
      child: Builder(
        builder: (BuildContext context) {
          final GlassLayoutContext glass = GlassLayoutScope.of(context);

          final bool compact = glass.isSmallMobile || glass.isMobile;
          final double horizontalPadding = compact ? 12.0 : 24.0;

          return SingleChildScrollView(
            padding: EdgeInsets.only(
              top: glass.spacing(12),
              bottom: glass.spacing(24),
              left: glass.spacing(horizontalPadding),
              right: glass.spacing(horizontalPadding),
            ),
            child: FutureBuilder<VillaSpecModel>(
              future: _future,
              builder: (BuildContext context, AsyncSnapshot<VillaSpecModel> snapshot) {
                // ============================================================
                // CHARGEMENT
                // ============================================================

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: GlassSurfaceContainer(
                      role: GlassSurfaceRole.card,
                      style: glass.effectiveGlassStyle,
                      effects: glass.effects,
                      borderRadius: BorderRadius.circular(
                        glass.theme.borderRadius,
                      ),
                      padding: const EdgeInsets.all(24),
                      child: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          CircularProgressIndicator(),
                          SizedBox(height: 12),
                          GlassText('Chargement des villas...'),
                        ],
                      ),
                    ),
                  );
                }

                // ============================================================
                // ERREUR
                // ============================================================

                if (snapshot.hasError) {
                  return GlassSurfaceContainer(
                    role: GlassSurfaceRole.card,
                    style: glass.effectiveGlassStyle,
                    effects: glass.effects,
                    borderRadius: BorderRadius.circular(
                      glass.theme.borderRadius,
                    ),
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: <Widget>[
                        const Icon(Icons.error_outline, size: 40),
                        const SizedBox(height: 12),
                        GlassText('Erreur : ${snapshot.error}'),
                        const SizedBox(height: 16),
                        GlassAction.dialog(
                          label: 'Recharger',
                          isPrimary: true,
                          icon: const Icon(Icons.refresh_rounded),
                          onPressed: _reload,
                        ),
                      ],
                    ),
                  );
                }

                // ============================================================
                // AUCUNE DONNÉE
                // ============================================================

                if (!snapshot.hasData) {
                  return const GlassText('Aucune donnée disponible.');
                }

                // ============================================================
                // FICHE VILLA
                // ============================================================

                return VillaSpecCard(
                  data: snapshot.data!,
                  placeholderAsset: 'assets/images/placeholder_villa.jpg',
                  imageHeight: 260,
                  showImageSeparator: true,
                  minLines: 5,
                  maxLines: 8,
                );
              },
            ),
          );
        },
      ),
    );
  }
}
