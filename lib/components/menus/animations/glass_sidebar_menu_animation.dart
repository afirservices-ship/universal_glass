
import 'package:flutter/material.dart';

import '../core/glass_menu_types.dart';

/// ============================================================================
/// GLASS SIDEBAR MENU ANIMATION
/// ============================================================================
///
/// Gestionnaire des animations du menu latéral Universal Glass.
///
/// Responsabilités :
/// - animer le déplacement horizontal du panneau ;
/// - animer l'opacité du fond sombre ;
/// - gérer les ouvertures et fermetures successives ;
/// - prendre en charge les animations activées ou désactivées ;
/// - adapter la direction de l'animation au côté du menu.
///
/// Cette classe ne gère ni le contenu du menu, ni les interactions avec ses
/// éléments, ni son contrôleur logique externe.
///
/// Le widget parent reste responsable de la visibilité du panneau.
///
/// Exemple :
///
/// ```dart
/// late final GlassSidebarMenuAnimation animation;
///
/// @override
/// void initState() {
///   super.initState();
///
///   animation = GlassSidebarMenuAnimation(
///     vsync: this,
///     side: GlassMenuSide.left,
///   );
/// }
///
/// @override
/// void dispose() {
///   animation.dispose();
///   super.dispose();
/// }
/// ```
class GlassSidebarMenuAnimation {
  /// Crée le gestionnaire d'animation du menu latéral.
  GlassSidebarMenuAnimation({
    required TickerProvider vsync,
    GlassMenuSide side = GlassMenuSide.left,
    Duration duration = const Duration(milliseconds: 320),
    Curve curve = Curves.easeOutCubic,
    Curve reverseCurve = Curves.easeInCubic,
    bool enabled = true,
    bool initiallyOpen = false,
  })  : _side = side,
        _duration = duration,
        _curve = curve,
        _reverseCurve = reverseCurve,
        _enabled = enabled {
    _controller = AnimationController(
      vsync: vsync,
      duration: _duration,
      value: initiallyOpen ? 1.0 : 0.0,
    );

    _configureAnimations();
  }

  late final AnimationController _controller;

  late Animation<Offset> _slide;
  late Animation<double> _scrimOpacity;

  GlassMenuSide _side;
  Duration _duration;
  Curve _curve;
  Curve _reverseCurve;
  bool _enabled;

  bool _disposed = false;

  /// Contrôleur d'animation interne.
  AnimationController get controller => _controller;

  /// Animation du déplacement horizontal du panneau.
  Animation<Offset> get slide => _slide;

  /// Animation de l'opacité du fond sombre.
  Animation<double> get scrimOpacity => _scrimOpacity;

  /// Progression de l'animation, comprise entre 0 et 1.
  double get value => _controller.value;

  /// Indique si le menu est complètement ouvert.
  bool get isCompleted => _controller.isCompleted;

  /// Indique si le menu est complètement fermé.
  bool get isDismissed => _controller.isDismissed;

  /// Indique si une animation est en cours.
  bool get isAnimating => _controller.isAnimating;

  /// Indique si les animations sont activées.
  bool get enabled => _enabled;

  /// Direction configurée du menu.
  GlassMenuSide get side => _side;

  /// Durée de l'animation.
  Duration get duration => _duration;

  /// Définit la position de départ du panneau.
  Offset _slideBeginFor(GlassMenuSide side) {
    switch (side) {
      case GlassMenuSide.left:
        return const Offset(-1.0, 0.0);

      case GlassMenuSide.right:
        return const Offset(1.0, 0.0);
    }
  }

  /// Configure les animations à partir du contrôleur interne.
  void _configureAnimations() {
    final curvedAnimation = CurvedAnimation(
      parent: _controller,
      curve: _curve,
      reverseCurve: _reverseCurve,
    );

    _slide = Tween<Offset>(
      begin: _slideBeginFor(_side),
      end: Offset.zero,
    ).animate(curvedAnimation);

    _scrimOpacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(curvedAnimation);
  }

  /// Ouvre le menu.
  ///
  /// Si une fermeture est en cours, l'animation repart de sa position
  /// actuelle et poursuit sa progression vers l'état ouvert.
  Future<void> open() {
    if (_disposed) return Future<void>.value();

    if (!_enabled) {
      _controller.value = 1.0;
      return Future<void>.value();
    }

    return _controller.forward();
  }

  /// Ferme le menu.
  ///
  /// Si une ouverture est en cours, l'animation repart de sa position
  /// actuelle et poursuit sa progression vers l'état fermé.
  
/// Ferme progressivement le menu.
///
/// L'animation repart de sa progression actuelle pour éviter une disparition
/// brutale lorsque la fermeture interrompt une ouverture.
Future<void> close() {
  if (_disposed) return Future<void>.value();

  if (!_enabled) {
    _controller.value = 0.0;
    return Future<void>.value();
  }

  return _controller.animateBack(
    0.0,
    duration: _duration,
    curve: _reverseCurve,
  );
}



  /// Inverse l'état de l'animation.
  Future<void> toggle() {
    if (_disposed) return Future<void>.value();

    if (_controller.status == AnimationStatus.forward ||
        _controller.status == AnimationStatus.completed) {
      return close();
    }

    return open();
  }

  /// Définit explicitement l'état visuel du menu.
  ///
  /// Contrairement à [open] et [close], cette méthode peut synchroniser
  /// immédiatement l'animation avec l'état logique externe.
  void setOpen(bool isOpen, {bool animate = true}) {
    if (_disposed) return;

    if (!_enabled || !animate) {
      _controller.value = isOpen ? 1.0 : 0.0;
      return;
    }

    if (isOpen) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  /// Met à jour les paramètres de l'animation.
  ///
  /// Permet au widget parent de réagir aux modifications de configuration
  /// sans recréer inutilement le gestionnaire.
  void configure({
    GlassMenuSide? side,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    bool? enabled,
  }) {
    if (_disposed) return;

    bool mustReconfigureAnimations = false;

    if (side != null && side != _side) {
      _side = side;
      mustReconfigureAnimations = true;
    }

    if (duration != null && duration != _duration) {
      _duration = duration;
      _controller.duration = duration;
    }

    if (curve != null && curve != _curve) {
      _curve = curve;
      mustReconfigureAnimations = true;
    }

    if (reverseCurve != null && reverseCurve != _reverseCurve) {
      _reverseCurve = reverseCurve;
      mustReconfigureAnimations = true;
    }

    if (enabled != null && enabled != _enabled) {
      _enabled = enabled;

      if (!_enabled) {
        // Termine immédiatement l'animation dans son état actuel.
        // Le widget parent synchronisera ensuite la valeur souhaitée.
        _controller.stop();
      }
    }

    if (mustReconfigureAnimations) {
      _configureAnimations();
    }
  }

  /// Synchronise immédiatement la progression de l'animation.
  ///
  /// Utile lorsqu'un état externe impose une position précise.
  void setValue(double value) {
    if (_disposed) return;

    _controller.value = value.clamp(0.0, 1.0).toDouble();
  }

  /// Libère les ressources de l'animation.
  void dispose() {
    if (_disposed) return;

    _disposed = true;
    _controller.dispose();
  }
}

