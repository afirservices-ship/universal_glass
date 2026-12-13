import 'package:flutter/material.dart';
import 'package:universal_glass/utils/generic_bubble.dart';

import 'package:universal_glass/components/cards/models/card_metadata.dart';
import 'package:universal_glass/components/cards/widgets/card_metadata_view.dart';
import 'package:universal_glass/components/surface/glass_surface_container.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/settings/widgets/glass_text.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';

/// ============================================================================
/// CARD DETAIL METADATA
/// ============================================================================
///
/// Affiche les métadonnées complémentaires d'une fiche détaillée.
///
/// Deux rendus sont disponibles :
/// - rendu classique délégué à [CardMetadataView] ;
/// - rendu Glass avec une surface indépendante pour chaque métadonnée.
///
/// Fonctionnalités :
/// - titre facultatif ;
/// - dispositions classiques inline, list, chips ou grid ;
/// - cartes Glass individuelles ;
/// - icônes dans des bulles convexes ;
/// - couleurs, badges et valeurs mises en évidence ;
/// - adaptation responsive selon le contexte Glass disponible ;
/// - fonctionnement sécurisé lorsque le composant est utilisé hors
///   d'un [GlassLayoutScope].
///
/// Exemple :
///
/// `dart
/// CardDetailMetadata(
///   title: 'Caractéristiques',
// ignore: unintended_html_in_doc_comment
///   metadata: const <CardMetadata>[
///     CardMetadata(
///       label: 'Prix',
///       value: '22 500 000 FCFA',
///       icon: Icons.payments_rounded,
///       isHighlighted: true,
///     ),
///     CardMetadata(
///       label: 'Superficie',
///       value: '240 m²',
///       icon: Icons.landscape_rounded,
///     ),
///     CardMetadata(
///       label: 'Disponibilité',
///       value: 'Disponible',
///       icon: Icons.check_circle_rounded,
///       isBadge: true,
///       backgroundColor: Color(0xFF1B7D57),
///     ),
///   ],
///   useGlassCards: true,
///   minItemWidth: 150,
/// )
/// `
class CardDetailMetadata extends StatelessWidget {
  const CardDetailMetadata({
    super.key,
    required this.metadata,
    this.layout = CardMetadataLayout.grid,
    this.title = 'Caractéristiques',
    this.showTitle = true,
    this.showMetadata = true,
    this.showIcons = true,
    this.showLabels = true,
    this.showContainer = false,
    this.spacing = 16.0,
    this.runSpacing = 12.0,
    this.iconSize = 16.0,
    this.padding = const EdgeInsets.all(16.0),
    this.borderRadius = 16.0,
    this.backgroundColor,
    this.borderColor,
    this.labelStyle,
    this.valueStyle,
    this.titleStyle,
    this.labelColor,
    this.valueColor,
    this.gridColumns = 2,
    this.showBadgeBackground = true,
    this.showHighlightedBackground = false,
    this.highlightedBackgroundColor,
    this.itemBuilder,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.useGlassCards = false,
    this.minItemWidth = 150.0,
    this.cardMinHeight = 10.0,
    this.iconBubbleSize = 20,
  }) : assert(spacing >= 0, 'spacing doit être positif ou nul.'),
       assert(runSpacing >= 0, 'runSpacing doit être positif ou nul.'),
       assert(iconSize >= 0, 'iconSize doit être positif ou nul.'),
       assert(gridColumns > 0, 'gridColumns doit être supérieur à zéro.'),
       assert(minItemWidth > 0, 'minItemWidth doit être supérieur à zéro.'),
       assert(cardMinHeight >= 0, 'cardMinHeight doit être positif ou nul.');

  /// Métadonnées à afficher.
  final List<CardMetadata> metadata;

  /// Disposition utilisée en mode classique.
  final CardMetadataLayout layout;

  /// Titre de la section.
  final String title;

  /// Affiche ou masque le titre.
  final bool showTitle;

