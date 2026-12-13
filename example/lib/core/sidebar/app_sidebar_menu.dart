
import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

/// ============================================================================
/// APP SIDEBAR MENU
/// ============================================================================
///
/// Centralise les éléments du menu latéral de Universal Glass Example.
///
/// Responsabilités :
/// - définir les entrées du groupe Navigation ;
/// - définir les entrées du groupe Compte ;
/// - conserver les icônes, libellés, sous-titres et transformations ;
/// - associer les actions aux entrées ;
/// - exposer la frontière entre les deux groupes.
///
/// Cette classe ne possède pas le contrôleur du menu latéral.
/// La gestion du panneau reste confiée à AppGlassScaffold et au package
/// Universal Glass.
/// ============================================================================
class AppSidebarMenu {
  AppSidebarMenu._();

  /// Nombre d'éléments du groupe Navigation.
  ///
  /// Utilisé pour positionner le séparateur avant le premier élément du
  /// groupe Compte.
  static const int navigationGroupLength = 8;

  /// Index du premier élément du groupe Compte.
  static const int separatorBeforeIndex = navigationGroupLength;

  /// Construit tous les éléments du menu latéral.
  ///
  /// [onClose] ferme le panneau latéral.
  ///
  /// [onOpenSettings] ouvre la page des paramètres.
  ///
  /// Les destinations non encore implémentées conservent une action de
  /// fermeture du menu, sans inventer de route.
  static List<GlassMenuItem> build({
    required VoidCallback onClose,
    required VoidCallback onOpenSettings,
  }) {
    final transform = GlassControlTransform.extrudedLong();

    GlassMenuItem item({
      required String id,
      required String label,
      required String subtitle,
      required IconData icon,
      VoidCallback? onPressed,
      bool selected = false,
      double? bubbleRadius,
    }) {
      return GlassMenuItem(
        id: id,
        label: label,
        subtitle: subtitle,
        icon: icon,
        isSelected: selected,
        iconBubble: true,
        iconBubbleCircle: true,
        iconBubbleSize: 30,
        iconBubbleRadius: bubbleRadius ?? 15.0,
        transform: transform,
        onPressed: onPressed ?? onClose,
      );
    }

    return <GlassMenuItem>[
      // ----------------------------------------------------------------------
      // GROUPE 1 : NAVIGATION
      // ----------------------------------------------------------------------

      item(
        id: 'home',
        label: 'Accueil',
        subtitle: 'Centre de démonstration',
        icon: Icons.home_outlined,
        selected: true,
      ),

      item(
        id: 'components',
        label: 'Composants',
        subtitle: 'Découvrir les composants Glass',
        icon: Icons.widgets_outlined,
      ),

      item(
        id: 'discover',
        label: 'Découverte',
        subtitle: 'Explorer les démonstrations',
        icon: Icons.explore_outlined,
      ),

      item(
        id: 'forms',
        label: 'Formulaires',
        subtitle: 'Champs et contrôles interactifs',
        icon: Icons.dynamic_form_outlined,
        bubbleRadius: 12,
      ),

      item(
        id: 'menus',
        label: 'Menus & navigation',
        subtitle: 'Popup, sidebar et navigation',
        icon: Icons.menu_open_outlined,
      ),

      item(
        id: 'dialogs',
        label: 'Dialogues',
        subtitle: 'Fenêtres et boîtes de dialogue',
        icon: Icons.web_asset_outlined,
      ),

      item(
        id: 'phone',
        label: 'Téléphone',
        subtitle: 'Indicatifs et saisie téléphonique',
        icon: Icons.phone_android_outlined,
      ),

      item(
        id: 'settings',
        label: 'Paramètres',
        subtitle: 'Configurer Universal Glass',
        icon: Icons.settings_outlined,
        onPressed: () {
          onClose();
          onOpenSettings();
        },
      ),

      // ----------------------------------------------------------------------
      // GROUPE 2 : COMPTE
      // ----------------------------------------------------------------------

      item(
        id: 'profile',
        label: 'Mon profil',
        subtitle: 'Consulter mes informations personnelles',
        icon: Icons.account_circle_outlined,
      ),

      item(
        id: 'login',
        label: 'Connexion',
        subtitle: 'Se connecter à son compte',
        icon: Icons.login_outlined,
      ),

      item(
        id: 'register',
        label: 'Créer un compte',
        subtitle: 'Rejoindre Universal Glass',
        icon: Icons.person_add_alt_1_outlined,
      ),
    ];
  }
}

