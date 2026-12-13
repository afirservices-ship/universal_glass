// file: src/components/form/internals/glass_form_header.dart
import 'package:flutter/material.dart';

class GlassFormHeader extends StatelessWidget {
  final Widget header;

  const GlassFormHeader({super.key, required this.header});

  @override
  Widget build(BuildContext context) {
    return Align(alignment: Alignment.centerLeft, child: header);
  }
}
