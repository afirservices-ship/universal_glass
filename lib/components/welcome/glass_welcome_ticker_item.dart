import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:universal_glass/components/welcome/glass_welcome_models.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';

/// Élément individuel du bandeau défilant.
class GlassWelcomeTickerItem extends StatelessWidget {
  const GlassWelcomeTickerItem({
    super.key,
    required this.data,
    required this.glass,
    required this.accent,
    this.showSeparator = true,
  });

  final GlassWelcomeTickerItemData data;
  final GlassLayoutContext glass;
  final Color accent;
  final bool showSeparator;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: glass.spacing(10.0),
          ),
          child: Text(
            data.label,
            style: TextStyle(
              color: accent.withValues(alpha: 0.52),
              fontSize: glass.fontSize(9.0),
              fontWeight: FontWeight.w700,
              letterSpacing: glass.fontSize(1.2),
            ),
          ),
        ),

        if (showSeparator)
          Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: glass.size(4.0),
              height: glass.size(4.0),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.42),
                borderRadius: BorderRadius.circular(1.0),
              ),
            ),
          ),
      ],
    );
  }
}