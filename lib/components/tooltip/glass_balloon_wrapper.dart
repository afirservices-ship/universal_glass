// file: src/components/tooltip/glass_balloon_wrapper.dart
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/core/layout/glass_boundary_scope.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';

import 'glass_tooltip.dart';

class GlassBalloonWrapper extends ConsumerStatefulWidget {
  final Widget child;
  final String title;
  final String body;
  final GlassTooltipIcon iconType;
  final GlassTooltipPosition position;
  final Color? backgroundColor;
  final Gradient? gradient;
  final Color? borderColor;
  final double borderWidth;
  final double borderRadius;
  final double arrowWidth;
  final double arrowHeight;
  final double arrowOffset;
  final double width;
  final double? maxWidth;
  final Color? infoIconColor;
  final Color? warnIconColor;
  final Color? titleColor;
  final Color? bodyColor;
  final Duration hoverDelay;
  final Duration visibleDuration;
  final bool enabled;
  final VoidCallback? onShow;
  final VoidCallback? onHide;
  final BuildContext? boundaryContext;
  final GlassControlTransform? transform;

  const GlassBalloonWrapper({
    super.key,
    required this.child,
    required this.title,
    required this.body,
    this.iconType = GlassTooltipIcon.info,
    this.position = GlassTooltipPosition.top,
    this.backgroundColor,
    this.gradient,
    this.borderColor,
    this.borderWidth = 1.0,
    this.borderRadius = 8.0,
    this.arrowWidth = 12.0,
    this.arrowHeight = 12.0,
    this.arrowOffset = 20.0,
    this.width = 220.0,
    this.maxWidth,
    this.infoIconColor,
    this.warnIconColor,
    this.titleColor,
    this.bodyColor,
    this.hoverDelay = const Duration(milliseconds: 400),
    this.visibleDuration = const Duration(seconds: 5),
    this.enabled = true,
    this.onShow,
    this.onHide,
    this.boundaryContext,
    this.transform,
  });

  @override
  ConsumerState<GlassBalloonWrapper> createState() => _GlassBalloonWrapperState();
}

