import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/glass.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_profiles_notifier.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_settings.dart';
import 'package:universal_glass_example/settings/widgets/appearance/glass_style_adapter.dart';

/// ============================================================================
/// AFIR PHONE INPUT
/// ============================================================================
///
/// Couche d'intégration AfirServices pour [UniversalGlassPhoneInput].
///
/// Responsabilités :
///
/// - récupérer le profil d'apparence actif ;
/// - convertir [AppearanceInputSettings] en [GlassInputStyle] ;
/// - transmettre les paramètres au composant Universal Glass ;
/// - gérer les contrôleurs et FocusNode internes si nécessaire ;
/// - exposer les opérations de validation au niveau du wrapper Afir ;
/// - intégrer [GlassLayoutScope] lorsque le champ est utilisé hors layout ;
/// - participer à la validation centralisée via [GlassValidatable].
///
/// Ne contient pas :
///
/// - la logique pays ;
/// - la sélection du pays ;
/// - le formatage du numéro ;
/// - la détection automatique du pays ;
/// - la détection opérateur ;
/// - la validation métier du téléphone ;
/// - le rendu interne.
///
/// Ces responsabilités restent dans [UniversalGlassPhoneInput].
class AfirPhoneInput extends ConsumerStatefulWidget {
  // ==========================================================================
  // CONTROLLER
  // ==========================================================================

  final TextEditingController? controller;

  // ==========================================================================
  // FOCUS
  // ==========================================================================

  final FocusNode? focusNode;

  // ==========================================================================
  // COUNTRY
  // ==========================================================================

  final PhoneCountry? country;
  final List<PhoneCountry>? countries;
  final String initialCountryIsoCode;
  final bool countryPickerEnabled;
  final void Function(PhoneCountry country)? onCountryChanged;
  final void Function(PhoneCountry country)? onCountryTap;
  final String countryPickerTitle;
  final String countryPickerSubtitle;

  // ==========================================================================
  // LABEL / HINT
  // ==========================================================================

  final String label;
  final String? hintText;

  // ==========================================================================
  // PHONE FORMAT
  // ==========================================================================

  final int maxPhoneDigits;
  final List<int> phoneFormatGroups;
  final bool formatPhoneNumber;

  // ==========================================================================
  // SUFFIX
  // ==========================================================================

  final IconData? suffixIcon;
  final VoidCallback? onSuffixTap;

  // ==========================================================================
  // PREFIX
  // ==========================================================================

  final IconData? prefixIcon;

  // ==========================================================================
  // BEHAVIOR
  // ==========================================================================

  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final bool obscureText;

  // ==========================================================================
  // VALIDATION
  // ==========================================================================

  /// Indique si le numéro est obligatoire.
  ///
  /// Lorsque `true`, un champ vide produit l'erreur :
  /// `Veuillez saisir votre numéro.`
  ///
  /// La validation reste gérée par [UniversalGlassPhoneInput].
  final bool required;

  /// Clé optionnelle permettant d'accéder directement à l'état interne de
  /// [UniversalGlassPhoneInput].
  ///
  /// Cette API est conservée pour compatibilité avec les utilisations
  /// existantes qui souhaitent accéder directement au composant Universal
  /// Glass.
  final GlobalKey<UniversalGlassPhoneInputState>? validationKey;

  /// Validator métier optionnel fourni par l'application.
  ///
  /// Il intervient après les validations structurelles du composant
  /// Universal Glass.
  final String? Function(String?)? validator;

  /// Mode d'autovalidation conservé dans l'API publique.
  final AutovalidateMode autovalidateMode;

  /// Texte affiché lorsque le numéro est valide.
  final String? successText;

  // ==========================================================================
  // CALLBACKS
  // ==========================================================================

  final void Function(String)? onChanged;
  final VoidCallback? onTap;
  final void Function(String)? onSubmitted;
  final ValueChanged<bool>? onValidationChanged;
  final TextInputAction textInputAction;

  // ==========================================================================
  // DIMENSIONS / STYLE
  // ==========================================================================

  final double? width;
  final double? iconSize;
  final double? iconInnerRatio;
  final GlassTextCase textCase;
  final List<TextInputFormatter>? inputFormatters;

  // ==========================================================================
  // OPTIONAL INFORMATION DISPLAY
  // ==========================================================================

  final bool showOperatorBadge;
  final bool showNormalizedPhone;
  final bool showSubmittedPhone;

