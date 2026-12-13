import 'package:flutter/material.dart';
import 'package:universal_glass/components/actions/glass_action.dart';
import 'package:universal_glass/components/grids/glass_grid_item_width.dart';
import 'package:universal_glass/utils/glass_footer_colors.dart';

typedef GlassActionWrapperBuilder = Widget Function(
  BuildContext context,
  Widget action,
  int index,
);

class GlassFormFooter extends StatelessWidget {
  final List<GlassAction> actions;
  final GlassActionWrapperBuilder? actionWrapperBuilder;
  final Alignment alignment;
  final double spacing;
  final double runSpacing;
  final GlassGridItemWidth itemWidth;
  final bool expandItems;
  final GlassFormFooterColor color;
  final Color? backgroundColor;
  final List<Color>? gradientColors;
  final Gradient? gradient;
  final double backgroundOpacity;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry padding;

  final double? height;
  final double? minHeight;
  final double? maxHeight;

  const GlassFormFooter({
    super.key,
    required this.actions,
    this.actionWrapperBuilder,
    this.alignment = Alignment.centerRight,
    this.spacing = 12.0,
    this.runSpacing = 8.0,
    this.itemWidth = GlassGridItemWidth.equal,
    this.expandItems = false,
    this.color = GlassFormFooterColor.dark,
    this.backgroundColor,
    this.gradientColors,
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
    final bool isSingle = actions.length == 1;
    final double opacity = backgroundOpacity.clamp(0.0, 1.0).toDouble();

    Widget content = Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: _resolveGradient(opacity) == null
        ? _resolveBackgroundColor().withValues(alpha: opacity)
            : null,
        gradient: _resolveGradient(opacity),
        borderRadius: borderRadius,
      ),
      child: Padding(
        padding: padding,
        child: GlassFormFooterActions(
          actions: _buildWrappedActions(context),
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

  List<Widget> _buildWrappedActions(BuildContext context) {
    return List.generate(actions.length, (i) {
      final w = actions[i];
      if (actionWrapperBuilder!= null) return actionWrapperBuilder!(context, w, i);
      return w;
    });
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

  Gradient _applyOpacity(Gradient source, double opacity) {
    if (opacity >= 1.0) return source;
    List<Color> withOpacity(List<Color> colors) =>
        [for (final c in colors) c.withValues(alpha: c.a * opacity)];
    if (source is LinearGradient) {
      return LinearGradient(
        begin: source.begin, end: source.end,
        colors: withOpacity(source.colors),
        stops: source.stops, tileMode: source.tileMode, transform: source.transform,
      );
    }
    if (source is RadialGradient) {
      return RadialGradient(
        center: source.center, radius: source.radius,
        colors: withOpacity(source.colors),
        stops: source.stops, tileMode: source.tileMode,
        focal: source.focal, focalRadius: source.focalRadius, transform: source.transform,
      );
    }
    if (source is SweepGradient) {
      return SweepGradient(
        center: source.center, startAngle: source.startAngle, endAngle: source.endAngle,
        colors: withOpacity(source.colors),
        stops: source.stops, tileMode: source.tileMode, transform: source.transform,
      );
    }
    return source;
  }
}

class GlassFormFooterActions extends StatelessWidget {
  final List<Widget> actions;
  final Alignment alignment;
  final double spacing;
  final double runSpacing;
  final GlassGridItemWidth itemWidth;
  final bool expandItems;

  const GlassFormFooterActions({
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
    if (itemWidth.isEqual) return _buildEqual();
    return Align(
      alignment: alignment,
      child: Wrap(
        alignment: _resolveWrapAlignment(),
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: spacing, runSpacing: runSpacing,
        children: [for (final a in actions) _buildAction(a)],
      ),
    );
  }

  Widget _buildEqual() => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      for (int i = 0; i < actions.length; i++)...[
        if (i > 0) SizedBox(width: spacing),
        Expanded(child: actions[i]),
      ],
    ],
  );

  Widget _buildAction(Widget action) {
    final resolved = _resolveWidth(action);
    if (expandItems) return _expand(resolved);
    return resolved;
  }

  Widget _resolveWidth(Widget action) {
    if (itemWidth.isFill) return SizedBox(width: double.infinity, child: action);
    if (itemWidth.isContent) return action;
    if (itemWidth.isFixed) {
      final w = itemWidth.fixedWidth;
      if (w!= null) return SizedBox(width: w, child: action);
    }
    return action;
  }

  Widget _expand(Widget action) {
    if (itemWidth.isFill) return SizedBox(width: double.infinity, child: action);
    if (itemWidth.isFixed) {
      final w = itemWidth.fixedWidth;
      if (w!= null) return SizedBox(width: w, child: action);
    }
    return action;
  }

  WrapAlignment _resolveWrapAlignment() {
    if (alignment == Alignment.centerLeft) return WrapAlignment.start;
    if (alignment == Alignment.center) return WrapAlignment.center;
    if (alignment == Alignment.centerRight) return WrapAlignment.end;
    return WrapAlignment.end;
  }
}