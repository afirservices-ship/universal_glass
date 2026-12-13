
import 'package:flutter/foundation.dart';

/// ============================================================================
/// GLASS SIDEBAR MENU CONTROLLER
/// ============================================================================
///
/// Contrôleur permettant de piloter un menu latéral [GlassSidebarMenu]
/// depuis n'importe quel widget.
///
/// Fonctionnalités :
/// - ouverture du menu avec [open] ;
/// - fermeture du menu avec [close] ;
/// - inversion de l'état avec [toggle] ;
/// - définition explicite de l'état avec [setOpen] ;
/// - écoute des changements avec [addListener].
///
/// Exemple :
///
/// ```dart
/// final controller = GlassSidebarMenuController();
///
/// controller.open();
/// controller.close();
/// controller.toggle();
/// controller.setOpen(true);
/// ```
///
/// Le contrôleur ne dépend pas de l'interface graphique.
/// Il peut donc être utilisé par un bouton, une barre de navigation
/// ou un autre composant.
///
/// Pense à appeler [dispose] lorsque tu n'en as plus besoin.
/// ============================================================================
class GlassSidebarMenuController extends ChangeNotifier {
  /// Crée un contrôleur de menu latéral.
  ///
  /// [initiallyOpen] définit l'état initial du menu.
  GlassSidebarMenuController({
    bool initiallyOpen = false,
  }) : _isOpen = initiallyOpen;

  bool _isOpen;

  /// Indique si le menu est ouvert.
  bool get isOpen => _isOpen;

  /// Indique si le menu est fermé.
  bool get isClosed => !_isOpen;

  /// Ouvre le menu.
  void open() => setOpen(true);

  /// Ferme le menu.
  void close() => setOpen(false);

  /// Inverse l'état actuel du menu.
  void toggle() => setOpen(!_isOpen);

  /// Définit explicitement l'état du menu.
  ///
  /// Aucune notification n'est envoyée si l'état ne change pas.
  void setOpen(bool value) {
    if (_isOpen == value) return;

    _isOpen = value;
    notifyListeners();
  }
}

