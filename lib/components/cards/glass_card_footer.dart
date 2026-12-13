import 'package:flutter/material.dart';

import 'package:universal_glass/core/layout/glass_layout_context.dart';

/// Pied de carte générique.
class GlassCardFooter extends StatelessWidget {
  const GlassCardFooter({
    super.key,
    required this.glass,
    required this.child,
    this.padding,
    this.alignment = Alignment.centerRight,
  });

  final GlassLayoutContext glass;

  final Widget child;

  final EdgeInsetsGeometry? padding;

  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final Widget content = Align(
      alignment: alignment,
      child: child,
    );

    if (padding == null) {
      return content;
    }

    return Padding(
      padding: padding!,
      child: content,
    );
  }
}