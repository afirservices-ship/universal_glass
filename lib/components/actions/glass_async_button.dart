// file: src/components/actions/internals/glass_async_button.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:universal_glass/components/glass_button.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/theme/glass_effects.dart';

class GlassAsyncButton extends StatefulWidget {
  final String label;
  final String loadingLabel;
  final Widget? icon;
  final bool isPrimary;
  final bool isDestructive;
  final bool enabled;
  final double height;
  final SpinnerPosition spinnerPosition;
  final TextStyle? textStyle;
  final GlassEffects effects;
  final Color foregroundColor;
  final Color? backgroundColor;
  final GlassStyle glassStyle;
  final Future<void> Function() onTap;
  final bool enableTransform;
  final bool enableHaptic;

  const GlassAsyncButton({
    super.key,
    required this.label,
    required this.loadingLabel,
    this.icon,
    required this.isPrimary,
    required this.isDestructive,
    required this.enabled,
    required this.height,
    required this.spinnerPosition,
    this.textStyle,
    required this.effects,
    required this.foregroundColor,
    this.backgroundColor,
    required this.glassStyle,
    required this.onTap,
    this.enableTransform = true,
    this.enableHaptic = true,
  });

  @override
  State<GlassAsyncButton> createState() => _GlassAsyncButtonState();
}

class _GlassAsyncButtonState extends State<GlassAsyncButton>
    with SingleTickerProviderStateMixin {
  bool _isLoading = false;
  late final AnimationController _pressController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 110),
      reverseDuration: const Duration(milliseconds: 160),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    if (_isLoading || !widget.enabled) return;
    if (widget.enableHaptic) HapticFeedback.lightImpact();
    setState(() => _isLoading = true);
    try {
      await widget.onTap();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onTapDown(_) {
    if (!widget.enableTransform || !widget.enabled || _isLoading) return;
    _pressController.forward();
  }

  void _onTapUp(_) {
    if (!widget.enableTransform) return;
    _pressController.reverse();
  }

  void _onTapCancel() {
    if (!widget.enableTransform) return;
    _pressController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    IconData? leadingIcon;
    if (widget.icon is Icon) leadingIcon = (widget.icon as Icon).icon;

    final bool isEnabled = widget.enabled && !_isLoading;

    Widget button = GlassButton(
      effects: widget.effects,
      shape: GlassShapeType.pillHorizontal,
      style: widget.glassStyle,
      backgroundColor: widget.backgroundColor,
      height: widget.height,
      label: _isLoading ? widget.loadingLabel : widget.label,
      leadingIcon: leadingIcon,
      iconPosition: GlassButtonIconPosition.left,
      showSpinner: _isLoading,
      spinnerPosition: widget.spinnerPosition,
      textStyle: widget.textStyle,
      leadingIconColor: widget.foregroundColor,
      textColor: widget.foregroundColor,
      spinnerColor: widget.foregroundColor,
      leadingIconScale: 42,
      fontSize: 14,
      enabled: isEnabled,
      onTap: isEnabled ? _handleTap : () {},
    );

    if (!widget.enableTransform) return button;

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) => Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        ),
        child: button,
      ),
    );
  }
}