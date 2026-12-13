import 'package:flutter/material.dart';
import 'package:universal_glass/components/actions/glass_action.dart';
import 'package:universal_glass/components/grids/glass_grid_item_width.dart';
import 'package:universal_glass/utils/glass_footer_colors.dart';

class GlassWizardFooter extends StatelessWidget {
  final List<GlassAction> actions;
  final Alignment alignment;
  final double spacing;
  final double runSpacing;
  final GlassGridItemWidth itemWidth;
  final bool expandItems;
  final GlassWizardFooterColor color;
  final Color? backgroundColor;
  final Gradient? gradient;
  final double backgroundOpacity;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry padding;

  // Hauteurs
  final double? height;
  final double? minHeight;
  final double? maxHeight;

  const GlassWizardFooter({
    super.key,
    required this.actions,
    this.alignment = Alignment.centerRight,
    this.spacing = 12.0,
    this.runSpacing = 8.0,
    this.itemWidth = GlassGridItemWidth.equal,
    this.expandItems = false,
    this.color = GlassWizardFooterColor.dark,
    this.backgroundColor,
    this.gradient,
    this.backgroundOpacity = 0.92,
    this.borderRadius,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    this.height,
    this.minHeight = 56.0,
    this.maxHeight,
  });

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return const SizedBox.shrink();
    final isSingle = actions.length == 1;
    final opacity = backgroundOpacity.clamp(0.0, 1.0).toDouble();

    Widget content = Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: gradient == null? _resolveBackgroundColor().withValues(alpha: opacity) : null,
        gradient: _resolveGradient(opacity),
        borderRadius: borderRadius,
      ),
      child: Padding(
        padding: padding,
        child: GlassWizardFooterActions(
          actions: actions,
          alignment: isSingle? Alignment.center : alignment,
          spacing: spacing,
          runSpacing: runSpacing,
          itemWidth: isSingle? GlassGridItemWidth.fill : itemWidth,
          expandItems: isSingle || expandItems,
        ),
      ),
    );

    if (minHeight!= null || maxHeight!= null) {
      content = ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: height?? minHeight?? 0,
          maxHeight: maxHeight?? double.infinity,
        ),
        child: content,
      );
    }

    return content;
  }

  Color _resolveBackgroundColor() => backgroundColor?? color.color;

  Gradient? _resolveGradient(double opacity) {
    if (gradient == null) return null;
    if (opacity >= 1.0) return gradient;
    return _applyGradientOpacity(gradient!, opacity);
  }

  Gradient _applyGradientOpacity(Gradient source, double opacity) {
    List<Color> withO(List<Color> cs) => [for (final c in cs) c.withValues(alpha: c.a * opacity)];
    if (source is LinearGradient) {
      return LinearGradient(begin: source.begin, end: source.end, colors: withO(source.colors), stops: source.stops, tileMode: source.tileMode, transform: source.transform);
    }
    if (source is RadialGradient) {
      return RadialGradient(center: source.center, radius: source.radius, colors: withO(source.colors), stops: source.stops, tileMode: source.tileMode, focal: source.focal, focalRadius: source.focalRadius, transform: source.transform);
    }
    if (source is SweepGradient) {
      return SweepGradient(center: source.center, startAngle: source.startAngle, endAngle: source.endAngle, colors: withO(source.colors), stops: source.stops, tileMode: source.tileMode, transform: source.transform);
    }
    return source;
  }
}

class GlassWizardFooterActions extends StatelessWidget {
  final List<GlassAction> actions;
  final Alignment alignment;
  final double spacing;
  final double runSpacing;
  final GlassGridItemWidth itemWidth;
  final bool expandItems;

  const GlassWizardFooterActions({
    super.key,
    required this.actions,
    required this.alignment,
    required this.spacing,
    required this.runSpacing,
    required this.itemWidth,
    required this.expandItems,
  });

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return const SizedBox.shrink();
    if (itemWidth.isEqual) {
      return Row(children: [
        for (int i = 0; i < actions.length; i++)...[
          if (i > 0) SizedBox(width: spacing),
          Expanded(child: actions[i]),
        ],
      ]);
    }
    return Align(
      alignment: alignment,
      child: Wrap(
        alignment: alignment == Alignment.centerLeft? WrapAlignment.start : alignment == Alignment.center? WrapAlignment.center : WrapAlignment.end,
        spacing: spacing,
        runSpacing: runSpacing,
        children: [for (final a in actions) _resolveWidth(a)],
      ),
    );
  }

  Widget _resolveWidth(GlassAction action) {
    if (itemWidth.isFill) return SizedBox(width: double.infinity, child: action);
    if (itemWidth.isContent) return action;
    if (itemWidth.isFixed) {
      final w = itemWidth.fixedWidth;
      if (w!= null) return SizedBox(width: w, child: action);
    }
    return action;
  }
}