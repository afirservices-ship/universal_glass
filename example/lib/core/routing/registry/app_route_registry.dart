
import 'package:flutter/material.dart';

import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/core/routing/app_route_definition.dart';
import 'package:universal_glass_example/core/routing/app_routes.dart';

import 'package:universal_glass_example/features/articles/pages/articles_page.dart';
import 'package:universal_glass_example/features/favorites/pages/favorites_page.dart';

import 'package:universal_glass_example/home/home_page.dart';
import 'package:universal_glass_example/home/widgets/generic_card_detail_preview_page.dart';
import 'package:universal_glass_example/home/widgets/glass_gradient_animation_demo.dart';
import 'package:universal_glass_example/home/widgets/glass_preset_picker_demo.dart';
import 'package:universal_glass_example/home/widgets/glass_style_gallery/glass_style_gallery.dart';
import 'package:universal_glass_example/home/widgets/phone_country_crud_screen.dart';

import 'package:universal_glass_example/previews/dialog/glass_dialog_preview_page.dart';
import 'package:universal_glass_example/previews/form/glass_form_preview_page.dart';
import 'package:universal_glass_example/previews/modal/glass_modal_preview_page.dart';
import 'package:universal_glass_example/previews/villas/villa_preview_page.dart';

import 'package:universal_glass_example/settings/glass_global_settings_page.dart';
import 'package:universal_glass_example/settings/settings_page.dart';

import 'package:universal_glass_example/views/control_panel/control_panel_page.dart';
import 'package:universal_glass_example/views/physical_toggles/physical_toggles_page.dart';