  const AfirPhoneInput({
    super.key,
    this.controller,
    this.focusNode,

    // Country
    this.country,
    this.countries,
    this.initialCountryIsoCode = 'BF',
    this.countryPickerEnabled = true,
    this.onCountryChanged,
    this.onCountryTap,
    this.countryPickerTitle = 'Changer de pays',
    this.countryPickerSubtitle = 'Sélectionnez votre indicatif',

    // Label / hint
    this.label = 'Numéro de téléphone',
    this.hintText,

    // Phone format
    this.maxPhoneDigits = 8,
    this.phoneFormatGroups = const <int>[2, 2, 2, 2],
    this.formatPhoneNumber = true,

    // Suffix
    this.suffixIcon,
    this.onSuffixTap,

    // Prefix
    this.prefixIcon,

    // Behavior
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.obscureText = false,

    // Validation
    this.required = false,
    this.validationKey,
    this.validator,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.successText,

    // Callbacks
    this.onChanged,
    this.onTap,
    this.onSubmitted,
    this.onValidationChanged,
    this.textInputAction = TextInputAction.next,

    // Dimensions / style
    this.width,
    this.iconSize,
    this.iconInnerRatio,
    this.textCase = GlassTextCase.normal,
    this.inputFormatters,

    // Optional information
    this.showOperatorBadge = false,
    this.showNormalizedPhone = false,
    this.showSubmittedPhone = false,
  });

  @override
  ConsumerState<AfirPhoneInput> createState() => AfirPhoneInputState();
}

