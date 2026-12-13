import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/components/inputs/fielddrop/glass_dropdown_overlay.dart';
import 'package:universal_glass/components/inputs/glass_dropdown_text_field.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/theme/glass_effects.dart';
import 'package:universal_glass/utils/glass_field_notch_wrapper.dart';
import 'package:universal_glass/utils/glass_input_state_style.dart';
import 'package:universal_glass/utils/glass_input_utils.dart';
import 'package:universal_glass/utils/glass_layout_calibrator.dart';

class GlassDropdownTextFieldState<T>
    extends ConsumerState<GlassDropdownTextField<T>> {
  final LayerLink _layerLink = LayerLink();
  final FocusNode _focusNode = FocusNode();
  final GlobalKey _fieldKey = GlobalKey();

  OverlayEntry? _overlayEntry;

  bool _isOpen = false;
  bool _isHovered = false;
  bool _openUp = false;

  /// Indique qu'un reset de validation vient d'être effectué.
  ///
  /// Le dropdown reçoit normalement [hasError] et [hasSuccess] depuis son
  /// widget parent. Après un reset, cet état local empêche temporairement
  /// l'affichage de l'ancien résultat de validation.
  ///
  /// Une nouvelle interaction avec le champ réactive immédiatement
  /// l'utilisation de l'état de validation fourni par le parent.
  bool _validationWasReset = false;

  // ==========================================================================
  // INITIALISATION
  // ==========================================================================

  @override
  void initState() {
    super.initState();

    _focusNode.addListener(_onFocusChanged);
    _focusNode.onKeyEvent = _handleKeyEvent;
  }

  // ==========================================================================
  // MISE À JOUR
  // ==========================================================================

  @override
  void didUpdateWidget(covariant GlassDropdownTextField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Si le parent confirme que l'erreur a effectivement disparu,
    // le verrou local de reset peut être supprimé.
    if (!widget.hasError && !widget.hasSuccess) {
      _validationWasReset = false;
    }
  }

  // ==========================================================================
  // DISPOSE
  // ==========================================================================

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    _overlayEntry?.remove();

    super.dispose();
  }

  // ==========================================================================
  // VALIDATION
  // ==========================================================================

  /// Réinitialise uniquement l'état visuel de validation du dropdown.
  ///
  /// La valeur sélectionnée n'est pas modifiée.
  ///
  /// Cette méthode est utilisée par [GlassValidationRegistry] via
  /// l'adaptateur Afir correspondant.
  void resetValidation() {
    if (!mounted) {
      return;
    }

    setState(() {
      _validationWasReset = true;
    });
  }

  /// Indique si le champ doit actuellement afficher une erreur.
  bool get _hasError {
    return widget.hasError && !_validationWasReset;
  }

  /// Indique si le champ doit actuellement afficher un état de succès.
  bool get _hasSuccess {
    return widget.hasSuccess && !_validationWasReset;
  }

  // ==========================================================================
  // CLAVIER
  // ==========================================================================

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event.logicalKey == LogicalKeyboardKey.escape && _isOpen) {
      _closeDropdown();
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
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
  // OUVERTURE DROPDOWN
  // ==========================================================================

  void _openDropdown() {
    if (_isOpen || !widget.style.enabled) {
      return;
    }

    // Toute nouvelle interaction réactive l'état de validation fourni
    // par le parent.
    if (_validationWasReset) {
      setState(() {
        _validationWasReset = false;
      });
    }

    final RenderBox? box =
        _fieldKey.currentContext?.findRenderObject() as RenderBox?;

    if (box == null) {
      return;
    }

    final Offset position = box.localToGlobal(Offset.zero);
    final double screenHeight = MediaQuery.of(context).size.height;
    final double keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    final double spaceBelow =
        screenHeight -
        position.dy -
        box.size.height -
        keyboardHeight -
        100.0;

    _openUp = spaceBelow < 200.0;

    final glass = GlassLayoutScope.of(context);

    _overlayEntry = OverlayEntry(
      builder: (_) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: _closeDropdown,
              behavior: HitTestBehavior.translucent,
              child: Container(
                color: Colors.transparent,
              ),
            ),
          ),
          Positioned(
            left: position.dx,
            width: box.size.width,
            top: _openUp
                ? null
                : position.dy + box.size.height + 6.0,
            bottom: _openUp
                ? screenHeight - position.dy + 6.0
                : null,
            child: GlassDropdownOverlay<T>(
              layerLink: _layerLink,
              width: box.size.width,
              items: widget.items,
              itemLabelExtractor: widget.itemLabelExtractor,
              glass: glass,
              style: widget.style,
              onSelected: _handleSelection,
              selectedValue: widget.value,
              enableSearch: widget.enableSearch,
              searchMinItems: widget.searchMinItems,
              itemFontSize: widget.itemFontSize,
              itemHeight: widget.itemHeight,
              visibleItemCount: widget.visibleItemCount,
              displayMode: widget.displayMode,
              itemEnabled: widget.itemEnabled,
              sortMode: widget.sortMode,
              showItemNumbers: widget.showItemNumbers,
              forcedOpenUp: _openUp,
              animationType: widget.animationType,
            ),
          ),
        ],
      ),
    );

    Overlay.of(context, rootOverlay: true).insert(_overlayEntry!);

    _focusNode.requestFocus();

    setState(() {
      _isOpen = true;
    });
  }

  // ==========================================================================
  // FERMETURE DROPDOWN
  // ==========================================================================

  void _closeDropdown() {
    if (!_isOpen) {
      return;
    }

    _overlayEntry?.remove();
    _overlayEntry = null;

    _focusNode.unfocus();

    if (mounted) {
      setState(() {
        _isOpen = false;
      });
    }
  }

  // ==========================================================================
  // TOGGLE
  // ==========================================================================

  void _toggleDropdown() {
    if (!widget.style.enabled) {
      return;
    }

    if (_isOpen) {
      _closeDropdown();
    } else {
      _openDropdown();
    }
  }

  // ==========================================================================
  // SÉLECTION
  // ==========================================================================

  void _handleSelection(T? value) {
    // Une nouvelle sélection constitue une nouvelle interaction.
    if (_validationWasReset) {
      setState(() {
        _validationWasReset = false;
      });
    }

    widget.onChanged?.call(value);

    if (widget.closeOnSelect) {
      _closeDropdown();
    }
  }

  // ==========================================================================
  // EFFACEMENT
  // ==========================================================================

  void _clearSelection() {
    if (!widget.allowClear ||
        widget.value == null ||
        !widget.style.enabled) {
      return;
    }

    if (_validationWasReset) {
      setState(() {
        _validationWasReset = false;
      });
    }

    widget.onChanged?.call(null);
    _closeDropdown();
  }

  // ==========================================================================
  // LARGEUR
  // ==========================================================================

  double _resolveWidth(
    BoxConstraints constraints,
    BuildContext context,
  ) {
    final double availableWidth = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : MediaQuery.sizeOf(context).width;

    if (!availableWidth.isFinite || availableWidth <= 0.0) {
      return 1.0;
    }

    if (!widget.width.isFinite || widget.width <= 0.0) {
      return availableWidth;
    }

    return widget.width.clamp(1.0, availableWidth);
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final glass = GlassLayoutScope.of(context);
    final style = widget.style;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double resolvedWidth = _resolveWidth(
          constraints,
          context,
        );

        return _buildField(
          context: context,
          glass: glass,
          style: style,
          resolvedWidth: resolvedWidth,
        );
      },
    );
  }

  // ==========================================================================
  // FIELD
  // ==========================================================================

  Widget _buildField({
    required BuildContext context,
    required dynamic glass,
    required dynamic style,
    required double resolvedWidth,
  }) {
    final decoration = glass.inputDecoration(
      hasError: _hasError,
      isFocused: _isOpen,
    );

    final stateStyle = GlassInputStateStyle.resolve(
      decoration: decoration,
      hasError: _hasError,
      hasSuccess: _hasSuccess,
      isFocused: _isOpen,
      isHovered: _isHovered,
      enabled: style.enabled,
    );

    final double baseFontSize = style.fontSize <= 0.0
        ? 1.0
        : style.fontSize;

    final double textScaleFactor =
        MediaQuery.textScalerOf(context).scale(baseFontSize) /
        baseFontSize;

    final double effectiveTextScale =
        textScaleFactor.clamp(0.5, 3.0).toDouble();

    final geo = GlassLayoutCalibrator(
      fieldHeight: style.fieldHeight,
      fontSize: style.fontSize,
      hasPrefixIcon: widget.prefixIcon != null,
      textScaleFactor: effectiveTextScale,
      textOffsetY: style.textOffsetY,
      hintOffsetY: style.hintOffsetY,
      textOffsetX: style.textOffsetX,
    );

    final bool hasValue = widget.value != null;
    final bool isFloating = _isOpen || hasValue;

    final String displayLabel = hasValue
        ? widget.itemLabelExtractor(widget.value as T)
        : '';

    final double bubble = GlassInputUtils.bubbleSize(
      fieldHeight: style.fieldHeight,
    );

    final GlassEffects baseEffects =
        GlassEffects.fromTheme(glass.palette);

    final GlassEffects effectiveEffects = baseEffects.copyWith(
      bgBlur: style.enableBlur ? style.blur : 0,
      blur: style.enableBlur ? style.blur : 0,
      bgNoise: 0,
      noise: 0,
      surfaceOpacity: stateStyle.backgroundOpacity,
      enableBorder: style.enableBorder,
      borderRadius: style.borderRadius,
      borderOpacity: style.borderOpacity,
      borderWidth: style.borderWidth,
      enableShadow:
          style.enableShadow && stateStyle.isActive,
      shadowOpacity: style.shadowOpacity,
      shadowBlur: style.shadowBlur,
      shadowOffsetY: style.shadowOffsetY,
    );

    final BorderRadius borderRadius =
        BorderRadius.circular(style.borderRadius);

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
      cursor: style.enabled
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      child: SizedBox(
        width: resolvedWidth,
        height: style.fieldHeight,
        child: Row(
          children: [
            if (widget.prefixIcon != null) ...[
              context.buildInputIcon(
                icon: widget.prefixIcon!,
                isActive: stateStyle.isActive,
                enabled: style.enabled,
                bubbleRatio: geo.isVeryCompact ? 0.70 : 0.65,
                fieldHeight: style.fieldHeight,
                color: stateStyle.iconColor,
                onTap: _toggleDropdown,
              ),
              SizedBox(width: bubble * 0.25),
            ],
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _toggleDropdown,
                child: geo.alignAndTranslateStaticText(
                  hasValue: hasValue,
                  child: Text(
                    hasValue ? displayLabel : widget.hintText,
                    style: TextStyle(
                      color: hasValue
                          ? stateStyle.textColor
                          : stateStyle.hintColor,
                      fontSize: baseFontSize,
                      fontWeight: decoration.fontWeight,
                      height: 1.0,
                      leadingDistribution:
                          TextLeadingDistribution.even,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
            if (widget.allowClear && hasValue)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _clearSelection,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4.0,
                  ),
                  child: Icon(
                    Icons.clear_rounded,
                    size: 20.0,
                    color: stateStyle.iconColor,
                  ),
                ),
              ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _toggleDropdown,
              child: AnimatedRotation(
                duration: const Duration(milliseconds: 200),
                turns: _isOpen ? 0.5 : 0.0,
                child: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 22.0,
                  color: stateStyle.iconColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return CompositedTransformTarget(
      link: _layerLink,
      child: Container(
        key: _fieldKey,
        child: GlassFieldNotchWrapper(
          label: widget.label,
          isFloating: isFloating,
          inputStyle: stateStyle,
          enabled: style.enabled,
          fieldHeight: style.fieldHeight,
          fontSize: baseFontSize,
          borderRadius: borderRadius,
          decoration: decoration,
          geo: geo,
          style: glass.effectiveGlassStyle,
          effects: effectiveEffects,
          shape: GlassShapeType.squareRounded,
          width: resolvedWidth,
          helperText: _hasError
              ? 'Veuillez sélectionner un élément.'
              : null,
          child: fieldContent,
        ),
      ),
    );
  }
}