/// ============================================================================
/// APP ROUTE REGISTRY
/// ============================================================================
///
/// Registre central des routes de l'application.
///
/// Responsabilités :
/// - déclarer les destinations disponibles ;
/// - centraliser les métadonnées de navigation ;
/// - définir les titres, sous-titres et icônes des pages ;
/// - indiquer les routes disponibles dans les accès rapides ;
/// - recevoir les dépendances nécessaires à certaines pages.
///
/// La génération effective des routes Flutter reste la responsabilité
/// de [AppRouter].
///
/// Les dépendances spécifiques, comme le contrôleur téléphonique, sont
/// injectées depuis le routeur afin de limiter le couplage entre le registre,
/// le stockage et les composants métier.
abstract final class AppRouteRegistry {
  /// Retourne la liste des routes disponibles.
  ///
  /// Le paramètre [buildPhoneInputPreview] permet de construire la page de
  /// prévisualisation téléphonique sans coupler le registre au contrôleur
  /// téléphonique ni au stockage local.
  ///
  /// Exemple :
  ///
  /// ```dart
  /// final routes = AppRouteRegistry.routes(
  ///   buildPhoneInputPreview: () => const MyPhonePreviewPage(),
  /// );
  /// ```
  static List<AppRouteDefinition> routes({
    required Widget Function() buildPhoneInputPreview,
  }) {
    return <AppRouteDefinition>[
      // ======================================================================
      // ACCUEIL
      // ======================================================================

      AppRouteDefinition(
        route: AppRoutes.home,
        title: 'Home',
        subtitle: 'Accueil de l’application',
        icon: Icons.home_rounded,
        builder: (_) => const HomePage(),
      ),

      // ======================================================================
      // ADMINISTRATION ET CONFIGURATION
      // ======================================================================

      AppRouteDefinition(
        route: AppRoutes.controlPanel,
        title: 'Control Panel',
        subtitle: 'Contrôler les composants',
        icon: Icons.tune_rounded,
        showInQuickAccess: true,
        builder: (_) => const ControlPanelPage(),
      ),

      AppRouteDefinition(
        route: AppRoutes.settings,
        title: 'Settings',
        subtitle: 'Configurer l’application',
        icon: Icons.settings_rounded,
        showInQuickAccess: true,
        builder: (_) => const SettingsPage(),
      ),

      AppRouteDefinition(
        route: AppRoutes.glassGlobalSettings,
        title: 'Glass Settings',
        subtitle: 'Configurer le Glass global',
        icon: Icons.design_services_rounded,
        showInQuickAccess: true,
        builder: (_) => const GlassGlobalSettingsPage(),
      ),

      AppRouteDefinition(
        route: AppRoutes.physicalToggles,
        title: 'Physical Toggles',
        subtitle: 'Tester les interrupteurs',
        icon: Icons.toggle_on_rounded,
        showInQuickAccess: true,
        builder: (_) => const PhysicalTogglesPage(),
      ),

      AppRouteDefinition(
        route: AppRoutes.appearance,
        title: 'Appearance',
        subtitle: 'Personnaliser les profils',
        icon: Icons.palette_rounded,
        showInQuickAccess: true,
        builder: (_) => const SettingsPage(
          initialSection: SettingsSection.appearance,
        ),
      ),

      // ======================================================================
      // CHAMPS DE SAISIE ET GESTION TÉLÉPHONIQUE
      // ======================================================================

      AppRouteDefinition(
        route: AppRoutes.phoneInput,
        title: 'Phone Input',
        subtitle: 'Tester le champ téléphone',
        icon: Icons.phone_rounded,
        builder: (_) => buildPhoneInputPreview(),
      ),

      AppRouteDefinition(
        route: AppRoutes.phoneCrud,
        title: 'Phone CRUD',
        subtitle: 'Gérer les préfixes réseau',
        icon: Icons.phonelink_setup_rounded,
        showInQuickAccess: true,
        builder: (_) => const PhoneCountryCrudPage(),
      ),

      // ======================================================================
      // DÉMONSTRATIONS GLASS
      // ======================================================================

      AppRouteDefinition(
        route: AppRoutes.gradientAnimationDemo,
        title: 'Gradient Animation',
        subtitle: 'Tester les animations de gradient',
        icon: Icons.gradient_rounded,
        builder: (_) => const GlassGradientAnimationDemo(),
      ),

      AppRouteDefinition(
        route: AppRoutes.presetPickerDemo,
        title: 'Preset Picker',
        subtitle: 'Choisir un preset Glass',
        icon: Icons.auto_awesome_rounded,
        builder: (_) => const GlassPresetPickerDemo(),
      ),

      AppRouteDefinition(
        route: AppRoutes.styleGallery,
        title: 'Style Gallery',
        subtitle: 'Tester les ${GlassStyle.values.length} presets',
        icon: Icons.layers_rounded,
        showInQuickAccess: true,
        builder: (_) => const GlassStyleGallery(),
      ),

      // ======================================================================
      // APERÇUS DES COMPOSANTS
      // ======================================================================

      AppRouteDefinition(
        route: AppRoutes.dialog,
        title: 'Dialog',
        subtitle: 'Tester les dialogues Glass',
        icon: Icons.chat_bubble_outline_rounded,
        showInQuickAccess: true,
        builder: (_) => const GlassDialogPreviewPage(),
      ),

      AppRouteDefinition(
        route: AppRoutes.modal,
        title: 'Modal',
        subtitle: 'Tester les fenêtres modales',
        icon: Icons.open_in_new_rounded,
        showInQuickAccess: true,
        builder: (_) => const GlassModalPreviewPage(),
      ),

      AppRouteDefinition(
        route: AppRoutes.form,
        title: 'Form',
        subtitle: 'Tester les formulaires Glass',
        icon: Icons.dynamic_form_rounded,
        showInQuickAccess: true,
        builder: (_) => const GlassFormPreviewPage(),
      ),

      // ======================================================================
      // FICHE DÉTAILLÉE GÉNÉRIQUE
      // ======================================================================

      AppRouteDefinition(
        route: AppRoutes.genericCardDetail,
        title: 'Generic Card Detail',
        subtitle: 'Fiche détaillée avec galerie multi-images',
        icon: Icons.photo_library_rounded,
        showInQuickAccess: true,
        builder: (_) => const GenericCardDetailPreviewPage(),
      ),

      // ======================================================================
      // VILLAS
      // ======================================================================

      AppRouteDefinition(
        route: AppRoutes.villas,
        title: 'Villas Sociales',
        subtitle: 'F2 / F3 - Specs dynamiques',
        icon: Icons.home_work_rounded,
        showInQuickAccess: true,
        builder: (_) => const VillaPreviewPage(),
      ),

      // ======================================================================
      // ARTICLES
      // ======================================================================

      AppRouteDefinition(
        route: AppRoutes.articles,
        title: 'Articles',
        subtitle: 'Actualités, guides et conseils',
        icon: Icons.article_rounded,
        showInQuickAccess: true,
        builder: (_) => const ArticlesPage(),
      ),

      // ======================================================================
      // FAVORIS
      // ======================================================================

      AppRouteDefinition(
        route: AppRoutes.favorites,
        title: 'Mes favoris',
        subtitle: 'Retrouver les éléments enregistrés',
        icon: Icons.favorite_rounded,
        showInQuickAccess: true,
        builder: (_) => const FavoritesPage(),
      ),
    ];
  }
}

