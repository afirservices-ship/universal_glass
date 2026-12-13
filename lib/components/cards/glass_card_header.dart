import 'package:flutter/material.dart';

import 'package:universal_glass/core/layout/glass_layout_context.dart';

/// En-tête générique d'une [GlassCard].
///
/// L'en-tête reste volontairement simple afin de pouvoir être utilisé
/// aussi bien par une carte classique que par une carte métier.
class GlassCardHeader extends StatelessWidget {
  const GlassCardHeader({
    super.key,
    required this.glass,
    this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.padding,
  });

  final GlassLayoutContext glass;

  final String? title;

  final String? subtitle;

  final Widget? leading;

  final Widget? trailing;

  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final Widget content = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (leading != null) ...[
          leading!,
          SizedBox(width: glass.spacing(10.0)),
        ],
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null && title!.trim().isNotEmpty)
                Text(
                  title!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: glass.fontSize(16.0),
                    fontWeight: FontWeight.w600,
                    color: glass.palette.surface,
                  ),
                ),
              if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
                const SizedBox(height: 3.0),
                Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: glass.fontSize(13.0),
                    color: glass.palette.surfaceSecondary.withValues(alpha: 0.70),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[
          SizedBox(width: glass.spacing(10.0)),
          trailing!,
        ],
      ],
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