class _GlassBalloonWrapperState extends ConsumerState<GlassBalloonWrapper> with SingleTickerProviderStateMixin {
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();
  Timer? _delayTimer;
  Timer? _autoCloseTimer;
  late final AnimationController _animCtrl;
  GlassLayoutContext? _capturedLayout;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
      reverseDuration: const Duration(milliseconds: 140),
    );
  }

  Rect _getBoundaryRect() {
    final BuildContext? boundaryContext = widget.boundaryContext ?? GlassBoundaryScope.maybeOf(context);
    if (boundaryContext == null) {
      final mediaQuery = MediaQuery.of(context);
      return Offset.zero & mediaQuery.size;
    }
    final renderObject = boundaryContext.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      final mediaQuery = MediaQuery.of(context);
      return Offset.zero & mediaQuery.size;
    }
    final topLeft = renderObject.localToGlobal(Offset.zero);
    return topLeft & renderObject.size;
  }

  Rect _globalRectToOverlayRect(Rect globalRect, BuildContext overlayContext) {
    final renderObject = overlayContext.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      return globalRect;
    }
    final overlayTopLeft = renderObject.localToGlobal(Offset.zero);
    return globalRect.shift(-overlayTopLeft);
  }

  void _showTooltip() {
    if (!mounted || !widget.enabled || _overlayEntry != null) return;
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.hasSize) return;

    _capturedLayout = GlassLayoutScope.maybeOf(context);
    final position = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;
    final boundaryRect = _getBoundaryRect();

    final effectiveArrowWidth = _capturedLayout == null ? widget.arrowWidth : _capturedLayout!.size(widget.arrowWidth);
    final effectiveArrowOffset = _capturedLayout == null ? widget.arrowOffset : _capturedLayout!.size(widget.arrowOffset);
    final requestedWidth = _capturedLayout == null ? widget.width : _capturedLayout!.size(widget.width);
    final requestedMaxWidth = widget.maxWidth == null ? requestedWidth : _capturedLayout == null ? widget.maxWidth! : _capturedLayout!.size(widget.maxWidth!);
    final availableBoundaryWidth = (boundaryRect.width - 16.0).clamp(0.0, double.infinity);
    final effectiveWidth = requestedMaxWidth.clamp(0.0, availableBoundaryWidth);

    final spaceAbove = position.dy - boundaryRect.top;
    final spaceBelow = boundaryRect.bottom - (position.dy + size.height);

    GlassTooltipPosition effectivePosition = widget.position;
    if (effectivePosition == GlassTooltipPosition.top && spaceAbove < 120.0 && spaceBelow > spaceAbove) {
      effectivePosition = GlassTooltipPosition.bottom;
    } else if (effectivePosition == GlassTooltipPosition.bottom && spaceBelow < 120.0 && spaceAbove > spaceBelow) {
      effectivePosition = GlassTooltipPosition.top;
    }

    final desiredLeft = position.dx - effectiveArrowOffset + 10.0;
    final minLeft = boundaryRect.left + 8.0;
    final maxLeft = boundaryRect.right - effectiveWidth - 8.0;
    final clampedLeft = maxLeft < minLeft ? minLeft : desiredLeft.clamp(minLeft, maxLeft);
    final offsetDx = clampedLeft - position.dx;

    final targetCenterX = position.dx + size.width / 2.0;
    final minArrowOffset = effectiveArrowWidth + 12.0;
    final maxArrowOffset = effectiveWidth - effectiveArrowWidth - 12.0;
    final newArrowOffset = maxArrowOffset < minArrowOffset ? effectiveWidth / 2.0 : targetCenterX.clamp(clampedLeft + minArrowOffset, clampedLeft + maxArrowOffset) - clampedLeft;

    late final Alignment targetAnchor;
    late final Alignment followerAnchor;
    late final Offset followerOffset;

    switch (effectivePosition) {
      case GlassTooltipPosition.top:
        targetAnchor = Alignment.topLeft;
        followerAnchor = Alignment.bottomLeft;
        followerOffset = Offset(offsetDx, -8.0);
        break;
      case GlassTooltipPosition.bottom:
        targetAnchor = Alignment.bottomLeft;
        followerAnchor = Alignment.topLeft;
        followerOffset = Offset(offsetDx, 8.0);
        break;
      case GlassTooltipPosition.left:
        targetAnchor = Alignment.topLeft;
        followerAnchor = Alignment.topRight;
        followerOffset = const Offset(-8.0, 0.0);
        break;
      case GlassTooltipPosition.right:
        targetAnchor = Alignment.topRight;
        followerAnchor = Alignment.topLeft;
        followerOffset = const Offset(8.0, 0.0);
        break;
    }

    _overlayEntry = OverlayEntry(
      builder: (overlayContext) {
        final overlayBoundaryRect = _globalRectToOverlayRect(boundaryRect, overlayContext);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            // PLUS DE Positioned.fill avec onTap ici !
            Positioned.fromRect(
              rect: overlayBoundaryRect,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    width: effectiveWidth,
                    child: CompositedTransformFollower(
                      link: _layerLink,
                      showWhenUnlinked: false,
                      targetAnchor: targetAnchor,
                      followerAnchor: followerAnchor,
                      offset: followerOffset,
                      child: TapRegion(
                        onTapOutside: (_) => _hideTooltip(),
                        child: MouseRegion(
                          onEnter: (_) => _autoCloseTimer?.cancel(),
                          onExit: (_) => _startAutoCloseTimer(),
                          child: FadeTransition(
                            opacity: CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut),
                            child: ScaleTransition(
                              scale: Tween<double>(begin: 0.92, end: 1.0).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutBack)),
                              child: Material(
                                type: MaterialType.transparency,
                                child: Semantics(
                                  label: '${widget.title}: ${widget.body}',
                                  tooltip: widget.body,
                                  child: GlassLayoutScope(
                                    layoutOverride: _capturedLayout,
                                    child: GlassTooltip(
                                      title: widget.title,
                                      body: widget.body,
                                      iconType: widget.iconType,
                                      position: effectivePosition,
                                      backgroundColor: widget.backgroundColor,
                                      gradient: widget.gradient,
                                      borderColor: widget.borderColor,
                                      borderWidth: widget.borderWidth,
                                      borderRadius: widget.borderRadius,
                                      arrowWidth: widget.arrowWidth,
                                      arrowHeight: widget.arrowHeight,
                                      arrowOffset: newArrowOffset,
                                      width: effectiveWidth,
                                      infoIconColor: widget.infoIconColor,
                                      warnIconColor: widget.warnIconColor,
                                      titleColor: widget.titleColor,
                                      bodyColor: widget.bodyColor,
                                      transform: widget.transform ?? const GlassControlTransform.neon(depth: 2),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );

    Overlay.of(context).insert(_overlayEntry!);
    _animCtrl.forward(from: 0.0);
    widget.onShow?.call();
    _startAutoCloseTimer();
  }

  void _startHoverTimer() {
    _cancelTimers();
    if (!widget.enabled) {
      return;
    }
    _delayTimer = Timer(widget.hoverDelay, _showTooltip);
  }

  void _startAutoCloseTimer() {
    _autoCloseTimer?.cancel();
    _autoCloseTimer = Timer(widget.visibleDuration, _hideTooltip);
  }

  void _hideTooltip() {
    _delayTimer?.cancel();
    _delayTimer = null;
    _autoCloseTimer?.cancel();
    _autoCloseTimer = null;
    if (_overlayEntry == null) {
      return;
    }
    final entry = _overlayEntry;
    _overlayEntry = null;
    _animCtrl.reverse().whenComplete(() {
      entry?.remove();
      widget.onHide?.call();
    });
  }

  void _cancelTimers() {
    _delayTimer?.cancel();
    _delayTimer = null;
    _autoCloseTimer?.cancel();
    _autoCloseTimer = null;
  }

  @override
  void dispose() {
    _cancelTimers();
    _overlayEntry?.remove();
    _overlayEntry = null;
    _animCtrl.dispose();
    super.dispose();
  }

@override
Widget build(BuildContext context) {
  if (!widget.enabled) return widget.child;
  final isMobile = defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.android;

  Widget current = GestureDetector(
    behavior: HitTestBehavior.deferToChild, // laisse passer le tap au bouton
    onLongPressStart: (_) => _showTooltip(),
    onLongPressEnd: (_) => _hideTooltip(),
    child: widget.child,
  );

  if (!isMobile) {
    current = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => _startHoverTimer(),
      onExit: (_) => _hideTooltip(),
      child: current,
    );
  }
  return CompositedTransformTarget(link: _layerLink, child: current);
}

}