
import 'package:flutter/foundation.dart';

/// Contrôleur observable de l'état d'ouverture d'un menu Glass.
///
/// Ce contrôleur peut être partagé entre un déclencheur et un panneau de menu,
/// qu'il s'agisse d'un popup ou d'une sidebar.
///
/// Il est indépendant de Flutter Navigator :
/// - [open] demande l'ouverture du menu ;
/// - [close] demande sa fermeture ;
/// - [toggle] inverse son état ;
/// - [setOpen] définit explicitement son état.
///
/// Le widget associé au menu reste responsable de traduire cet état
/// en comportement visuel et en navigation.
///
/// Les écouteurs sont notifiés uniquement lorsque l'état change.
///
/// Exemple :
///
/// ```dart
/// final controller = GlassMenuController();
///
/// controller.open();
/// assert(controller.isOpen);
///
/// controller.toggle();
/// assert(!controller.isOpen);
///
/// controller.dispose();
/// ```
class GlassMenuController extends ChangeNotifier {
  /// Crée un contrôleur de menu.
  ///
  /// [initiallyOpen] définit l'état initial du menu.
  GlassMenuController({bool initiallyOpen = false})
      : _isOpen = initiallyOpen;

  bool _isOpen;

  /// Indique si le menu est ouvert.
  bool get isOpen => _isOpen;

  /// Indique si le menu est fermé.
  bool get isClosed => !_isOpen;

  /// Demande l'ouverture du menu.
  ///
  /// Ne notifie pas les écouteurs si le menu est déjà ouvert.
  void open() {
    setOpen(true);
  }

  /// Demande la fermeture du menu.
  ///
  /// Ne notifie pas les écouteurs si le menu est déjà fermé.
  void close() {
    setOpen(false);
  }

  /// Inverse l'état actuel du menu.
  void toggle() {
    setOpen(!_isOpen);
  }

  /// Définit explicitement l'état d'ouverture du menu.
  ///
  /// Les écouteurs sont notifiés uniquement si le nouvel état
  /// est différent de l'état actuel.
  void setOpen(bool value) {
    if (_isOpen == value) return;

    _isOpen = value;
    notifyListeners();
  }
}

