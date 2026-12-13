import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/glass.dart';

import 'afir_tooltip.dart';

/// ============================================================================
/// AFIR TOOLTIP STATE
/// ============================================================================

class AfirTooltipState extends ConsumerState<AfirTooltip> {
  @override
  Widget build(BuildContext context) {
    final GlassLayoutContext? existingLayout =
        GlassLayoutScope.maybeOf(context);

    final Widget tooltip = GlassBalloonWrapper(
      title: widget.title,
      body: widget.body,
      iconType: widget.iconType,
      position: widget.position,
      backgroundColor: widget.backgroundColor,
      gradient: widget.gradient,
      borderColor: widget.borderColor,
      borderWidth: widget.borderWidth,
      borderRadius: widget.borderRadius,
      arrowWidth: widget.arrowWidth,
      arrowHeight: widget.arrowHeight,
      arrowOffset: widget.arrowOffset,
      width: widget.width,
      infoIconColor: widget.infoIconColor,
      warnIconColor: widget.warnIconColor,
      titleColor: widget.titleColor,
      bodyColor: widget.bodyColor,
      hoverDelay: widget.hoverDelay,
      visibleDuration: widget.visibleDuration,
      enabled: widget.enabled,
      child: widget.child,
    );

    if (existingLayout != null) {
      return tooltip;
    }

    return GlassLayoutScope(
      child: tooltip,
    );
  }
}