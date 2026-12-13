import 'package:flutter/material.dart';

import 'package:universal_glass/components/modalwizard/glass_wizard_controller.dart';

/// Décrit une étape d'un [GlassModalWizard].
///
/// Chaque étape possède :
/// - un titre ;
/// - un sous-titre ;
/// - une icône ;
/// - son contenu ;
/// - éventuellement une validation avant de passer à l'étape suivante.
///
/// Exemple :
/// ```dart
/// GlassWizardStep(
///   title: 'Informations',
///   subtitle: 'Informations personnelles',
///   icon: Icons.person_outline,
///   builder: (context, ctrl) {
///     return const Text('Contenu de la première étape');
///   },
/// )
/// ```
class GlassWizardStep {
  /// Titre affiché dans le stepper.
  final String title;

  /// Sous-titre affiché sous le titre.
  final String subtitle;

  /// Icône associée à l'étape.
  final IconData icon;

  /// Construit le contenu de l'étape.
  ///
  /// Le [GlassWizardController] permet au contenu de consulter
  /// ou modifier l'état de navigation du wizard.
  final Widget Function(
    BuildContext context,
    GlassWizardController ctrl,
  ) builder;

  /// Validation exécutée avant de passer à l'étape suivante.
  ///
  /// Retourne :
  /// - `true` pour autoriser la navigation ;
  /// - `false` pour empêcher le passage à l'étape suivante.
  ///
  /// Si `null`, l'étape est considérée comme valide.
  final bool Function()? canNext;

  const GlassWizardStep({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.builder,
    this.canNext,
  });

  /// Vérifie si l'utilisateur peut passer à l'étape suivante.
  bool get isValid => canNext?.call() ?? true;
}