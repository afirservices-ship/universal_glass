
import 'package:flutter/material.dart';

/// ============================================================================
/// CARD DETAIL ACTIONS
/// ============================================================================
///
/// Barre d'actions réutilisable pour GenericCardDetail.
///
/// Actions intégrées :
/// - partage ;
/// - ajout ou retrait des favoris ;
/// - retour à la page précédente.
///
/// Des actions personnalisées peuvent également être ajoutées.
///
/// Exemple :
///
/// ```dart
/// CardDetailActions(
///   onShare: () {
///     debugPrint('Partager le contenu');
///   },
///   onFavorite: () {
///     debugPrint('Modifier les favoris');
///   },
///   isFavorite: false,
/// )
/// ```
///
/// Exemple avec des actions personnalisées :
///
/// ```dart
/// CardDetailActions(
///   onShare: onShare,
///   onFavorite: onFavorite,
///   isFavorite: isFavorite,
///   customActions: [
///     CardDetailCustomAction(
///       label: 'Réserver',
///       icon: Icons.event_available_outlined,
///       onPressed: onReserve,
///       isPrimary: true,
///     ),
///   ],
/// )
/// ```
///
/// Les callbacks restent sous la responsabilité de l'application appelante.
/// Ce widget ne déclenche pas lui-même de service de partage ou de favoris.
class CardDetailActions extends StatelessWidget {
  /// Crée une barre d'actions.
  const CardDetailActions({
    super.key,
    this.onShare,
    this.onFavorite,
    this.onBack,
    this.isFavorite = false,
    this.showShare = true,
    this.showFavorite = true,
    this.showBack = true,
    this.showLabels = true,
    this.customActions = const <CardDetailCustomAction>[],
    this.alignment = WrapAlignment.start,
    this.spacing = 12,
    this.runSpacing = 12,
    this.favoriteColor,
  })  : assert(spacing >= 0),
        assert(runSpacing >= 0);

  /// Callback de partage.
  final VoidCallback? onShare;

  /// Callback de modification des favoris.
  final VoidCallback? onFavorite;

  /// Callback de retour personnalisé.
  ///
  /// Si ce callback est absent, le widget utilise Navigator.maybePop.
  final VoidCallback? onBack;

  /// État actuel du favori.
  final bool isFavorite;

  /// Affiche ou masque le bouton de partage.
  final bool showShare;

  /// Affiche ou masque le bouton de favoris.
  final bool showFavorite;

  /// Affiche ou masque le bouton de retour.
  final bool showBack;

  /// Affiche les libellés des boutons.
  ///
  /// Si cette valeur est false, seuls les boutons avec leurs icônes sont
  /// affichés. Les infobulles restent disponibles.
  final bool showLabels;

  /// Actions supplémentaires.
  final List<CardDetailCustomAction> customActions;

  /// Alignement horizontal des boutons.
  final WrapAlignment alignment;

  /// Espacement horizontal entre les boutons.
  final double spacing;

  /// Espacement vertical entre les lignes.
  final double runSpacing;

  /// Couleur personnalisée de l'icône de favori.
  final Color? favoriteColor;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final List<Widget> actions = <Widget>[];

    // ------------------------------------------------------------------------
    // SHARE
    // ------------------------------------------------------------------------
    if (showShare) {
      actions.add(
        _buildStandardAction(
          context,
          icon: Icons.share_outlined,
          label: 'Partager',
          tooltip: 'Partager le contenu',
          onPressed: onShare,
          isPrimary: false,
        ),
      );
    }

    // ------------------------------------------------------------------------
    // FAVORITE
    // ------------------------------------------------------------------------
    if (showFavorite) {
      actions.add(
        _buildStandardAction(
          context,
          icon: isFavorite
              ? Icons.favorite_rounded
              : Icons.favorite_border_rounded,
          label: isFavorite ? 'Dans les favoris' : 'Ajouter aux favoris',
          tooltip: isFavorite
              ? 'Retirer des favoris'
              : 'Ajouter aux favoris',
          onPressed: onFavorite,
          isPrimary: false,
          foregroundColor: favoriteColor ??
              (isFavorite ? Colors.redAccent : colors.primary),
        ),
      );
    }

