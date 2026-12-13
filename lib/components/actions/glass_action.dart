// file: src/components/actions/glass_action.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/components/actions/glass_action_color_resolver.dart';
import 'package:universal_glass/components/glass_button.dart';
import 'package:universal_glass/components/tooltip/glass_balloon_wrapper.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/provider/glass_theme_provider.dart';
import 'package:universal_glass/provider/glass_theme_state.dart';
import 'package:universal_glass/theme/glass_color_palette.dart';
import 'package:universal_glass/theme/glass_effects.dart';
import 'package:universal_glass/utils/glass_button_style.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';

import 'glass_async_button.dart';

class _GlassPressTransform extends StatefulWidget {
  final bool enabled;
  final bool enableTransform;
  final Widget child;
  const _GlassPressTransform({required this.enabled, required this.enableTransform, required this.child});
  @override
  State<_GlassPressTransform> createState() => _GlassPressTransformState();
}

class _GlassPressTransformState extends State<_GlassPressTransform> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 110), reverseDuration: const Duration(milliseconds: 180));
    _scale = Tween<double>(begin: 1.0, end: 0.96).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    if (!widget.enableTransform) {
      return widget.child;
    }
    return GestureDetector(
      onTapDown: (_) {
        if (widget.enabled) {
          _ctrl.forward();
        }
      },
      onTapUp: (_) => _ctrl.reverse(),
      onTapCancel: () => _ctrl.reverse(),
      child: AnimatedBuilder(animation: _scale, builder: (_, child) => Transform.scale(scale: _scale.value, child: child), child: widget.child),
    );
  }
}

sealed class GlassAction extends ConsumerWidget {
  final String label;
  final Widget? icon;
  final bool isPrimary;
  final bool isDestructive;
  final bool enabled;
  final Color? color;
  final GlassActionColor colorRole;
  final AlignmentGeometry alignment;
  final bool showSpinner;
  final SpinnerPosition spinnerPosition;
  final double height;
  final TextStyle? textStyle;
  final bool enableTransform;
  final bool enableHaptic;
  // === TOOLTIP INTERNE ===
  final String? tooltip;
  final String? tooltipTitle;
  final GlassTooltipIcon tooltipIconType;
  final GlassTooltipPosition tooltipPosition;
  final double? tooltipWidth;
  final double? tooltipMaxWidth;
  final GlassControlTransform? tooltipTransform; // <-- AJOUT BUSSEAU

  const GlassAction._({
    super.key,
    required this.label,
    this.icon,
    required this.isPrimary,
    required this.isDestructive,
    required this.enabled,
    this.color,
    this.colorRole = GlassActionColor.auto,
    required this.alignment,
    required this.showSpinner,
    required this.spinnerPosition,
    required this.height,
    this.textStyle,
    this.enableTransform = true,
    this.enableHaptic = true,
    this.tooltip,
    this.tooltipTitle,
    this.tooltipIconType = GlassTooltipIcon.info,
    this.tooltipPosition = GlassTooltipPosition.top,
    this.tooltipWidth,
    this.tooltipMaxWidth,
    this.tooltipTransform,
  });

  const factory GlassAction.dialog({
    Key? key, required String label, VoidCallback? onPressed, Widget? icon,
    bool isPrimary, bool isDestructive, bool enabled, Color? color,
    GlassActionColor colorRole, AlignmentGeometry alignment,
    bool showSpinner, SpinnerPosition spinnerPosition, double height,
    TextStyle? textStyle, bool enableTransform, bool enableHaptic,
    String? tooltip, String? tooltipTitle,
    GlassTooltipIcon tooltipIconType, GlassTooltipPosition tooltipPosition,
    double? tooltipWidth, double? tooltipMaxWidth,
    GlassControlTransform? tooltipTransform,
  }) = GlassDialogAction;

