import 'package:flutter/material.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';

import '../../enums/glass_enums.dart';

class GlassSliderValueInput extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final double width;
  final Color activeColor;
  final Color textColor;
  final Color? backgroundColor;
  final double borderRadius;
  final VoidCallback? onEditingStarted;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmitted;
  final VoidCallback? onFocusLost;
  final bool enabled;
  final double fontSize;
  final double borderWidth;
  final double focusedBorderWidth;
  final double backgroundOpacity;
  final double borderOpacity;
  final double focusedBorderOpacity;
  final GlassControlTransform transform;
  final GlassStyle? style;
  final bool isDragging;

  const GlassSliderValueInput({
    required this.controller,
    required this.focusNode,
    required this.width,
    required this.activeColor,
    required this.textColor,
    required this.transform,
    this.style,
    this.backgroundColor,
    this.borderRadius = 8.0,
    this.onEditingStarted,
    this.onChanged,
    this.onSubmitted,
    this.onFocusLost,
    this.enabled = true,
    this.fontSize = 13.0,
    this.borderWidth = 1.0,
    this.focusedBorderWidth = 1.25,
    this.backgroundOpacity = 0.08,
    this.borderOpacity = 0.30,
    this.focusedBorderOpacity = 0.90,
    this.isDragging = false,
    super.key,
  });

  @override
  State<GlassSliderValueInput> createState() => _GlassSliderValueInputState();
}

class _GlassSliderValueInputState extends State<GlassSliderValueInput> {
  bool _hovered = false;
  bool _focused = false;

  bool _isAqua(GlassStyle? s) {
    if (s == null) {
      return true;
    }

    return s == GlassStyle.transparentAqua ||
        s == GlassStyle.solidAqua;
  }

  @override
  void initState() {
    super.initState();

    _focused = widget.focusNode.hasFocus;
    widget.focusNode.addListener(_handleFocusChanged);
  }

  @override
  void didUpdateWidget(covariant GlassSliderValueInput oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!identical(oldWidget.focusNode, widget.focusNode)) {
      oldWidget.focusNode.removeListener(_handleFocusChanged);

      _focused = widget.focusNode.hasFocus;
      widget.focusNode.addListener(_handleFocusChanged);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_handleFocusChanged);
    super.dispose();
  }

  void _handleFocusChanged() {
    final bool focused = widget.focusNode.hasFocus;

    if (_focused == focused) {
      return;
    }

    setState(() {
      _focused = focused;
    });

    if (focused) {
      widget.onEditingStarted?.call();
    } else {
      widget.onFocusLost?.call();
    }
  }

  void _handleTap() {
    if (!widget.enabled) {
      return;
    }

    if (!widget.focusNode.hasFocus) {
      widget.focusNode.requestFocus();
    }

    widget.onEditingStarted?.call();
  }

  Color _resolveBackgroundColor(bool isAquaStyle) {
    if (widget.backgroundColor != null) {
      return widget.backgroundColor!;
    }

    final double opacity = _focused
        ? 0.18
        : _hovered
            ? 0.14
            : widget.backgroundOpacity;

    if (isAquaStyle) {
      return Colors.white.withValues(
        alpha: opacity.clamp(0.0, 1.0),
      );
    }

    return widget.activeColor.withValues(
      alpha: opacity.clamp(0.0, 1.0),
    );
  }

  Color _resolveBorderColor(bool isAquaStyle) {
    final double opacity = _focused
        ? widget.focusedBorderOpacity
        : _hovered
            ? widget.focusedBorderOpacity * 0.70
            : widget.borderOpacity;

    if (isAquaStyle) {
      return Colors.white.withValues(
        alpha: opacity.clamp(0.0, 1.0),
      );
    }

    return widget.activeColor.withValues(
      alpha: opacity.clamp(0.0, 1.0),
    );
  }

  double _resolveBorderWidth() {
    return _focused
        ? widget.focusedBorderWidth
        : widget.borderWidth;
  }

  @override
  Widget build(BuildContext context) {
    final bool isAquaStyle = _isAqua(widget.style);

    final GlassControlTransform effectiveTransform =
        widget.transform.copyWithPressed(
      _focused || widget.isDragging,
    );

    final Color backgroundColor =
        _resolveBackgroundColor(isAquaStyle);

    final Color borderColor =
        _resolveBorderColor(isAquaStyle);

    final BoxDecoration baseDeco = BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(widget.borderRadius),
      border: Border.all(
        color: borderColor,
        width: _resolveBorderWidth(),
      ),
      boxShadow: _focused
          ? [
              BoxShadow(
                color: widget.activeColor.withValues(
                  alpha: isAquaStyle ? 0.10 : 0.14,
                ),
                blurRadius: 8.0,
              ),
            ]
          : const [],
    );

    final BoxDecoration withTransform =
        effectiveTransform.decorate(
      baseDeco,
      widget.activeColor,
      backgroundColor,
    );

    final BoxDecoration finalDeco = withTransform.copyWith(
      borderRadius: BorderRadius.circular(widget.borderRadius),
    );

    return MouseRegion(
      cursor: widget.enabled
          ? SystemMouseCursors.text
          : SystemMouseCursors.basic,
      onEnter: widget.enabled
          ? (_) {
              if (!_hovered) {
                setState(() {
                  _hovered = true;
                });
              }
            }
          : null,
      onExit: widget.enabled
          ? (_) {
              if (_hovered) {
                setState(() {
                  _hovered = false;
                });
              }
            }
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        width: widget.width,
        height: 30.0,
        decoration: finalDeco,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(
            (widget.borderRadius - 1.0)
                .clamp(0.0, double.infinity),
          ),
          child: SizedBox(
            width: widget.width,
            height: 30.0,
            child: TextField(
              controller: widget.controller,
              focusNode: widget.focusNode,
              enabled: widget.enabled,
              textAlign: TextAlign.center,
              textAlignVertical: TextAlignVertical.center,
              textInputAction: TextInputAction.done,

              // IMPORTANT :
              // Le champ accepte désormais n'importe quel format :
              // nombre, %, devise, unité, espace, symbole, etc.
              keyboardType: TextInputType.text,

              cursorColor: widget.activeColor,
              style: TextStyle(
                color: widget.textColor,
                fontSize: widget.fontSize,
                fontWeight: FontWeight.w500,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              onTap: _handleTap,
              onChanged: widget.onChanged,
              onSubmitted: (_) {
                widget.onSubmitted?.call();
              },
            ),
          ),
        ),
      ),
    );
  }
}