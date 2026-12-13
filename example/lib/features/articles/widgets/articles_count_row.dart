import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/previews/form/afir_button.dart';

/// ============================================================================
/// ARTICLES COUNT ROW
/// ============================================================================
///
/// Compteur des articles et des résultats filtrés.
///
/// Responsabilités :
/// - afficher le nombre total d'articles publiés ;
/// - afficher le nombre de résultats après filtrage ;
/// - proposer une réinitialisation des filtres ;
/// - récupérer automatiquement le thème Glass actif.
///
/// Le composant est indépendant de ArticlesToolbar.
///
class ArticlesCountRow extends ConsumerWidget {
  const ArticlesCountRow({
    super.key,
    required this.totalCount,
    required this.resultCount,
    required this.compact,
    required this.hasActiveFilters,
    required this.onReset,
  });

  // ==========================================================================
  // PROPRIÉTÉS
  // ==========================================================================

  final int totalCount;
  final int resultCount;
  final bool compact;
  final bool hasActiveFilters;
  final VoidCallback onReset;

  static const Color _buttonForeground =
      Color.fromARGB(255, 199, 190, 163);

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GlassThemeState theme = ref.watch(glassThemeProvider);

    final GlassLayoutContext? glass = GlassLayoutScope.maybeOf(context);

    return Row(
      children: [
        Icon(
          Icons.article_rounded,
          size: compact ? 16.0 : 18.0,
          color: glass?.palette.primary ??
              Theme.of(context).colorScheme.primary,
        ),

        SizedBox(width: compact ? 5.0 : 8.0),

        Expanded(
          child: GlassText(
            _buildCountLabel(),
            fontSize: compact ? 12.0 : 14.0,
            fontWeight: FontWeight.w600,
            glassStyle: theme.glassStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),

        if (!compact && hasActiveFilters) ...[
          const SizedBox(width: 8.0),

          AfirButton(
            label: 'Réinitialiser',
            leadingIcon: Icons.filter_alt_off_rounded,
            onTap: onReset,
            enabled: true,
            height: 46.0,
            textStyle: const TextStyle(
              fontFamily: 'Trebuchet MS',
              fontSize: 13.0,
              fontWeight: FontWeight.w600,
              color: _buttonForeground,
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

  // ==========================================================================
  // LIBELLÉ DU COMPTEUR
  // ==========================================================================

  String _buildCountLabel() {
    if (totalCount == 0) {
      return 'Aucun article publié';
    }

    if (resultCount == totalCount) {
      return totalCount == 1
          ? '1 article publié'
          : '$totalCount articles publiés';
    }

    return '$resultCount résultat${resultCount > 1 ? 's' : ''} '
        'sur $totalCount article${totalCount > 1 ? 's' : ''}';
  }
}