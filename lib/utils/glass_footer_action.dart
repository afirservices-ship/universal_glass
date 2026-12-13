import 'package:flutter/material.dart';
import 'package:universal_glass/enums/glass_enums.dart';

/// Modèle de données générique pour configurer une action dans le pied de page [GlassFooter].
class GlassFooterAction {
  final String label;
  final Widget? icon;
  final VoidCallback? onPressed;
  final GlassButtonActionType type;
  final bool enabled;

  const GlassFooterAction({
    required this.label,
    this.icon,
    this.onPressed,
    this.type = GlassButtonActionType.secondary,
    this.enabled = true,
  });
}
