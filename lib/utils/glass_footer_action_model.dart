import 'package:flutter/material.dart';
import 'package:universal_glass/enums/glass_enums.dart';


class GlassFooterActionModel {
  final String label;
  final Widget? icon;
  final VoidCallback? onPressed;
  final GlassButtonActionType type;
  final bool enabled;

  const GlassFooterActionModel({
    required this.label,
    this.icon,
    this.onPressed,
    this.type = GlassButtonActionType.secondary,
    this.enabled = true,
  });
}
