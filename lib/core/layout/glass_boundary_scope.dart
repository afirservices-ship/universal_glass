import 'package:flutter/widgets.dart';

/// ============================================================================
/// GLASS BOUNDARY SCOPE
/// ============================================================================
///
/// Fournit une frontière visuelle aux widgets descendants.
///
/// Ce scope est générique et ne dépend d'aucun composant particulier.
/// Il peut notamment être utilisé par les overlays comme les tooltips.
///
/// Exemple :
///
/// ```dart
/// GlassBoundaryScope(
///   boundaryContext: boundaryContext,
///   child: ...,
/// )
/// ```
///
/// Un descendant peut ensuite récupérer automatiquement la frontière avec :
///
/// ```dart
/// final BuildContext? boundaryContext =
///     GlassBoundaryScope.maybeOf(context);
/// ```
class GlassBoundaryScope extends InheritedWidget {
  final BuildContext boundaryContext;

  const GlassBoundaryScope({
    super.key,
    required this.boundaryContext,
    required super.child,
  });

  /// Retourne la frontière disponible la plus proche.
  static BuildContext? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<GlassBoundaryScope>()
        ?.boundaryContext;
  }

  /// Retourne obligatoirement la frontière disponible.
  static BuildContext of(BuildContext context) {
    final GlassBoundaryScope? scope = context
        .dependOnInheritedWidgetOfExactType<GlassBoundaryScope>();

    assert(
      scope != null,
      'GlassBoundaryScope.of() a été appelé sans '
      'GlassBoundaryScope parent.',
    );

    return scope!.boundaryContext;
  }

  @override
  bool updateShouldNotify(
    GlassBoundaryScope oldWidget,
  ) {
    return oldWidget.boundaryContext != boundaryContext;
  }
}