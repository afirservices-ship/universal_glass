import 'package:flutter/foundation.dart';

/// Contrôleur permettant de contrôler manuellement un Toast.
///
/// Exemple :
///
/// ```dart
/// final controller = UniversalGlassToast.show(
///   context,
///   message: 'Traitement en cours...',
///   duration: const Duration(seconds: 10),
/// );
///
/// // Plus tard :
/// controller.dismiss();
///
/// // Ou via son identifiant :
/// UniversalGlassToast.dismiss(controller.id);
/// ```
class GlassToastController {
  GlassToastController({
    required this.id,
  });

  /// Identifiant unique du Toast.
  final String id;

  VoidCallback? _dismissCallback;

  bool _dismissed = false;

  /// Indique si une demande de fermeture a déjà été effectuée.
  bool get isDismissed => _dismissed;

  /// Demande la fermeture du Toast.
  void dismiss() {
    if (_dismissed) {
      return;
    }

    _dismissed = true;
    _dismissCallback?.call();
  }

  /// Attache le callback interne de fermeture.
  ///
  /// Cette méthode est destinée à être utilisée par
  /// [GlassToastState] lorsqu'un Toast devient visible.
  void attachDismissCallback(VoidCallback callback) {
    if (_dismissed) {
      callback();
      return;
    }

    _dismissCallback = callback;
  }

  /// Détache le callback lorsque le Toast est détruit.
  void detach() {
    _dismissCallback = null;
  }
}