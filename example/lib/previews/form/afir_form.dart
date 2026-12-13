import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';
import 'afir_form_state.dart';

class AfirForm extends ConsumerStatefulWidget {
  final GlobalKey<FormState>? formKey;
  final String? title;
  final String? subtitle;
  final IconData? icon;
  final Widget? leading;
  final Widget? header;
  final Widget? pinnedTop;
  final List<Widget> children;
  final List<GlassAction>? footerActions;
  final Widget? customActions;
  final EdgeInsetsGeometry? padding;
  final double? spacing;
  final AutovalidateMode? autovalidateMode;
  final VoidCallback? onChanged;
  final GlassStyle? style;
  final GlassEffects? effects;
  final BorderRadius? borderRadius;
  final double? maxHeight;
  final Color? headerBackgroundColor;
  final Color? footerBackgroundColor;
  final GlassFooterColor? footerColor;
  final double? headerHeight;
  final double? footerHeight;
  final double? footerMinHeight;

  const AfirForm({
    super.key,
    this.formKey,
    this.title,
    this.subtitle,
    this.icon,
    this.leading,
    this.header,
    this.pinnedTop,
    required this.children,
    this.footerActions,
    this.customActions,
    this.padding,
    this.spacing,
    this.autovalidateMode,
    this.onChanged,
    this.style,
    this.effects,
    this.borderRadius,
    this.maxHeight,
    this.headerBackgroundColor,
    this.footerBackgroundColor,
    this.footerColor,
    this.headerHeight,
    this.footerHeight,
    this.footerMinHeight,
  });

  @override
  ConsumerState<AfirForm> createState() => AfirFormState();
}