import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/glass.dart';

import 'afir_modal_wizard_state.dart';

/// ============================================================================
/// AFIR MODAL WIZARD
/// ============================================================================
///
/// Adaptateur AfirServices autour de [GlassModalWizard].
///
/// Le rendu et toute la logique interne du wizard restent entièrement gérés
/// par Universal Glass.
///
/// Cette classe expose uniquement l'API publique du wizard pour AfirServices.
class AfirModalWizard extends ConsumerStatefulWidget {
  final List<GlassWizardStep> steps;

  final String title;
  final Widget? leading;

  final double headerHeight;
  final double footerHeight;

  final List<GlassAction>? footerActions;
  final Widget? customFooter;

  final Color? footerBackgroundColor;
  final Gradient? footerGradient;
  final double footerOpacity;

  final EdgeInsetsGeometry footerPadding;
  final Alignment footerAlignment;

  final VoidCallback? onCancel;

  final FutureOr<bool> Function(GlassWizardController controller)? onNext;

  final FutureOr<bool> Function(GlassWizardController controller)? onPrevious;

  final FutureOr<void> Function(GlassWizardController controller)? onConfirm;

  final bool draggable;
  final GlassControlTransform? transform;

  const AfirModalWizard({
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

  /// Ouvre le wizard.
  ///
  /// Retourne :
  ///
  /// - `true` lorsque le wizard est confirmé par le comportement par défaut ;
  /// - la valeur retournée par un comportement personnalisé ;
  /// - `null` lorsque le wizard est fermé ou lorsque [steps] est vide.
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
    return GlassModalWizard.show<T>(
      context: context,
      steps: steps,
      title: title,
      leading: leading,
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
    );
  }

  @override
  ConsumerState<AfirModalWizard> createState() => AfirModalWizardState();
}