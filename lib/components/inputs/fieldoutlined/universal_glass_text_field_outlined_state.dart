import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/components/inputs/fieldoutlined/outlined_field_controller.dart';
import 'package:universal_glass/components/inputs/universal_glass_text_field_outlined.dart';

import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/utils/glass_input_style.dart';
import 'package:universal_glass/theme/glass_effects.dart';
import 'package:universal_glass/utils/glass_field_notch_wrapper.dart';
import 'package:universal_glass/utils/glass_input_decoration.dart';
import 'package:universal_glass/utils/glass_input_state_style.dart';
import 'package:universal_glass/utils/glass_input_utils.dart';
import 'package:universal_glass/utils/glass_layout_calibrator.dart';
import 'package:universal_glass/utils/glass_text_formatter.dart';

/// ============================================================================
/// UNIVERSAL GLASS TEXT FIELD OUTLINED STATE
/// ============================================================================
///
/// État public du champ [UniversalGlassTextFieldOutlined].
///
/// Cette classe contient le cycle de vie, le rendu et les opérations
/// de contrôle du champ.
///
/// La logique détaillée de validation reste encapsulée dans
/// [OutlinedFieldController].
class UniversalGlassTextFieldOutlinedState
    extends ConsumerState<UniversalGlassTextFieldOutlined> {
  late OutlinedFieldController _ctrl;

  bool _isHovered = false;

  // ==========================================================================
  // CONTROLLER
  // ==========================================================================

  OutlinedFieldController _createController() {
    return OutlinedFieldController(
      controller: widget.controller,
      focusNode: widget.focusNode,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      onUpdate: () {
        if (mounted) {
          setState(() {});
        }
      },
      obscureText: widget.obscureText,
    );
  }

  // ==========================================================================
  // INITIALISATION
  // ==========================================================================

  @override
  void initState() {
    super.initState();

    _ctrl = _createController();
    widget.focusNode.addListener(_onFocusChanged);
  }

  // ==========================================================================
  // MISE A JOUR
  // ==========================================================================

  @override
  void didUpdateWidget(covariant UniversalGlassTextFieldOutlined oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller ||
        oldWidget.focusNode != widget.focusNode) {
      _ctrl.dispose();

      oldWidget.focusNode.removeListener(_onFocusChanged);
      widget.focusNode.addListener(_onFocusChanged);

      _ctrl = _createController();
      return;
    }

    if (oldWidget.validator != widget.validator ||
        oldWidget.autovalidateMode != widget.autovalidateMode ||
        oldWidget.obscureText != widget.obscureText) {
      _ctrl.updateConfiguration(
        validator: widget.validator,
        autovalidateMode: widget.autovalidateMode,
        obscureText: widget.obscureText,
      );
    }
  }

  // ==========================================================================
  // DISPOSE
  // ==========================================================================

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocusChanged);
    _ctrl.dispose();

    super.dispose();
  }

  // ==========================================================================
  // FOCUS
  // ==========================================================================

  void _onFocusChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  // ==========================================================================
  // VALIDATION PUBLIQUE
  // ==========================================================================

  /// Valide explicitement la valeur actuelle du champ.
  ///
  /// Retourne `true` lorsque la valeur est valide et `false` lorsqu'une
  /// erreur de validation est détectée.
  ///
  /// L'erreur éventuelle est affichée sous la surface Glass par
  /// [GlassFieldNotchWrapper].
  ///
  /// Cette méthode ne modifie pas la hauteur interne du [TextFormField].
  bool validate() {
    return _ctrl.validate(widget.controller.text);
  }

  /// Réinitialise uniquement l'état de validation du champ.
  ///
  /// Cette méthode :
  ///
  /// - supprime l'erreur actuellement affichée ;
  /// - ne modifie pas la valeur du champ ;
  /// - ne déclenche pas le validator ;
  /// - remet le contrôleur de validation dans son état neutre.
  ///
  /// Elle est appelée par [GlassValidationRegistry.resetValidation].
  void resetValidation() {
    _ctrl.resetValidation();
  }

  /// Indique si la valeur actuelle du champ est valide.
  ///
  /// Cette propriété lit l'état courant du contrôleur de validation sans
  /// déclencher une nouvelle validation.
  bool get isValid {
    return _ctrl.isValid;
  }

  // ==========================================================================
  // SUFFIX
  // ==========================================================================

  void _handleSuffixTap() {
    if (!widget.style.enabled) {
      return;
    }

    if (widget.obscureText) {
      _ctrl.toggleObscure();
      return;
    }

    widget.onSuffixTap?.call();
  }

  IconData? get _effectiveSuffixIcon {
    if (widget.obscureText) {
      return _ctrl.isObscured
          ? Icons.visibility_outlined
          : Icons.visibility_off_outlined;
    }

    return widget.suffixIcon;
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final GlassLayoutContext glass = GlassLayoutScope.of(context);
    final GlassInputStyle s = widget.style;

    final GlassInputDecoration decoration = glass.inputDecoration(
      hasError: _ctrl.shouldShowError,
      isFocused: _ctrl.isFocused,
    );

    final bool hasText = widget.controller.text.isNotEmpty;
    final bool isFloating = _ctrl.isFocused || hasText;

    final double baseFontSize = s.fontSize <= 0.0 ? 1.0 : s.fontSize;

    final double textScaleFactor =
        MediaQuery.textScalerOf(context).scale(baseFontSize) / baseFontSize;

    final double effectiveTextScale = textScaleFactor
        .clamp(0.5, 3.0)
        .toDouble();

    // ==========================================================================
    // STYLE VISUEL SELON L'ETAT
    // ==========================================================================

    final GlassInputStateStyle inputStyle = GlassInputStateStyle.resolve(
      decoration: decoration,
      hasError: _ctrl.shouldShowError,
      hasSuccess: _ctrl.shouldShowSuccess,
      isFocused: _ctrl.isFocused,
      isHovered: _isHovered,
      enabled: s.enabled,
    );

    // ==========================================================================
    // CALIBRATION
    // ==========================================================================

    final GlassLayoutCalibrator geo = GlassLayoutCalibrator(
      fieldHeight: s.fieldHeight,
      fontSize: s.fontSize,
      hasPrefixIcon: widget.prefixIcon != null,
      textScaleFactor: effectiveTextScale,
      textOffsetY: s.textOffsetY,
      hintOffsetY: s.hintOffsetY,
      textOffsetX: s.textOffsetX,
    );

    final BorderRadius borderRadius = BorderRadius.circular(s.borderRadius);

    // ==========================================================================
    // EFFETS GLASS
    // ==========================================================================

    final GlassEffects baseEffects = GlassEffects.fromTheme(glass.palette);

    final GlassEffects effectiveEffects = baseEffects.copyWith(
      bgBlur: s.enableBlur ? s.blur : 0,
      blur: s.enableBlur ? s.blur : 0,
      bgNoise: 0,
      noise: 0,
      surfaceOpacity: inputStyle.backgroundOpacity,
      enableBorder: s.enableBorder,
      borderRadius: s.borderRadius,
      borderOpacity: s.borderOpacity,
      borderWidth: s.borderWidth,
      enableShadow: s.enableShadow && inputStyle.isActive,
      shadowOpacity: s.shadowOpacity,
      shadowBlur: s.shadowBlur,
      shadowOffsetY: s.shadowOffsetY,
    );

    // ==========================================================================
    // CONTENU DU CHAMP
    // ==========================================================================

    final Widget fieldContent = MouseRegion(
      onEnter: (_) {
        if (mounted) {
          setState(() {
            _isHovered = true;
          });
        }
      },
      onExit: (_) {
        if (mounted) {
          setState(() {
            _isHovered = false;
          });
        }
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (widget.prefixIcon != null) ...[
            context.buildInputIcon(
              icon: widget.prefixIcon!,
              isActive: inputStyle.isActive,
              enabled: s.enabled,
              onTap: null,
              glowColor: inputStyle.borderColor,
              fieldHeight: s.fieldHeight,
              bubbleRatio: geo.isVeryCompact ? 0.70 : 0.65,
              iconRatio: 0.66,
              showGlow: inputStyle.shouldShowGlow,
              hasError: inputStyle.hasError,
              hasSuccess: inputStyle.showSuccess,
            ),
            SizedBox(width: geo.isVeryCompact ? 8.0 : 12.0),
          ],
          Expanded(
            child: Transform.translate(
              offset: geo.textTranslation,
              child: TextFormField(
                controller: widget.controller,
                focusNode: widget.focusNode,
                enabled: s.enabled,
                readOnly: widget.readOnly,
                obscureText: _ctrl.isObscured,
                keyboardType: widget.keyboardType,
                textInputAction: widget.textInputAction,
                textAlignVertical: TextAlignVertical.center,
                style: TextStyle(
                  color: inputStyle.textColor,
                  fontSize: baseFontSize,
                  fontWeight: decoration.fontWeight,
                  leadingDistribution: TextLeadingDistribution.even,
                  letterSpacing: decoration.letterSpacing,
                ),
                cursorColor: inputStyle.borderColor,
                inputFormatters: [
                  if (widget.textCase == GlassTextCase.uppercase)
                    GlassTextFormatter.uppercaseFormatter,
                  if (widget.textCase == GlassTextCase.lowercase)
                    GlassTextFormatter.lowercaseFormatter,
                  if (widget.textCase == GlassTextCase.capitalize)
                    GlassTextFormatter.capitalizeFormatter,
                  ...?widget.inputFormatters,
                ],
                decoration: InputDecoration(
                  isDense: true,
                  isCollapsed: true,
                  border: InputBorder.none,

                  contentPadding: geo.contentPadding,
                  hintText: widget.hintText,
                  hintStyle: TextStyle(
                    color: inputStyle.hintColor,
                    fontSize: baseFontSize,
                    fontWeight: decoration.fontWeight,
                    leadingDistribution: TextLeadingDistribution.even,
                    letterSpacing: decoration.letterSpacing,
                  ),

                  // ----------------------------------------------------------------
                  // VALIDATION
                  // ----------------------------------------------------------------
                  //
                  // Le TextFormField ne reçoit volontairement ni validator ni
                  // errorText. La validation est gérée par OutlinedFieldController
                  // et son résultat visuel est rendu par GlassFieldNotchWrapper.
                  //
                  // Cette séparation empêche le mécanisme interne de FormField
                  // de modifier la hauteur du contenu lorsque l'erreur apparaît.
                  errorText: null,
                  suffixIcon: null,
                ),
                onChanged: (String value) {
                  widget.onChanged?.call(value);
                  _ctrl.handleChanged(value);
                },
                onFieldSubmitted: (String value) {
                  _ctrl.handleSubmitted(value);
                  widget.onSubmitted?.call(value);
                },
              ),
            ),
          ),
          _buildTrailingIcon(inputStyle, geo),
        ],
      ),
    );

    // ==========================================================================
    // SURFACE GLASS
    // ==========================================================================

    return GlassFieldNotchWrapper(
      label: widget.label,
      isFloating: isFloating,
      inputStyle: inputStyle,
      enabled: s.enabled,
      fieldHeight: s.fieldHeight,
      fontSize: s.fontSize,
      borderRadius: borderRadius,
      decoration: decoration,
      geo: geo,
      style: glass.effectiveGlassStyle,
      effects: effectiveEffects,
      shape: s.shape,
      width: widget.width,
      helperText: _ctrl.shouldShowError ? _ctrl.helperText : null,
      child: fieldContent,
    );
  }

  // ==========================================================================
  // TRAILING ICON
  // ==========================================================================

  Widget _buildTrailingIcon(
    GlassInputStateStyle inputStyle,
    GlassLayoutCalibrator geo,
  ) {
    final bool hasStatus = inputStyle.showError || inputStyle.showSuccess;

    if (hasStatus) {
      return const SizedBox.shrink();
    }

    final IconData? suffixIcon = _effectiveSuffixIcon;

    if (suffixIcon == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(left: 6.0),
      child: context.buildInputIcon(
        icon: suffixIcon,
        isActive: inputStyle.isActive,
        enabled: widget.style.enabled,
        onTap: widget.style.enabled ? _handleSuffixTap : null,
        glowColor: inputStyle.borderColor,
        fieldHeight: widget.style.fieldHeight,
        bubbleRatio: geo.isVeryCompact ? 0.65 : 0.60,
        iconRatio: widget.iconSize != null
            ? widget.iconSize! / geo.iconSize
            : 0.66,
        showGlow: inputStyle.shouldShowGlow,
        hasError: inputStyle.hasError,
        hasSuccess: inputStyle.showSuccess,
        onlyIcon: true,
      ),
    );
  }
}