/// ============================================================================
/// AFIR PHONE INPUT STATE
/// ============================================================================
///
/// État public du wrapper [AfirPhoneInput].
///
/// Cette couche permet à l'application AfirServices d'interagir avec
/// [AfirPhoneInput] sans dépendre directement de l'état interne de
/// [UniversalGlassPhoneInput].
///
/// Le State implémente également [GlassValidatable] afin de pouvoir être
/// enregistré automatiquement dans [GlassValidationRegistry].
///
/// La validation et la réinitialisation de validation sont déléguées au
/// véritable State de [UniversalGlassPhoneInput].
class AfirPhoneInputState extends ConsumerState<AfirPhoneInput>
    implements GlassValidatable {
  // ==========================================================================
  // INTERNAL CONTROLLER / FOCUS
  // ==========================================================================

  TextEditingController? _internalController;
  FocusNode? _internalFocusNode;

  // ==========================================================================
  // VALIDATION KEY
  // ==========================================================================

  /// Clé permettant d'accéder au véritable State du composant
  /// [UniversalGlassPhoneInput].
  ///
  /// Cette clé sert à déléguer la validation et l'accès aux informations
  /// du téléphone au composant Universal Glass.
  ///
  /// Elle ne sert pas à enregistrer le champ dans
  /// [GlassValidationRegistry].
  late final GlobalKey<UniversalGlassPhoneInputState> _universalPhoneKey =
      widget.validationKey ?? GlobalKey<UniversalGlassPhoneInputState>();

  // ==========================================================================
  // VALIDATION REGISTRY
  // ==========================================================================

  /// Registre de validation parent actuellement utilisé.
  ///
  /// Lorsque [GlassValidationScope] est disponible, le State s'enregistre
  /// automatiquement dans le registre associé.
  ///
  /// Sans scope, le composant reste utilisable de manière autonome.
  GlassValidationRegistry? _validationRegistry;

  // ==========================================================================
  // CONTROLLER EFFECTIF
  // ==========================================================================

  /// Contrôleur réellement utilisé par le composant.
  TextEditingController get _effectiveController {
    if (widget.controller != null) {
      return widget.controller!;
    }

    return _internalController ??= TextEditingController();
  }

  // ==========================================================================
  // FOCUS EFFECTIF
  // ==========================================================================

  /// FocusNode réellement utilisé par le composant.
  FocusNode get _effectiveFocusNode {
    if (widget.focusNode != null) {
      return widget.focusNode!;
    }

    return _internalFocusNode ??= FocusNode();
  }

  // ==========================================================================
  // VALIDATION
  // ==========================================================================

  /// Valide le numéro actuellement présent dans le contrôleur effectif.
  ///
  /// Lorsque [value] est fourni, cette valeur est validée à la place du
  /// contenu du contrôleur.
  ///
  /// Cette signature optionnelle permet de conserver les deux usages :
  ///
  /// ```dart
  /// phoneState.validate();
  /// ```
  ///
  /// et :
  ///
  /// ```dart
  /// phoneState.validate(phoneController.text);
  /// ```
  ///
  /// Le premier usage est celui utilisé par [GlassValidationRegistry].
  /// Le second conserve la compatibilité avec l'ancienne API.
  @override
  bool validate([String? value]) {
    return _validateValue(value ?? _effectiveController.text);
  }

  /// Effectue la validation réelle auprès de
  /// [UniversalGlassPhoneInputState].
  bool _validateValue(String value) {
    final UniversalGlassPhoneInputState? phoneState =
        _universalPhoneKey.currentState;

    if (phoneState == null) {
      return false;
    }

    return phoneState.validate(value);
  }

  /// Réinitialise uniquement l'état de validation du téléphone.
  ///
  /// La valeur saisie dans le contrôleur est conservée.
  ///
  /// Aucune validation n'est déclenchée et aucun numéro n'est effacé.
  ///
  /// La réinitialisation est déléguée à [UniversalGlassPhoneInputState].
  @override
  void resetValidation() {
    _universalPhoneKey.currentState?.resetValidation();
  }

  /// Retourne le numéro normalisé actuellement connu par le composant
  /// Universal Glass.
  String? get normalizedPhone {
    return _universalPhoneKey.currentState?.normalizedPhone;
  }

  /// Retourne l'erreur de validation actuelle.
  String? get validationError {
    return _universalPhoneKey.currentState?.validationError;
  }

  /// Retourne l'état interne du composant Universal Glass.
  ///
  /// Utile lorsque l'application doit accéder à une information spécifique
  /// déjà exposée par [UniversalGlassPhoneInputState].
  UniversalGlassPhoneInputState? get universalPhoneState {
    return _universalPhoneKey.currentState;
  }

  // ==========================================================================
  // DEPENDENCIES
  // ==========================================================================

  /// Synchronise le téléphone avec le [GlassValidationScope] parent.
  ///
  /// Si le scope change pendant la durée de vie du State, le composant est
  /// retiré de l'ancien registre puis enregistré dans le nouveau.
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
    _validationRegistry?.register(this);
  }

  // ==========================================================================
  // DISPOSE
  // ==========================================================================

  @override
  void dispose() {
    // Le State doit être retiré du registre avant sa destruction afin
    // d'éviter qu'un formulaire conserve une référence vers un State détruit.

    _validationRegistry?.unregister(this);
    _validationRegistry = null;

    _internalController?.dispose();
    _internalFocusNode?.dispose();

    super.dispose();
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    // =========================================================================
    // APPARENCE ACTIVE
    // =========================================================================

    final AppThemeMode mode = ref.watch(
      glassThemeProvider.select((state) => state.themeMode),
    );

    final AppearanceSettings settings = ref.watch(
      appearanceProfileProvider(mode),
    );

    // =========================================================================
    // STYLE INPUT
    // =========================================================================

    final AppearanceInputSettings inputSettings = settings.input;
    final GlassInputStyle inputStyle = inputSettings.toGlassStyle();

    // =========================================================================
    // UNIVERSAL GLASS PHONE INPUT
    // =========================================================================
    //
    // AfirPhoneInput ne calcule volontairement aucun paramètre métier du
    // téléphone.
    //
    // UniversalGlassPhoneInput reste la source de vérité pour :
    //
    // - le pays effectif ;
    // - la détection automatique du pays ;
    // - les données JSON ;
    // - le nombre de chiffres ;
    // - les groupes de formatage ;
    // - le placeholder/hint issu du JSON ;
    // - les indicatifs ;
    // - les opérateurs ;
    // - la normalisation ;
    // - la validation ;
    // - le rendu.

    final Widget phoneInput = UniversalGlassPhoneInput(
      key: _universalPhoneKey,
      controller: _effectiveController,
      focusNode: _effectiveFocusNode,

      // Country
      country: widget.country,
      countries: widget.countries,
      initialCountryIsoCode: widget.initialCountryIsoCode,
      countryPickerEnabled: widget.countryPickerEnabled,
      onCountryChanged: widget.onCountryChanged,
      onCountryTap: widget.onCountryTap,
      countryPickerTitle: widget.countryPickerTitle,
      countryPickerSubtitle: widget.countryPickerSubtitle,

      // Label / hint
      //
      // Si null, UniversalGlassPhoneInput utilise son effectiveHintText,
      // donc le placeholder provenant du JSON du pays sélectionné.
      label: widget.label,
      hintText: widget.hintText,

      // Phone format
      //
      // Ces valeurs restent des valeurs de secours.
      // UniversalGlassPhoneInput donne priorité aux données JSON du pays.
      maxPhoneDigits: widget.maxPhoneDigits,
      phoneFormatGroups: widget.phoneFormatGroups,
      formatPhoneNumber: widget.formatPhoneNumber,

      // Suffix
      suffixIcon: widget.suffixIcon,
      onSuffixTap: widget.onSuffixTap,

      // Prefix
      prefixIcon: widget.prefixIcon,

      // Behavior
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      obscureText: widget.obscureText,

      // Validation
      required: widget.required,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      successText: widget.successText,

      // Callbacks
      onChanged: widget.onChanged,
      onTap: widget.onTap,
      onSubmitted: widget.onSubmitted,
      onValidationChanged: widget.onValidationChanged,
      textInputAction: widget.textInputAction,

      // Style
      style: inputStyle,
      width: widget.width,
      iconSize: widget.iconSize,
      iconInnerRatio: widget.iconInnerRatio,
      textCase: widget.textCase,

      // Les formatters personnalisés restent optionnels.
      //
      // Le formatage téléphone principal est construit par
      // UniversalGlassPhoneInputState à partir du JSON.
      inputFormatters: widget.inputFormatters,

      // Optional information
      showOperatorBadge: widget.showOperatorBadge,
      showNormalizedPhone: widget.showNormalizedPhone,
      showSubmittedPhone: widget.showSubmittedPhone,
    );

    // =========================================================================
    // LAYOUT SCOPE
    // =========================================================================
    //
    // Si un GlassLayoutScope existe déjà, le composant l'utilise directement.
    // Sinon, un scope local est créé afin que le champ reste autonome.

    final GlassLayoutContext? layout = GlassLayoutScope.maybeOf(context);

    if (layout != null) {
      return phoneInput;
    }

    return GlassLayoutScope(child: phoneInput);
  }
}