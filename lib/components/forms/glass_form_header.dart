import 'package:flutter/material.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';

class GlassFormHeader extends StatelessWidget {
  final double? height;
  final String? title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget>? trailingActions;
  final GlassLayoutContext glass;
  final double opacity;
  final Color? backgroundColor;
  final Gradient? gradient;
  final BorderRadius? borderRadius;

  const GlassFormHeader({
    super.key,
    this.height,
    this.title,
    this.subtitle,
    this.leading,
    this.trailingActions,
    required this.glass,
    this.opacity = 1.0,
    this.backgroundColor,
    this.gradient,
    this.borderRadius,
  });

  @override
Widget build(BuildContext context) {
  final isMobile = GlassLayoutScope.of(context).isMobile;
  final hasText = title != null || subtitle != null;

  final double bubbleSize = isMobile ? 36 : 48;
  final double bubbleIconSize = isMobile ? 20 : 26;
  final double titleSize = isMobile ? 15.0 : 20.0;
  final double subtitleSize = isMobile ? 11.5 : 13.0;

  Widget leftBubble = leading != null
      ? Container(
          width: bubbleSize,
          height: bubbleSize,
          decoration: BoxDecoration(
            color: glass.palette.primary.withValues(alpha: 0.15),
            gradient: LinearGradient(
              colors: [glass.palette.primary.withValues(alpha: 0.25), glass.palette.primary.withValues(alpha: 0.08)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
            border: Border.all(color: glass.palette.primary.withValues(alpha: 0.2)),
            boxShadow: [BoxShadow(color: glass.palette.primary.withValues(alpha: 0.2), blurRadius: 12)],
          ),
          child: IconTheme(data: IconThemeData(color: glass.palette.primary, size: bubbleIconSize), child: leading!),
        )
      : const SizedBox.shrink();

  // CONTENU TOUJOURS CENTRÉ
  Widget centerTitle = hasText
      ? Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center, // FIX: toujours center
            children: [
              if (title != null)
                Text(title!, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: glass.palette.textPrimary, fontSize: titleSize, fontWeight: FontWeight.w700, height: 1.2, letterSpacing: -0.2)),
              if (title != null && subtitle != null) SizedBox(height: isMobile ? 2 : 4),
              if (subtitle != null)
                Text(subtitle!, textAlign: TextAlign.center, maxLines: isMobile ? 1 : 2, overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: glass.palette.textSecondary, fontSize: subtitleSize, height: 1.3)),
            ],
          ),
        )
      : const Spacer();

  return Opacity(
    opacity: opacity.clamp(0.0, 1.0),
    child: Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(color: backgroundColor, gradient: gradient, borderRadius: borderRadius),
      alignment: height != null ? Alignment.center : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (leading != null) ...[leftBubble, SizedBox(width: isMobile ? 10 : 14)],
          centerTitle,
          if (trailingActions != null) ...[SizedBox(width: isMobile ? 8 : 12), Row(mainAxisSize: MainAxisSize.min, children: trailingActions!)],
          // Équilibrage pour garder le centre parfait quand icône à gauche et pas d'actions à droite
          if (leading != null && trailingActions == null) SizedBox(width: bubbleSize + (isMobile ? 10 : 14)),
        ],
      ),
    ),
  );
}
}