  const factory GlassAction.modal({
    Key? key, required String label, VoidCallback? onPressed, Widget? icon,
    bool isPrimary, bool isDestructive, bool enabled, Color? color,
    GlassActionColor colorRole, AlignmentGeometry alignment,
    bool showSpinner, SpinnerPosition spinnerPosition, double height,
    TextStyle? textStyle, bool enableTransform, bool enableHaptic,
    String? tooltip, String? tooltipTitle,
    GlassTooltipIcon tooltipIconType, GlassTooltipPosition tooltipPosition,
    double? tooltipWidth, double? tooltipMaxWidth,
    GlassControlTransform? tooltipTransform,
  }) = GlassModalAction;

  const factory GlassAction.form({
    Key? key, required String label, required String loadingLabel,
    required Future<void> Function() onTap, Widget? icon,
    bool isPrimary, bool isDestructive, bool enabled, Color? color,
    GlassActionColor colorRole, AlignmentGeometry alignment,
    SpinnerPosition spinnerPosition, double height,
    TextStyle? textStyle, bool enableTransform, bool enableHaptic,
    String? tooltip, String? tooltipTitle,
    GlassTooltipIcon tooltipIconType, GlassTooltipPosition tooltipPosition,
    double? tooltipWidth, double? tooltipMaxWidth,
    GlassControlTransform? tooltipTransform,
  }) = GlassFormAction;

  const factory GlassAction.async({
    Key? key, required String label, required String loadingLabel,
    required Future<void> Function() onTap, Widget? icon,
    bool isPrimary, bool isDestructive, bool enabled, Color? color,
    GlassActionColor colorRole, AlignmentGeometry alignment,
    SpinnerPosition spinnerPosition, double height,
    TextStyle? textStyle, bool enableTransform, bool enableHaptic,
    String? tooltip, String? tooltipTitle,
    GlassTooltipIcon tooltipIconType, GlassTooltipPosition tooltipPosition,
    double? tooltipWidth, double? tooltipMaxWidth,
    GlassControlTransform? tooltipTransform,
  }) = GlassAsyncAction;

  GlassEffects _buildSharedEffects() {
    const transparent = <Color>[Colors.transparent, Colors.transparent];
    return GlassEffects(
      bgGradient: transparent, borderGradient: transparent,
      blur: 10, bgBlur: 10,
      borderOpacity: isPrimary || isDestructive ? 0.24 : 0.16,
      borderWidth: 0.8,
      shadowOpacity: isPrimary || isDestructive ? 0.16 : 0.10,
      shadowBlur: 8, shadowOffsetY: 3,
    );
  }

  Color _resolveForeground(GlassColorPalette palette) {
    if (!enabled) {
      return palette.textSecondary.withValues(alpha: 0.45);
    }
    if (color != null) {
      return color!;
    }
    return GlassActionColorResolver.resolve(role: colorRole, palette: palette, isPrimary: isPrimary, isDestructive: isDestructive);
  }

