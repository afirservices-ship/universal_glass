
import 'package:flutter/material.dart';

import 'package:universal_glass/components/cards/core/card_visual_config.dart';

/// ============================================================================
/// CARD BADGE RENDERER
/// ============================================================================
///
/// Construit les badges visuels de GenericCard.
///
/// L'animation reste gérée par le parent afin de préserver le comportement
/// actuel du badge DIRECT.
class CardBadgeRenderer {
  const CardBadgeRenderer._();

  /// Construit le contenu visuel d'un badge.
  static Widget build({
    required CardVisualConfig config,
    Color fallbackBackgroundColor = Colors.red,
    bool showIcon = true,
  }) {
    final Color backgroundColor =
        config.backgroundColor ?? fallbackBackgroundColor;

    final Color foregroundColor =
        config.foregroundColor ?? Colors.white;

    final List<BoxShadow> shadows = config.boxShadow ??
        <BoxShadow>[
          BoxShadow(
            color: backgroundColor.withValues(alpha: 0.35),
            blurRadius: 8,
          ),
        ];

    return Container(
      constraints: BoxConstraints(
        maxWidth: config.maxWidth ?? 180,
      ),
      padding: config.padding ??
          const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 6,
          ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(
          config.borderRadius ?? 20,
        ),
        border: config.borderColor != null
            ? Border.all(color: config.borderColor!)
            : null,
        boxShadow: shadows,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (showIcon && config.icon != null) ...<Widget>[
            Icon(
              config.icon,
              size: config.iconSize ?? 13,
              color: foregroundColor,
            ),
            const SizedBox(width: 3),
          ],
          Flexible(
            child: Text(
              config.label ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: foregroundColor,
                fontSize: config.fontSize ?? 10,
                fontWeight: config.fontWeight ?? FontWeight.w900,
                letterSpacing: config.letterSpacing ?? 0.7,
                fontFamily: config.fontFamily ?? 'Trebuchet MS',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

