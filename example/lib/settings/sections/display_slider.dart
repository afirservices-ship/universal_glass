import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/previews/form/afir_slider.dart';

class DisplaySlider extends StatelessWidget {
  const DisplaySlider({
    super.key,
    required this.glass,
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.description,
    required this.onChanged,
    this.valueFormatter,
    this.valueParser,
  });

  final GlassLayoutContext glass;
  final String title;
  final double value;
  final double min;
  final double max;
  final double step;
  final String description;
  final ValueChanged<double> onChanged;
  final String Function(double value)? valueFormatter;
  final double? Function(String text)? valueParser;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontSize: glass.fontSize(14.0),
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: glass.spacing(4.0)),
        Text(
          description,
          style: TextStyle(
            color: Colors.white54,
            fontSize: glass.fontSize(11.0),
            height: 1.35,
          ),
        ),
        SizedBox(height: glass.spacing(5.0)),
        AfirSlider(
          value: value,
          min: min,
          max: max,
          step: step,
          showTicks: false,
          showValueInput: true,
          valueFormatter: valueFormatter,
          valueParser: valueParser,
          label: '',
          deferChanges: true,
          onChanged: onChanged,
          onChangeEnd: onChanged,
        ),
      ],
    );
  }
}