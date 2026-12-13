import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/glass.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_profiles_notifier.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_settings.dart';
import 'package:universal_glass_example/settings/widgets/appearance/glass_style_adapter.dart';

import 'afir_text_field.dart';

/// ============================================================================
/// AFIR TEXT FIELD STATE
/// ============================================================================
///
/// État interne de [AfirTextField].
///
/// Responsabilités :
///
/// - gérer les contrôleurs internes lorsque le parent n'en fournit pas ;
/// - gérer le [FocusNode] interne lorsque le parent n'en fournit pas ;
/// - récupérer le profil d'apparence actif ;
/// - convertir les réglages d'apparence vers [GlassInputStyle] ;
/// - réutiliser un [GlassLayoutScope] parent lorsqu'il existe ;
/// - créer un scope local lorsque le champ est utilisé de manière autonome ;
/// - rendre [UniversalGlassTextFieldOutlined] ;
/// - déléguer la validation au champ Universal Glass interne ;
/// - s'enregistrer automatiquement dans [GlassValidationRegistry] ;
/// - exposer la validation via [GlassValidatable].
///
/// Les contrôleurs et FocusNode fournis par le parent restent sous la
/// responsabilité du parent et ne sont jamais détruits par ce State.
class AfirTextFieldState extends ConsumerState<AfirTextField>
    implements GlassValidatable {
  // ==========================================================================
  // CONTROLLERS
  // ==========================================================================

  late final TextEditingController _internalController;
  late final FocusNode _internalFocusNode;

  // ==========================================================================
  // INTERNAL FIELD KEY
  // ==========================================================================

  /// Référence vers le State du champ Universal Glass interne.
  ///
  /// Cette clé reste nécessaire car [AfirTextFieldState] délègue sa validation
  /// au composant [UniversalGlassTextFieldOutlined].
  ///
  /// Elle n'est donc pas utilisée pour enregistrer le champ dans le registre
  /// de validation du formulaire.
  late final GlobalKey<UniversalGlassTextFieldOutlinedState> _fieldKey;

  // ==========================================================================
  // VALIDATION REGISTRY
  // ==========================================================================

  /// Registre de validation actuellement fourni par le formulaire parent.
  ///
  /// Lorsque [GlassValidationScope] est présent dans l'arbre, ce champ
  /// s'enregistre automatiquement dans le registre associé.
  ///
  /// Lorsqu'aucun scope n'est disponible, [AfirTextField] reste parfaitement
  /// utilisable comme champ autonome.
  GlassValidationRegistry? _validationRegistry;

  // ==========================================================================
  // OWNERSHIP
  // ==========================================================================

  /// Indique si le contrôleur appartient à [AfirTextField].
  bool get _ownsController => widget.controller == null;

  /// Indique si le FocusNode appartient à [AfirTextField].
  bool get _ownsFocusNode => widget.focusNode == null;

  // ==========================================================================
  // EFFECTIVE CONTROLLERS
  // ==========================================================================

  /// Contrôleur réellement utilisé par le champ.
  TextEditingController get _controller =>
      widget.controller ?? _internalController;

  /// FocusNode réellement utilisé par le champ.
  FocusNode get _focusNode => widget.focusNode ?? _internalFocusNode;

  // ==========================================================================
  // INITIALIZATION
  // ==========================================================================

  @override
  void initState() {
    super.initState();

    _internalController = TextEditingController();
    _internalFocusNode = FocusNode();

    _fieldKey = GlobalKey<UniversalGlassTextFieldOutlinedState>();
  }

  // ==========================================================================
  // DEPENDENCIES
  // ==========================================================================

  /// Détecte le [GlassValidationScope] parent et enregistre automatiquement
  /// ce champ dans son [GlassValidationRegistry].
  ///
  /// Cette méthode gère également le déplacement éventuel du champ vers un
  /// autre scope de validation pendant sa durée de vie.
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
  // VALIDATION
  // ==========================================================================

  /// Valide explicitement le champ.
  ///
  /// La validation est déléguée au State du champ
  /// [UniversalGlassTextFieldOutlined].
  ///
  /// Retourne `true` lorsque le champ est valide et `false` lorsque :
  ///
  /// - le champ contient une erreur ;
  /// - le State interne n'est pas encore disponible.
  ///
  /// Cette méthode constitue l'implémentation de [GlassValidatable.validate].
  @override
  bool validate() {
    return _fieldKey.currentState?.validate() ?? false;
  }

  /// Réinitialise l'état de validation du champ.
  ///
  /// Cette méthode ne déclenche aucune validation.
  ///
  /// Elle délègue uniquement la suppression de l'état d'erreur au champ
  /// Universal Glass interne.
  ///
  /// La valeur du champ n'est pas modifiée.
  @override
  void resetValidation() {
    _fieldKey.currentState?.resetValidation();
  }

  /// Indique si le champ est actuellement considéré comme valide.
  ///
  /// Cette propriété lit directement l'état du champ Universal Glass interne.
  ///
  /// Contrairement à [validate], elle ne déclenche pas une nouvelle validation.
  bool get isValid {
    return _fieldKey.currentState?.isValid ?? false;
  }
  // ==========================================================================
  // DISPOSE
  // ==========================================================================

  @override
  void dispose() {
    // ------------------------------------------------------------------------
    // VALIDATION REGISTRY
    // ------------------------------------------------------------------------
    //
    // Le champ doit être retiré du registre avant la destruction du State afin
    // qu'aucune référence vers un composant détruit ne soit conservée.
    //

    _validationRegistry?.unregister(this);
    _validationRegistry = null;

    // ------------------------------------------------------------------------
    // CONTROLLER
    // ------------------------------------------------------------------------

    if (_ownsController) {
      _internalController.dispose();
    }

    // ------------------------------------------------------------------------
    // FOCUS NODE
    // ------------------------------------------------------------------------

    if (_ownsFocusNode) {
      _internalFocusNode.dispose();
    }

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
    //
    // Universal Glass reste la source de vérité du mode actif.
    //
    // AfirTextField ne maintient aucun état parallèle pour le mode.
    //

    final GlassThemeState glassTheme = ref.watch(glassThemeProvider);
    final AppThemeMode mode = glassTheme.themeMode;

    // ------------------------------------------------------------------------
    // 2. PROFIL D'APPARENCE
    // ------------------------------------------------------------------------
    //
    // Le profil correspondant au mode actif est observé réactivement.
    //

    final AppearanceSettings settings = ref.watch(
      appearanceProfileProvider(mode),
    );

    // ------------------------------------------------------------------------
    // 3. RÉGLAGES INPUT
    // ------------------------------------------------------------------------
    //
    // AppearanceInputSettings constitue la source de configuration
    // spécifique aux champs.
    //

    final AppearanceInputSettings input = settings.input;

    // ------------------------------------------------------------------------
    // 4. CONVERSION VERS UNIVERSAL GLASS
    // ------------------------------------------------------------------------
    //
    // La conversion est centralisée dans AppearanceInputToGlassStyle.
    //
    // AfirTextField ne reconstruit donc pas manuellement GlassInputStyle.
    //

    final GlassInputStyle style = input.toGlassStyle();

    // ------------------------------------------------------------------------
    // 5. LAYOUT SCOPE
    // ------------------------------------------------------------------------
    //
    // Si un GlassLayoutScope est déjà fourni par un parent, notamment
    // GlassScaffold, il est simplement réutilisé.
    //
    // Sinon, un scope local sera créé plus bas afin que le composant reste
    // autonome.
    //

    final GlassLayoutContext? existingLayout = GlassLayoutScope.maybeOf(
      context,
    );

    // ------------------------------------------------------------------------
    // 6. UNIVERSAL GLASS TEXT FIELD
    // ------------------------------------------------------------------------
    //
    // Toute la responsabilité du rendu graphique réel reste dans
    // UniversalGlassTextFieldOutlined.
    //
    // _fieldKey permet à AfirTextFieldState de déléguer validate() et isValid
    // au State du champ Universal Glass interne.
    //

    final Widget field = UniversalGlassTextFieldOutlined(
      key: _fieldKey,
      controller: _controller,
      focusNode: _focusNode,
      style: style,
      label: widget.label,
      hintText: widget.hintText,
      prefixIcon: widget.prefixIcon,
      suffixIcon: widget.suffixIcon,
      onSuffixTap: widget.onSuffixTap,
      obscureText: widget.obscureText,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      readOnly: widget.readOnly,
      iconSize: widget.iconSize,
      iconInnerRatio: widget.iconInnerRatio,
      textCase: widget.textCase,
      inputFormatters: widget.inputFormatters,
      width: widget.width,
    );

    // ------------------------------------------------------------------------
    // 7. SCOPE EXISTANT
    // ------------------------------------------------------------------------
    //
    // Un parent fournit déjà le contexte de layout :
    // aucune enveloppe supplémentaire n'est nécessaire.
    //

    if (existingLayout != null) {
      return field;
    }

    // ------------------------------------------------------------------------
    // 8. SCOPE LOCAL
    // ------------------------------------------------------------------------
    //
    // Utilisation autonome hors d'un GlassScaffold ou d'un autre parent
    // fournissant déjà un GlassLayoutScope.
    //

    return GlassLayoutScope(child: field);
  }
}