import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

class AfirSlider extends StatelessWidget {
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  /// Called when a deferred drag is completed.
  ///
  /// This is useful when changing the value causes expensive global
  /// rebuilds, such as display/layout settings.
  final ValueChanged<double>? onChangeEnd;

  /// When true, [onChanged] is not called continuously during a drag.
  ///
  /// The slider thumb still moves locally and smoothly. The final value
  /// is sent through [onChangeEnd] when the drag ends.
  ///
  /// This is particularly useful for settings that modify the global
  /// layout while the slider itself is being dragged.
  final bool deferChanges;

  final String label;
  final bool showTicks;
  final GlassSliderTickMark tickMark;
  final bool showValueInput;

  final double valueInputWidth;
  final int decimalPlaces;
  final double? step;

  final GlassSliderTooltipShape tooltipShape;
  final GlassControlTransform? transform;
  final GlassStyle? style;

  /// Formats the internal numeric value for display in the value input.
  ///
  /// Example:
  /// `0.75` → `75%`
  final String Function(double value)? valueFormatter;

  /// Parses the text entered in the value input back into a numeric value.
  ///
  /// Example:
  /// `75%` → `0.75`
  final double? Function(String text)? valueParser;

  const AfirSlider({
    required this.value,
    required this.onChanged,
    this.onChangeEnd,
    this.deferChanges = false,
    this.min = 0,
    this.max = 100,
    this.label = '',
    this.showTicks = true,
    this.tickMark = GlassSliderTickMark.none,
    this.showValueInput = false,
    this.valueInputWidth = 64,
    this.decimalPlaces = 1,
    this.step,
    this.tooltipShape = GlassSliderTooltipShape.rectangular,
    this.transform,
    this.style,
    this.valueFormatter,
    this.valueParser,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final double eMin = min.isFinite ? min : 0.0;

    final double eMax =
        max.isFinite && max > eMin ? max : eMin + 1.0;

    final double eVal = value.isFinite
        ? value.clamp(eMin, eMax).toDouble()
        : eMin;

    final double eW = valueInputWidth.isFinite
        ? valueInputWidth.clamp(40.0, 300.0)
        : 64.0;

    final int eDec = decimalPlaces.clamp(0, 10);

    final double? eStep =
        step != null && step!.isFinite && step! > 0.0
            ? step
            : null;

    return UniversalGlassSlider(
      value: eVal,
      min: eMin,
      max: eMax,
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
      deferChanges: deferChanges,
      label: label,
      showTicks: showTicks,
      tickMark: tickMark,
      showValueInput: showValueInput,
      valueInputWidth: eW,
      decimalPlaces: eDec,
      step: eStep,
      tooltipShape: tooltipShape,
      transform: transform,
      style: style,
      valueFormatter: valueFormatter,
      valueParser: valueParser,
    );
  }
}