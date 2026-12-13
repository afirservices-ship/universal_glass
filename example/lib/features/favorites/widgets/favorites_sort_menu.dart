import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/previews/form/afir_button.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_profiles_notifier.dart';


import '../utils/favorites_filter_sort.dart';

/// ============================================================================
/// FAVORITES SORT MENU
/// ============================================================================
///
/// Menu permettant de choisir l'ordre d'affichage des favoris.
///
/// Deux présentations sont disponibles :
/// - mode standard : bouton avec icône, libellé et flèche ;
/// - mode compact : bouton circulaire avec icône uniquement.
///
/// Le rayon du panneau popup reprend dynamiquement celui du profil
/// d'apparence actif utilisé par AfirButton.
///
/// Les effets visuels personnalisés sont transmis à AfirButton.
/// Lorsque [effects] est null, le profil d'apparence actif est utilisé.
///
/// Les couleurs du texte, des icônes et du spinner sont automatiquement
/// résolues par AfirButtonState à partir du dégradé effectif.
class FavoritesSortMenu extends ConsumerStatefulWidget {
  const FavoritesSortMenu({
    super.key,
    required this.value,
    required this.onChanged,
    this.expanded = false,
    this.compact = false,
    this.effects,
  });

  /// Ordre de tri actuellement sélectionné.
  final FavoritesSortOption value;

  /// Callback appelé lorsque l'utilisateur sélectionne un autre tri.
  final ValueChanged<FavoritesSortOption> onChanged;

  /// En mode standard, occupe toute la largeur disponible.
  final bool expanded;

  /// Affiche un bouton compact avec l'icône uniquement.
  ///
  /// À activer lorsque l'espace horizontal ou vertical est limité,
  /// notamment dans la barre d'outils mobile des favoris.
  final bool compact;

  /// Effets visuels personnalisés du bouton.
  ///
  /// Si null, AfirButton utilise les effets du profil d'apparence actif.
  final GlassEffects? effects;

  static const Map<FavoritesSortOption, String> _labels = {
    FavoritesSortOption.newestFirst: 'Plus récents',
    FavoritesSortOption.oldestFirst: 'Plus anciens',
    FavoritesSortOption.titleAscending: 'Titre : A → Z',
    FavoritesSortOption.titleDescending: 'Titre : Z → A',
    FavoritesSortOption.categoryAscending: 'Catégorie',
  };

  static const double _compactButtonSize = 50;

  @override
  ConsumerState<FavoritesSortMenu> createState() =>
      _FavoritesSortMenuState();
}

class _FavoritesSortMenuState extends ConsumerState<FavoritesSortMenu> {
  bool _isMenuOpen = false;

  String _labelFor(FavoritesSortOption option) {
    return FavoritesSortMenu._labels[option] ?? option.name;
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

    final options = FavoritesSortOption.values.map((option) {
      final selected = option == widget.value;

      return GlassMenuOption<FavoritesSortOption>(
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

    return GlassMenu<FavoritesSortOption>(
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
            message: 'Trier les favoris : $currentLabel',
            child: AfirButton(
              label: currentLabel,
              effects: widget.effects,
              leadingIcon: Icons.sort_rounded,
              onTap: openMenu,
              enabled: true,
              onlyIcon: true,
              width: FavoritesSortMenu._compactButtonSize,
              height: FavoritesSortMenu._compactButtonSize,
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
            message: 'Trier les favoris',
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

              // La couleur de la flèche est automatiquement calculée.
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