
import 'package:flutter/material.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';

import 'card_bubble_button.dart';

// ============================================================================
// CARD BUBBLE ACTION
// ============================================================================

/// Configuration d'une action circulaire affichée sur une carte.
///
/// Cette classe est indépendante du rendu de la carte : elle décrit
/// uniquement l'icône, son état, son apparence et l'action à exécuter.
///
/// Paramètres disponibles :
/// - [icon] : icône du bouton.
/// - [onPressed] : callback exécuté lors du clic.
/// - [tooltip] : texte de l'infobulle.
/// - [iconColor] : couleur de l'icône.
/// - [backgroundColor] : couleur du fond.
/// - [activeColor] : couleur de l'état actif.
/// - [isActive] : indique si l'action est active.
/// - [enabled] : autorise ou désactive l'interaction.
/// - [semanticLabel] : libellé pour l'accessibilité.
/// - [iconSize] : taille de l'icône.
/// - [size] : diamètre du bouton.
///
/// Exemple :
///
/// ```dart
/// CardBubbleAction(
///   icon: Icons.favorite_border_rounded,
///   tooltip: 'Ajouter aux favoris',
///   semanticLabel: 'Ajouter aux favoris',
///   onPressed: () {
///     debugPrint('Ajout aux favoris');
///   },
/// )
/// ```
@immutable
class CardBubbleAction {
  const CardBubbleAction({
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.iconColor,
    this.backgroundColor,
    this.activeColor,
    this.isActive = false,
    this.enabled = true,
    this.semanticLabel,
    this.iconSize = 20,
    this.size = 32,
  });

  /// Icône de l'action.
  final IconData icon;

  /// Callback exécuté lorsque l'action est activée.
  final VoidCallback? onPressed;

  /// Texte de l'infobulle.
  final String? tooltip;

  /// Couleur normale de l'icône.
  final Color? iconColor;

  /// Couleur de fond personnalisée.
  final Color? backgroundColor;

  /// Couleur de l'état actif.
  final Color? activeColor;

  /// Indique si l'action est active.
  final bool isActive;

  /// Autorise ou non l'interaction.
  final bool enabled;

  /// Libellé d'accessibilité.
  final String? semanticLabel;

  /// Taille de l'icône.
  final double iconSize;

  /// Diamètre du bouton.
  final double size;
}

// ============================================================================
// CARD BUBBLE ACTIONS
// ============================================================================

/// Groupe réutilisable de boutons-bulles.
///
/// Permet d'afficher plusieurs [CardBubbleAction] avec une orientation,
/// un alignement, des espacements et une transformation Glass configurables.
///
/// La disposition peut être :
///
/// - Horizontale avec [Axis.horizontal].
/// - Verticale avec [Axis.vertical].
///
/// Le widget peut être utilisé seul, dans une [Row], une [Column] ou
/// dans un [Stack], notamment pour positionner les actions sur une carte.
///
/// Exemple — disposition horizontale :
///
/// ```dart
/// CardBubbleActions(
///   direction: Axis.horizontal,
///   alignment: MainAxisAlignment.end,
///   crossAxisAlignment: CrossAxisAlignment.center,
///   spacing: 12,
///   actions: [
///     CardBubbleAction(
///       icon: Icons.favorite_border_rounded,
///       tooltip: 'Favoris',
///       onPressed: () {},
///     ),
///     CardBubbleAction(
///       icon: Icons.share_rounded,
///       tooltip: 'Partager',
///       onPressed: () {},
///     ),
///     CardBubbleAction(
///       icon: Icons.more_horiz_rounded,
///       tooltip: 'Plus d’options',
///       onPressed: () {},
///     ),
///   ],
/// )
/// ```
///
/// Exemple — disposition verticale :
///
/// ```dart
/// CardBubbleActions(
///   direction: Axis.vertical,
///   alignment: MainAxisAlignment.start,
///   crossAxisAlignment: CrossAxisAlignment.center,
///   spacing: 10,
///   actions: [
///     CardBubbleAction(
///       icon: Icons.favorite_border_rounded,
///       tooltip: 'Favoris',
///       onPressed: () {},
///     ),
///     CardBubbleAction(
///       icon: Icons.bookmark_border_rounded,
///       tooltip: 'Enregistrer',
///       onPressed: () {},
///     ),
///     CardBubbleAction(
///       icon: Icons.more_vert_rounded,
///       tooltip: 'Plus d’options',
///       onPressed: () {},
///     ),
///   ],
/// )
/// ```
///
/// Exemple — transformation Glass personnalisée :
///
/// ```dart
/// CardBubbleActions(
///   direction: Axis.vertical,
///   transform: customTransform,
///   animationDuration: const Duration(milliseconds: 250),
///   actions: actions,
/// )
/// ```
class CardBubbleActions extends StatelessWidget {
  const CardBubbleActions({
    super.key,
    required this.actions,
    this.direction = Axis.horizontal,
    this.alignment = MainAxisAlignment.end,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.spacing = 8.0,
    this.runSpacing = 8.0,
    this.padding = EdgeInsets.zero,
    this.transform,
    this.animationDuration = const Duration(milliseconds: 180),
  });

