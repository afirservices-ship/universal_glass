
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/components/grids/glass_grid_item_width.dart';
import 'package:universal_glass/components/surface/glass_surface_container.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/theme/glass_effects.dart';
import 'package:universal_glass/utils/glass_luminous_separator.dart';

import 'glass_dialog.dart';
import 'glass_dialog_action.dart';
import 'glass_dialog_header.dart';

class GlassDialogState extends ConsumerState<GlassDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  Offset _dragOffset = Offset.zero;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      reverseDuration: const Duration(milliseconds: 180),
    );

    _fade = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    _scale = Tween<double>(
      begin: 0.96,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeInBack,
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ==========================================================================
  // CLOSE
  // ==========================================================================

  Future<void> _close() async {
    widget.onClose?.call();

    await _controller.reverse();

    if (!mounted) {
      return;
    }

    Navigator.of(context).pop();
  }

  // ==========================================================================
  // SUBTITLE
  // ==========================================================================

  String? _resolveSubtitle() {
    final dynamic subtitle = widget.subtitle;

    if (subtitle == null) {
      return null;
    }

    if (subtitle is ValueListenable<String>) {
      return subtitle.value;
    }

    return subtitle as String?;
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final GlassLayoutContext glass =
        widget.layout ?? GlassLayoutScope.of(context);

    final double resolvedRadius =
        widget.borderRadius?.topLeft.x ?? glass.effects.borderRadius;

    final GlassEffects effectiveEffects =
        widget.effects ??
        glass.effects.copyWith(
          borderRadius: resolvedRadius,
        );

    final Size screenSize = MediaQuery.sizeOf(context);

    final Widget dialog = ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: widget.maxWidth,
        maxHeight: widget.maxHeight ??
            screenSize.height * 0.90,
      ),
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: GlassSurfaceContainer(
          role: GlassSurfaceRole.dialog,
          style: widget.style,
          effects: effectiveEffects,
          backgroundColor: widget.backgroundColor,
          backgroundOpacity: widget.backgroundOpacity,
          padding: EdgeInsets.zero,
          borderRadius: BorderRadius.circular(
            resolvedRadius,
          ),
          clipBehavior: Clip.none,
          child: _buildDialogLayout(
            glass,
            resolvedRadius,
          ),
        ),
      ),
    );

    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        child: Center(
          child: FadeTransition(
            opacity: _fade,
            child: ScaleTransition(
              scale: _scale,
              child: _buildDraggableIfNeeded(dialog),
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // DRAG
  // ==========================================================================

  Widget _buildDraggableIfNeeded(Widget child) {
    if (!widget.draggable) {
      return child;
    }

    return Transform.translate(
      offset: _dragOffset,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanUpdate: (details) {
          setState(() {
            _dragOffset += details.delta;
          });
        },
        onDoubleTap: () {
          setState(() {
            _dragOffset = Offset.zero;
          });
        },
        child: child,
      ),
    );
  }

  // ==========================================================================
  // DIALOG LAYOUT
  // ==========================================================================

  Widget _buildDialogLayout(
    GlassLayoutContext glass,
    double resolvedRadius,
  ) {
    final bool hasHeader =
        widget.title != null ||
        widget.subtitle != null ||
        widget.icon != null ||
        widget.showCloseButton;

    final bool hasFooter =
        widget.actions != null &&
        widget.actions!.isNotEmpty;

    final EdgeInsets pad = widget.padding is EdgeInsets
        ? widget.padding as EdgeInsets
        : const EdgeInsets.all(24);

    final BorderRadius bottomRadius = BorderRadius.only(
      bottomLeft: Radius.circular(resolvedRadius),
      bottomRight: Radius.circular(resolvedRadius),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ====================================================================
        // HEADER
        // ====================================================================

        if (hasHeader)
          Builder(
            builder: (context) {
              final bool isMobile =
                  GlassLayoutScope.of(context).isMobile;

              return Container(
                width: double.infinity,
                height: isMobile
                    ? null
                    : widget.headerHeight,
                constraints: BoxConstraints(
                  minHeight: isMobile
                      ? 56
                      : (widget.headerHeight ?? 64),
                ),
                decoration: BoxDecoration(
                  color: widget.headerBackgroundColor,
                  gradient: widget.headerGradient,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(
                      resolvedRadius,
                    ),
                    topRight: Radius.circular(
                      resolvedRadius,
                    ),
                  ),
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: isMobile ? 12 : 16,
                ),
                alignment: isMobile
                    ? Alignment.centerLeft
                    : Alignment.center,
                child: Opacity(
                  opacity: widget.headerOpacity
                      .clamp(0.0, 1.0)
                      .toDouble(),
                  child: _buildHeaderWithDynamicSubtitle(
                    glass,
                  ),
                ),
              );
            },
          ),

        // ====================================================================
        // HEADER SEPARATOR
        // ====================================================================

        if (hasHeader)
          const GlassLuminousSeparator(
            height: 1.0,
            opacity: 0.22,
            glowOpacity: 0.15,
            glowBlur: 6,
            horizontalPadding: 0,
          ),

        // ====================================================================
        // PINNED TOP
        // ====================================================================

        if (widget.pinnedTop != null)
          SizedBox(
            width: double.infinity,
            child: widget.pinnedTop!,
          ),

        if (widget.pinnedTop != null)
          const GlassLuminousSeparator(
            height: 1.0,
            opacity: 0.22,
            glowOpacity: 0.15,
            glowBlur: 6,
            horizontalPadding: 0,
          ),

        // ====================================================================
        // BODY
        // ====================================================================

        Flexible(
          child: SingleChildScrollView(
            padding: pad,
            child: Opacity(
              opacity: widget.bodyOpacity
                  .clamp(0.0, 1.0)
                  .toDouble(),
              child: widget.content,
            ),
          ),
        ),

        // ====================================================================
        // FOOTER
        // ====================================================================

        if (hasFooter)
          const GlassLuminousSeparator(
            height: 1.0,
            opacity: 0.22,
            glowOpacity: 0.15,
            glowBlur: 6,
            horizontalPadding: 0,
          ),

        if (hasFooter)
          ClipRRect(
            borderRadius: bottomRadius,
            child: Opacity(
              opacity: widget.footerOpacity
                  .clamp(0.0, 1.0)
                  .toDouble(),
              child: _buildFooter(
                bottomRadius,
              ),
            ),
          ),
      ],
    );
  }

  // ==========================================================================
  // HEADER
  // ==========================================================================

  Widget _buildHeaderWithDynamicSubtitle(
    GlassLayoutContext glass,
  ) {
    final dynamic subtitle = widget.subtitle;

    if (subtitle is ValueListenable<String>) {
      return ValueListenableBuilder<String>(
        valueListenable: subtitle,
        builder: (context, value, child) {
          return GlassDialogHeader(
            height: widget.headerHeight != null
                ? widget.headerHeight! - 24 - 12
                : null,
            title: widget.title,
            subtitle: value,
            leading: widget.icon != null
                ? Icon(widget.icon)
                : null,
            trailingActions: widget.trailingActions,
            showCloseButton: widget.showCloseButton,
            onClose: _close,
            glass: glass,
            opacity: 1.0,
            isDraggable: false,
          );
        },
      );
    }

    return GlassDialogHeader(
      height: widget.headerHeight != null
          ? widget.headerHeight! - 24 - 12
          : null,
      title: widget.title,
      subtitle: _resolveSubtitle(),
      leading: widget.icon != null
          ? Icon(widget.icon)
          : null,
      trailingActions: widget.trailingActions,
      showCloseButton: widget.showCloseButton,
      onClose: _close,
      glass: glass,
      opacity: 1.0,
      isDraggable: false,
    );
  }

  // ==========================================================================
  // FOOTER
  // ==========================================================================

  Widget _buildFooter(
    BorderRadius bottomRadius,
  ) {
    if (widget.actions!.length == 1) {
      final Widget first = widget.actions!.first;

      if (first is GlassDialogActions) {
        return first;
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      child: GlassDialogActions(
        spacing: 10,
        runSpacing: 8,
        alignment: Alignment.centerRight,
        itemWidth: GlassGridItemWidth.equal,
        expandItems: false,
        children: widget.actions!,
      ),
    );
  }
}

