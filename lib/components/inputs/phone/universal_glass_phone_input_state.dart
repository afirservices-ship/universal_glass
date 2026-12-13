import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/components/inputs/phone/universal_glass_phone_input_view.dart';
import 'package:universal_glass/components/inputs/universal_glass_phone_input.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/phone/phone_country.dart';
import 'package:universal_glass/phone/phone_country_registry.dart';
import 'package:universal_glass/utils/glass_text_formatter.dart';

class UniversalGlassPhoneInputState
    extends ConsumerState<UniversalGlassPhoneInput> {
  // ===========================================================================
  // CONTRÔLEURS INTERNES
  // ===========================================================================

  late final TextEditingController internalController;
  late final FocusNode internalFocusNode;
  late final Future<PhoneCountryRegistry> registryFuture;

  bool _countryInitializationStarted = false;

  // ===========================================================================
  // SYNCHRONISATION DU CONTROLLER
  // ===========================================================================

  /// Indique si le listener du controller actif est attaché.
  bool _controllerListenerAttached = false;

  /// Empêche le listener de retraiter les modifications effectuées
  /// programmatiquement par le composant lui-même.
  bool _updatingController = false;

  /// Dernière valeur observée par le listener.
  ///
  /// Permet d'éviter les validations et notifications en double.
  String _lastObservedControllerText = '';

  /// Dernière valeur de validité communiquée au parent.
  ///
  /// Le callback [widget.onValidationChanged] n'est appelé que lorsque
  /// cette valeur change réellement.
  bool? _lastPublishedValidation;

  // ===========================================================================
  // CONTRÔLEURS EFFECTIFS
  // ===========================================================================

  TextEditingController get controller =>
      widget.controller ?? internalController;

  FocusNode get focusNode => widget.focusNode ?? internalFocusNode;

  // ===========================================================================
  // ÉTAT
  // ===========================================================================

  PhoneCountry? internalCountry;

  bool hasFocus = false;

  GlassFieldState fieldState = GlassFieldState.normal;

  String? helperText;

  // ===========================================================================
  // OPÉRATEUR DÉTECTÉ
  // ===========================================================================

  /// Retourne l'opérateur correspondant au préfixe du numéro.
  ///
  /// La détection utilise exclusivement les règles du pays actuellement
  /// sélectionné dans le registre JSON.
  PhoneOperator? get detectedPhoneOperator {
    final String normalized = normalizePhoneNumber(controller.text);
    final PhoneCountry? country = effectiveCountry;

    if (country == null || normalized.isEmpty) {
      return null;
    }

    return country.operatorForPrefix(normalized);
  }

  /// Nom court de l'opérateur détecté.
  String get detectedOperator {
    return detectedPhoneOperator?.shortName ?? '';
  }

  // ===========================================================================
  // COMPATIBILITÉ
  // ===========================================================================

  String? get errorText {
    return fieldState == GlassFieldState.error ? helperText : null;
  }

  String? get successText {
    return fieldState == GlassFieldState.success ? helperText : null;
  }

  bool get hasError {
    return fieldState == GlassFieldState.error;
  }

  bool get hasSuccess {
    return fieldState == GlassFieldState.success;
  }

  bool get isFocused {
    return focusNode.hasFocus;
  }

  String? get validationError {
    return getValidationError(controller.text);
  }

  // ===========================================================================
  // SYNCHRONISATION CONTROLLER
  // ===========================================================================

  /// Réagit aux modifications programmatiques du controller.
  ///
  /// Ce listener complète [handleChanged] :
  ///
  ///   - la saisie utilisateur passe par [handleChanged] ;
  ///   - une modification externe de [controller] passe ici.
  ///
  /// Les deux chemins utilisent ensuite exactement la même validation.
  void _handleControllerChanged() {
    if (!mounted || _updatingController) {
      return;
    }

    final String currentText = controller.text;

    if (currentText == _lastObservedControllerText) {
      return;
    }

    _lastObservedControllerText = currentText;

    final String normalized = normalizePhoneNumber(currentText);

    validate(normalized);
  }

  /// Attache le listener au controller actuellement utilisé.
  void _attachControllerListener() {
    final TextEditingController activeController = controller;

    activeController.addListener(_handleControllerChanged);

    _controllerListenerAttached = true;
    _lastObservedControllerText = activeController.text;
  }

  /// Retire le listener du controller actuellement utilisé.
  void _detachControllerListener() {
    if (!_controllerListenerAttached) {
      return;
    }

    controller.removeListener(_handleControllerChanged);

    _controllerListenerAttached = false;
  }

  // ===========================================================================
  // PAYS EFFECTIF
  // ===========================================================================

  /// Pays réellement utilisé par le champ.
  ///
  /// Priorité :
  ///
  /// 1. [widget.country]
  /// 2. [internalCountry]
  PhoneCountry? get effectiveCountry {
    return widget.country ?? internalCountry;
  }

  String get effectiveCountryCode {
    return effectiveCountry?.dialCode ?? '';
  }

  String get effectiveCountryFlag {
    return effectiveCountry?.flag ?? '🌐';
  }

  String? get effectiveFlagAsset {
    final PhoneCountry? country = effectiveCountry;

    if (country == null) {
      return null;
    }

    final String asset = country.effectiveFlagAsset;

    if (asset.trim().isEmpty) {
      return null;
    }

    return asset;
  }

  // ===========================================================================
  // FORMATAGE EFFECTIF
  // ===========================================================================

  /// Nombre maximum de chiffres nationaux.
  ///
  /// Les règles du JSON du pays sont prioritaires sur la valeur générique
  /// fournie au widget.
  int get effectiveMaxPhoneDigits {
    final PhoneCountry? country = effectiveCountry;

    if (country != null && country.nationalDigits.isNotEmpty) {
      return country.nationalDigits.reduce((int a, int b) => a > b ? a : b);
    }

    return widget.maxPhoneDigits;
  }

  /// Groupes de formatage du pays.
  ///
  /// Exemple :
  ///
  ///     [3, 3, 3]
  ///
  /// produit :
  ///
  ///     555 555 555
  List<int> get effectivePhoneFormatGroups {
    final PhoneCountry? country = effectiveCountry;

    if (country != null && country.formatGroups.isNotEmpty) {
      return country.formatGroups;
    }

    return widget.phoneFormatGroups;
  }

  // ===========================================================================
  // ÉTAT PUBLIC DE VALIDATION
  // ===========================================================================

  /// Indique si le numéro actuellement saisi est valide.
  ///
  /// La validation utilise exactement les mêmes règles que le champ visuel
  /// et le TextFormField.validator.
  bool get isValid {
    final String value = controller.text;

    if (value.trim().isEmpty) {
      return false;
    }

    return getValidationError(value) == null;
  }

  /// Indique si le champ peut actuellement être soumis.
  ///
  /// Contrairement à [isValid], cette propriété tient également compte de
  /// l'état du composant.
  bool get canSubmit {
    return widget.enabled && !widget.readOnly && isValid;
  }

  /// Numéro actuellement normalisé.
  String get normalizedPhone {
    return normalizePhoneNumber(controller.text);
  }

  /// Indique si un numéro est actuellement renseigné.
  bool get hasPhoneNumber {
    return normalizedPhone.isNotEmpty;
  }

  // ===========================================================================
  // NOTIFICATION VALIDATION
  // ===========================================================================

  /// Notifie le parent uniquement lorsque la validité réelle du numéro change.
  ///
  /// Cela permet à un formulaire externe de synchroniser un bouton de
  /// soumission sans dupliquer les règles de validation.
  void _notifyValidationChanged() {
    final bool valid = isValid;

    if (_lastPublishedValidation == valid) {
      return;
    }

    _lastPublishedValidation = valid;

    widget.onValidationChanged?.call(valid);
  }

  // ===========================================================================
  // HINT EFFECTIF
  // ===========================================================================

  /// Hint réellement affiché.
  ///
  /// Priorité :
  ///
  /// 1. [widget.hintText]
  /// 2. `placeholder` du JSON
  /// 3. `example` du JSON
  /// 4. format calculé depuis [formatGroups]
  /// 5. texte générique
  String get effectiveHintText {
    // -------------------------------------------------------------------------
    // 1. Hint fourni explicitement par l'appelant
    // -------------------------------------------------------------------------

    final String? explicit = widget.hintText;

    if (explicit != null && explicit.trim().isNotEmpty) {
      return explicit.trim();
    }

    // -------------------------------------------------------------------------
    // 2. Placeholder provenant du JSON
    // -------------------------------------------------------------------------

    final PhoneCountry? country = effectiveCountry;

    if (country != null) {
      final String placeholder = country.effectivePlaceholder;

      if (placeholder.trim().isNotEmpty) {
        return placeholder.trim();
      }

      // -----------------------------------------------------------------------
      // 3. Exemple JSON comme fallback
      // -----------------------------------------------------------------------

      final String? example = country.example;

      if (example != null && example.trim().isNotEmpty) {
        return example.trim();
      }
    }

    // -------------------------------------------------------------------------
    // 4. Génération depuis formatGroups
    // -------------------------------------------------------------------------

    if (widget.formatPhoneNumber && effectivePhoneFormatGroups.isNotEmpty) {
      return effectivePhoneFormatGroups
          .map((int group) => 'x' * group)
          .join(' ');
    }

    // -------------------------------------------------------------------------
    // 5. Fallback générique
    // -------------------------------------------------------------------------

    return 'Numéro de téléphone';
  }

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    return UniversalGlassPhoneInputView(state: this);
  }

  // ===========================================================================
  // INITIALISATION
  // ===========================================================================

  @override
  void initState() {
    super.initState();

    internalController = TextEditingController();
    internalFocusNode = FocusNode();

    _attachControllerListener();

    focusNode.addListener(handleFocusChanged);

    hasFocus = focusNode.hasFocus;

    registryFuture = PhoneCountryRegistry.load();

    initializeCountry();

    formatInitialValue();

    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }

        if (widget.enabled && !widget.readOnly) {
          focusNode.requestFocus();
        }
      });
    }
  }

  // ===========================================================================
  // INITIALISATION DU PAYS
  // ===========================================================================

  Future<void> initializeCountry() async {
    if (_countryInitializationStarted) {
      return;
    }

    // Un pays fourni explicitement par le widget est toujours prioritaire.
    if (widget.country != null) {
      return;
    }

    _countryInitializationStarted = true;

    try {
      final PhoneCountryRegistry registry = await registryFuture;

      PhoneCountry? selectedCountry;

      // -----------------------------------------------------------------------
      // 1. CODE PAYS DEMANDÉ
      // -----------------------------------------------------------------------

      final String requestedIsoCode = widget.initialCountryIsoCode
          .trim()
          .toUpperCase();

      if (requestedIsoCode.isNotEmpty) {
        selectedCountry = registry.findByIsoCode(requestedIsoCode);
      }

      // -----------------------------------------------------------------------
      // 2. FALLBACK BF
      // -----------------------------------------------------------------------

      selectedCountry ??= registry.findByIsoCode('BF');

      // -----------------------------------------------------------------------
      // 3. DERNIER FALLBACK
      // -----------------------------------------------------------------------

      selectedCountry ??= registry.first();

      if (!mounted) {
        return;
      }

      setState(() {
        internalCountry = selectedCountry;
        fieldState = GlassFieldState.normal;
        helperText = null;
      });

      // Les règles de formatage dépendent maintenant du pays JSON.
      formatInitialValue();

      // Si une valeur était déjà présente, synchroniser l'état de validation.
      if (controller.text.isNotEmpty) {
        validate(controller.text);
      } else {
        _notifyValidationChanged();
      }
    } catch (error, stackTrace) {
      debugPrint('UniversalGlassPhoneInput: erreur chargement pays => $error');

      debugPrintStack(stackTrace: stackTrace);
    }
  }

  // ===========================================================================
  // DID UPDATE WIDGET
  // ===========================================================================

  @override
  void didUpdateWidget(covariant UniversalGlassPhoneInput oldWidget) {
    super.didUpdateWidget(oldWidget);

    // -------------------------------------------------------------------------
    // FOCUS
    // -------------------------------------------------------------------------

    if (oldWidget.focusNode != widget.focusNode) {
      final FocusNode oldNode = oldWidget.focusNode ?? internalFocusNode;

      oldNode.removeListener(handleFocusChanged);

      final FocusNode newNode = focusNode;

      newNode.addListener(handleFocusChanged);

      hasFocus = newNode.hasFocus;
    }

    // -------------------------------------------------------------------------
    // CONTROLLER
    // -------------------------------------------------------------------------

    if (oldWidget.controller != widget.controller) {
      _detachControllerListener();
      _attachControllerListener();

      final TextEditingController newController = controller;

      formatInitialValue();

      if (newController.text.isNotEmpty) {
        validate(newController.text);
      } else {
        _notifyValidationChanged();
      }
    }

    // -------------------------------------------------------------------------
    // PAYS EXPLICITE
    // -------------------------------------------------------------------------

    if (oldWidget.country != widget.country) {
      setState(() {
        fieldState = GlassFieldState.normal;
        helperText = null;
      });

      _lastPublishedValidation = null;

      formatInitialValue();

      if (controller.text.isNotEmpty) {
        validate(controller.text);
      } else {
        _notifyValidationChanged();
      }
    }

    // -------------------------------------------------------------------------
    // CODE PAYS INITIAL
    // -------------------------------------------------------------------------

    if (oldWidget.initialCountryIsoCode != widget.initialCountryIsoCode) {
      if (widget.country == null) {
        _countryInitializationStarted = false;
        initializeCountry();
      }
    }

    // -------------------------------------------------------------------------
    // FORMAT
    // -------------------------------------------------------------------------

    final bool formatChanged =
        oldWidget.maxPhoneDigits != widget.maxPhoneDigits ||
        !_listEquals(oldWidget.phoneFormatGroups, widget.phoneFormatGroups) ||
        oldWidget.formatPhoneNumber != widget.formatPhoneNumber;

    if (formatChanged) {
      formatInitialValue();

      if (controller.text.isNotEmpty) {
        validate(controller.text);
      } else {
        _notifyValidationChanged();
      }
    }

    // -------------------------------------------------------------------------
    // VALIDATOR
    // -------------------------------------------------------------------------

    if (oldWidget.validator != widget.validator ||
        oldWidget.successText != widget.successText ||
        oldWidget.autovalidateMode != widget.autovalidateMode) {
      if (controller.text.isNotEmpty) {
        validate(controller.text);
      } else {
        _notifyValidationChanged();
      }
    }

    // -------------------------------------------------------------------------
    // CALLBACK DE VALIDATION
    // -------------------------------------------------------------------------

    if (oldWidget.onValidationChanged != widget.onValidationChanged) {
      _lastPublishedValidation = null;
      _notifyValidationChanged();
    }
  }

  // ===========================================================================
  // COMPARAISON LISTES
  // ===========================================================================

  bool _listEquals(List<int> a, List<int> b) {
    if (identical(a, b)) {
      return true;
    }

    if (a.length != b.length) {
      return false;
    }

    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) {
        return false;
      }
    }

    return true;
  }

  // ===========================================================================
  // FOCUS
  // ===========================================================================

  void handleFocusChanged() {
    if (!mounted) {
      return;
    }

    final bool focused = focusNode.hasFocus;

    if (hasFocus != focused) {
      setState(() {
        hasFocus = focused;
      });
    }

    // -------------------------------------------------------------------------
    // VALIDATION AU RETRAIT DU FOCUS
    // -------------------------------------------------------------------------

    if (!focused && widget.autovalidateMode == AutovalidateMode.onUnfocus) {
      validate(controller.text);
    }
  }

  // ===========================================================================
  // FORMATAGE INITIAL
  // ===========================================================================

  void formatInitialValue() {
    final String currentText = controller.text;

    if (currentText.isEmpty) {
      _lastObservedControllerText = currentText;
      return;
    }

    int cursorOffset = controller.selection.baseOffset;

    if (cursorOffset < 0) {
      cursorOffset = currentText.length;
    }

    cursorOffset = cursorOffset.clamp(0, currentText.length);

    final int digitsBeforeCursor = GlassTextFormatter.countDigitsBeforeCursor(
      currentText,
      cursorOffset,
    );

    final String formatted = GlassTextFormatter.formatPhone(
      currentText,
      groups: effectivePhoneFormatGroups,
      maxDigits: effectiveMaxPhoneDigits,
      enabled: widget.formatPhoneNumber,
    );

    if (currentText == formatted) {
      _lastObservedControllerText = currentText;
      return;
    }

    final int newCursorPosition = GlassTextFormatter.calculateCursorPosition(
      formatted: formatted,
      digitCountBeforeCursor: digitsBeforeCursor,
    );

    _updatingController = true;

    controller.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(
        offset: newCursorPosition.clamp(0, formatted.length),
      ),
      composing: TextRange.empty,
    );

    _lastObservedControllerText = formatted;

    _updatingController = false;
  }

  // ===========================================================================
  // NORMALISATION
  // ===========================================================================

  String normalizePhoneNumber(String value) {
    return GlassTextFormatter.clearPhoneString(
      value,
      maxDigits: effectiveMaxPhoneDigits,
    );
  }

  // ===========================================================================
  // CHANGEMENT TEXTE
  // ===========================================================================

  void handleChanged(String value) {
    _lastObservedControllerText = value;

    final String normalized = normalizePhoneNumber(value);

    // -------------------------------------------------------------------------
    // VALIDATION TÉLÉPHONE INTERNE
    // -------------------------------------------------------------------------
    //
    // IMPORTANT :
    //
    // La validité structurelle du téléphone provient du JSON du pays.
    //
    // Elle doit être évaluée immédiatement dès qu'un numéro contient
    // des chiffres, indépendamment de AutovalidateMode.
    //
    // AutovalidateMode contrôle le comportement de validation du Form Flutter.
    // Il ne désactive pas les règles natives du composant téléphone.
    //
    // Exemple BF :
    //
    //     5484
    //
    // peut permettre de détecter un opérateur selon le préfixe, mais reste
    // invalide si la longueur définie dans le JSON n'est pas respectée.
    //

    if (normalized.isNotEmpty) {
      validate(normalized);
    } else if (hasError) {
      // -----------------------------------------------------------------------
      // Si l'utilisateur efface complètement un numéro qui était invalide,
      // on repasse par la validation afin de laisser le validator métier
      // décider si le champ vide est obligatoire.
      // -----------------------------------------------------------------------

      validate(normalized);
    } else {
      // -----------------------------------------------------------------------
      // Pas de numéro et aucune erreur précédente :
      // ne pas afficher immédiatement une erreur "champ obligatoire".
      // -----------------------------------------------------------------------

      if (mounted) {
        setState(() {
          fieldState = GlassFieldState.normal;
          helperText = null;
        });

        _notifyValidationChanged();
      }
    }

    widget.onChanged?.call(normalized);
  }

  // ===========================================================================
  // SUBMIT
  // ===========================================================================

  void handleSubmitted(String value) {
    final String normalized = normalizePhoneNumber(value);

    validate(normalized);

    widget.onSubmitted?.call(normalized);
  }

  // ===========================================================================
  // VALIDATION — PRÉFIXE JSON
  // ===========================================================================

  /// Vérifie que le numéro commence par un préfixe valide du pays.
  ///
  /// Les [PhoneOperator.prefixes] sont prioritaires lorsqu'ils existent.
  /// Cela permet de valider directement les numéros définis dans
  /// `operatorsDetailed` du JSON.
  bool _hasValidPhonePrefix(String normalized) {
    final PhoneCountry? country = effectiveCountry;

    if (country == null || normalized.isEmpty) {
      return true;
    }

    // -------------------------------------------------------------------------
    // Les préfixes des opérateurs détaillés sont la source de vérité lorsque
    // le JSON en contient.
    // -------------------------------------------------------------------------

    final bool hasOperatorPrefixes = country.operatorsDetailed.any(
      (PhoneOperator operator) => operator.prefixes.isNotEmpty,
    );

    if (hasOperatorPrefixes) {
      return country.operatorForPrefix(normalized) != null;
    }

    // -------------------------------------------------------------------------
    // Sinon, utiliser les préfixes généraux du pays.
    // -------------------------------------------------------------------------

    return country.acceptsPrefix(normalized);
  }

  // ===========================================================================
  // VALIDATION PURE
  // ===========================================================================

  /// Retourne uniquement le message d'erreur du numéro.
  ///
  /// Cette méthode ne modifie jamais l'état du widget.
  ///
  /// Elle constitue la source unique de validation pour :
  ///
  /// - la validation visuelle Glass ;
  /// - le `TextFormField.validator` ;
  /// - le `FormState.validate()` ;
  /// - la propriété [isValid] ;
  /// - les notifications [widget.onValidationChanged].
  ///
  /// Ordre de validation :
  ///
  /// 1. numéro vide + validator externe ;
  /// 2. longueur définie par le JSON du pays ;
  /// 3. préfixe / opérateur défini par le JSON ;
  /// 4. validator métier externe ;
  /// 5. aucune erreur.
  ///
  /// IMPORTANT :
  ///
  /// Le composant ne considère pas automatiquement un numéro vide comme
  /// invalide. Le caractère obligatoire reste la responsabilité de
  /// [widget.validator].
  String? getValidationError(String? value) {
    final String normalized = normalizePhoneNumber(value ?? '');
    final PhoneCountry? country = effectiveCountry;

    // -------------------------------------------------------------------------
    // NUMÉRO VIDE
    // -------------------------------------------------------------------------
    //
    // Le composant ne considère pas automatiquement un champ vide comme
    // invalide.
    //
    // Si l'application souhaite rendre le champ obligatoire, elle peut fournir
    // un validator externe via [widget.validator].
    //

    if (normalized.isEmpty) {
      if (widget.required) {
        return 'Veuillez saisir votre numéro.';
      }

      final String? Function(String?)? validator = widget.validator;

      if (validator != null) {
        return validator(normalized);
      }

      return null;
    }

    // -------------------------------------------------------------------------
    // LONGUEUR
    // -------------------------------------------------------------------------
    //
    // Les règles du pays JSON sont prioritaires.
    //

    final bool validCountryLength = country != null
        ? country.acceptsLength(normalized.length)
        : normalized.length >= effectiveMaxPhoneDigits;

    if (!validCountryLength) {
      return 'Numéro de téléphone invalide';
    }

    // -------------------------------------------------------------------------
    // PRÉFIXE / OPÉRATEUR
    // -------------------------------------------------------------------------
    //
    // Lorsque le JSON fournit des préfixes opérateurs détaillés, ils sont
    // utilisés en priorité par [_hasValidPhonePrefix].
    //

    final bool validPrefix = _hasValidPhonePrefix(normalized);

    if (!validPrefix) {
      return 'Préfixe téléphonique invalide';
    }

    // -------------------------------------------------------------------------
    // VALIDATOR MÉTIER EXTERNE
    // -------------------------------------------------------------------------
    //
    // Le validator de l'application intervient après les règles structurelles
    // du composant.
    //

    final String? Function(String?)? validator = widget.validator;

    if (validator != null) {
      final String? error = validator(normalized);

      if (error != null && error.isNotEmpty) {
        return error;
      }
    }

    // -------------------------------------------------------------------------
    // AUCUNE ERREUR
    // -------------------------------------------------------------------------

    return null;
  }


  // ===========================================================================