  /// Affiche ou masque les métadonnées.
  final bool showMetadata;

  /// Affiche ou masque les icônes.
  final bool showIcons;

  /// Affiche ou masque les libellés.
  final bool showLabels;

  /// Enveloppe la section dans un conteneur classique.
  ///
  /// Ce paramètre ne remplace pas les surfaces individuelles du mode Glass.
  final bool showContainer;

  /// Espacement horizontal entre les éléments.
  final double spacing;

  /// Espacement vertical entre les rangées.
  final double runSpacing;

  /// Taille des icônes en mode classique.
  final double iconSize;

  final double iconBubbleSize;

  /// Marge intérieure du conteneur classique.
  final EdgeInsetsGeometry padding;

  /// Rayon des coins du conteneur classique.
  final double borderRadius;

  /// Couleur de fond du conteneur classique.
  final Color? backgroundColor;

  /// Couleur de bordure du conteneur classique.
  final Color? borderColor;

  /// Style des libellés.
  final TextStyle? labelStyle;

  /// Style des valeurs.
  final TextStyle? valueStyle;

  /// Style du titre.
  final TextStyle? titleStyle;

  /// Couleur par défaut des libellés.
  final Color? labelColor;

  /// Couleur par défaut des valeurs.
  final Color? valueColor;

  /// Nombre de colonnes du rendu classique en grille.
  final int gridColumns;

  /// Affiche le fond des badges.
  final bool showBadgeBackground;

  /// Affiche un fond pour les valeurs mises en évidence.
  final bool showHighlightedBackground;

  /// Couleur du fond des valeurs mises en évidence.
  final Color? highlightedBackgroundColor;

  /// Personnalise le rendu d'une métadonnée en mode classique.
  final Widget Function(BuildContext context, CardMetadata metadata, int index)?
  itemBuilder;

  /// Alignement transversal du contenu classique.
  final CrossAxisAlignment crossAxisAlignment;

  /// Alignement principal du contenu classique.
  final MainAxisAlignment mainAxisAlignment;

  /// Affiche chaque métadonnée dans sa propre surface Glass.
  ///
  /// Si aucun [GlassLayoutScope] n'est disponible, le composant utilise
  /// automatiquement le rendu classique pour éviter une exception.
  final bool useGlassCards;

  /// Largeur minimale souhaitée pour chaque carte Glass.
  ///
  /// Le nombre de colonnes est calculé à partir de la largeur disponible.
  final double minItemWidth;

  /// Hauteur minimale des cartes Glass.
  final double cardMinHeight;

  /// Transformation convexe commune aux bulles d'icônes.
  static const GlassControlTransform _bubbleTransform =
      //GlassControlTransform.convex(depth: 5, bevel: 3);
 GlassControlTransform.extrudedLong();
  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    if (!showMetadata || metadata.isEmpty) {
      return const SizedBox.shrink();
    }

    final List<Widget> children = <Widget>[];

    if (showTitle && title.trim().isNotEmpty) {
      children.add(
        useGlassCards
            ? GlassText(title, fontSize: 18, fontWeight: FontWeight.w700)
            : Text(
                title,
                style:
                    titleStyle ??
                    Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
      );

      children.add(const SizedBox(height: 12));
    }

    children.add(
      useGlassCards ? _buildGlassMetadata(context) : _buildClassicMetadata(),
    );

    final Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );

    if (!showContainer || useGlassCards) {
      return content;
    }

