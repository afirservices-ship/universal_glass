import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/settings/widgets/appearance/appearance_profiles_notifier.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_settings.dart';
import 'package:universal_glass_example/settings/widgets/appearance/glass_style_adapter.dart';

import 'afir_date_picker_text.dart';

/// ============================================================================
/// AFIR DATE PICKER TEXT STATE
/// ============================================================================
///
/// État interne de [AfirDatePickerText].
///
/// Cette classe gère :
///
/// - l'inscription automatique au système de validation Universal Glass ;
/// - la récupération du profil d'apparence actif ;
/// - la conversion des réglages d'apparence vers [GlassInputStyle] ;
/// - la validation explicite de la date sélectionnée ;
/// - la réinitialisation de l'état de validation ;
/// - l'état d'erreur issu de la validation ;
/// - le rendu de [GlassDatePickerTextField].
///
/// Le rendu graphique et le comportement du sélecteur de date restent sous
/// la responsabilité de [GlassDatePickerTextField].
class AfirDatePickerTextState extends ConsumerState<AfirDatePickerText>
    implements GlassValidatable {
  // ==========================================================================
  // VALIDATION
  // ==========================================================================

  /// Registre de validation actuellement associé au composant.
  ///
  /// Le registre est découvert automatiquement via [GlassValidationScope].
  GlassValidationRegistry? _validationRegistry;

  /// Indique si une validation explicite a déjà été demandée.
  ///
  /// Tant qu'aucune validation n'a été demandée, une date absente ne provoque
  /// pas automatiquement l'affichage d'une erreur.
  bool _validationAttempted = false;

  /// Indique si une date est actuellement sélectionnée.
  ///
  /// Une date sélectionnée constitue l'état valide du composant.
  bool get isValid => widget.selectedDate != null;

  /// Indique si le DatePicker doit actuellement afficher un état d'erreur.
  ///
  /// [widget.hasError] permet au parent de forcer explicitement l'état
  /// d'erreur.
  ///
  /// Une date absente devient automatiquement une erreur après une validation
  /// explicite via [validate].
  bool get _effectiveHasError {
    if (widget.hasError) {
      return true;
    }

    return _validationAttempted && !isValid;
  }

  /// Indique si le DatePicker doit actuellement afficher un état de succès.
  ///
  /// Le succès reste piloté par le parent afin de conserver une cohérence
  /// avec les autres composants Afir.
  bool get _effectiveHasSuccess {
    if (_effectiveHasError) {
      return false;
    }

    return widget.hasSuccess;
  }

  /// Valide explicitement le DatePicker.
  ///
  /// Une date sélectionnée est considérée comme valide.
  ///
  /// Cette méthode est appelée automatiquement par
  /// [GlassValidationRegistry.validateAll] lorsque le composant est placé
  /// sous un [GlassValidationScope].
  ///
  /// Elle peut également être appelée directement si nécessaire.
  @override
  bool validate() {
    final bool valid = isValid;

    if (mounted) {
      setState(() {
        _validationAttempted = true;
      });
    }

    return valid;
  }

  /// Réinitialise uniquement l'état de validation.
  ///
  /// Cette méthode :
  ///
  /// - masque l'erreur générée par une validation précédente ;
  /// - remet [_validationAttempted] à `false` ;
  /// - conserve la date actuellement sélectionnée ;
  /// - ne modifie aucune valeur du composant ;
  /// - ne déclenche pas de nouvelle validation.
  ///
  /// Elle est appelée par [GlassValidationRegistry.resetValidation].
  @override
  void resetValidation() {
    if (!mounted) {
      return;
    }

    setState(() {
      _validationAttempted = false;
    });
  }

  // ==========================================================================
  // VALIDATION REGISTRY
  // ==========================================================================

  /// Enregistre automatiquement le composant auprès du registre de validation.
  ///
  /// Si le [GlassValidationScope] change au cours de la vie du widget,
  /// l'inscription dans l'ancien registre est supprimée avant l'inscription
  /// dans le nouveau.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final GlassValidationRegistry? registry =
        GlassValidationScope.maybeOf(context);

    if (identical(registry, _validationRegistry)) {
      return;
    }

    _validationRegistry?.unregister(this);

    _validationRegistry = registry;

    registry?.register(this);
  }

  // ==========================================================================
  // DISPOSE
  // ==========================================================================

  @override
  void dispose() {
    _validationRegistry?.unregister(this);
    _validationRegistry = null;

    super.dispose();
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    // ------------------------------------------------------------------------
    // 1. MODE D'APPARENCE ACTIF
    // ------------------------------------------------------------------------

    final GlassThemeState glassTheme = ref.watch(glassThemeProvider);

    final AppThemeMode mode = glassTheme.themeMode;

    // ------------------------------------------------------------------------
    // 2. PROFIL D'APPARENCE
    // ------------------------------------------------------------------------

    final AppearanceSettings settings = ref.watch(
      appearanceProfileProvider(mode),
    );

    // ------------------------------------------------------------------------
    // 3. RÉGLAGES INPUT
    // ------------------------------------------------------------------------

    final AppearanceInputSettings input = settings.input;

    // ------------------------------------------------------------------------
    // 4. CONVERSION VERS UNIVERSAL GLASS
    // ------------------------------------------------------------------------

    final GlassInputStyle style = input.toGlassStyle();

    // ------------------------------------------------------------------------
    // 5. COMPOSANT UNIVERSAL GLASS
    // ------------------------------------------------------------------------

    return GlassDatePickerTextField(
      style: style,
      fieldHeight: widget.fieldHeight,
      width: widget.width,
      label: widget.label,
      hintText: widget.hintText,
      selectedDate: widget.selectedDate,
      onDateSelected: widget.onDateSelected,
      hasError: _effectiveHasError,
      hasSuccess: _effectiveHasSuccess,
      layout: widget.layout,
    );
  }
}