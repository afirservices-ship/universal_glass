import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/components/sliders/glass_slider_tooltip.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/provider/glass_theme_provider.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';

import '../../enums/glass_enums.dart';
import 'glass_slider_ticks.dart';
import 'glass_slider_track.dart';
import 'glass_slider_value_input.dart';

class UniversalGlassSlider extends ConsumerStatefulWidget {
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  /// Called when a deferred drag is finished.
  final ValueChanged<double>? onChangeEnd;

  /// When true, [onChanged] is not called during drag.
  ///
  /// The slider moves locally and the final value is emitted through
  /// [onChangeEnd] when the drag ends.
  ///
  /// This is useful for sliders that modify the layout in which they
  /// are displayed, such as global display settings.
  final bool deferChanges;

  final GlassSliderTooltipShape tooltipShape;
  final GlassControlTransform? transform;
  final GlassStyle? style;

  final String label;
  final bool showTicks;
  final GlassSliderTickMark tickMark;
  final bool showValueInput;

  final double valueInputWidth;
  final int decimalPlaces;
  final double? step;

  /// Converts the internal numeric value into the displayed text.
  final String Function(double value)? valueFormatter;

  /// Converts the text entered by the user into the internal numeric value.
  final double? Function(String text)? valueParser;

  const UniversalGlassSlider({
    required this.value,
    required this.onChanged,
    this.onChangeEnd,
    this.deferChanges = false,
    this.min = 0,
    this.max = 100,
    this.tooltipShape = GlassSliderTooltipShape.rectangular,
    this.transform,
    this.style,
    this.label = '',
    this.showTicks = true,
    this.tickMark = GlassSliderTickMark.none,
    this.showValueInput = false,
    this.valueInputWidth = 64,
    this.decimalPlaces = 1,
    this.step,
    this.valueFormatter,
    this.valueParser,
    super.key,
  });

  @override
  ConsumerState<UniversalGlassSlider> createState() =>
      _UniversalGlassSliderState();
}