  /// Liste des actions à afficher.
  final List<CardBubbleAction> actions;

  /// Orientation des actions.
  ///
  /// - [Axis.horizontal] : boutons alignés horizontalement.
  /// - [Axis.vertical] : boutons empilés verticalement.
  final Axis direction;

  /// Alignement dans l'axe principal.
  ///
  /// Pour une rangée horizontale, contrôle l'alignement horizontal.
  /// Pour une colonne verticale, contrôle l'alignement vertical.
  final MainAxisAlignment alignment;

  /// Alignement dans l'axe transversal.
  ///
  /// Pour une rangée horizontale, contrôle l'alignement vertical.
  /// Pour une colonne verticale, contrôle l'alignement horizontal.
  final CrossAxisAlignment crossAxisAlignment;

  /// Espacement entre les boutons dans l'axe principal.
  ///
  /// En disposition horizontale, espace les boutons horizontalement.
  /// En disposition verticale, ce paramètre conserve la même valeur
  /// pour l'espacement vertical entre les boutons.
  final double spacing;

  /// Espacement complémentaire pour une éventuelle disposition en plusieurs
  /// lignes ou colonnes.
  ///
  /// Dans cette implémentation, les boutons sont placés dans une seule
  /// [Row] ou une seule [Column] : ce paramètre est conservé pour
  /// permettre une évolution vers une disposition avec retour à la ligne.
  final double runSpacing;

  /// Marge intérieure du groupe de boutons.
  final EdgeInsetsGeometry padding;

  /// Transformation Glass personnalisée partagée par les boutons.
  final GlassControlTransform? transform;

  /// Durée des animations des boutons.
  final Duration animationDuration;

  @override
  Widget build(BuildContext context) {
    // Aucun bouton à afficher.
    if (actions.isEmpty) {
      return const SizedBox.shrink();
    }

    // ------------------------------------------------------------------------
    // CONSTRUCTION DES BOUTONS
    // ------------------------------------------------------------------------

    final List<Widget> buttons = actions.map((CardBubbleAction action) {
      return CardBubbleButton(
        icon: action.icon,
        tooltip: action.tooltip,
        iconColor: action.iconColor,
        backgroundColor: action.backgroundColor,
        activeColor: action.activeColor,
        isActive: action.isActive,
        enabled: action.enabled,
        semanticLabel: action.semanticLabel,
        size: action.size,
        iconSize: action.iconSize,
        onPressed: action.onPressed,
        transform: transform,
        animationDuration: animationDuration,
      );
    }).toList(growable: false);

    // ------------------------------------------------------------------------
    // DISPOSITION HORIZONTALE OU VERTICALE
    // ------------------------------------------------------------------------

    final Widget content;

    if (direction == Axis.horizontal) {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: alignment,
        crossAxisAlignment: crossAxisAlignment,
        children: _insertSpacing(
          buttons,
          spacing: spacing,
        ),
      );
    } else {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: alignment,
        crossAxisAlignment: crossAxisAlignment,
        children: _insertSpacing(
          buttons,
          spacing: spacing,
        ),
      );
    }

    // ------------------------------------------------------------------------
    // MARGE INTÉRIEURE
    // ------------------------------------------------------------------------

    return Padding(
      padding: padding,
      child: content,
    );
  }

  /// Insère un espacement constant entre les boutons.
  ///
  /// L'espacement est calculé selon [direction] :
  ///
  /// - Horizontal : espace en largeur.
  /// - Vertical : espace en hauteur.
  List<Widget> _insertSpacing(
    List<Widget> children, {
    required double spacing,
  }) {
    final List<Widget> result = <Widget>[];

    for (int index = 0; index < children.length; index++) {
      if (index > 0) {
        result.add(
          SizedBox(
            width: direction == Axis.horizontal ? spacing : 0,
            height: direction == Axis.vertical ? spacing : 0,
          ),
        );
      }

      result.add(children[index]);
    }

    return result;
  }
}