    final ThemeData theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ?? theme.colorScheme.outlineVariant,
        ),
      ),
      child: content,
    );
  }

  // ===========================================================================
  // CLASSIC RENDERING
  // ===========================================================================

  /// Construit le rendu classique existant.
  Widget _buildClassicMetadata() {
    return CardMetadataView(
      metadata: metadata,
      layout: layout,
      spacing: spacing,
      runSpacing: runSpacing,
      iconSize: iconSize,
      showIcons: showIcons,
      showLabels: showLabels,
      labelStyle: labelStyle,
      valueStyle: valueStyle,
      labelColor: labelColor,
      valueColor: valueColor,
      gridColumns: gridColumns,
      showBadgeBackground: showBadgeBackground,
      showHighlightedBackground: showHighlightedBackground,
      highlightedBackgroundColor: highlightedBackgroundColor,
      crossAxisAlignment: crossAxisAlignment,
      mainAxisAlignment: mainAxisAlignment,
      itemBuilder: itemBuilder,
    );
  }

  // ===========================================================================
  // GLASS GRID
  // ===========================================================================

  /// Construit une grille de surfaces Glass individuelles.
  ///
  /// Le contexte est récupéré avec [GlassLayoutScope.maybeOf] afin de ne
  /// jamais déclencher l'exception produite par [GlassLayoutScope.of] lorsque
  /// le composant est placé hors d'un scope.
  ///
  /// En l'absence du contexte Glass, le rendu classique sert de solution
  /// de repli. Cela permet notamment d'utiliser ce composant dans des fiches
  /// autonomes, des dialogues ou des aperçus.
  Widget _buildGlassMetadata(BuildContext context) {
    final GlassLayoutContext? glass = GlassLayoutScope.maybeOf(context);

    if (glass == null) {
      return _buildClassicMetadata();
    }

    final double horizontalSpacing = glass.spacing(spacing);
    final double verticalSpacing = glass.spacing(runSpacing);
    final double minimumWidth = glass.size(minItemWidth);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double availableWidth = constraints.maxWidth;

        if (!availableWidth.isFinite || availableWidth <= 0) {
          return const SizedBox.shrink();
        }

        final double safeMinimumWidth = minimumWidth > 0 ? minimumWidth : 1.0;

        final int columns =
            ((availableWidth + horizontalSpacing) /
                    (safeMinimumWidth + horizontalSpacing))
                .floor()
                .clamp(1, metadata.length);

        final double itemWidth =
            (availableWidth - (columns - 1) * horizontalSpacing) / columns;

        return Wrap(
          spacing: horizontalSpacing,
          runSpacing: verticalSpacing,
          children: <Widget>[
            for (final CardMetadata item in metadata)
              SizedBox(
                width: itemWidth,
                child: _buildGlassCard(context, glass, item),
              ),
          ],
        );
      },
    );
  }

  // ===========================================================================
  // GLASS CARD
  // ===========================================================================

  /// Construit une surface Glass pour une métadonnée.
  ///
  /// Si le libellé est affiché et contient du texte :
  /// - l'icône et le libellé sont sur la première ligne ;
  /// - la valeur est affichée en dessous.
  ///
  /// Si le libellé est absent ou masqué :
  /// - l'icône et la valeur sont alignées horizontalement ;
  /// - la carte est plus compacte en hauteur.
  ///
  
  /// Les badges et les couleurs personnalisées sont conservés.
  Widget _buildGlassCard(
    BuildContext context,
    GlassLayoutContext glass,
    CardMetadata item,
  ) 
  {
    final palette = glass.palette;
    final theme = glass.theme;

    final bool compact = glass.isSmallMobile;
    final Color accent = palette.accent;

    final bool hasVisibleLabel =
        showLabels && (item.label?.trim().isNotEmpty ?? false);

    final Color effectiveLabelColor =
        item.labelColor ?? labelColor ?? palette.textSecondary;

    final Color effectiveValueColor =
        item.valueColor ??
        valueColor ??
        (item.isHighlighted ? accent : palette.textPrimary);

    final double effectiveIconSize = glass.size(compact ?iconSize : 18.0);
    final double innerPadding = glass.spacing(compact ? 4.0 : 8.0);
    final double effectiveSpacing = glass.spacing(6.0);
    final double effectiveiconBubbleSize = glass.size(compact ? iconBubbleSize : 25.0);

    // -------------------------------------------------------------------------
    // ICÔNE
    // -------------------------------------------------------------------------

// -------------------------------------------------------------------------
// ICÔNE DANS UNE BULLE RÉUTILISABLE
// -------------------------------------------------------------------------

Widget? iconBubble;

if (showIcons && item.icon != null) 
{
  final Color bubbleBackground = accent.withValues(alpha: 0.15);
 

  iconBubble = GenericBubble(
  width: effectiveiconBubbleSize,
  height: effectiveiconBubbleSize,
  circle: true,
  padding: EdgeInsets.zero,
  backgroundColor: bubbleBackground,
  borderColor: accent.withValues(alpha: 0.18),
  alignment: Alignment.center,
  transform: _bubbleTransform,
  child: Icon(
    item.icon,
    size: effectiveIconSize,
    color: accent,
    
  ),
);
}

    // -------------------------------------------------------------------------
    // VALEUR OU BADGE
    // -------------------------------------------------------------------------

    final Widget valueWidget = item.isBadge
        ? _buildBadge(
            item: item,
            glass: glass,
            accent: accent,
            valueColor: effectiveValueColor,
            compact: compact,
          )
        : GlassText(
            item.value,
            fontSize: item.isHighlighted
                ? (compact ? 15.0 : 18.0)
                : (compact ? 12.0 : 14.0),
            fontWeight: item.isHighlighted ? FontWeight.bold : FontWeight.w600,
            color: effectiveValueColor,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          );

    // -------------------------------------------------------------------------
    // LIBELLÉ PRÉSENT : ICÔNE + LIBELLÉ, PUIS VALEUR
    // -------------------------------------------------------------------------

    final Widget content;

    if (hasVisibleLabel) {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              if (iconBubble != null) ...<Widget>[
                iconBubble,
                SizedBox(width: effectiveSpacing),
              ],
              Expanded(
                child: GlassText(
                  item.label?.trim() ?? '',
                  fontSize: compact ? 11.0 : 12.0,
                  fontWeight: FontWeight.w500,
                  color: effectiveLabelColor,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          SizedBox(height: glass.spacing(2.0)),
          Padding(
            padding: EdgeInsets.only(left: glass.spacing(10.0)),
            child: valueWidget,
          ),
          //valueWidget,
        ],
      );
    } else {
      // -----------------------------------------------------------------------
      // SANS LIBELLÉ : ICÔNE + VALEUR SUR UNE SEULE LIGNE
      // -----------------------------------------------------------------------

      content = Row(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          if (iconBubble != null) ...<Widget>[
            iconBubble,
            SizedBox(width: effectiveSpacing),
          ],
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: glass.spacing(10.0)),
              child: valueWidget,
            ),
          ),
        ],
      );
    }

    // -------------------------------------------------------------------------
    // SURFACE GLASS
    // -------------------------------------------------------------------------

    return GlassSurfaceContainer(
      role: GlassSurfaceRole.card,
      style: theme.glassStyle,
      effects: glass.effects,
      width: double.infinity,
      constraints: BoxConstraints(minHeight: glass.size(cardMinHeight)),
      padding: EdgeInsets.all(innerPadding),
      borderRadius: BorderRadius.circular(glass.size(compact ? 12.0 : 16.0)),
      liftOnHover: theme.enableHover,
      child: content,
    );
  }
  // ===========================================================================
  // BADGE
  // ===========================================================================

  /// Construit le badge de disponibilité ou d'état.
  Widget _buildBadge({
    required CardMetadata item,
    required GlassLayoutContext glass,
    required Color accent,
    required Color valueColor,
    required bool compact,
  }) {
    final Color badgeColor =
        item.backgroundColor ?? accent.withValues(alpha: 0.15);

    final Color foregroundColor = item.valueColor ?? valueColor;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: glass.spacing(10.0),
          vertical: glass.spacing(6.0),
        ),
        decoration: BoxDecoration(
          color: badgeColor,
          borderRadius: BorderRadius.circular(20.0),
        ),
        child: Text(
          item.value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: foregroundColor,
            fontSize: compact ? 11.0 : 12.0,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
