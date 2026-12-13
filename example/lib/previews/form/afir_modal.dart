import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';
import 'afir_modal_state.dart';

class AfirModal extends ConsumerStatefulWidget {
  const AfirModal({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.leading,
    this.trailingActions,
    this.actions,
    this.pinnedTop,
    this.style = GlassStyle.transparentAqua,
    this.effects,
    this.backgroundColor,
    this.backgroundOpacity = 1.0,
    this.width,
    this.maxWidth = 560,
    this.height,
    this.maxHeight,
    this.padding = const EdgeInsets.all(24),
    this.barrierDismissible = true,
    this.showCloseButton = true,
    this.barrierColor,
    this.borderRadius,
    this.onClose,
    this.layout,
    this.draggable = false,
    this.headerOpacity = 1.0,
    this.bodyOpacity = 1.0,
    this.footerOpacity = 1.0,
    this.headerBackgroundColor,
    this.footerBackgroundColor,
    this.headerGradientColors,
    this.footerGradientColors,
    this.headerGradient,
    this.footerGradient,
    this.headerHeight,
    this.headerMinHeight = 56.0,
    this.headerMaxHeight,
    this.footerHeight,
    this.footerMinHeight = 56.0,
    this.footerMaxHeight,
    this.footerColor,
    this.alignment = Alignment.centerRight,
    this.spacing = 12.0,
  });

  final Widget child;
  final String? title;
  final dynamic subtitle;
  final Widget? leading;
  final List<Widget>? trailingActions;
  final List<GlassAction>? actions;
  final Widget? pinnedTop;
  final GlassStyle style;
  final GlassEffects? effects;
  final Color? backgroundColor;
  final double backgroundOpacity;
  final double? width;
  final double? maxWidth;
  final double? height;
  final double? maxHeight;
  final EdgeInsetsGeometry padding;
  final bool barrierDismissible;
  final bool showCloseButton;
  final Color? barrierColor;
  final BorderRadius? borderRadius;
  final VoidCallback? onClose;
  final GlassLayoutContext? layout;
  final bool draggable;
  final double headerOpacity;
  final double bodyOpacity;
  final double footerOpacity;
  final Color? headerBackgroundColor;
  final Color? footerBackgroundColor;
  final List<Color>? headerGradientColors;
  final List<Color>? footerGradientColors;
  final Gradient? headerGradient;
  final Gradient? footerGradient;
  final double? headerHeight;
  final double? headerMinHeight;
  final double? headerMaxHeight;
  final double? footerHeight;
  final double? footerMinHeight;
  final double? footerMaxHeight;
  final GlassFooterColor? footerColor;
  final Alignment alignment;
  final double spacing;

  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
    String? title,
    dynamic subtitle,
    Widget? leading,
    List<Widget>? trailingActions,
    List<GlassAction>? actions,
    Widget? pinnedTop,
    GlassStyle style = GlassStyle.transparentAqua,
    GlassEffects? effects,
    Color? backgroundColor,
    double backgroundOpacity = 1.0,
    double? width,
    double? maxWidth = 560,
    double? height,
    double? maxHeight,
    EdgeInsetsGeometry padding = const EdgeInsets.all(24),
    bool barrierDismissible = true,
    bool showCloseButton = true,
    Color? barrierColor,
    BorderRadius? borderRadius,
    VoidCallback? onClose,
    bool draggable = false,
    double headerOpacity = 1.0,
    double bodyOpacity = 1.0,
    double footerOpacity = 1.0,
    Color? headerBackgroundColor,
    Color? footerBackgroundColor,
    List<Color>? headerGradientColors,
    List<Color>? footerGradientColors,
    Gradient? headerGradient,
    Gradient? footerGradient,
    double? headerHeight,
    double? headerMinHeight = 56.0,
    double? headerMaxHeight,
    double? footerHeight,
    double? footerMinHeight = 56.0,
    double? footerMaxHeight,
    GlassFooterColor? footerColor,
    Alignment alignment = Alignment.centerRight,
    double spacing = 12.0,
  }) {
    return GlassModal.show<T>(
      context: context,
      child: child,
      title: title,
      subtitle: subtitle,
      leading: leading,
      trailingActions: trailingActions,
      actions: actions,
      pinnedTop: pinnedTop,
      style: style,
      effects: effects,
      backgroundColor: backgroundColor,
      backgroundOpacity: backgroundOpacity,
      width: width,
      maxWidth: maxWidth,
      height: height,
      maxHeight: maxHeight,
      padding: padding,
      barrierDismissible: barrierDismissible,
      showCloseButton: showCloseButton,
      barrierColor: barrierColor,
      borderRadius: borderRadius,
      onClose: onClose,
      draggable: draggable,
      headerOpacity: headerOpacity,
      bodyOpacity: bodyOpacity,
      footerOpacity: footerOpacity,
      headerBackgroundColor: headerBackgroundColor ?? const Color(0xFF0A1E1E).withValues(alpha: 0.96),
      footerBackgroundColor: footerBackgroundColor,
      headerGradientColors: headerGradientColors,
      footerGradientColors: footerGradientColors,
      headerGradient: headerGradient,
      footerGradient: footerGradient,
      headerHeight: headerHeight,
      headerMinHeight: headerMinHeight,
      headerMaxHeight: headerMaxHeight,
      footerHeight: footerHeight,
      footerMinHeight: footerMinHeight,
      footerMaxHeight: footerMaxHeight,
      footerColor: footerColor,
      alignment: alignment,
      spacing: spacing,
    );
  }

  @override
  ConsumerState<AfirModal> createState() => AfirModalState();
}