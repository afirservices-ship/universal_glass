import 'package:flutter/material.dart';

import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/enums/glass_enums.dart';

import 'glass_toast_action.dart';
import 'glass_toast_controller.dart';

/// Entrée interne utilisée par [GlassToastManager].
///
/// Une entrée représente un Toast en attente ou actuellement affiché.
///
/// Cette classe ne construit aucun widget et ne manipule pas directement
/// l'[Overlay]. Elle conserve uniquement la configuration nécessaire
/// à l'affichage du Toast.
class GlassToastEntry {
  final GlassLayoutContext glass;
  final OverlayState overlayState;

  final String? title;
  final String message;

  final GlassToastType type;
  final GlassToastPosition position;
  final GlassStyle? style;
  final Color? backgroundColor;

  final Duration duration;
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

  final GlassToastController controller;

  GlassToastEntry({
    required this.glass,
    required this.overlayState,
    required this.message,
    required this.controller,
    this.title,
    this.type = GlassToastType.info,
    this.position = GlassToastPosition.topCenter,
    this.style,
    this.backgroundColor,
    this.duration = const Duration(seconds: 3),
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
  });

  /// Identifiant unique du Toast.
  ///
  /// L'ID appartient au contrôleur afin d'éviter toute duplication
  /// de l'état d'identification.
  String get id => controller.id;
}