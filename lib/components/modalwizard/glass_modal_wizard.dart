import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/components/actions/glass_action.dart';
import 'package:universal_glass/components/modalwizard/glass_wizard_controller.dart';
import 'package:universal_glass/components/modalwizard/glass_wizard_step.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';

import 'internals/glass_modal_wizard_state.dart';

/// ============================================================================
/// GLASS MODAL WIZARD
/// ============================================================================
///
/// Wizard autonome de Universal Glass.
///
/// Contrairement à [GlassModal], le Wizard possède sa propre structure :
///
/// ```text
/// GlassModalWizard
/// └── GlassSurfaceContainer
///     ├── Header
///     ├── GlassWizardStepper
///     ├── Body
///     └── GlassWizardFooter
/// ```
///
/// Le Wizard ne dépend donc pas de :
///
/// - [GlassModal] ;
/// - [GlassModalState] ;
/// - [AfirModalFooter] ;
/// - [GlassModalActions].
///
/// Le footer possède une API configurable similaire au Modal.
///
/// La navigation possède également des callbacks métier permettant à chaque
/// Wizard de définir son propre comportement.
///
/// Exemple :
///
/// ```dart
/// await GlassModalWizard.show(
///   context: context,
///   title: 'Inscription',
///   onNext: (controller) async {
///     return await validateCurrentStep();
///   },
///   onConfirm: (controller) async {
///     await createAccount();
///   },
///   steps: [...],
/// );
/// ```
///
/// [onNext] retourne `true` pour autoriser le passage à l'étape suivante.
/// Retourner `false` conserve l'utilisateur sur l'étape courante.
///
/// [onPrevious] fonctionne de la même manière pour le retour à l'étape
/// précédente.
///
/// [onConfirm] est exécuté uniquement lorsque l'utilisateur est sur la
/// dernière étape et appuie sur Confirmer.
///
/// [onCancel] permet de personnaliser l'action d'annulation.
///
/// Le footer peut également être totalement personnalisé avec [customFooter]
/// ou remplacé par une liste d'actions avec [footerActions].
class GlassModalWizard extends ConsumerStatefulWidget {
  /// Liste des étapes du Wizard.
  final List<GlassWizardStep> steps;

  /// Titre principal affiché dans le header.
  final String title;

  /// Widget affiché avant le titre.
  final Widget? leading;

  /// Hauteur du header.
  final double headerHeight;

  /// Hauteur du footer.
  final double footerHeight;

  /// Actions affichées dans le footer.
  ///
  /// Si `null`, le Wizard génère automatiquement :
  ///
  /// - Cancel / Next ;
  /// - Previous / Next ;
  /// - Previous / Confirm.
  ///
  /// Lorsque cette propriété est renseignée, elle permet de remplacer les
  /// actions générées automatiquement.
  final List<GlassAction>? footerActions;

  /// Footer entièrement personnalisé.
  ///
  /// Lorsqu'il est fourni, [customFooter] remplace complètement le
  /// [GlassWizardFooter] généré automatiquement.
  final Widget? customFooter;

  /// Couleur de fond du footer.
  ///
  /// `null` signifie qu'aucune couleur explicite n'est imposée.
  final Color? footerBackgroundColor;

  /// Gradient du footer.
  ///
  /// Lorsqu'il est fourni, il est utilisé à la place de
  /// [footerBackgroundColor].
  final Gradient? footerGradient;

  /// Opacité visuelle du footer.
  final double footerOpacity;

  /// Padding interne du footer.
  final EdgeInsetsGeometry footerPadding;

  /// Alignement des actions du footer.
  final Alignment footerAlignment;

  /// Callback exécuté lorsque l'utilisateur annule le Wizard.
  ///
  /// Si `null`, le comportement par défaut ferme le Wizard.
  final VoidCallback? onCancel;

  /// Callback exécuté avant le passage à l'étape suivante.
  ///
  /// Retourne :
  ///
  /// - `true` : le Wizard avance ;
  /// - `false` : le Wizard reste sur l'étape courante.
  ///
  /// Le callback peut être asynchrone afin de permettre une validation ou
  /// une opération distante.
  final FutureOr<bool> Function(GlassWizardController controller)? onNext;

  /// Callback exécuté avant le retour à l'étape précédente.
  ///
  /// Retourne :
  ///
  /// - `true` : le Wizard revient à l'étape précédente ;
  /// - `false` : le Wizard reste sur l'étape courante.
  final FutureOr<bool> Function(GlassWizardController controller)? onPrevious;

