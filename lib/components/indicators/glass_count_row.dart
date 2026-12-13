
import 'package:flutter/material.dart';
import 'package:universal_glass/components/glass_button.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/theme/glass_effects.dart';

import '../../core/layout/glass_layout_scope.dart';
import '../../settings/widgets/glass_text.dart';

import 'glass_count_row_config.dart';

/// ============================================================================
/// GLASS COUNT ROW
/// ============================================================================
///
/// Ligne générique d'indicateur de résultats.
///
/// Responsabilités :
/// - afficher une icône facultative ;
/// - afficher un libellé personnalisé ;
/// - s'adapter aux écrans compacts ;
/// - proposer une action secondaire facultative ;
/// - récupérer automatiquement les couleurs du contexte Glass.
///
/// La présentation est centralisée dans GlassCountRowConfig.
///
/// Indépendant de toute fonctionnalité métier.
///
class GlassCountRow extends StatelessWidget {
  const GlassCountRow({
    super.key,
    required this.label,
    required this.effects,
    this.icon,
    this.onReset,
    this.config = const GlassCountRowConfig(),
  });

  // ==========================================================================
  // CONTENU
  // ==========================================================================

  /// Libellé personnalisé de l'indicateur.
  final String label;

  /// Icône facultative de l'indicateur.
  final IconData? icon;

  // ==========================================================================
  // ACTION
  // ==========================================================================

  /// Action déclenchée lors de la réinitialisation.
  final VoidCallback? onReset;

  // ==========================================================================
  // CONFIGURATION
  // ==========================================================================

  /// Configuration visuelle et responsive.
  final GlassCountRowConfig config;

  /// Effets Glass appliqués au bouton secondaire.
  final GlassEffects effects;

  static const Color _defaultButtonForeground =
      Color.fromARGB(255, 199, 190, 163);

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final glass = GlassLayoutScope.maybeOf(context);

    final Color effectiveColor =
        config.foregroundColor ??
        glass?.palette.accent ??
        Theme.of(context).colorScheme.primary;

    final bool compact = config.compact;

    final double effectiveSpacing =
        config.spacing ?? (compact ? 5.0 : 8.0);

    final bool showIcon = icon != null && config.showIcon;

    final bool showReset =
        !compact && config.showReset && onReset != null;

    return Row(
      children: [
        if (showIcon) ...[
          Icon(
            icon,
            size: config.iconSize ?? (compact ? 16.0 : 18.0),
            color: effectiveColor,
          ),
          SizedBox(width: effectiveSpacing),
        ],

        Expanded(
          child: GlassText(
            label,
            fontSize: config.fontSize ?? (compact ? 12.0 : 14.0),
            fontWeight: FontWeight.w600,
            color: effectiveColor,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),

        if (showReset) ...[
          SizedBox(width: effectiveSpacing),

          GlassButton(
            label: config.resetLabel,
            leadingIcon: config.resetIcon,
            effects: effects,
            onTap: onReset!,
            enabled: true,
            height: config.resetHeight,
            textStyle: config.resetTextStyle ??
                const TextStyle(
                  fontFamily: 'Trebuchet MS',
                  fontSize: 13.0,
                  fontWeight: FontWeight.w600,
                  color: _defaultButtonForeground,
                ),
            showGlow: false,
            shape: GlassShapeType.pill,
            useIconBubble: false,
            showTooltip: false,
          ),
        ],
      ],
    );
  }
}

