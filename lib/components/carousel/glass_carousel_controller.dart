
import 'package:flutter/foundation.dart';

/// Contrôleur externe de [GlassCarousel].
///
/// Permet de piloter un carousel depuis un autre widget sans exposer
/// sa logique interne de navigation, d'autoplay ou de pagination.
///
/// Exemple :
///
/// ```dart
/// final controller = GlassCarouselController();
///
/// GlassCarousel(
///   controller: controller,
///   children: [
///     FirstCard(),
///     SecondCard(),
///     ThirdCard(),
///   ],
/// );
///
/// controller.next();
/// controller.previous();
/// controller.goTo(2);
/// controller.play();
/// controller.pause();
/// ```
class GlassCarouselController extends ChangeNotifier {
  int _currentIndex = 0;
  int _itemCount = 0;
  bool _isPlaying = false;
  bool _isAttached = false;

  VoidCallback? _onNext;
  VoidCallback? _onPrevious;
  ValueChanged<int>? _onGoTo;
  VoidCallback? _onPlay;
  VoidCallback? _onPause;

  /// Index logique actuellement affiché.
  int get currentIndex => _currentIndex;

  /// Nombre d'éléments actuellement disponibles.
  int get itemCount => _itemCount;

  /// Indique si l'autoplay est actuellement actif.
  bool get isPlaying => _isPlaying;

  /// Indique si le contrôleur est actuellement attaché à un carousel.
  bool get isAttached => _isAttached;

  /// Indique si le carousel contient plusieurs éléments navigables.
  bool get canNavigate => _isAttached && _itemCount > 1;

  /// Attache le contrôleur à un carousel.
  ///
  /// Cette méthode est appelée par [GlassCarouselState].
  ///
  /// Le contrôleur ne possède aucune logique de navigation : il délègue
  /// simplement les commandes au carousel auquel il est attaché.
  void attach({
    required int itemCount,
    required int currentIndex,
    required bool isPlaying,
    required VoidCallback onNext,
    required VoidCallback onPrevious,
    required ValueChanged<int> onGoTo,
    required VoidCallback onPlay,
    required VoidCallback onPause,
  }) {
    final int normalizedItemCount = itemCount < 0 ? 0 : itemCount;
    final int normalizedIndex = _normalizeIndex(
      currentIndex,
      normalizedItemCount,
    );

    _itemCount = normalizedItemCount;
    _currentIndex = normalizedIndex;
    _isPlaying = isPlaying;

    _onNext = onNext;
    _onPrevious = onPrevious;
    _onGoTo = onGoTo;
    _onPlay = onPlay;
    _onPause = onPause;

    _isAttached = true;

    notifyListeners();
  }

  /// Met à jour l'état exposé par le carousel.
  ///
  /// Cette méthode ne modifie pas les callbacks de navigation.
  void updateState({
    required int currentIndex,
    required bool isPlaying,
  }) {
    if (!_isAttached) {
      return;
    }

    final int normalizedIndex = _normalizeIndex(
      currentIndex,
      _itemCount,
    );

    if (_currentIndex == normalizedIndex &&
        _isPlaying == isPlaying) {
      return;
    }

    _currentIndex = normalizedIndex;
    _isPlaying = isPlaying;

    notifyListeners();
  }

  /// Détache le contrôleur du carousel.
  ///
  /// Les commandes deviennent inactives jusqu'à la prochaine attache.
  void detach() {
    if (!_isAttached &&
        _onNext == null &&
        _onPrevious == null &&
        _onGoTo == null &&
        _onPlay == null &&
        _onPause == null) {
      return;
    }

    _onNext = null;
    _onPrevious = null;
    _onGoTo = null;
    _onPlay = null;
    _onPause = null;

    _itemCount = 0;
    _currentIndex = 0;
    _isPlaying = false;
    _isAttached = false;

    notifyListeners();
  }

  /// Passe à l'élément suivant.
  ///
  /// Ne fait rien si le contrôleur n'est pas attaché.
  void next() {
    if (!canNavigate) {
      return;
    }

    _onNext?.call();
  }

  /// Passe à l'élément précédent.
  ///
  /// Ne fait rien si le contrôleur n'est pas attaché.
  void previous() {
    if (!canNavigate) {
      return;
    }

    _onPrevious?.call();
  }

  /// Va directement à l'élément [index].
  ///
  /// Les index invalides sont ignorés.
  void goTo(int index) {
    if (!canNavigate) {
      return;
    }

    if (index < 0 || index >= _itemCount) {
      return;
    }

    if (index == _currentIndex) {
      return;
    }

    _onGoTo?.call(index);
  }

  /// Démarre l'autoplay.
  ///
  /// Ne fait rien si le contrôleur n'est pas attaché ou si l'autoplay
  /// est déjà actif.
  void play() {
    if (!_isAttached || _isPlaying) {
      return;
    }

    _onPlay?.call();
  }

  /// Met l'autoplay en pause.
  ///
  /// Ne fait rien si le contrôleur n'est pas attaché ou si l'autoplay
  /// est déjà arrêté.
  void pause() {
    if (!_isAttached || !_isPlaying) {
      return;
    }

    _onPause?.call();
  }

  /// Bascule entre lecture et pause.
  void togglePlayPause() {
    if (!_isAttached) {
      return;
    }

    if (_isPlaying) {
      pause();
    } else {
      play();
    }
  }

  int _normalizeIndex(
    int index,
    int itemCount,
  ) {
    if (itemCount <= 0) {
      return 0;
    }

    return index.clamp(0, itemCount - 1);
  }
}

