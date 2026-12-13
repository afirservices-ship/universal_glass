
import 'package:flutter/material.dart';

import 'package:universal_glass/components/cards/core/card_visual_config.dart';

/// ============================================================================
/// CARD PLAY RENDERER
/// ============================================================================
///
/// Construit le bouton circulaire de l'action principale.
///
/// L'icône, les couleurs, la taille et la bordure sont personnalisables.
class CardPlayRenderer {
  const CardPlayRenderer._();

  static Widget build({
    required VoidCallback? onTap,
    required CardVisualConfig config,
    double size = 44,
    bool enabled = true,
  }) {
    final Color backgroundColor =
        config.backgroundColor ?? Colors.black.withValues(alpha: 0.30);

    final Color foregroundColor =
        config.foregroundColor ?? Colors.white;

    final double buttonSize = size;

    return Center(
      child: Material(
        color: backgroundColor,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: enabled ? onTap : null,
          child: Container(
            width: buttonSize,
            height: buttonSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: config.borderColor ??
                    Colors.white.withValues(alpha: 0.80),
                width: 1.4,
              ),
            ),
            child: Icon(
              config.icon ?? Icons.play_arrow_rounded,
              size: config.iconSize ?? 30,
              color: foregroundColor,
            ),
          ),
        ),
      ),
    );
  }
}