// VALIDATION VISUELLE
// ===========================================================================

/// Valide le numéro et synchronise l'état visuel Glass.
///
/// Retourne `true` lorsque le numéro est valide.
///
/// La logique métier reste centralisée dans [getValidationError].
bool validate(String? value) {
  final String phoneValue = value ?? controller.text;
  final String normalized = normalizePhoneNumber(phoneValue);
  final String? error = getValidationError(phoneValue);

  if (!mounted) {
    return error == null || error.isEmpty;
  }

  // -------------------------------------------------------------------------
  // ERREUR
  // -------------------------------------------------------------------------

  if (error != null && error.isNotEmpty) {
    setState(() {
      fieldState = GlassFieldState.error;
      helperText = error;
    });

    _notifyValidationChanged();

    return false;
  }

  // -------------------------------------------------------------------------
  // VALEUR VIDE AUTORISÉE
  // -------------------------------------------------------------------------

  if (normalized.isEmpty) {
    setState(() {
      fieldState = GlassFieldState.normal;
      helperText = null;
    });

    _notifyValidationChanged();

    return true;
  }

  // -------------------------------------------------------------------------
  // SUCCÈS
  // -------------------------------------------------------------------------

  setState(() {
    fieldState = GlassFieldState.success;
    helperText = widget.successText ?? 'Numéro valide';
  });

  _notifyValidationChanged();

  return true;
}

