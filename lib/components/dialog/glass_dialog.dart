
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/theme/glass_effects.dart';

import 'glass_dialog_state.dart';

class GlassDialog extends ConsumerStatefulWidget {
  // ==========================================================================
  // HEADER
  // ==========================================================================

  final String? title;
  final String? subtitle;
  final IconData? icon;
  final Widget? leading;
  final List<Widget>? trailingActions;

  final bool showCloseButton;
  final VoidCallback? onClose;

  final double? headerHeight;
  final Color? headerBackgroundColor;
  final Gradient? headerGradient;
  final double headerOpacity;

  // ==========================================================================
  // BODY
  // ==========================================================================

  final Widget content;
  final Widget? pinnedTop;
  final double bodyOpacity;

  // ==========================================================================
  // FOOTER
  // ==========================================================================

  final List<Widget>? actions;
  final double footerOpacity;

  // ==========================================================================
  // SURFACE
  // ==========================================================================

  final GlassStyle style;
  final GlassEffects? effects;
  final Color? backgroundColor;
  final double backgroundOpacity;
  final BorderRadius? borderRadius;

  // ==========================================================================
  // DIMENSIONS
  // ==========================================================================

  final double? width;
  final double? height;
  final double maxWidth;
  final double? maxHeight;

  final EdgeInsetsGeometry padding;

  // ==========================================================================
  // BEHAVIOR
  // ==========================================================================

  final bool barrierDismissible;
  final bool draggable;

  // ==========================================================================
  // LAYOUT
  // ==========================================================================

  final GlassLayoutContext? layout;

  const GlassDialog({
    super.key,

    // Header
    this.title,
    this.subtitle,
    this.icon,
    this.leading,
    this.trailingActions,
    this.showCloseButton = true,
    this.onClose,
    this.headerHeight,
    this.headerBackgroundColor,
    this.headerGradient,
    this.headerOpacity = 1.0,

    // Body
    required this.content,
    this.pinnedTop,
    this.bodyOpacity = 1.0,

    // Footer
    this.actions,
    this.footerOpacity = 1.0,

    // Surface
    this.style = GlassStyle.transparentAqua,
    this.effects,
    this.backgroundColor,
    this.backgroundOpacity = 1.0,
    this.borderRadius,

    // Dimensions
    this.width,
    this.height,
    this.maxWidth = 520,
    this.maxHeight,

    this.padding = const EdgeInsets.fromLTRB(
      24,
      14,
      24,
      14,
    ),

    // Behavior
    this.barrierDismissible = true,
    this.draggable = false,

    // Layout
    this.layout,
  });

  // ==========================================================================
  // SHOW
  // ==========================================================================

  static Future<T?> show<T>({
    required BuildContext context,

    // Header
    String? title,
    String? subtitle,
    IconData? icon,
    Widget? leading,
    List<Widget>? trailingActions,
    bool showCloseButton = true,
    VoidCallback? onClose,
    double? headerHeight,
    Color? headerBackgroundColor,
    Gradient? headerGradient,
    double headerOpacity = 1.0,

    // Body
    required Widget content,
    Widget? pinnedTop,
    double bodyOpacity = 1.0,

    // Footer
    List<Widget>? actions,
    double footerOpacity = 1.0,

    // Surface
    GlassStyle style = GlassStyle.transparentAqua,
    GlassEffects? effects,
    Color? backgroundColor,
    double backgroundOpacity = 1.0,
    BorderRadius? borderRadius,

    // Dimensions
    double? width,
    double? height,
    double maxWidth = 520,
    double? maxHeight,

    EdgeInsetsGeometry padding = const EdgeInsets.fromLTRB(
      15,
      14,
      15,
      14,
    ),

    // Behavior
    bool barrierDismissible = true,
    bool draggable = false,
  }) {
    final GlassLayoutContext? layout =
        GlassLayoutScope.maybeOf(context);

    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (BuildContext dialogContext) {
        final Widget dialog = GlassDialog(
          // Header
          title: title,
          subtitle: subtitle,
          icon: icon,
          leading: leading,
          trailingActions: trailingActions,
          showCloseButton: showCloseButton,
          onClose: onClose,
          headerHeight: headerHeight,
          headerBackgroundColor: headerBackgroundColor,
          headerGradient: headerGradient,
          headerOpacity: headerOpacity,

          // Body
          content: content,
          pinnedTop: pinnedTop,
          bodyOpacity: bodyOpacity,

          // Footer
          actions: actions,
          footerOpacity: footerOpacity,

          // Surface
          style: style,
          effects: effects,
          backgroundColor: backgroundColor,
          backgroundOpacity: backgroundOpacity,
          borderRadius: borderRadius,

          // Dimensions
          width: width,
          height: height,
          maxWidth: maxWidth,
          maxHeight: maxHeight,
          padding: padding,

          // Behavior
          barrierDismissible: barrierDismissible,
          draggable: draggable,

          // Layout
          layout: layout,
        );

        if (layout == null) {
          return GlassLayoutScope(
            child: dialog,
          );
        }

        return GlassLayoutScope(
          layoutOverride: layout,
          child: dialog,
        );
      },
    );
  }

  // ==========================================================================
  // STATE
  // ==========================================================================

  @override
  ConsumerState<GlassDialog> createState() {
    return GlassDialogState();
  }
}

