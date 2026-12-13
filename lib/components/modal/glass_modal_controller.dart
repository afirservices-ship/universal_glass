import 'package:flutter/material.dart';

/// Controller interne pour [GlassModal].
/// Non exporté par `glass.dart`.
/// - Gère l'état de fermeture
/// - Évite les fermetures multiples
/// - Déclenche [onClose]
class GlassModalController {
  GlassModalController({VoidCallback? onClose}) : _onClose = onClose;

  final VoidCallback? _onClose;
  bool _closed = false;

  /// True si le modal a déjà été fermé.
  bool get isClosed => _closed;

  /// Ferme le modal une seule fois.
  void close() {
    if (_closed) return;
    _closed = true;
    _onClose?.call();
  }

  /// Reset l'état pour réutilisation.
  void reset() {
    _closed = false;
  }
}