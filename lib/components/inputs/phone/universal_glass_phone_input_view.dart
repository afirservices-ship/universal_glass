import 'package:flutter/material.dart';

import 'package:universal_glass/components/inputs/phone/universal_glass_phone_input_state.dart';
import 'package:universal_glass/components/inputs/universal_glass_phone_input.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/phone/phone_country.dart';
import 'package:universal_glass/phone/phone_country_picker.dart';
import 'package:universal_glass/phone/phone_country_registry.dart';
import 'package:universal_glass/theme/glass_effects.dart';
import 'package:universal_glass/utils/glass_field_notch_wrapper.dart';
import 'package:universal_glass/utils/glass_input_decoration.dart';
import 'package:universal_glass/utils/glass_input_state_style.dart';
import 'package:universal_glass/utils/glass_input_utils.dart';
import 'package:universal_glass/utils/glass_layout_calibrator.dart';

/// ============================================================================
/// UNIVERSAL GLASS — PHONE INPUT VIEW
/// ============================================================================
///
/// Responsabilité :
/// - construit uniquement la représentation visuelle du téléphone ;
/// - affiche le sélecteur de pays ;
/// - affiche la surface Glass ;
/// - affiche le badge opérateur ;
/// - gère l'état visuel de survol ;
/// - délègue toute la logique métier au [UniversalGlassPhoneInputState].
///
/// La logique de validation, de formatage, de pays et d'opérateur ne doit pas
/// être dupliquée dans cette classe.
/// ============================================================================
class UniversalGlassPhoneInputView extends StatelessWidget {
  final UniversalGlassPhoneInputState state;