  /// Callback exécuté lorsque l'utilisateur confirme la dernière étape.
  ///
  /// Cette action est propre au Wizard appelant.
  ///
  /// Le callback peut être asynchrone afin de permettre une sauvegarde,
  /// une requête réseau, une validation finale, etc.
  ///
  /// Si `null`, le comportement par défaut peut fermer le Wizard.
  final FutureOr<void> Function(GlassWizardController controller)? onConfirm;

  /// Autorise le déplacement du Wizard par son header.
  final bool draggable;

  /// Transformation visuelle appliquée au Wizard.
  final GlassControlTransform? transform;

  const GlassModalWizard({
    super.key,
    required this.steps,
    this.title = 'Advance Sign Up Form Wizard',
    this.leading,
    this.headerHeight = 95,
    this.footerHeight = 70,
    this.footerActions,
    this.customFooter,
    this.footerBackgroundColor,
    this.footerGradient,
    this.footerOpacity = 1.0,
    this.footerPadding = const EdgeInsets.symmetric(
      horizontal: 16,
      vertical: 8,
    ),
    this.footerAlignment = Alignment.centerRight,
    this.onCancel,
    this.onNext,
    this.onPrevious,
    this.onConfirm,
    this.draggable = true,
    this.transform,
  });

  /// ==========================================================================
  /// SHOW
  /// ==========================================================================
  ///
  /// Ouvre le Wizard directement avec [showGeneralDialog].
  ///
  /// Le contexte Glass actif est capturé avant l'ouverture du dialog puis
  /// réinjecté dans la nouvelle route grâce à [GlassLayoutScope].
  ///
  /// Cela permet au Wizard de conserver :
  ///
  /// - le thème actif ;
  /// - la palette ;
  /// - les effets Glass ;
  /// - le responsive ;
  /// - les paramètres de layout.
  static Future<T?> show<T>({
    required BuildContext context,
    required List<GlassWizardStep> steps,
    String? title,
    Widget? leading,
    double headerHeight = 95,
    double footerHeight = 70,
    List<GlassAction>? footerActions,
    Widget? customFooter,
    Color? footerBackgroundColor,
    Gradient? footerGradient,
    double footerOpacity = 1.0,
    EdgeInsetsGeometry footerPadding = const EdgeInsets.symmetric(
      horizontal: 16,
      vertical: 8,
    ),
    Alignment footerAlignment = Alignment.centerRight,
    VoidCallback? onCancel,
    FutureOr<bool> Function(GlassWizardController controller)? onNext,
    FutureOr<bool> Function(GlassWizardController controller)? onPrevious,
    FutureOr<void> Function(GlassWizardController controller)? onConfirm,
    bool draggable = true,
    GlassControlTransform? transform,
  }) {
    if (steps.isEmpty) {
      return Future<T?>.value(null);
    }

    final GlassLayoutContext glass = GlassLayoutScope.of(context);

    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Wizard',
      barrierColor: Colors.black.withValues(alpha: 0.32),
      transitionDuration: const Duration(
        milliseconds: 240,
      ),
      pageBuilder: (
        BuildContext dialogContext,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
      ) {
        return GlassLayoutScope(
          layoutOverride: glass,
          child: GlassModalWizard(
            steps: steps,
            title: title ?? 'Advance Sign Up Form Wizard',
            leading: leading ?? const Icon(Icons.shield_rounded),
            headerHeight: headerHeight,
            footerHeight: footerHeight,
            footerActions: footerActions,
            customFooter: customFooter,
            footerBackgroundColor: footerBackgroundColor,
            footerGradient: footerGradient,
            footerOpacity: footerOpacity,
            footerPadding: footerPadding,
            footerAlignment: footerAlignment,
            onCancel: onCancel,
            onNext: onNext,
            onPrevious: onPrevious,
            onConfirm: onConfirm,
            draggable: draggable,
            transform: transform,
          ),
        );
      },
      transitionBuilder: (
        BuildContext context,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
        Widget child,
      ) {
        final CurvedAnimation fade = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );

        final Animation<double> scale = Tween<double>(
          begin: 0.94,
          end: 1.0,
        ).animate(
          CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutBack,
            reverseCurve: Curves.easeInBack,
          ),
        );

        return FadeTransition(
          opacity: fade,
          child: ScaleTransition(
            scale: scale,
            child: child,
          ),
        );
      },
    );
  }

  @override
  ConsumerState<GlassModalWizard> createState() {
    return GlassModalWizardState();
  }
}