import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/components/inputs/phone/universal_glass_phone_input_state.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/utils/glass_input_style.dart';
import 'package:universal_glass/phone/phone_country.dart';

class UniversalGlassPhoneInput extends ConsumerStatefulWidget {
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
  // PHONE FORMAT - RESTE ICI C'EST MÉTIER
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
  // BEHAVIOR - RESTE ICI
  // ==========================================================================

  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final bool obscureText;

  // ==========================================================================
  // VALIDATION - RESTE ICI
  // ==========================================================================

  /// Indique si le numéro est obligatoire.
  ///
  /// Lorsque [true], un numéro vide produit :
  ///
  /// `Veuillez saisir votre numéro.`
  ///
  /// La validation est gérée directement par [UniversalGlassPhoneInputState]
  /// et non par le validator natif du [TextFormField] interne.
  final bool required;

  /// Validator métier optionnel fourni par l'application.
  ///
  /// Il intervient après les validations structurelles du composant.
  final String? Function(String?)? validator;

  /// Mode d'autovalidation conservé dans l'API publique.
  ///
  /// La validation visuelle reste gérée par Universal Glass.
  final AutovalidateMode autovalidateMode;

  /// Notifie le parent lorsque la validité du numéro change.
  final ValueChanged<bool>? onValidationChanged;

  /// Texte affiché lorsque le numéro est valide.
  final String? successText;

  // ==========================================================================
  // CALLBACKS
  // ==========================================================================

  final void Function(String)? onChanged;
  final VoidCallback? onTap;
  final void Function(String)? onSubmitted;
  final TextInputAction textInputAction;

  // ==========================================================================
  // DIMENSIONS / STYLE - VISUEL UNIQUEMENT
  // ==========================================================================

  final GlassInputStyle style;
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

  const UniversalGlassPhoneInput({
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
    this.validator,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.onValidationChanged,
    this.successText,

    // Callbacks
    this.onChanged,
    this.onTap,
    this.onSubmitted,
    this.textInputAction = TextInputAction.next,

    // Style
    required this.style,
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
  ConsumerState<UniversalGlassPhoneInput> createState() =>
      UniversalGlassPhoneInputState();
}
