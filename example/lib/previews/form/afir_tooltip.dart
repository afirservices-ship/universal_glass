import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/glass.dart';

import 'afir_tooltip_state.dart';

/// ============================================================================
/// AFIR TOOLTIP
/// ============================================================================
///
/// Adaptateur AfirServices autour de [GlassBalloonWrapper].
///
/// Le positionnement, le comportement hover/focus/long-press et le rendu
/// graphique restent entièrement gérés par Universal Glass.
class AfirTooltip extends ConsumerStatefulWidget {
  final Widget child;

  /// Titre affiché dans le tooltip.
  final String title;

  /// Contenu descriptif affiché dans le tooltip.
  final String body;

  /// Type d'icône par défaut du tooltip.
  ///
  /// [isWarning] est prioritaire lorsqu'il vaut `true`.
  final GlassTooltipIcon iconType;

  /// Force l'affichage du tooltip en mode warning.
  ///
  /// Lorsque `true`, [iconType] est remplacé par
  /// [GlassTooltipIcon.warning].
  final bool isWarning;

  /// Position de la bulle par rapport au widget enfant.
  final GlassTooltipPosition position;

  /// Couleur de fond du tooltip.
  final Color? backgroundColor;

  /// Dégradé du tooltip.
  final Gradient? gradient;

  /// Couleur de la bordure.
  final Color? borderColor;

  /// Épaisseur de la bordure.
  final double borderWidth;

  /// Rayon des angles.
  final double borderRadius;

  /// Largeur de la flèche.
  final double arrowWidth;

  /// Hauteur de la flèche.
  final double arrowHeight;

  /// Décalage de la flèche.
  final double arrowOffset;

  /// Largeur par défaut du tooltip.
  final double width;

  /// Override ponctuel de la largeur maximale du tooltip.
  ///
  /// Lorsqu'elle est renseignée, cette valeur est utilisée à la place
  /// de [width].
  final double? maxWidth;

  /// Couleur de l'icône information.
  final Color? infoIconColor;

  /// Couleur de l'icône warning.
  final Color? warnIconColor;

  /// Couleur du titre.
  final Color? titleColor;

  /// Couleur du corps du tooltip.
  final Color? bodyColor;

  /// Délai avant l'affichage au survol.
  final Duration hoverDelay;

  /// Durée d'affichage du tooltip.
  final Duration visibleDuration;

  /// Active ou désactive le tooltip.
  final bool enabled;

  const AfirTooltip({
    super.key,
    required this.child,
    required this.title,
    required this.body,
    this.iconType = GlassTooltipIcon.info,
    this.isWarning = false,
    this.position = GlassTooltipPosition.top,
    this.backgroundColor = const Color.fromARGB(255, 252, 252, 153),
    this.gradient,
    this.borderColor = Colors.black,
    this.borderWidth = 1,
    this.borderRadius = 8,
    this.arrowWidth = 12,
    this.arrowHeight = 12,
    this.arrowOffset = 20,
    this.width = 220,
    this.maxWidth,
    this.infoIconColor = const Color(0xFF107573),
    this.warnIconColor = const Color(0xFFD32F2F),
    this.titleColor = Colors.black,
    this.bodyColor = Colors.black,
    this.hoverDelay = const Duration(milliseconds: 400),
    this.visibleDuration = const Duration(seconds: 5),
    this.enabled = true,
  });

  @override
  ConsumerState<AfirTooltip> createState() => AfirTooltipState();
}