  Color? _resolveBackground(GlassColorPalette palette) {
    if (!enabled || colorRole == GlassActionColor.auto) {
      return null;
    }
    return GlassActionColorResolver.resolveBackground(role: colorRole, palette: palette, isPrimary: isPrimary, isDestructive: isDestructive);
  }

Widget _wrapWithTooltip(Widget child) {
  if (tooltip == null) return child;
  return GlassBalloonWrapper(
    title: tooltipTitle ?? label,
    body: tooltip!,
    iconType: tooltipIconType,
    position: tooltipPosition,
    width: tooltipWidth ?? 220,
    maxWidth: tooltipMaxWidth ?? 320,
    transform: tooltipTransform ?? const GlassControlTransform.neon(depth: 2),
    child: child,
  );
}
Widget buildButton(GlassThemeState theme, {VoidCallback? onTap}) {
  final IconData? leading = icon is Icon ? (icon as Icon).icon : null;
  final bool isEnabled = enabled && onTap != null;
  final Color foregroundColor = _resolveForeground(theme.palette);
  final Color? backgroundColor = _resolveBackground(theme.palette);

  // FIX: on branche le style comme tes inputs, avec opacité forte pour primary
  final bool hasTint = backgroundColor != null && backgroundColor != Colors.transparent;
  final double bgOpacity = hasTint ? (isPrimary ? 0.85 : 0.45) : 0.12;

  final buttonStyle = GlassButtonStyle(
    height: height,
    borderRadius: 35.0,
    shape: GlassShapeType.pillHorizontal,
    backgroundColor: backgroundColor,
    backgroundOpacity: bgOpacity,
    borderOpacity: isPrimary || isDestructive ? 0.24 : 0.16,
    blur: 10,
    enableBlur: true,
  );

  final GlassButton btn = GlassButton(
    buttonStyle: buttonStyle,
    effects: _buildSharedEffects(),
    shape: GlassShapeType.pillHorizontal,
    style: isPrimary ? GlassStyle.transparentAqua : GlassStyle.opaqueMat,
    backgroundColor: backgroundColor, // garde pour fallback
    onTap: () { 
      if (onTap != null) { 
        if (enableHaptic) HapticFeedback.lightImpact();
        onTap(); 
      } 
    },
    height: height, 
    label: label, 
    leadingIcon: leading,
    iconPosition: GlassButtonIconPosition.left,
    showSpinner: showSpinner, 
    spinnerPosition: spinnerPosition,
    textStyle: textStyle, 
    leadingIconColor: foregroundColor,
    textColor: foregroundColor, 
    spinnerColor: foregroundColor,
    leadingIconScale: 42, 
    fontSize: 14, 
    enabled: isEnabled,
  );

  final wrapped = _wrapWithTooltip(btn);
  return _GlassPressTransform(
    enabled: isEnabled, 
    enableTransform: enableTransform, 
    child: wrapped,
  );
}
}
/*
  Widget buildButton(GlassThemeState theme, {VoidCallback? onTap}) {
    final IconData? leading = icon is Icon ? (icon as Icon).icon : null;
    final bool isEnabled = enabled && onTap != null;
    final Color foregroundColor = _resolveForeground(theme.palette);
    final Color? backgroundColor = _resolveBackground(theme.palette);

    final GlassButton btn = GlassButton(
      effects: _buildSharedEffects(),
      shape: GlassShapeType.pillHorizontal,
      style: isPrimary ? GlassStyle.transparentAqua : GlassStyle.opaqueMat,
      backgroundColor: backgroundColor,
      onTap: () { 
        if (onTap != null) { 
          if (enableHaptic) {
            HapticFeedback.lightImpact();
          }
          onTap(); 
        } 
      },
      height: height, label: label, leadingIcon: leading,
      iconPosition: GlassButtonIconPosition.left,
      showSpinner: showSpinner, spinnerPosition: spinnerPosition,
      textStyle: textStyle, leadingIconColor: foregroundColor,
      textColor: foregroundColor, spinnerColor: foregroundColor,
      leadingIconScale: 42, fontSize: 14, enabled: isEnabled,
    );

    final wrapped = _wrapWithTooltip(btn);
  // Transform DEHORS pour que le scale marche même avec tooltip
  return _GlassPressTransform(
    enabled: isEnabled, 
    enableTransform: enableTransform, 
    child: wrapped,
  );

    //return _wrapWithTooltip(_GlassPressTransform(enabled: isEnabled, enableTransform: enableTransform, child: btn));
  }
}
*/
final class GlassDialogAction extends GlassAction {
  final VoidCallback? onPressed;
  const GlassDialogAction({super.key, required super.label, this.onPressed, super.icon, super.isPrimary = false, super.isDestructive = false, super.enabled = true, super.color, super.colorRole = GlassActionColor.auto, super.alignment = Alignment.center, super.showSpinner = false, super.spinnerPosition = SpinnerPosition.left, super.height = 46.0, super.textStyle, super.enableTransform = true, super.enableHaptic = true, super.tooltip, super.tooltipTitle, super.tooltipIconType, super.tooltipPosition, super.tooltipWidth, super.tooltipMaxWidth, super.tooltipTransform}) : super._();
  @override
  Widget build(BuildContext context, WidgetRef ref) => buildButton(ref.watch(glassThemeProvider), onTap: onPressed);
}