    // ------------------------------------------------------------------------
    // CUSTOM ACTIONS
    // ------------------------------------------------------------------------
    for (final CardDetailCustomAction action in customActions) {
      actions.add(
        _buildCustomAction(
          context,
          action,
        ),
      );
    }

    // ------------------------------------------------------------------------
    // BACK
    // ------------------------------------------------------------------------
    if (showBack) {
      actions.add(
        _buildStandardAction(
          context,
          icon: Icons.arrow_back_rounded,
          label: 'Retour',
          tooltip: 'Retour à la page précédente',
          onPressed: onBack ?? () => Navigator.of(context).maybePop(),
          isPrimary: false,
        ),
      );
    }

    if (actions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Wrap(
      alignment: alignment,
      spacing: spacing,
      runSpacing: runSpacing,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: actions,
    );
  }

  /// Construit une action standard.
  Widget _buildStandardAction(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String tooltip,
    required VoidCallback? onPressed,
    required bool isPrimary,
    Color? foregroundColor,
  }) {
    if (!showLabels) {
      return IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(
          icon,
          color: foregroundColor,
        ),
        style: IconButton.styleFrom(
          foregroundColor: foregroundColor,
        ),
      );
    }

    if (isPrimary) {
      return FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
      );
    }

    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(
        icon,
        color: foregroundColor,
      ),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: foregroundColor,
      ),
    );
  }

  /// Construit une action personnalisée.
  Widget _buildCustomAction(
    BuildContext context,
    CardDetailCustomAction action,
  ) {
    if (!showLabels) {
      return IconButton(
        tooltip: action.tooltip ?? action.label,
        onPressed: action.onPressed,
        icon: Icon(
          action.icon,
          color: action.foregroundColor,
        ),
        style: IconButton.styleFrom(
          foregroundColor: action.foregroundColor,
          backgroundColor: action.backgroundColor,
        ),
      );
    }

    if (action.isPrimary) {
      return FilledButton.icon(
        onPressed: action.onPressed,
        icon: Icon(action.icon),
        label: Text(action.label),
        style: FilledButton.styleFrom(
          backgroundColor: action.backgroundColor,
          foregroundColor: action.foregroundColor,
        ),
      );
    }

    return OutlinedButton.icon(
      onPressed: action.onPressed,
      icon: Icon(action.icon),
      label: Text(action.label),
      style: OutlinedButton.styleFrom(
        foregroundColor: action.foregroundColor,
        backgroundColor: action.backgroundColor,
        side: action.borderColor == null
            ? null
            : BorderSide(color: action.borderColor!),
      ),
    );
  }
}

/// ============================================================================
/// CARD DETAIL CUSTOM ACTION
/// ============================================================================
///
/// Décrit une action personnalisée de CardDetailActions.
///
/// Exemple :
///
/// ```dart
/// const CardDetailCustomAction(
///   label: 'Réserver',
///   icon: Icons.event_available_outlined,
///   isPrimary: true,
/// )
/// ```
@immutable
class CardDetailCustomAction {
  /// Crée une action personnalisée.
  const CardDetailCustomAction({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.isPrimary = false,
    this.foregroundColor,
    this.backgroundColor,
    this.borderColor,
  });

  /// Texte affiché sur le bouton.
  final String label;

  /// Icône du bouton.
  final IconData icon;

  /// Callback exécuté lors de l'appui.
  final VoidCallback? onPressed;

  /// Infobulle facultative.
  final String? tooltip;

  /// Indique si le bouton utilise le style principal.
  final bool isPrimary;

  /// Couleur du texte et de l'icône.
  final Color? foregroundColor;

  /// Couleur du fond.
  final Color? backgroundColor;

  /// Couleur de la bordure.
  final Color? borderColor;
}