  const UniversalGlassPhoneInputView({super.key, required this.state});

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    return _PhoneInputVisualBuilder(
      focusNode: state.focusNode,
      controller: state.controller,
      builder:
          (BuildContext context, bool hasFocus, bool hasText, bool isHovered) {
            return _buildPhoneInput(context: context, isHovered: isHovered);
          },
    );
  }

  // ==========================================================================
  // PHONE INPUT
  // ==========================================================================

  Widget _buildPhoneInput({
    required BuildContext context,
    required bool isHovered,
  }) {
    final UniversalGlassPhoneInput widget = state.widget;
    final GlassLayoutContext glass = GlassLayoutScope.of(context);
    final dynamic s = widget.style;

    // -------------------------------------------------------------------------
    // ÉTAT
    // -------------------------------------------------------------------------

    final bool hasText = state.controller.text.isNotEmpty;
    final bool isFloating = state.isFocused || hasText;

    // -------------------------------------------------------------------------
    // DÉCORATION / STYLE
    // -------------------------------------------------------------------------

    final GlassInputDecoration decoration = glass.inputDecoration(
      hasError: state.hasError,
      isFocused: state.isFocused,
    );

    // -------------------------------------------------------------------------
    // STATE STYLE
    // -------------------------------------------------------------------------
    //
    // IMPORTANT :
    // isHovered est transmis ici afin que le moteur d'état puisse considérer
    // le survol comme un état actif, exactement comme les autres champs Glass.
    // -------------------------------------------------------------------------

    final GlassInputStateStyle inputStyle = GlassInputStateStyle.resolve(
      decoration: decoration,
      hasError: state.hasError,
      hasSuccess: state.hasSuccess,
      isFocused: state.isFocused,
      isHovered: isHovered,
      enabled: s.enabled,
    );

    // -------------------------------------------------------------------------
    // CALIBRATION
    // -------------------------------------------------------------------------

    final double baseFontSize = s.fontSize <= 0.0 ? 1.0 : s.fontSize;

    final double textScaleFactor =
        MediaQuery.textScalerOf(context).scale(baseFontSize) / baseFontSize;

    final double effectiveTextScale = textScaleFactor.clamp(0.5, 3.0);

    final GlassLayoutCalibrator geo = GlassLayoutCalibrator(
      fieldHeight: s.fieldHeight,
      fontSize: s.fontSize,
      hasPrefixIcon: true,
      textScaleFactor: effectiveTextScale,
    );

    final BorderRadius borderRadius = BorderRadius.circular(s.borderRadius);

    // -------------------------------------------------------------------------
    // EFFECTS
    // -------------------------------------------------------------------------

    final GlassEffects baseEffects = GlassEffects.fromTheme(glass.palette);

    final GlassEffects effectiveEffects = baseEffects.copyWith(
      bgBlur: s.enableBlur ? s.blur : 0,
      blur: s.enableBlur ? s.blur : 0,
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

    // =========================================================================
    // BADGE OPÉRATEUR
    // =========================================================================

    final PhoneOperator? detectedOperator = state.detectedPhoneOperator;

    Widget? operatorBadge;

    if (widget.showOperatorBadge && detectedOperator != null) {
      final Color operatorColor = detectedOperator.color;

      operatorBadge = Padding(
        padding: const EdgeInsets.only(top: 6, left: 4),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: operatorColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: operatorColor.withValues(alpha: 0.35),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, size: 7, color: operatorColor),
                const SizedBox(width: 5),
                Text(
                  detectedOperator.shortName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: operatorColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // =========================================================================
    // CONTENU DE LA SURFACE
    // =========================================================================
    //
    // La surface contient uniquement :
    //
    //     [ bubble téléphone ] [ numéro ]
    //
    // Le sélecteur pays est complètement indépendant et se trouve au-dessus.
    // =========================================================================

    final Widget fieldContent = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // ---------------------------------------------------------------------
        // BUBBLE TÉLÉPHONE
        // ---------------------------------------------------------------------
        _buildPhoneBubble(context: context, geo: geo, inputStyle: inputStyle),

        const SizedBox(width: 10),

        // ---------------------------------------------------------------------
        // NUMÉRO
        // ---------------------------------------------------------------------
        Expanded(
          child: geo.translateTextVertically(
            TextFormField(
              controller: state.controller,
              focusNode: state.focusNode,
              enabled: s.enabled,
              readOnly: widget.readOnly,
              autofocus: false,
              obscureText: widget.obscureText,

              showCursor: true,

              keyboardType: TextInputType.phone,
              textInputAction: widget.textInputAction,

              textAlign: TextAlign.start,
              textAlignVertical: TextAlignVertical.center,

              inputFormatters: state.inputFormatters,

              style: TextStyle(
                color: inputStyle.textColor,
                fontSize: s.fontSize,
                fontWeight: decoration.fontWeight,
                letterSpacing: decoration.letterSpacing,
              ),

              cursorColor: inputStyle.borderColor,
              cursorHeight: s.fontSize * 1.2,

              onTap: widget.onTap,
              onChanged: state.handleChanged,
              onFieldSubmitted: state.handleSubmitted,

              decoration: InputDecoration(
                isDense: true,
                isCollapsed: true,
                border: InputBorder.none,
                contentPadding: geo.contentPadding,
                hintText: state.effectiveHintText,
                errorText: null,
                hintStyle: TextStyle(
                  color: inputStyle.hintColor,
                  fontSize: geo.hintFontSize,
                  fontWeight: decoration.fontWeight,
                  height: null,
                  leadingDistribution: TextLeadingDistribution.even,
                  letterSpacing: decoration.letterSpacing,
                ),
              ),
            ),
          ),
        ),
      ],
    );

    // =========================================================================
    // SURFACE GLASS
    // =========================================================================

    final Widget glassField = GlassFieldNotchWrapper(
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
      helperText: state.helperText,
      child: fieldContent,
    );

    // =========================================================================
    // SÉLECTEUR PAYS
    // =========================================================================

    final Widget countrySelector = _buildCountrySelector(
      context: context,
      geo: geo,
      inputStyle: inputStyle,
      decoration: decoration,
    );

    // =========================================================================
    // LAYOUT GLOBAL
    // =========================================================================

    return Opacity(
      opacity: s.enabled ? 1.0 : 0.65,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===================================================================
          // 1. PAYS
          // ===================================================================
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: countrySelector,
          ),

          // ===================================================================
          // 2. SURFACE DU NUMÉRO
          // ===================================================================
          glassField,

          // ===================================================================
          // 3. OPÉRATEUR
          // ===================================================================

          // ignore: use_null_aware_elements
          if (operatorBadge != null) operatorBadge,
        ],
      ),
    );
  }

  // ===========================================================================
  // BUBBLE TÉLÉPHONE
  // ===========================================================================

  Widget _buildPhoneBubble({
    required BuildContext context,
    required GlassLayoutCalibrator geo,
    required GlassInputStateStyle inputStyle,
  }) {
    final UniversalGlassPhoneInput widget = state.widget;
    final dynamic s = widget.style;

    final double bubbleSize = GlassInputUtils.bubbleSize(
      fieldHeight: s.fieldHeight,
      ratio: geo.isVeryCompact ? 0.70 : 0.65,
    );

    return context.buildInputBubbleWithChild(
      child: Icon(
        Icons.phone_rounded,
        size: GlassInputUtils.iconSize(bubbleSize: bubbleSize, ratio: 0.66),
        color: inputStyle.iconColor,
      ),
      // -----------------------------------------------------------------------
      // IMPORTANT :
      // inputStyle.isActive est maintenant calculé avec isHovered.
      // La bubble réagit donc au survol du champ.
      // -----------------------------------------------------------------------
      isActive: inputStyle.isActive,
      enabled: s.enabled && !widget.readOnly,
      onTap: null,
      fieldHeight: s.fieldHeight,
      bubbleRatio: geo.isVeryCompact ? 0.70 : 0.65,
      color: inputStyle.iconColor,
      glowColor: inputStyle.borderColor,
      showGlow: inputStyle.shouldShowGlow,
      hasError: inputStyle.hasError,
      hasSuccess: inputStyle.showSuccess,
    );
  }

  // ===========================================================================
  // COUNTRY SELECTOR
  // ===========================================================================

  Widget _buildCountrySelector({
    required BuildContext context,
    required GlassLayoutCalibrator geo,
    required GlassInputStateStyle inputStyle,
    required GlassInputDecoration decoration,
  }) {
    final UniversalGlassPhoneInput widget = state.widget;
    final dynamic s = widget.style;
    final GlassLayoutContext glass = GlassLayoutScope.of(context);

    final bool canOpen =
        s.enabled && !widget.readOnly && widget.countryPickerEnabled;

    // -------------------------------------------------------------------------
    // TAILLE BUBBLE
    // -------------------------------------------------------------------------

    final double bubbleSize = GlassInputUtils.bubbleSize(
      fieldHeight: s.fieldHeight,
      ratio: geo.isVeryCompact ? 0.70 : 0.65,
    );

    // -------------------------------------------------------------------------
    // DRAPEAU
    // -------------------------------------------------------------------------

    final Widget bubble = context.buildInputBubbleWithChild(
      child: _buildCountryFlag(
        size: GlassInputUtils.iconSize(bubbleSize: bubbleSize, ratio: 0.66),
      ),
      isActive: inputStyle.isActive,
      enabled: canOpen,
      onTap: canOpen ? () => _handleCountryTap(context) : null,
      fieldHeight: s.fieldHeight,
      bubbleRatio: geo.isVeryCompact ? 0.70 : 0.65,
      color: inputStyle.iconColor,
      glowColor: inputStyle.borderColor,
      showGlow: inputStyle.shouldShowGlow,
      hasError: inputStyle.hasError,
      hasSuccess: inputStyle.showSuccess,
    );

    // -------------------------------------------------------------------------
    // COULEUR CODE PAYS
    // -------------------------------------------------------------------------

    final Color finalTextColor = !s.enabled
        ? inputStyle.textColor.withValues(alpha: 0.40)
        : inputStyle.isActive
        ? inputStyle.borderColor
        : inputStyle.textColor;

    // -------------------------------------------------------------------------
    // SÉPARATEUR
    // -------------------------------------------------------------------------

    final Color separatorColor = inputStyle.isActive
        ? inputStyle.borderColor.withValues(alpha: 0.4)
        : glass.palette.border.withValues(alpha: 0.3);

    // -------------------------------------------------------------------------
    // CODE PAYS
    // -------------------------------------------------------------------------

    final Widget countryCode = Text(
      state.effectiveCountryCode,
      style: TextStyle(
        color: finalTextColor,
        fontSize: s.fontSize - 1,
        fontWeight: FontWeight.w700,
      ),
    );

    // -------------------------------------------------------------------------
    // CHEVRON
    // -------------------------------------------------------------------------

    final Widget chevron = geo.translateChevron(
      context.buildInputIcon(
        icon: Icons.expand_more_rounded,
        isActive: inputStyle.isActive,
        enabled: canOpen,
        onTap: canOpen ? () => _handleCountryTap(context) : null,
        fieldHeight: s.fieldHeight,
        bubbleRatio: 0.66,
        hasError: inputStyle.hasError,
        onlyIcon: true,
      ),
    );

    // -------------------------------------------------------------------------
    // LAYOUT
    // -------------------------------------------------------------------------

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // ---------------------------------------------------------------------
        // BUBBLE DRAPEAU
        // ---------------------------------------------------------------------
        bubble,

        const SizedBox(width: 8),

        // ---------------------------------------------------------------------
        // INDICATIF + CHEVRON
        // ---------------------------------------------------------------------
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: canOpen ? () => _handleCountryTap(context) : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              countryCode,
              const SizedBox(width: 8),
              Container(
                width: 1,
                height: GlassInputUtils.separatorHeight(bubbleSize),
                color: separatorColor,
              ),
              const SizedBox(width: 4),
              chevron,
            ],
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // COUNTRY PICKER
  // ===========================================================================

  Future<void> _handleCountryTap(BuildContext context) async {
    final UniversalGlassPhoneInput widget = state.widget;
    final dynamic s = widget.style;

    if (!s.enabled || widget.readOnly || !widget.countryPickerEnabled) {
      return;
    }

    FocusScope.of(context).unfocus();

    final PhoneCountry? currentCountry = state.effectiveCountry;

    // -------------------------------------------------------------------------
    // CALLBACK PERSONNALISÉ
    // -------------------------------------------------------------------------

    if (widget.onCountryTap != null && currentCountry != null) {
      widget.onCountryTap!(currentCountry);
      return;
    }

    try {
      final PhoneCountryRegistry registry = await state.registryFuture;

      if (!context.mounted) {
        return;
      }

      final GlassLayoutContext glass = GlassLayoutScope.of(context);

      final List<PhoneCountry> countries = widget.countries ?? registry.all();

      final PhoneCountry? selected = await PhoneCountryPicker.show(
        context: context,
        countries: countries,
        palette: glass.palette,
        selectedCountry: currentCountry,
        title: widget.countryPickerTitle,
        subtitle: widget.countryPickerSubtitle,
      );

      if (selected != null && context.mounted) {
        state.selectCountry(selected);
      }
    } catch (error, stackTrace) {
      debugPrint(
        'UniversalGlassPhoneInput: '
        'erreur country picker => $error',
      );

      debugPrintStack(stackTrace: stackTrace);
    }
  }

  // ===========================================================================
  // DRAPEAU
  // ===========================================================================

  Widget _buildCountryFlag({double size = 22}) {
    final String? asset = state.effectiveFlagAsset;

    if (asset != null && asset.trim().isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Image.asset(
          asset,
          package: 'universal_glass',
          width: size,
          height: size * 0.60,
          fit: BoxFit.cover,
          cacheWidth: (size * 2.4).toInt(),
          errorBuilder:
              (BuildContext context, Object error, StackTrace? stack) {
                return Text(
                  state.effectiveCountryFlag,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: size, height: 1),
                );
              },
        ),
      );
    }

    return Text(
      state.effectiveCountryFlag,
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: size, height: 1),
    );
  }
}