final class GlassModalAction extends GlassAction {
  final VoidCallback? onPressed;
  const GlassModalAction({super.key, required super.label, this.onPressed, super.icon, super.isPrimary = false, super.isDestructive = false, super.enabled = true, super.color, super.colorRole = GlassActionColor.auto, super.alignment = Alignment.centerRight, super.showSpinner = false, super.spinnerPosition = SpinnerPosition.left, super.height = 46.0, super.textStyle, super.enableTransform = true, super.enableHaptic = true, super.tooltip, super.tooltipTitle, super.tooltipIconType, super.tooltipPosition, super.tooltipWidth, super.tooltipMaxWidth, super.tooltipTransform}) : super._();
  @override
  Widget build(BuildContext context, WidgetRef ref) => buildButton(ref.watch(glassThemeProvider), onTap: onPressed);
}

final class GlassFormAction extends GlassAction {
  final String loadingLabel;
  final Future<void> Function() onTap;
  const GlassFormAction({super.key, required super.label, required this.loadingLabel, required this.onTap, super.icon, super.isPrimary = false, super.isDestructive = false, super.enabled = true, super.color, super.colorRole = GlassActionColor.auto, super.alignment = Alignment.centerRight, super.spinnerPosition = SpinnerPosition.left, super.height = 44.0, super.textStyle, super.enableTransform = true, super.enableHaptic = true, super.tooltip, super.tooltipTitle, super.tooltipIconType, super.tooltipPosition, super.tooltipWidth, super.tooltipMaxWidth, super.tooltipTransform}) : super._(showSpinner: false);
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(glassThemeProvider);
    final fg = _resolveForeground(theme.palette);
    final bg = _resolveBackground(theme.palette);
    final btn = GlassAsyncButton(label: label, loadingLabel: loadingLabel, icon: icon, isPrimary: isPrimary, isDestructive: isDestructive, enabled: enabled, height: height, spinnerPosition: spinnerPosition, textStyle: textStyle, effects: _buildSharedEffects(), foregroundColor: fg, backgroundColor: bg, glassStyle: isPrimary ? GlassStyle.transparentAqua : GlassStyle.opaqueMat, onTap: onTap, enableTransform: enableTransform, enableHaptic: enableHaptic);
    return _wrapWithTooltip(btn);
  }
}

final class GlassAsyncAction extends GlassAction {
  final String loadingLabel;
  final Future<void> Function() onTap;
  const GlassAsyncAction({super.key, required super.label, required this.loadingLabel, required this.onTap, super.icon, super.isPrimary = false, super.isDestructive = false, super.enabled = true, super.color, super.colorRole = GlassActionColor.auto, super.alignment = Alignment.center, super.spinnerPosition = SpinnerPosition.right, super.height = 46.0, super.textStyle, super.enableTransform = true, super.enableHaptic = true, super.tooltip, super.tooltipTitle, super.tooltipIconType, super.tooltipPosition, super.tooltipWidth, super.tooltipMaxWidth, super.tooltipTransform}) : super._(showSpinner: false);
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(glassThemeProvider);
    final fg = _resolveForeground(theme.palette);
    final bg = _resolveBackground(theme.palette);
    final btn = GlassAsyncButton(label: label, loadingLabel: loadingLabel, icon: icon, isPrimary: isPrimary, isDestructive: isDestructive, enabled: enabled, height: height, spinnerPosition: spinnerPosition, textStyle: textStyle, effects: _buildSharedEffects(), foregroundColor: fg, backgroundColor: bg, glassStyle: isPrimary ? GlassStyle.transparentAqua : GlassStyle.opaqueMat, onTap: onTap, enableTransform: enableTransform, enableHaptic: enableHaptic);
    return _wrapWithTooltip(btn);
  }
}