// ===========================================================================
// RESET VALIDATION
// ===========================================================================

/// Réinitialise uniquement l'état visuel de validation.
///
/// La valeur saisie est conservée.
///
/// Cette méthode :
///
/// - supprime l'erreur ;
/// - supprime le succès ;
/// - supprime le message de validation ;
/// - remet le champ à l'état normal ;
/// - conserve le numéro saisi ;
/// - conserve le pays sélectionné ;
/// - ne déclenche aucune validation.
void resetValidation() {
  if (!mounted) {
    return;
  }

  setState(() {
    fieldState = GlassFieldState.normal;
    helperText = null;
  });

  // Autorise une nouvelle notification lors de la prochaine validation.
  _lastPublishedValidation = null;
}

  // ===========================================================================
  // SÉLECTION DU PAYS
  // ===========================================================================

  void selectCountry(PhoneCountry country) {
    if (!mounted) {
      return;
    }

    setState(() {
      if (widget.country == null) {
        internalCountry = country;
      }

      fieldState = GlassFieldState.normal;
      helperText = null;
    });

    // Le numéro est remis à zéro car ses règles de formatage et de longueur
    // peuvent changer avec le nouveau pays.
    controller.clear();

    widget.onCountryChanged?.call(country);
  }

  // ===========================================================================
  // SUFFIX
  // ===========================================================================

  void handleSuffixTap() {
    if (!widget.enabled || widget.readOnly || widget.onSuffixTap == null) {
      return;
    }

    widget.onSuffixTap!();
  }

  // ===========================================================================
  // FORMATTERS
  // ===========================================================================

  /// Formatters réellement utilisés par le TextFormField.
  ///
  /// Les règles du téléphone proviennent du pays JSON.
  ///
  /// Les formatters personnalisés fournis par l'appelant sont conservés.
  List<TextInputFormatter> get inputFormatters {
    final List<TextInputFormatter> formatters = <TextInputFormatter>[
      ...?widget.inputFormatters,
    ];

    if (widget.formatPhoneNumber) {
      formatters.add(
        GlassTextFormatter.phoneFormatter(
          groups: effectivePhoneFormatGroups,
          maxDigits: effectiveMaxPhoneDigits,
        ),
      );

      return formatters;
    }

    formatters.add(FilteringTextInputFormatter.digitsOnly);

    formatters.add(LengthLimitingTextInputFormatter(effectiveMaxPhoneDigits));

    return formatters;
  }

  // ===========================================================================
  // DISPOSE
  // ===========================================================================

  @override
  void dispose() {
    // Le controller externe appartient à l'appelant.
    // Le controller interne appartient au composant.
    _detachControllerListener();

    // Le FocusNode externe appartient à l'appelant.
    focusNode.removeListener(handleFocusChanged);

    // Ces instances appartiennent au composant.
    internalController.dispose();
    internalFocusNode.dispose();

    super.dispose();
  }
}