// ============================================================================
// HELPER : REBUILD SUR FOCUS / TEXTE / HOVER
// ============================================================================
//
// Ce widget est volontairement isolé afin de reconstruire uniquement la partie
// visuelle lorsque le focus, la présence de texte ou le survol change.
//
// La logique métier reste dans UniversalGlassPhoneInputState.
// ============================================================================
class _PhoneInputVisualBuilder extends StatefulWidget {
  final FocusNode focusNode;
  final TextEditingController controller;

  final Widget Function(
    BuildContext context,
    bool hasFocus,
    bool hasText,
    bool isHovered,
  )
  builder;

  const _PhoneInputVisualBuilder({
    required this.focusNode,
    required this.controller,
    required this.builder,
  });

  @override
  State<_PhoneInputVisualBuilder> createState() =>
      _PhoneInputVisualBuilderState();
}

class _PhoneInputVisualBuilderState extends State<_PhoneInputVisualBuilder> {
  late bool _hasFocus;
  late bool _hasText;
  bool _isHovered = false;

  // ===========================================================================
  // INIT
  // ===========================================================================

  @override
  void initState() {
    super.initState();

    _hasFocus = widget.focusNode.hasFocus;
    _hasText = widget.controller.text.isNotEmpty;

    widget.focusNode.addListener(_handleFocusChanged);
    widget.controller.addListener(_handleTextChanged);
  }