class _UniversalGlassSliderState
    extends ConsumerState<UniversalGlassSlider> {
  static const double _thumbSize = 32.0;
  static const double _trackHeight = 2.0;
  static const double _sliderHeight = 32.0;
  static const int _divisionCount = 5;
  static const double _valueEpsilon = 0.000001;

  late final TextEditingController _valueController;
  late final FocusNode _valueFocusNode;

  bool _dragging = false;
  bool _hover = false;
  bool _editingValue = false;

  double _dragOffset = 0.0;
  double? _dragValue;

  /// Last value explicitly committed through the value input.
  ///
  /// This prevents a parent rebuild from immediately replacing the user's
  /// submitted value with a stale external value.
  double? _lastCommittedInputValue;

  double get _range =>
      (widget.max - widget.min) <= 0.0
          ? 1.0
          : widget.max - widget.min;

  int get _effectiveDecimalPlaces =>
      widget.decimalPlaces.clamp(0, 10);

  double get _currentValue {
    final double value = _dragValue ?? widget.value;

    if (!value.isFinite) {
      return widget.min;
    }

    return value.clamp(widget.min, widget.max).toDouble();
  }

  double _toPercent(double value) {
    return ((value - widget.min) / _range)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  double _toValue(double percent) {
    return widget.min +
        percent.clamp(0.0, 1.0).toDouble() * _range;
  }

  String _formatValue(double value) {
    final double safe =
        value.clamp(widget.min, widget.max).toDouble();

    final String Function(double value)? formatter =
        widget.valueFormatter;

    if (formatter != null) {
      return formatter(safe);
    }

    if (_effectiveDecimalPlaces == 0) {
      return safe.round().toString();
    }

    return safe.toStringAsFixed(_effectiveDecimalPlaces);
  }

  double _applyDecimalPlaces(double value) {
    if (_effectiveDecimalPlaces == 0) {
      return value.roundToDouble();
    }

    double factor = 1.0;

    for (int i = 0; i < _effectiveDecimalPlaces; i++) {
      factor *= 10.0;
    }

    return (value * factor).roundToDouble() / factor;
  }

  double _applyStep(double value) {
    final double? step = widget.step;

    if (step == null || !step.isFinite || step <= 0.0) {
      return value;
    }

    return widget.min +
        ((value - widget.min) / step).roundToDouble() * step;
  }

  double _normalizeValue(double value) {
    double normalized =
        value.clamp(widget.min, widget.max).toDouble();

    normalized = _applyDecimalPlaces(normalized);
    normalized = _applyStep(normalized);

    return normalized.clamp(widget.min, widget.max).toDouble();
  }

  bool _sameValue(double first, double second) {
    return (first - second).abs() < _valueEpsilon;
  }

  void _syncValueController(
    double value, {
    bool force = false,
  }) {
    if (!widget.showValueInput) {
      return;
    }

    if (_editingValue && !force) {
      return;
    }

    final String formatted = _formatValue(value);

    if (_valueController.text == formatted) {
      return;
    }

    _valueController.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(
        offset: formatted.length,
      ),
    );
  }

  void _startEditingValue() {
    if (_editingValue) {
      return;
    }

    setState(() {
      _editingValue = true;
    });
  }

  double? _parseInputValue(String text) {
    final double? Function(String text)? parser =
        widget.valueParser;

    if (parser != null) {
      final double? parsed = parser(text);

      if (parsed == null || !parsed.isFinite) {
        return null;
      }

      return parsed;
    }

    final double? parsed = double.tryParse(
      text.trim().replaceAll(',', '.'),
    );

    if (parsed == null || !parsed.isFinite) {
      return null;
    }

    return parsed;
  }

  void _commitInputValue() {
    if (!_editingValue) {
      return;
    }

    final String text = _valueController.text.trim();

    if (text.isEmpty) {
      _editingValue = false;
      _lastCommittedInputValue = null;

      _syncValueController(
        widget.value,
        force: true,
      );
      return;
    }

    final double? parsed = _parseInputValue(text);

    if (parsed == null) {
      _editingValue = false;
      _lastCommittedInputValue = null;

      _syncValueController(
        widget.value,
        force: true,
      );
      return;
    }

    final double normalized = _normalizeValue(parsed);

    _editingValue = false;
    _dragValue = null;

    _lastCommittedInputValue = normalized;

    // IMPORTANT :
    // Send the value before any controller synchronization.
    widget.onChanged(normalized);

    // Keep exactly what the user committed visible immediately.
    _syncValueController(
      normalized,
      force: true,
    );
  }

  void _emitDragValue(double value) {
    if (widget.deferChanges) {
      setState(() {
        _dragValue = value;
      });
      return;
    }

    widget.onChanged(value);
  }

  void _updateValue(
    Offset localPosition,
    double width,
  ) {
    final double usableWidth = (width - _thumbSize)
        .clamp(1.0, double.infinity)
        .toDouble();

    final double percent =
        ((localPosition.dx -
                    _dragOffset -
                    _thumbSize / 2) /
                usableWidth)
            .clamp(0.0, 1.0)
            .toDouble();

    final double normalized = _normalizeValue(
      _toValue(percent),
    );

    _emitDragValue(normalized);
  }

  void _finishDrag() {
    if (!widget.deferChanges) {
      setState(() {
        _dragging = false;
      });
      return;
    }

    final double? finalValue = _dragValue;

    setState(() {
      _dragging = false;
      _dragValue = null;
    });

    if (finalValue != null) {
      _lastCommittedInputValue = null;
      widget.onChangeEnd?.call(finalValue);
    }
  }

  void _cancelDrag() {
    setState(() {
      _dragging = false;
      _dragValue = null;
    });
  }

  @override
  void initState() {
    super.initState();

    _valueController = TextEditingController(
      text: _formatValue(widget.value),
    );

    _valueFocusNode = FocusNode()
      ..addListener(_handleValueFocusChanged);
  }

  void _handleValueFocusChanged() {
    if (_valueFocusNode.hasFocus) {
      _startEditingValue();
    } else {
      _commitInputValue();
    }
  }

  @override
  void didUpdateWidget(
    covariant UniversalGlassSlider oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    final bool externalValueChanged =
        !_sameValue(oldWidget.value, widget.value);

    if (externalValueChanged) {
      final double externalValue =
          _normalizeValue(widget.value);

      final double? committedValue =
          _lastCommittedInputValue;

      if (committedValue != null) {
        if (_sameValue(
          externalValue,
          committedValue,
        )) {
          // The parent has confirmed the committed value.
          _lastCommittedInputValue = null;

          _syncValueController(
            externalValue,
            force: true,
          );
        } else {
          // Ignore the stale external value.
          _syncValueController(
            committedValue,
            force: true,
          );
        }
      } else {
        // Normal external update.
        _syncValueController(
          externalValue,
          force: false,
        );
      }
    }

    if (oldWidget.showValueInput && !widget.showValueInput) {
      _valueFocusNode.unfocus();
      _editingValue = false;
      _lastCommittedInputValue = null;
    }

    if (!oldWidget.showValueInput && widget.showValueInput) {
      _lastCommittedInputValue = null;

      _syncValueController(
        widget.value,
        force: true,
      );
    }

    // IMPORTANT :
    // A formatter change alone must NEVER overwrite the current
    // text input. This is particularly important for DisplaySection,
    // where the parent rebuilds frequently.
    //
    // The controller will naturally be synchronized when the actual
    // numeric value changes.
    if (oldWidget.deferChanges && !widget.deferChanges) {
      _dragValue = null;
    }
  }

  @override
  void dispose() {
    _valueFocusNode.removeListener(
      _handleValueFocusChanged,
    );
    _valueController.dispose();
    _valueFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final GlassLayoutContext glass =
        GlassLayoutScope.of(context);

    final palette = glass.palette;

    final themeState = ref.watch(glassThemeProvider);

    final GlassControlTransform baseTransform =
        widget.transform ?? themeState.defaultTransform;

    final GlassControlTransform effectiveTransform =
        baseTransform.copyWithPressed(_dragging);

    final GlassStyle effectiveStyle =
        widget.style ?? themeState.glassStyle;

    final bool isAqua =
        effectiveStyle == GlassStyle.transparentAqua ||
        effectiveStyle == GlassStyle.solidAqua;

    final Color activeColor = isAqua
        ? Colors.white.withValues(alpha: 0.9)
        : palette.primary;

    final Color trackColor = isAqua
        ? Colors.white.withValues(alpha: 0.25)
        : palette.primary.withValues(alpha: 0.25);

    final double displayedValue = _currentValue;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
          ),
          child: Row(
            children: <Widget>[
              if (widget.label.isNotEmpty) ...[
                Expanded(
                  child: Text(
                    widget.label.toUpperCase(),
                    style: TextStyle(
                      color: palette.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w300,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ] else ...[
                const Spacer(),
              ],
              if (widget.showValueInput) ...[
                GlassSliderValueInput(
                  controller: _valueController,
                  focusNode: _valueFocusNode,
                  width: widget.valueInputWidth,
                  activeColor: activeColor,
                  textColor: palette.textPrimary,
                  transform: effectiveTransform,
                  onEditingStarted: _startEditingValue,
                  onChanged: (_) => _startEditingValue(),
                  onSubmitted: _commitInputValue,
                ),
              ] else ...[
                Text(
                  _formatValue(displayedValue),
                  style: TextStyle(
                    color: activeColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    height: 1,
                  ),
                ),
              ],
            ],
          ),
        ),
        MouseRegion(
          cursor: _dragging
              ? SystemMouseCursors.grabbing
              : SystemMouseCursors.click,
          onEnter: (_) {
            if (!_hover) {
              setState(() {
                _hover = true;
              });
            }
          },
          onExit: (_) {
            if (_hover) {
              setState(() {
                _hover = false;
              });
            }
          },
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double width = constraints.maxWidth.isFinite
                  ? constraints.maxWidth
                  : MediaQuery.of(context).size.width;

              if (width <= 0.0) {
                return const SizedBox(
                  height: _sliderHeight,
                );
              }

              final double percent =
                  _toPercent(displayedValue);

              final double usableWidth = (width - _thumbSize)
                  .clamp(1.0, double.infinity)
                  .toDouble();

              final double thumbLeft =
                  percent * usableWidth;

              final double thumbCenter =
                  thumbLeft + _thumbSize / 2;

              final double activeTrackWidth =
                  (thumbCenter - _thumbSize / 2)
                      .clamp(0.0, usableWidth)
                      .toDouble();

              return GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTapDown: (details) {
                  _dragOffset = 0.0;

                  _updateValue(
                    details.localPosition,
                    width,
                  );

                  if (widget.deferChanges) {
                    final double value = _currentValue;

                    _lastCommittedInputValue = null;

                    widget.onChangeEnd?.call(value);

                    setState(() {
                      _dragValue = null;
                    });
                  }
                },
                onHorizontalDragStart: (details) {
                  final bool grabbed =
                      details.localPosition.dx >= thumbLeft &&
                      details.localPosition.dx <=
                          thumbLeft + _thumbSize;

                  _dragOffset = grabbed
                      ? details.localPosition.dx - thumbCenter
                      : 0.0;

                  _lastCommittedInputValue = null;

                  setState(() {
                    _dragging = true;
                  });

                  _updateValue(
                    details.localPosition,
                    width,
                  );
                },
                onHorizontalDragUpdate: (details) {
                  _updateValue(
                    details.localPosition,
                    width,
                  );
                },
                onHorizontalDragEnd: (_) {
                  _finishDrag();
                },
                onHorizontalDragCancel: () {
                  _cancelDrag();
                },
                child: SizedBox(
                  height: _sliderHeight,
                  width: width,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      Positioned.fill(
                        child: GlassSliderTrack(
                          trackTop: 15,
                          trackHeight: _trackHeight,
                          thumbLeft: thumbLeft,
                          activeTrackWidth:
                              activeTrackWidth,
                          thumbOuterSize: _thumbSize,
                          thumbInnerSize: 10,
                          activeColor: activeColor,
                          trackColor: trackColor,
                          isDragging: _dragging,
                          tickMark: widget.tickMark,
                          tickPositions:
                              List<double>.generate(
                            _divisionCount + 1,
                            (int i) =>
                                i / _divisionCount,
                          ),
                          tickColor:
                              palette.textSecondary.withValues(
                            alpha: 0.9,
                          ),
                          transform: effectiveTransform,
                          style: effectiveStyle,
                        ),
                      ),
                      Positioned(
                        left: thumbCenter - 22,
                        top: -38,
                        child: GlassSliderTooltip(
                          value: _formatValue(
                            displayedValue,
                          ),
                          shape: widget.tooltipShape,
                          visible: _hover || _dragging,
                          activeColor: activeColor,
                          textColor: palette.textPrimary,
                          transform: effectiveTransform,
                          style: effectiveStyle,
                          isDragging: _dragging,
                          backgroundColor: null,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        if (widget.showTicks) ...[
          GlassSliderTicks(
            divisions: List<double>.generate(
              _divisionCount + 1,
              (int i) =>
                  widget.min +
                  i * _range / _divisionCount,
            ),
            valueFormatter: _formatValue,
            fontSize: 14,
            color: palette.textSecondary.withValues(
              alpha: 0.7,
            ),
            horizontalPadding: _thumbSize / 2,
          ),
        ],
      ],
    );
  }
}