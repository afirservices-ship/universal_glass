import 'package:flutter/material.dart';

import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/enums/glass_enums.dart';

import 'glass_toast_action.dart';
import 'glass_toast_controller.dart';
import 'glass_toast_state.dart';

class GlassToast extends StatefulWidget {
  final GlassLayoutContext glass;

  final String? title;
  final String message;

  final IconData icon;
  final Color statusColor;

  final Duration duration;
  final GlassToastPosition position;
  final GlassStyle style;
  final Color backgroundColor;
  final double backgroundOpacity;

  final double? width;
  final double maxWidth;

  final bool showIcon;
  final bool showCloseButton;
  final bool showProgress;
  final bool persistent;

  final GlassToastAction? action;

  final VoidCallback? onTap;
  final VoidCallback? onDismiss;

  final VoidCallback onOverlayDismiss;
  final GlassToastController? controller;

  const GlassToast({
    super.key,
    required this.glass,
    this.title,
    required this.message,
    required this.icon,
    required this.statusColor,
    required this.duration,
    required this.position,
    required this.style,
    required this.backgroundColor,
    this.backgroundOpacity = 0.90,
    this.width,
    this.maxWidth = 420.0,
    this.showIcon = true,
    this.showCloseButton = false,
    this.showProgress = false,
    this.persistent = false,
    this.action,
    this.onTap,
    this.onDismiss,
    required this.onOverlayDismiss,
    this.controller,
  });

  @override
  GlassToastState createState() => GlassToastState();
}