  // ===========================================================================
  // UPDATE
  // ===========================================================================

  @override
  void didUpdateWidget(covariant _PhoneInputVisualBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);

    // -------------------------------------------------------------------------
    // FOCUS NODE
    // -------------------------------------------------------------------------

    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_handleFocusChanged);

      _hasFocus = widget.focusNode.hasFocus;

      widget.focusNode.addListener(_handleFocusChanged);
    }

    // -------------------------------------------------------------------------
    // CONTROLLER
    // -------------------------------------------------------------------------

    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleTextChanged);

      _hasText = widget.controller.text.isNotEmpty;

      widget.controller.addListener(_handleTextChanged);
    }
  }

  // ===========================================================================
  // FOCUS
  // ===========================================================================

  void _handleFocusChanged() {
    if (!mounted) {
      return;
    }

    final bool value = widget.focusNode.hasFocus;

    if (_hasFocus != value) {
      setState(() {
        _hasFocus = value;
      });
    }
  }

  // ===========================================================================
  // TEXTE
  // ===========================================================================

  void _handleTextChanged() {
    if (!mounted) {
      return;
    }

    final bool value = widget.controller.text.isNotEmpty;

    if (_hasText != value) {
      setState(() {
        _hasText = value;
      });
    }

    // -------------------------------------------------------------------------
    // IMPORTANT
    // -------------------------------------------------------------------------
    //
    // Le changement d'opérateur peut se produire sans changement de
    // _hasText. Dans ce cas, le State principal déclenche déjà sa propre
    // reconstruction via handleChanged().
    //
    // Aucun setState supplémentaire n'est donc nécessaire ici.
    // -------------------------------------------------------------------------
  }

  // ===========================================================================
  // HOVER
  // ===========================================================================

  void _handleHoverChanged(bool value) {
    if (!mounted) {
      return;
    }

    if (_isHovered != value) {
      setState(() {
        _isHovered = value;
      });
    }
  }

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _handleHoverChanged(true),
      onExit: (_) => _handleHoverChanged(false),
      child: widget.builder(context, _hasFocus, _hasText, _isHovered),
    );
  }

  // ===========================================================================
  // DISPOSE
  // ===========================================================================

  @override
  void dispose() {
    widget.focusNode.removeListener(_handleFocusChanged);
    widget.controller.removeListener(_handleTextChanged);

    super.dispose();
  }
}
