import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

class GlassSectionCard extends StatelessWidget {
  const GlassSectionCard({
    super.key,
    required this.title,
    this.subtitle,
    this.child,
    this.children,
    this.style = GlassStyle.opaqueMat,
    this.customGradient,
    this.padding = const EdgeInsets.all(16),
    this.icon,
  }) : assert(child != null || children != null, 'child ou children requis');

  final String title;
  final String? subtitle;
  final Widget? child;
  final List<Widget>? children;
  final GlassStyle style;
  final List<Color>? customGradient;
  final EdgeInsets padding;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return GlassSurfaceContainer(
      style: style,
      role: GlassSurfaceRole.card,
      customGradient: customGradient,
      padding: padding,
      backgroundOpacity: 1.0,
      disableBackdropEffects: false,
      transform: null, // IMPORTANT: plus de watch glassThemeProvider
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: subtitle != null ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Padding(
                  padding: EdgeInsets.only(top: subtitle != null ? 2 : 0),
                  child: Icon(icon, size: 18, color: Colors.white),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(subtitle!, style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12, fontWeight: FontWeight.w400)),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (child != null) child! else ...children!,
        ],
      ),
    );
  }
}