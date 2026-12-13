import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/components/inputs/fieldoutlined/glass_rich_controller.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/theme/glass_effects.dart';
import 'package:universal_glass/utils/glass_field_notch_wrapper.dart';
import 'package:universal_glass/utils/glass_input_state_style.dart';
import 'package:universal_glass/utils/glass_input_style.dart';
import 'package:universal_glass/utils/glass_layout_calibrator.dart';

import 'glass_rich_toolbar.dart';

class UniversalGlassRichTextField extends ConsumerStatefulWidget {
  final GlassRichController controller;
  final FocusNode focusNode;
  final String label;
  final String hintText;
  final GlassInputStyle style;
  final double width;
  final String? helperText;

  const UniversalGlassRichTextField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.label,
    required this.hintText,
    required this.style,
    this.width = double.infinity,
    this.helperText,
  });

  @override
  ConsumerState<UniversalGlassRichTextField> createState() => _RichState();
}

class _RichState extends ConsumerState<UniversalGlassRichTextField> {
  bool _isHovered = false;
  bool _isFocused = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocusChange);
    widget.controller.addListener(_onControllerChange);
    _isFocused = widget.focusNode.hasFocus;
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocusChange);
    widget.controller.removeListener(_onControllerChange);
    _scrollController.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    final bool hasFocus = widget.focusNode.hasFocus;
    if (mounted) setState(() => _isFocused = hasFocus);
    if (!hasFocus && widget.controller.autovalidateMode == AutovalidateMode.onUnfocus) {
      widget.controller.validateOnUnfocus();
    }
  }

  void _onControllerChange() { if (mounted) setState(() {}); }

  bool validate() => widget.controller.validate();
  void resetValidation() { widget.controller.resetValidation(); if (mounted) setState(() {}); }
  bool get isValid => widget.controller.isValid;

  // --- ACTIONS CLAVIER ---
  void _do(GlassRichType type) { widget.controller.apply(type); _onControllerChange(); }
  void _insert(String text) {
    final sel = widget.controller.selection;
    final start = sel.start < 0 ? widget.controller.text.length : sel.start;
    final end = sel.end < 0 ? start : sel.end;
    widget.controller.text = widget.controller.text.replaceRange(start, end, text);
    widget.controller.selection = TextSelection.collapsed(offset: start + text.length);
    _onControllerChange();
  }

  @override
  Widget build(BuildContext context) {
    final glassScope = GlassLayoutScope.of(context);
    final GlassInputStyle s = widget.style;
    final double baseFont = s.fontSize <= 0 ? 14.0 : s.fontSize;
    final double textScale = MediaQuery.textScalerOf(context).scale(baseFont) / baseFont;

    final GlassLayoutCalibrator geo = GlassLayoutCalibrator(
      fieldHeight: s.fieldHeight, fontSize: baseFont, hasPrefixIcon: false,
      textScaleFactor: textScale.clamp(0.5, 3.0), textOffsetY: s.textOffsetY,
      hintOffsetY: s.hintOffsetY, textOffsetX: s.textOffsetX,
    );

    final bool hasError = widget.controller.shouldShowError;
    final bool hasSuccess = widget.controller.shouldShowSuccess && !hasError;
    final decoration = glassScope.inputDecoration(hasError: hasError, isFocused: _isFocused);
    final inputStyle = GlassInputStateStyle.resolve(
      decoration: decoration, hasError: hasError, hasSuccess: hasSuccess,
      isFocused: _isFocused, isHovered: _isHovered, enabled: s.enabled,
    );
    final GlassEffects effects = GlassEffects.fromTheme(glassScope.palette).copyWith(
      bgBlur: s.blur, blur: s.blur, surfaceOpacity: inputStyle.backgroundOpacity, borderRadius: s.borderRadius,
    );
    final TextStyle baseTextStyle = TextStyle(
      color: inputStyle.textColor, fontSize: baseFont, fontWeight: decoration.fontWeight, height: 1.4, leadingDistribution: TextLeadingDistribution.even,
    );
    final bool isFloating = _isFocused || widget.controller.text.isNotEmpty;
    final String? displayedHelperText = widget.controller.shouldShowError ? widget.controller.errorText : widget.helperText;

    // Raccourcis clavier branchés sur le TextField
    final Map<ShortcutActivator, VoidCallback> shortcuts = {
      const SingleActivator(LogicalKeyboardKey.keyB, control: true): () => _do(GlassRichType.bold),
      const SingleActivator(LogicalKeyboardKey.keyI, control: true): () => _do(GlassRichType.italic),
      const SingleActivator(LogicalKeyboardKey.keyU, control: true): () => _do(GlassRichType.underline),
      const SingleActivator(LogicalKeyboardKey.keyB, control: true, shift: true): () => _do(GlassRichType.strike),
      const SingleActivator(LogicalKeyboardKey.keyL, control: true): () => _insert('• '),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GlassRichToolbar(controller: widget.controller, onChanged: _onControllerChange),
        const SizedBox(height: 10),
        MouseRegion(
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: GlassFieldNotchWrapper(
            label: widget.label, isFloating: isFloating, inputStyle: inputStyle, enabled: s.enabled,
            fieldHeight: s.fieldHeight * 3.5, fontSize: baseFont,
            borderRadius: BorderRadius.circular(s.borderRadius), decoration: decoration,
            geo: geo, style: glassScope.effectiveGlassStyle, effects: effects, shape: s.shape,
            width: widget.width, helperText: displayedHelperText,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: s.fieldHeight * 3, maxHeight: 220),
              child: SingleChildScrollView(
                controller: _scrollController,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    geo.contentPadding.left + geo.textOffsetX,
                    geo.contentPadding.top + geo.textOffsetY + 2.0,
                    geo.contentPadding.right, geo.contentPadding.bottom,
                  ),
                  child: CallbackShortcuts(
                    bindings: shortcuts,
                    child: TextField(
                      controller: widget.controller,
                      focusNode: widget.focusNode,
                      enabled: s.enabled,
                      maxLines: null,
                      minLines: 3,
                      cursorColor: inputStyle.borderColor,
                      cursorWidth: 1.5,
                      style: baseTextStyle,
                      decoration: InputDecoration(
                        border: InputBorder.none, isDense: true, isCollapsed: true,
                        contentPadding: EdgeInsets.zero,
                        hintText: widget.controller.text.isEmpty ? widget.hintText : null,
                        hintStyle: baseTextStyle.copyWith(color: inputStyle.hintColor),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}