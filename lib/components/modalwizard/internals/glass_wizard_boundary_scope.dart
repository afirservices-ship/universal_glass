import 'package:flutter/widgets.dart';

/// ============================================================================
/// GLASS WIZARD BOUNDARY SCOPE
/// ============================================================================
///
/// Fournit aux widgets descendants du Wizard le contexte correspondant à la
/// surface physique du Wizard.
///
/// Cette information est notamment utilisée par les tooltips afin qu'ils
/// puissent rester visuellement confinés au panneau du Wizard.
///
/// Le scope est volontairement indépendant de [GlassLayoutScope] :
///
/// - GlassLayoutScope transporte les informations de layout ;
/// - GlassWizardBoundaryScope identifie la frontière visuelle du Wizard.
class GlassWizardBoundaryScope extends InheritedWidget {
  final BuildContext boundaryContext;

  const GlassWizardBoundaryScope({
    super.key,
    required this.boundaryContext,
    required super.child,
  });

  /// Récupère le scope depuis [context].
  static GlassWizardBoundaryScope? maybeOf(
    BuildContext context,
  ) {
    return context.dependOnInheritedWidgetOfExactType<
        GlassWizardBoundaryScope>();
  }

  /// Récupère obligatoirement la frontière du Wizard.
  static BuildContext of(BuildContext context) {
    final GlassWizardBoundaryScope? scope = maybeOf(context);

    assert(
      scope != null,
      'GlassWizardBoundaryScope.of() a été appelé en dehors '
      'd’un GlassModalWizard.',
    );

    return scope!.boundaryContext;
  }

  @override
  bool updateShouldNotify(
    GlassWizardBoundaryScope oldWidget,
  ) {
    return oldWidget.boundaryContext != boundaryContext;
  }
}