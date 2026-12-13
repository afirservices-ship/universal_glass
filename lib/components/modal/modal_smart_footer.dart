import 'package:flutter/material.dart';
import 'package:universal_glass/components/actions/glass_action.dart';
import 'package:universal_glass/components/grids/glass_grid_item_width.dart';
import 'package:universal_glass/utils/glass_footer_colors.dart';

typedef GlassActionWrapperBuilder = Widget Function(
  BuildContext context,
  Widget action,
  int index,
);

class AfirModalFooter extends StatelessWidget {
  final List<GlassAction> actions;
  final GlassActionWrapperBuilder? actionWrapperBuilder;
  final Alignment alignment;
  final double spacing;
  final double runSpacing;
  final GlassGridItemWidth itemWidth;
  final bool expandItems;

  final AfirModalFooterColor color;
  final Color? backgroundColor;
  final double backgroundOpacity;
  final List<Color>? gradientColors;
  final Gradient? gradient;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry padding;

  // Hauteurs
  final double? height;
  final double? minHeight;
  final double? maxHeight;

  const AfirModalFooter({
    super.key,
    required this.actions,
    this.actionWrapperBuilder,
    this.alignment = Alignment.centerRight,
    this.spacing = 12.0,
    this.runSpacing = 8.0,
    this.itemWidth = GlassGridItemWidth.equal,
    this.expandItems = false,
    this.color = AfirModalFooterColor.dark,
    this.backgroundColor,
    this.backgroundOpacity = 0.92,
    this.gradientColors,
    this.gradient,
    this.borderRadius,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    this.height,
    this.minHeight = 56.0,
    this.maxHeight,
  });

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return const SizedBox.shrink();
    final bool isSingle = actions.length == 1;
    final double opacity = backgroundOpacity.clamp(0.0, 1.0).toDouble();

    Widget content = Container(
      width: double.infinity,
      height: height,
      decoration: _buildDecoration(opacity),
      child: Padding(
        padding: padding,
        child: AfirModalFooterActions(
          actions: _wrapped(context),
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

  List<Widget> _wrapped(BuildContext context) {
    return List.generate(actions.length, (i) {
      final w = actions[i];
      if (actionWrapperBuilder!= null) return actionWrapperBuilder!(context, w, i);
      return w;
    });
  }

  BoxDecoration _buildDecoration(double opacity) {
    return BoxDecoration(
      color: _resolveGradient(opacity) == null
        ? _resolveBackgroundColor().withValues(alpha: opacity)
          : null,
      gradient: _resolveGradient(opacity),
      borderRadius: borderRadius,
    );
  }

  Color _resolveBackgroundColor() {
    if (backgroundColor!= null) return backgroundColor!;
    if (gradientColors!= null && gradientColors!.isNotEmpty) return gradientColors!.first;
    return color.color;
  }

  Gradient? _resolveGradient(double opacity) {
    if (gradient!= null) return _applyOpacity(gradient!, opacity);
    if (gradientColors!= null && gradientColors!.length >= 2) {
      return LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [for (final c in gradientColors!) c.withValues(alpha: c.a * opacity)],
      );
    }
    return null;
  }

  Gradient _applyOpacity(Gradient g, double o) {
    if (o >= 1.0) return g;
    List<Color> withO(List<Color> cs) => [for (final c in cs) c.withValues(alpha: c.a * o)];
    if (g is LinearGradient) return LinearGradient(begin: g.begin, end: g.end, colors: withO(g.colors), stops: g.stops, tileMode: g.tileMode, transform: g.transform);
    if (g is RadialGradient) return RadialGradient(center: g.center, radius: g.radius, colors: withO(g.colors), stops: g.stops, tileMode: g.tileMode, focal: g.focal, focalRadius: g.focalRadius, transform: g.transform);
    if (g is SweepGradient) return SweepGradient(center: g.center, startAngle: g.startAngle, endAngle: g.endAngle, colors: withO(g.colors), stops: g.stops, tileMode: g.tileMode, transform: g.transform);
    return g;
  }
}

class AfirModalFooterActions extends StatelessWidget {
  final List<Widget> actions;
  final Alignment alignment;
  final double spacing;
  final double runSpacing;
  final GlassGridItemWidth itemWidth;
  final bool expandItems;

  const AfirModalFooterActions({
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
      return Row(
        children: [
          for (int i = 0; i < actions.length; i++)...[
            if (i > 0) SizedBox(width: spacing),
            Expanded(child: actions[i]),
          ],
        ],
      );
    }
    return Align(
      alignment: alignment,
      child: Wrap(
        alignment: alignment == Alignment.centerLeft? WrapAlignment.start : alignment == Alignment.center? WrapAlignment.center : WrapAlignment.end,
        spacing: spacing,
        runSpacing: runSpacing,
        children: actions,
      ),
    );
  }
}