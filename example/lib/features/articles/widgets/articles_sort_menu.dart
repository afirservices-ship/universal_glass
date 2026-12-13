import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/features/articles/utils/articles_filter_sort.dart';
import 'package:universal_glass_example/previews/form/afir_button.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_profiles_notifier.dart';

/// ============================================================================
/// ARTICLES SORT MENU
/// ============================================================================
///
/// Menu permettant de choisir l'ordre d'affichage des articles.
///
/// Deux présentations sont disponibles :
/// - mode standard : bouton avec icône, libellé et flèche ;
/// - mode compact : bouton circulaire avec icône uniquement.
///
/// Le rayon du panneau popup reprend dynamiquement celui du profil
/// d'apparence actif utilisé par AfirButton.
///
/// Les effets personnalisés sont transmis à AfirButton.
/// Lorsque [effects] est null, le profil d'apparence actif est utilisé.
///
/// Les couleurs du texte, des icônes et du spinner sont automatiquement
/// résolues par AfirButtonState à partir du dégradé effectif.
class ArticlesSortMenu extends ConsumerStatefulWidget {
  const ArticlesSortMenu({
    super.key,
    required this.value,
    required this.onChanged,
    this.expanded = false,
    this.compact = false,
    this.effects,
  });

  /// Ordre de tri actuellement sélectionné.
  final ArticlesSortOption value;

  /// Callback appelé lorsque l'utilisateur sélectionne un autre tri.
  final ValueChanged<ArticlesSortOption> onChanged;

  /// En mode standard, occupe toute la largeur disponible.
  final bool expanded;

  /// Affiche un bouton compact avec l'icône uniquement.
  ///
  /// À activer lorsque l'espace horizontal ou vertical est limité,
  /// notamment dans la barre d'outils mobile des articles.
  final bool compact;

  /// Effets visuels personnalisés du bouton.
  ///
  /// Si null, AfirButton utilise les effets du profil d'apparence actif.
  final GlassEffects? effects;

  static const Map<ArticlesSortOption, String> _labels = {
    ArticlesSortOption.newestFirst: 'Plus récents',
    ArticlesSortOption.oldestFirst: 'Plus anciens',
    ArticlesSortOption.titleAscending: 'Titre : A → Z',
    ArticlesSortOption.titleDescending: 'Titre : Z → A',
    ArticlesSortOption.categoryAscending: 'Catégorie',
  };

  static const double _compactButtonSize = 50;

  @override
  ConsumerState<ArticlesSortMenu> createState() =>
      _ArticlesSortMenuState();
}

class _ArticlesSortMenuState extends ConsumerState<ArticlesSortMenu> {
  bool _isMenuOpen = false;

  String _labelFor(ArticlesSortOption option) {
    return ArticlesSortMenu._labels[option] ?? option.name;
  }

  void _handleOpenStateChanged(bool isOpen) {
    if (!mounted || _isMenuOpen == isOpen) return;

    setState(() {
      _isMenuOpen = isOpen;
    });
  }

  @override
  Widget build(BuildContext context) {
    // =========================================================================
    // PROFIL D'APPARENCE
    // =========================================================================

    // Même profil d'apparence que celui utilisé par AfirButtonState.
    final glassTheme = ref.watch(glassThemeProvider);

    final settings = ref.watch(
      appearanceProfileProvider(glassTheme.themeMode),
    );

    // Rayon effectif configuré dans les paramètres d'apparence.
    final double buttonBorderRadius =
        settings.button.effectiveBorderRadius;

    // =========================================================================
    // OPTIONS DU MENU
    // =========================================================================

    final colors = Theme.of(context).colorScheme;
    final currentLabel = _labelFor(widget.value);

    final options = ArticlesSortOption.values.map((option) {
      final selected = option == widget.value;

      return GlassMenuOption<ArticlesSortOption>(
        label: _labelFor(option),
        value: option,
        icon: selected ? Icons.check_rounded : null,
        isSelected: selected,
        foregroundColor: selected ? colors.primary : null,
      );
    }).toList(growable: false);

    // =========================================================================
    // MENU POPUP
    // =========================================================================

    return GlassMenu<ArticlesSortOption>(
      options: options,
      onOpenStateChanged: _handleOpenStateChanged,
      onSelected: widget.onChanged,
      config: GlassMenuConfig(
        type: GlassMenuType.popup,
        alignment: GlassMenuAlignment.center,
        side: GlassMenuSide.right,
        openBelowTrigger: true,
        closeOnItemTap: true,
        closeOnOutsideTap: true,
        enableAnimation: true,
        disableBackdropEffects: true,

        // Le rayon suit celui du profil AfirButton.
        borderRadius: buttonBorderRadius,

        elevation: 8,
        minWidth: 140,
        maxWidth: 220,
        padding: const EdgeInsets.all(6),
        itemPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        itemSpacing: 2,
        glassStyle: glassTheme.glassStyle,
      ),
      builder: (context, openMenu) {
        // =====================================================================
        // MODE COMPACT
        // =====================================================================

        if (widget.compact) {
          return Tooltip(
            message: 'Trier les articles : $currentLabel',
            child: AfirButton(
              label: currentLabel,
              effects: widget.effects,
              leadingIcon: Icons.sort_rounded,
              onTap: openMenu,
              enabled: true,
              onlyIcon: true,
              width: ArticlesSortMenu._compactButtonSize,
              height: ArticlesSortMenu._compactButtonSize,
              showGlow: false,
              shape: GlassShapeType.circle,
              useIconBubble: false,
              showTooltip: false,
            ),
          );
        }

        // =====================================================================
        // MODE STANDARD
        // =====================================================================

        return SizedBox(
          width: widget.expanded ? double.infinity : null,
          child: Tooltip(
            message: 'Trier les articles',
            child: AfirButton(
              label: currentLabel,
              effects: widget.effects,
              leadingIcon: Icons.sort_rounded,
              onTap: openMenu,
              enabled: true,
              width: widget.expanded ? double.infinity : null,
              height: 46,

              // La typographie est personnalisée.
              // La couleur reste automatiquement calculée.
              textStyle: const TextStyle(
                fontFamily: 'Trebuchet MS',
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),

              trailingIcon: Icons.keyboard_arrow_down_rounded,

              // La couleur de la flèche est également automatique.
              trailingIconTurns: _isMenuOpen ? 0.5 : 0.0,
              trailingIconAnimationDuration:
                  const Duration(milliseconds: 180),

              showGlow: false,
              shape: GlassShapeType.pill,
              useIconBubble: false,
              showTooltip: false,
            ),
          ),
        );
      },
    );
  }
}