import 'package:flutter/foundation.dart';

/// Contrôleur de navigation du [GlassModalWizard].
///
/// Il permet à chaque étape de connaître et de modifier la position
/// courante dans le wizard.
///
/// Exemple :
/// ```dart
/// GlassWizardStep(
///   title: 'Informations',
///   subtitle: 'Vos informations personnelles',
///   icon: Icons.person,
///   builder: (context, ctrl) {
///     return Column(
///       children: [
///         Text('Étape ${ctrl.index + 1} / ${ctrl.total}'),
///         ElevatedButton(
///           onPressed: ctrl.isLast ? null : ctrl.next,
///           child: const Text('Suivant'),
///         ),
///       ],
///     );
///   },
/// );
/// ```
class GlassWizardController extends ChangeNotifier {
  int _index = 0;
  int _total;

  GlassWizardController({
    required int total,
    int initialIndex = 0,
  }) : _total = total {
    _index = initialIndex.clamp(0, _maxIndex);
  }

  /// Nombre total d'étapes.
  int get total => _total;

  /// Index de l'étape courante.
  int get index => _index;

  /// Indique si le wizard est sur la première étape.
  bool get isFirst => _index == 0;

  /// Indique si le wizard est sur la dernière étape.
  bool get isLast => _index == _maxIndex;

  int get _maxIndex => _total > 0 ? _total - 1 : 0;

  /// Définit le nombre total d'étapes.
  ///
  /// L'index courant est automatiquement ajusté si nécessaire.
  void setTotal(int total) {
    final int newTotal = total < 0 ? 0 : total;

    if (_total == newTotal) {
      return;
    }

    _total = newTotal;

    final int newIndex = _index.clamp(0, _maxIndex);

    if (_index != newIndex) {
      _index = newIndex;
    }

    notifyListeners();
  }

  /// Va à l'étape suivante.
  ///
  /// Retourne `true` si la navigation a réellement eu lieu.
  bool next() {
    if (isLast) {
      return false;
    }

    _index++;
    notifyListeners();
    return true;
  }

  /// Revient à l'étape précédente.
  ///
  /// Retourne `true` si la navigation a réellement eu lieu.
  bool previous() {
    if (isFirst) {
      return false;
    }

    _index--;
    notifyListeners();
    return true;
  }

  /// Va directement à une étape.
  ///
  /// L'index est automatiquement limité aux bornes valides.
  bool goTo(int index) {
    if (_total <= 0) {
      return false;
    }

    final int newIndex = index.clamp(0, _maxIndex);

    if (_index == newIndex) {
      return false;
    }

    _index = newIndex;
    notifyListeners();
    return true;
  }

  /// Réinitialise le wizard sur la première étape.
  bool reset() {
    if (_index == 0) {
      return false;
    }

    _index = 0;
    notifyListeners();
    return true;
  }
}