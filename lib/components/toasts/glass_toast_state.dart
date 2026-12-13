import 'dart:async';

import 'package:flutter/material.dart';

import 'package:universal_glass/components/surface/glass_surface_container.dart';
import 'package:universal_glass/components/toasts/glass_toast_action.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/theme/glass_effects.dart';

import 'glass_toast.dart';

class GlassToastState extends State<GlassToast>
    with TickerProviderStateMixin {
  late final AnimationController _animationController;
  late final AnimationController _progressController;

  late final Animation<double> _opacityAnimation;
  late final Animation<Offset> _slideAnimation;

  Timer? _dismissTimer;

  bool _dismissed = false;

  // ===========================================================================
  // INIT
  // ===========================================================================

  @override
  void initState() {
    super.initState();

    // =========================================================================
    // ENTRY / EXIT ANIMATION
    // =========================================================================

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      reverseDuration: const Duration(milliseconds: 220),
    );

    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    final Offset beginOffset = switch (widget.position) {
      GlassToastPosition.topCenter => const Offset(0.0, -0.3),
      GlassToastPosition.bottomCenter => const Offset(0.0, 0.3),
      GlassToastPosition.center => const Offset(0.0, 0.1),
    };

    _slideAnimation = Tween<Offset>(
      begin: beginOffset,
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutCubic,
      ),
    );

    // =========================================================================
    // PROGRESS
    // =========================================================================

    _progressController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    // =========================================================================
    // CONTROLLER
    // =========================================================================

    widget.controller?.attachDismissCallback(_dismiss);

    // =========================================================================
    // START
    // =========================================================================

    _animationController.forward();

    if (!widget.persistent) {
      if (widget.showProgress) {
        _progressController.reverse(from: 1.0);
      }

      _dismissTimer = Timer(
        widget.duration,
        _dismiss,
      );
    }
  }

  // ===========================================================================
  // DISMISS
  // ===========================================================================

  Future<void> _dismiss() async {
    if (!mounted || _dismissed) {
      return;
    }

    _dismissed = true;

    _dismissTimer?.cancel();
    _dismissTimer = null;

    _progressController.stop();

    await _animationController.reverse();

    if (!mounted) {
      return;
    }

    widget.onDismiss?.call();
    widget.onOverlayDismiss();
  }

  // ===========================================================================
  // DISPOSE
  // ===========================================================================

  @override
  void dispose() {
    _dismissTimer?.cancel();

    widget.controller?.detach();

    _progressController.dispose();
    _animationController.dispose();

    super.dispose();
  }

  // ===========================================================================
  // LAYOUT
  // ===========================================================================

  Alignment _resolveAlignment() {
    return switch (widget.position) {
      GlassToastPosition.topCenter => Alignment.topCenter,
      GlassToastPosition.bottomCenter => Alignment.bottomCenter,
      GlassToastPosition.center => Alignment.center,
    };
  }

  EdgeInsets _resolvePadding(bool isMobile) {
    return EdgeInsets.symmetric(
      horizontal: isMobile ? 16.0 : 32.0,
      vertical: widget.position == GlassToastPosition.bottomCenter
          ? 40.0
          : 20.0,
    );
  }

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    // Le Toast est rendu dans un Overlay.
    //
    // Le GlassLayoutContext doit donc provenir de widget.glass.
    // On ne doit jamais appeler GlassLayoutScope.of(context) ici.

    final GlassLayoutContext glass = widget.glass;
    final bool isMobile = glass.isMobile;

    final GlassEffects toastEffects = glass.effects.copyWith(
      surfaceOpacity: widget.backgroundOpacity,
      borderRadius: 16.0,
    );

    Widget toast = ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: widget.maxWidth,
      ),
      child: SizedBox(
        width: widget.width,
        child: GlassSurfaceContainer(
          role: GlassSurfaceRole.card,
          style: widget.style,
          effects: toastEffects,
          backgroundColor: widget.backgroundColor,
          backgroundOpacity: widget.backgroundOpacity,
          borderRadius: BorderRadius.circular(16.0),
          padding: EdgeInsets.zero,
          liftOnHover: false,
          child: _buildContent(glass),
        ),
      ),
    );

    if (widget.onTap != null) {
      toast = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: toast,
      );
    }

    return SafeArea(
      child: Align(
        alignment: _resolveAlignment(),
        child: SlideTransition(
          position: _slideAnimation,
          child: FadeTransition(
            opacity: _opacityAnimation,
            child: Padding(
              padding: _resolvePadding(isMobile),
              child: Material(
                type: MaterialType.transparency,
                child: toast,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // CONTENT
  // ===========================================================================

  Widget _buildContent(GlassLayoutContext glass) {
    return Padding(
      padding: const EdgeInsets.all(14.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (widget.showIcon) ...[
                _buildStatusIcon(),
                const SizedBox(width: 12.0),
              ],
              Expanded(
                child: _buildText(glass),
              ),
              if (widget.showCloseButton) ...[
                const SizedBox(width: 8.0),
                _buildCloseButton(glass),
              ],
            ],
          ),

          // -------------------------------------------------------------------
          // ACTION
          // -------------------------------------------------------------------

          if (widget.action != null)
            Padding(
              padding: const EdgeInsets.only(top: 6.0),
              child: _buildAction(),
            ),

          // -------------------------------------------------------------------
          // PROGRESS
          // -------------------------------------------------------------------

          if (widget.showProgress && !widget.persistent)
            Padding(
              padding: const EdgeInsets.only(top: 10.0),
              child: _buildProgressIndicator(),
            ),
        ],
      ),
    );
  }

  // ===========================================================================
  // STATUS ICON
  // ===========================================================================

  Widget _buildStatusIcon() {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: widget.statusColor.withValues(alpha: 0.40),
            blurRadius: 12.0,
            spreadRadius: 1.0,
          ),
        ],
      ),
      child: Icon(
        widget.icon,
        color: widget.statusColor,
        size: 22.0,
      ),
    );
  }

  // ===========================================================================
  // TEXT
  // ===========================================================================

  Widget _buildText(GlassLayoutContext glass) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.title != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 2.0),
            child: Text(
              widget.title!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: glass.palette.textPrimary,
                fontSize: 13.0,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        Text(
          widget.message,
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: glass.palette.textSecondary.withValues(
              alpha: 0.90,
            ),
            fontSize: 12.0,
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // ACTION
  // ===========================================================================

  Widget _buildAction() {
    final GlassToastAction action = widget.action!;

    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: action.onPressed,
        style: TextButton.styleFrom(
          foregroundColor: action.color ?? widget.statusColor,
          padding: const EdgeInsets.symmetric(
            horizontal: 8.0,
            vertical: 4.0,
          ),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
        ),
        child: Text(
          action.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 11.0,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // CLOSE BUTTON
  // ===========================================================================

  Widget _buildCloseButton(GlassLayoutContext glass) {
    return IconButton(
      onPressed: _dismiss,
      tooltip: 'Fermer',
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(
        minWidth: 32.0,
        minHeight: 32.0,
      ),
      icon: Icon(
        Icons.close_rounded,
        size: 18.0,
        color: glass.palette.textSecondary,
      ),
    );
  }

  // ===========================================================================
  // PROGRESS
  // ===========================================================================

  Widget _buildProgressIndicator() {
    return AnimatedBuilder(
      animation: _progressController,
      builder: (context, child) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(999.0),
          child: LinearProgressIndicator(
            value: _progressController.value,
            minHeight: 2.0,
            backgroundColor: widget.statusColor.withValues(
              alpha: 0.12,
            ),
            valueColor: AlwaysStoppedAnimation<Color>(
              widget.statusColor.withValues(
                alpha: 0.80,
              ),
            ),
          ),
        );
      },
    );
  }
}