import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/components/inputs/glass_date_picker_text_field.dart';
import 'package:universal_glass/components/inputs/datepicker/glass_date_input_formatter.dart';
import 'package:universal_glass/components/inputs/datepicker/glass_date_picker_overlay.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/utils/glass_input_style.dart';
import 'package:universal_glass/theme/glass_effects.dart';
import 'package:universal_glass/utils/glass_field_notch_wrapper.dart';
import 'package:universal_glass/utils/glass_input_decoration.dart';
import 'package:universal_glass/utils/glass_input_state_style.dart';
import 'package:universal_glass/utils/glass_input_utils.dart';
import 'package:universal_glass/utils/glass_layout_calibrator.dart';

/// ============================================================================
/// GLASS DATE PICKER TEXT FIELD STATE
/// ============================================================================
///
/// État interne du champ de sélection de date.
///
/// Architecture visuelle alignée sur les autres champs Glass :
///
/// - [GlassInputStyle]
/// - [GlassFieldNotchWrapper]
/// - [GlassLayoutCalibrator]
/// - [GlassInputDecoration]
/// - [GlassInputStateStyle]
/// - [GlassInputUtils]
///
/// Fonctionnalités :
///
/// - sélection via le calendrier Glass ;
/// - saisie directe d'une date ;
/// - masque automatique `dd/mm/yyyy` ;
/// - validation réelle de la date ;
/// - synchronisation avec [GlassDatePickerTextField.selectedDate] ;
/// - overlay Glass positionné sous le champ ;
/// - largeur de l'overlay synchronisée dynamiquement avec le champ.
class GlassDatePickerTextFieldState
    extends ConsumerState<GlassDatePickerTextField> {
  // ==========================================================================
  // STATE
  // ==========================================================================

  bool _isPickerActive = false;
  bool _isHovered = false;

  /// Indique qu'une reconstruction de l'overlay a déjà été programmée
  /// pour la fin de la frame courante.
  bool _overlayRebuildScheduled = false;

  /// Dernière date déjà envoyée au callback.
  ///
  /// Évite plusieurs appels consécutifs à [onDateSelected] pour
  /// une même date.
  DateTime? _lastEmittedDate;

  // ==========================================================================
  // TEXT INPUT
  // ==========================================================================

  late final TextEditingController _dateController;
  late final FocusNode _dateFocusNode;

  // ==========================================================================
  // OVERLAY
  // ==========================================================================

  final LayerLink _layerLink = LayerLink();

  OverlayEntry? _overlayEntry;

  // ==========================================================================
  // CONSTANTES
  // ==========================================================================

  static final DateTime _firstDate = DateTime(2000);
  static final DateTime _lastDate = DateTime(2100);

  static const double _baseFontSize = 15.0;

  // ==========================================================================
  // STYLE EFFECTIF
  // ==========================================================================

  /// Style réellement utilisé par le champ.
  ///
  /// Lorsque le caller ne fournit pas de [GlassInputStyle], on conserve
  /// les valeurs par défaut du composant tout en respectant [widget.fieldHeight].
  GlassInputStyle get _effectiveStyle {
    return widget.style ?? GlassInputStyle(fieldHeight: widget.fieldHeight);
  }

  // ==========================================================================
  // INIT
  // ==========================================================================

  @override
  void initState() {
    super.initState();

    _dateController = TextEditingController(
      text: widget.selectedDate == null
          ? ''
          : _formatDate(widget.selectedDate!),
    );

    _dateFocusNode = FocusNode();

    _dateController.addListener(_handleTextChanged);
    _dateFocusNode.addListener(_handleFocusChanged);

    _lastEmittedDate = widget.selectedDate;
  }

  // ==========================================================================
  // DID UPDATE WIDGET
  // ==========================================================================

  @override
  void didUpdateWidget(covariant GlassDatePickerTextField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.selectedDate != oldWidget.selectedDate) {
      final String newValue = widget.selectedDate == null
          ? ''
          : _formatDate(widget.selectedDate!);

      _lastEmittedDate = widget.selectedDate;

      if (_dateController.text != newValue) {
        _dateController.value = TextEditingValue(
          text: newValue,
          selection: TextSelection.collapsed(offset: newValue.length),
        );
      }
    }

    // ------------------------------------------------------------------------
    // LARGEUR EXPLICITE
    // ------------------------------------------------------------------------
    //
    // Si la largeur fournie au champ change pendant que le picker est ouvert,
    // la reconstruction de l'overlay est reportée à la fin de la frame.
    //
    if (widget.width != oldWidget.width) {
      _scheduleOverlayRebuild();
    }
  }

  // ==========================================================================
  // TEXT CHANGED
  // ==========================================================================

  void _handleTextChanged() {
    final String value = _dateController.text;

    if (value.length != 10) {
      _lastEmittedDate = null;
      return;
    }

    final DateTime? date = _tryParseDate(value);

    if (date == null) {
      _lastEmittedDate = null;
      return;
    }

    if (_isSameDate(_lastEmittedDate, date)) {
      return;
    }

    _lastEmittedDate = date;

    widget.onDateSelected?.call(date);
  }

  // ==========================================================================
  // DATE COMPARISON
  // ==========================================================================

  bool _isSameDate(DateTime? first, DateTime? second) {
    if (first == null || second == null) {
      return false;
    }

    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  // ==========================================================================
  // FOCUS CHANGED
  // ==========================================================================

  void _handleFocusChanged() {
    if (!mounted) {
      return;
    }

    setState(() {});
  }

  // ==========================================================================
  // PARSE DATE
  // ==========================================================================

  DateTime? _tryParseDate(String value) {
    final RegExpMatch? match = RegExp(
      r'^(\d{2})/(\d{2})/(\d{4})$',
    ).firstMatch(value);

    if (match == null) {
      return null;
    }

    final int day = int.parse(match.group(1)!);
    final int month = int.parse(match.group(2)!);
    final int year = int.parse(match.group(3)!);

    final DateTime date = DateTime(year, month, day);

    // =========================================================================
    // DATE RÉELLEMENT VALIDE
    // =========================================================================

    if (date.year != year || date.month != month || date.day != day) {
      return null;
    }

    // =========================================================================
    // DATE DANS LA PLAGE AUTORISÉE
    // =========================================================================

    if (date.isBefore(_firstDate) || date.isAfter(_lastDate)) {
      return null;
    }

    return date;
  }

  // ==========================================================================
  // SCHEDULE OVERLAY REBUILD
  // ==========================================================================

  void _scheduleOverlayRebuild() {
    if (!_isPickerActive || _overlayEntry == null || _overlayRebuildScheduled) {
      return;
    }

    _overlayRebuildScheduled = true;

    SchedulerBinding.instance.addPostFrameCallback((_) {
      _overlayRebuildScheduled = false;

      if (!mounted || !_isPickerActive || _overlayEntry == null) {
        return;
      }

      _overlayEntry!.markNeedsBuild();
    });
  }

  // ==========================================================================
  // FIELD SIZE CHANGED
  // ==========================================================================

  bool _handleFieldSizeChanged(SizeChangedLayoutNotification notification) {
    _scheduleOverlayRebuild();

    return false;
  }

  // ==========================================================================
  // OPEN DATE PICKER
  // ==========================================================================

  void _openDatePicker(BuildContext context, GlassLayoutContext glass) {
    final GlassInputStyle style = _effectiveStyle;

    if (_isPickerActive || !style.enabled) {
      return;
    }

    // ------------------------------------------------------------------------
    // IMPORTANT
    // ------------------------------------------------------------------------
    //
    // Ne pas appeler unfocus() ici.
    //
    // L'ouverture du calendrier ne doit pas provoquer artificiellement une
    // perte de focus pouvant déclencher la validation externe du champ.
    //

    _overlayEntry = OverlayEntry(
      builder: (BuildContext overlayContext) {
        return Positioned.fill(
          child: Stack(
            children: [
              // =================================================================
              // DISMISS LAYER
              // =================================================================
              GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _closeDatePicker,
                child: const SizedBox.expand(),
              ),

              // =================================================================
              // DATE PICKER OVERLAY
              // =================================================================
              GlassDatePickerOverlay(
                layerLink: _layerLink,
                width: widget.width,
                glass: glass,
                style: style,
                selectedDate: widget.selectedDate,
                firstDate: _firstDate,
                lastDate: _lastDate,
                onSelected: _handleDateSelected,
                onClose: _closeDatePicker,
              ),
            ],
          ),
        );
      },
    );

    Overlay.of(context, rootOverlay: true).insert(_overlayEntry!);

    setState(() {
      _isPickerActive = true;
    });
  }

  // ==========================================================================
  // DATE SELECTED
  // ==========================================================================

  void _handleDateSelected(DateTime date) {
    final String formattedDate = _formatDate(date);

    _lastEmittedDate = date;

    _dateController.value = TextEditingValue(
      text: formattedDate,
      selection: TextSelection.collapsed(offset: formattedDate.length),
    );

    widget.onDateSelected?.call(date);

    _closeDatePicker();
  }

  // ==========================================================================
  // CLOSE DATE PICKER
  // ==========================================================================

  void _closeDatePicker() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    _overlayRebuildScheduled = false;

    if (!mounted) {
      return;
    }

    setState(() {
      _isPickerActive = false;
    });
  }

  // ==========================================================================
  // DISPOSE
  // ==========================================================================

  @override
  void dispose() {
    _overlayEntry?.remove();
    _overlayEntry = null;

    _overlayRebuildScheduled = false;

    _dateController.removeListener(_handleTextChanged);
    _dateFocusNode.removeListener(_handleFocusChanged);

    _dateController.dispose();
    _dateFocusNode.dispose();

    super.dispose();
  }

  // ==========================================================================
  // FORMAT DATE
  // ==========================================================================

  String _formatDate(DateTime date) {
    final String day = date.day.toString().padLeft(2, '0');
    final String month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final GlassLayoutContext glass =
        widget.layout ?? GlassLayoutScope.of(context);

    final GlassInputStyle style = _effectiveStyle;

    // ------------------------------------------------------------------------
    // ÉTATS DU CHAMP
    // ------------------------------------------------------------------------
    //
    // IMPORTANT :
    //
    // isFocused représente uniquement le focus réel du TextField.
    //
    // _isPickerActive représente uniquement l'ouverture du calendrier.
    //
    // _isHovered est transmis séparément à GlassInputStateStyle afin que
    // le hover puisse déclencher le même état lumineux que le champ de
    // référence UniversalGlassTextFieldOutlined.
    //

    final bool isFocused = _dateFocusNode.hasFocus;
    final bool isActive = isFocused || _isPickerActive;

    // =========================================================================
    // INPUT DECORATION
    // =========================================================================

    final GlassInputDecoration decoration = glass.inputDecoration(
      hasError: widget.hasError,
      isFocused: isFocused,
    );

    // =========================================================================
    // STYLE VISUEL SELON L'ÉTAT
    // =========================================================================

    final GlassInputStateStyle inputStyle = GlassInputStateStyle.resolve(
      decoration: decoration,
      hasError: widget.hasError,
      hasSuccess: widget.hasSuccess,
      isFocused: isFocused,
      isHovered: _isHovered,
      enabled: style.enabled,
    );

    // =========================================================================
    // TEXT SCALE
    // =========================================================================

    final double baseFontSize = style.fontSize <= 0.0
        ? _baseFontSize
        : style.fontSize;

    final double textScaleFactor =
        MediaQuery.textScalerOf(context).scale(baseFontSize) / baseFontSize;

    final double effectiveTextScale = textScaleFactor
        .clamp(0.5, 3.0)
        .toDouble();

    // =========================================================================
    // LAYOUT CALIBRATOR
    // =========================================================================
    /*
    final GlassLayoutCalibrator calibrator = GlassLayoutCalibrator(
      fieldHeight: style.fieldHeight,
      fontSize: style.fontSize,
      hasPrefixIcon: true,
      textScaleFactor: effectiveTextScale,
    );*/

    final GlassLayoutCalibrator calibrator = GlassLayoutCalibrator(
      fieldHeight: style.fieldHeight,
      fontSize: style.fontSize,
      hasPrefixIcon: widget.prefixIcon != null,
      textScaleFactor: effectiveTextScale,
      textOffsetY: style.textOffsetY,
      hintOffsetY: style.hintOffsetY,
      textOffsetX: style.textOffsetX,
    );

    // =========================================================================
    // VALUE / LABEL
    // =========================================================================

    final bool hasValue = _dateController.text.isNotEmpty;
    final bool isFloating = isActive || hasValue;

    // =========================================================================
    // BORDER RADIUS
    // =========================================================================

    final BorderRadius borderRadius = BorderRadius.circular(style.borderRadius);

    // =========================================================================
    // EFFECTS
    // =========================================================================

    final GlassEffects baseEffects = GlassEffects.fromTheme(glass.palette);

    final GlassEffects effectiveEffects = baseEffects.copyWith(
      bgBlur: style.enableBlur ? style.blur : 0,
      blur: style.enableBlur ? style.blur : 0,
      bgNoise: 0,
      noise: 0,
      surfaceOpacity: inputStyle.backgroundOpacity,
      enableBorder: style.enableBorder,
      borderRadius: style.borderRadius,
      borderOpacity: style.borderOpacity,
      borderWidth: style.borderWidth,
      enableShadow: style.enableShadow && inputStyle.isActive,
      shadowOpacity: style.shadowOpacity,
      shadowBlur: style.shadowBlur,
      shadowOffsetY: style.shadowOffsetY,
    );

    // =========================================================================
    // FIELD CONTENT
    // =========================================================================

    final Widget fieldContent = MouseRegion(
      onEnter: (_) {
        if (!mounted || _isHovered) {
          return;
        }

        setState(() {
          _isHovered = true;
        });
      },
      onExit: (_) {
        if (!mounted || !_isHovered) {
          return;
        }

        setState(() {
          _isHovered = false;
        });
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          context.buildInputIcon(
            icon: Icons.calendar_month_rounded,
            isActive: inputStyle.isActive,
            enabled: style.enabled,
            onTap: style.enabled ? () => _openDatePicker(context, glass) : null,
            glowColor: inputStyle.borderColor,
            fieldHeight: style.fieldHeight,
            bubbleRatio: calibrator.isVeryCompact ? 0.70 : 0.65,
            iconRatio: 0.66,
            //showGlow: inputStyle.shouldShowGlow,
            hasError: inputStyle.hasError,
            hasSuccess: inputStyle.showSuccess,
          ),
          SizedBox(width: calibrator.isVeryCompact ? 6.0 : 8.0),
          Expanded(
            child: TextField(
              controller: _dateController,
              focusNode: _dateFocusNode,
              enabled: style.enabled,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: const [GlassDateInputFormatter()],
              maxLength: 10,
              maxLines: 1,
              textAlign: TextAlign.left,
              style: TextStyle(
                color: inputStyle.textColor,
                fontSize: style.fontSize,
                fontWeight: decoration.fontWeight,
                letterSpacing: decoration.letterSpacing,
                leadingDistribution: TextLeadingDistribution.even,
              ),
              cursorColor: inputStyle.borderColor,
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle: TextStyle(
                  color: inputStyle.hintColor,
                  // On utilise la taille de police calculée par le calibrateur
                  fontSize: calibrator.hintFontSize,
                  fontWeight: decoration.fontWeight,
                  letterSpacing: decoration.letterSpacing,
                  leadingDistribution: TextLeadingDistribution.even,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                counterText: '',
                isDense: true,
                // 1. INDISPENSABLE pour retirer la structure de hauteur par défaut de Flutter
                isCollapsed: true,
                // 2. On injecte le padding précis calculé pour le TextField
                contentPadding: calibrator.contentPadding,
              ),
            ),
          ),
        ],
      ),
    );

    // =========================================================================
    // FIELD + NOTCH
    // =========================================================================

    return SizeChangedLayoutNotifier(
      child: NotificationListener<SizeChangedLayoutNotification>(
        onNotification: _handleFieldSizeChanged,
        child: CompositedTransformTarget(
          link: _layerLink,
          child: GlassFieldNotchWrapper(
            label: widget.label,
            isFloating: isFloating,
            inputStyle: inputStyle,
            enabled: style.enabled,
            fieldHeight: style.fieldHeight,
            fontSize: style.fontSize,
            borderRadius: borderRadius,
            decoration: decoration,
            geo: calibrator,
            style: glass.effectiveGlassStyle,
            effects: effectiveEffects,
            shape: style.shape,
            width: widget.width,
            helperText: widget.hasError
                ? 'Veuillez sélectionner une date.'
                : null,
            child: fieldContent,
          ),
        ),
      ),
    );
  }
}
