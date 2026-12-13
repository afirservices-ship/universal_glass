import 'package:flutter/material.dart';

import 'package:universal_glass/core/layout/glass_layout_context.dart';

/// Séparateur lumineux animé de [GlassWelcomeCard].
class GlassWelcomeSeparator extends StatelessWidget {
  const GlassWelcomeSeparator({
    super.key,
    required this.glass,
    required this.accent,
    required this.animation,
  });

  final GlassLayoutContext glass;
  final Color accent;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (BuildContext context, Widget? child) {
        final double value = animation.value;

        return SizedBox(
          height: 1.0,
          child: Stack(
            children: [
              // =================================================================
              // LIGNE PRINCIPALE
              // =================================================================

              Positioned.fill(
                child: Container(
                  color: accent.withValues(alpha: 0.08),
                ),
              ),

              // =================================================================
              // LUMIÈRE MOBILE
              // =================================================================

              FractionallySizedBox(
                widthFactor: 0.22,
                alignment: Alignment(
                  -1.0 + (value * 2.0),
                  0.0,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        accent.withValues(alpha: 0.0),
                        accent.withValues(alpha: 0.55),
                        accent.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}