import 'package:flutter/material.dart';
import 'package:universal_glass/enums/glass_enums.dart';


import '../models/card_metadata.dart';

// ============================================================================
// CARD METADATA VIEW
// ============================================================================

/// Affiche les métadonnées complémentaires d'une carte.
///
/// Ce composant est indépendant de [GenericCard] et peut être utilisé pour
/// présenter les informations d'un bien immobilier, d'un produit, d'un
/// contenu culturel ou d'un service.
///
/// Les styles disponibles sont :
///
/// - [CardMetadataLayout.inline] : informations sur une ligne, avec retour
///   automatique à la ligne lorsque l'espace est insuffisant.
/// - [CardMetadataLayout.list] : informations organisées verticalement.
/// - [CardMetadataLayout.chips] : informations présentées sous forme de badges.
/// - [CardMetadataLayout.grid] : informations réparties dans une grille.
///
/// Le composant prend également en charge :
///
/// - les icônes facultatives ;
/// - les libellés et les valeurs ;
/// - les couleurs personnalisées ;
/// - les valeurs mises en évidence, notamment les prix ;
/// - les badges, notamment pour la disponibilité ;
/// - un constructeur personnalisé par élément.
///
/// Exemple :
///
/// ```dart
/// CardMetadataView(
///   metadata: const <CardMetadata>[
///     CardMetadata(
///       icon: Icons.payments_outlined,
///       label: 'Prix',
///       value: '18 500 000 FCFA',
///       isHighlighted: true,
///     ),
///     CardMetadata(
///       icon: Icons.location_on_outlined,
///       label: 'Site',
///       value: 'Ouagadougou',
///     ),
///     CardMetadata(
///       icon: Icons.square_foot_rounded,
///       label: 'Superficie',
///       value: '240 m²',
///     ),
///     CardMetadata(
///       icon: Icons.check_circle_outline_rounded,
///       label: 'Disponibilité',
///       value: 'Disponible',
///       isBadge: true,
///       valueColor: Colors.green,
///     ),
///   ],
///   layout: CardMetadataLayout.grid,
/// )
/// ```
class CardMetadataView extends StatelessWidget {
  const CardMetadataView({
    super.key,
    required this.metadata,
    this.layout = CardMetadataLayout.inline,
    this.direction,
    this.spacing = 12,
    this.runSpacing = 8,
    this.padding = EdgeInsets.zero,
    this.iconSize = 16,
    this.iconBubbleSize = 20,
    this.labelStyle,
    this.valueStyle,
    this.iconColor,
    this.labelColor,
    this.valueColor,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.maxLines = 1,
    this.overflow = TextOverflow.ellipsis,
    this.showLabels = true,
    this.showIcons = true,
    this.gridColumns = 2,
    this.gridChildAspectRatio = 2.8,
    this.gridCrossAxisSpacing = 10,
    this.gridMainAxisSpacing = 8,
    this.chipPadding = const EdgeInsets.symmetric(
      horizontal: 10,
      vertical: 6,
    ),
    this.chipBorderRadius = 20,
    this.highlightedValueStyle,
    this.highlightedBackgroundColor,
    this.showHighlightedBackground = false,
    this.showBadgeBackground = true,
    this.itemBuilder,
  }) : assert(gridColumns > 0, 'gridColumns doit être supérieur à zéro.'),
       assert(maxLines > 0, 'maxLines doit être supérieur à zéro.');

  // --------------------------------------------------------------------------
  // DATA
  // --------------------------------------------------------------------------

  /// Liste des métadonnées à afficher.
  final List<CardMetadata> metadata;

  // --------------------------------------------------------------------------
  // LAYOUT
  // --------------------------------------------------------------------------

  /// Style général de présentation.
  ///
  /// Le style est utilisé lorsque [direction] n'est pas spécifié.
  final CardMetadataLayout layout;

  /// Orientation historique des métadonnées.
  ///
  /// Ce paramètre permet de conserver la compatibilité avec les anciennes
  /// utilisations de CardMetadataView.
  ///
  /// - [Axis.horizontal] sélectionne le style inline.
  /// - [Axis.vertical] sélectionne le style list.
  ///
  /// Lorsqu'il est renseigné, ce paramètre est prioritaire sur [layout].
  final Axis? direction;

  /// Espacement entre les éléments.
  final double spacing;

  /// Espacement entre les lignes d'un Wrap.
  final double runSpacing;

  /// Marge intérieure du groupe.
  final EdgeInsetsGeometry padding;

  /// Alignement transversal des éléments.
  final CrossAxisAlignment crossAxisAlignment;

  /// Alignement principal des éléments.
  final MainAxisAlignment mainAxisAlignment;

  // --------------------------------------------------------------------------
  // GRID
  // --------------------------------------------------------------------------

  /// Nombre de colonnes de la grille.
  final int gridColumns;

  /// Rapport largeur/hauteur des cellules de la grille.
  ///
  /// Cette valeur est utilisée par [GridView] uniquement lorsque les
  /// contraintes disponibles permettent de calculer une hauteur appropriée.
  ///
  /// Le rendu de grille ci-dessous utilise plutôt une hauteur minimale
  /// explicite pour mieux s'adapter au contenu textuel.
  final double gridChildAspectRatio;

  /// Espacement horizontal entre les cellules.
  final double gridCrossAxisSpacing;

  /// Espacement vertical entre les cellules.
  final double gridMainAxisSpacing;

  // --------------------------------------------------------------------------
  // ICON
  // --------------------------------------------------------------------------

  /// Taille des icônes.
  final double iconSize;

   final double iconBubbleSize ;

  /// Couleur par défaut des icônes.
  final Color? iconColor;

  /// Indique si les icônes doivent être affichées.
  final bool showIcons;

  // --------------------------------------------------------------------------
  // TEXT
  // --------------------------------------------------------------------------

  /// Style des libellés.
  final TextStyle? labelStyle;

  /// Style des valeurs.
  final TextStyle? valueStyle;

  /// Couleur par défaut des libellés.
  final Color? labelColor;

  /// Couleur par défaut des valeurs.
  ///
  /// Une couleur définie dans [CardMetadata.valueColor] est prioritaire.
  final Color? valueColor;

  /// Indique si les libellés doivent être affichés.
  final bool showLabels;

  /// Nombre maximal de lignes pour les textes.
  final int maxLines;

  /// Comportement de débordement des textes.
  final TextOverflow overflow;

  // --------------------------------------------------------------------------
  // CHIPS
  // --------------------------------------------------------------------------

  /// Marge intérieure des badges.
  final EdgeInsetsGeometry chipPadding;

  /// Rayon des coins des badges.
  final double chipBorderRadius;

  /// Indique si les badges utilisent leur couleur de fond.
  final bool showBadgeBackground;

  // --------------------------------------------------------------------------
  // HIGHLIGHT
  // --------------------------------------------------------------------------

  /// Style facultatif des valeurs mises en évidence.
  ///
  /// Si ce paramètre n'est pas renseigné, un style en gras est dérivé
  /// du style de valeur.
  final TextStyle? highlightedValueStyle;

  /// Couleur de fond des valeurs mises en évidence.
  final Color? highlightedBackgroundColor;

  /// Indique si une valeur mise en évidence possède un fond.
  final bool showHighlightedBackground;

  // --------------------------------------------------------------------------
  // CUSTOM BUILDER
  // --------------------------------------------------------------------------

  /// Permet de personnaliser le rendu d'une métadonnée.
  ///
  /// Lorsque ce paramètre est renseigné, il remplace le rendu standard
  /// de chaque élément, quel que soit le style sélectionné.
  final Widget Function(
    BuildContext context,
    CardMetadata metadata,
    int index,
  )? itemBuilder;

  // --------------------------------------------------------------------------
  // EFFECTIVE LAYOUT
  // --------------------------------------------------------------------------

  /// Détermine le style effectif en tenant compte de l'ancien paramètre
  /// direction.
  CardMetadataLayout get _effectiveLayout {
    if (direction == Axis.horizontal) {
      return CardMetadataLayout.inline;
    }

    if (direction == Axis.vertical) {
      return CardMetadataLayout.list;
    }

    return layout;
  }

  // --------------------------------------------------------------------------
  // BUILD
  // --------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (metadata.isEmpty) {
      return const SizedBox.shrink();
    }

    final List<_IndexedMetadata> visibleMetadata = <_IndexedMetadata>[];

    for (int index = 0; index < metadata.length; index++) {
      final CardMetadata item = metadata[index];

      if (item.value.trim().isEmpty) {
        continue;
      }

      visibleMetadata.add(
        _IndexedMetadata(
          metadata: item,
          originalIndex: index,
        ),
      );
    }

    if (visibleMetadata.isEmpty) {
      return const SizedBox.shrink();
    }

    final Widget content;

    switch (_effectiveLayout) {
      case CardMetadataLayout.inline:
        content = _buildInlineLayout(
          context,
          visibleMetadata,
        );

      case CardMetadataLayout.list:
        content = _buildListLayout(
          context,
          visibleMetadata,
        );

      case CardMetadataLayout.chips:
        content = _buildChipsLayout(
          context,
          visibleMetadata,
        );

      case CardMetadataLayout.grid:
        content = _buildGridLayout(
          context,
          visibleMetadata,
        );
    }

    return Padding(
      padding: padding,
      child: content,
    );
  }

  // --------------------------------------------------------------------------
  // INLINE LAYOUT
  // --------------------------------------------------------------------------

  /// Affiche les métadonnées horizontalement avec retour à la ligne.
  Widget _buildInlineLayout(
    BuildContext context,
    List<_IndexedMetadata> items,
  ) {
    return Wrap(
      direction: Axis.horizontal,
      alignment: _wrapAlignment,
      crossAxisAlignment: _wrapCrossAxisAlignment,
      spacing: spacing,
      runSpacing: runSpacing,
      children: items.map((entry) {
        return _buildCustomOrStandardItem(
          context,
          entry,
          CardMetadataLayout.inline,
        );
      }).toList(),
    );
  }

  // --------------------------------------------------------------------------
  // LIST LAYOUT
  // --------------------------------------------------------------------------

  /// Affiche les métadonnées verticalement.
  Widget _buildListLayout(
    BuildContext context,
    List<_IndexedMetadata> items,
  ) {
    final List<Widget> children = <Widget>[];

    for (final _IndexedMetadata entry in items) {
      children.add(
        _buildCustomOrStandardItem(
          context,
          entry,
          CardMetadataLayout.list,
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: _insertSpacing(
        children,
        spacing,
        Axis.vertical,
      ),
    );
  }

  // --------------------------------------------------------------------------
  // CHIPS LAYOUT
  // --------------------------------------------------------------------------

  /// Affiche les métadonnées sous forme de badges.
  ///
  /// La couleur de fond peut provenir de la métadonnée ou du thème.
  Widget _buildChipsLayout(
    BuildContext context,
    List<_IndexedMetadata> items,
  ) {
    return Wrap(
      direction: Axis.horizontal,
      alignment: _wrapAlignment,
      crossAxisAlignment: _wrapCrossAxisAlignment,
      spacing: spacing,
      runSpacing: runSpacing,
      children: items.map((entry) {
        return _buildCustomOrStandardItem(
          context,
          entry,
          CardMetadataLayout.chips,
        );
      }).toList(),
    );
  }

  // --------------------------------------------------------------------------
  // GRID LAYOUT
  // --------------------------------------------------------------------------

  /// Affiche les métadonnées dans une grille non défilante.
  ///
  /// Un Wrap permet de calculer automatiquement les lignes et évite de placer
  /// un GridView défilant dans une carte ou dans un autre espace contraint.
  ///
  /// Chaque cellule occupe une fraction de la largeur disponible.
  Widget _buildGridLayout(
    BuildContext context,
    List<_IndexedMetadata> items,
  ) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int columns = gridColumns.clamp(1, items.length);

        final double totalSpacing =
            gridCrossAxisSpacing * (columns - 1);

        final double availableWidth = constraints.maxWidth;

        final double cellWidth = availableWidth.isFinite
            ? (availableWidth - totalSpacing) / columns
            : double.infinity;

        return Wrap(
          spacing: gridCrossAxisSpacing,
          runSpacing: gridMainAxisSpacing,
          children: items.map((entry) {
            return SizedBox(
              width: cellWidth.isFinite ? cellWidth : null,
              child: _buildCustomOrStandardItem(
                context,
                entry,
                CardMetadataLayout.grid,
              ),
            );
          }).toList(),
        );
      },
    );
  }

  // --------------------------------------------------------------------------
  // ITEM BUILDER
  // --------------------------------------------------------------------------

  /// Utilise le constructeur personnalisé ou le rendu standard.
  Widget _buildCustomOrStandardItem(
    BuildContext context,
    _IndexedMetadata entry,
    CardMetadataLayout currentLayout,
  ) {
    final Widget? custom = itemBuilder?.call(
      context,
      entry.metadata,
      entry.originalIndex,
    );

    if (custom != null) {
      return custom;
    }

    switch (currentLayout) {
      case CardMetadataLayout.inline:
        return _buildInlineItem(
          context,
          entry.metadata,
        );

      case CardMetadataLayout.list:
        return _buildListItem(
          context,
          entry.metadata,
        );

      case CardMetadataLayout.chips:
        return _buildChipItem(
          context,
          entry.metadata,
        );

      case CardMetadataLayout.grid:
        return _buildGridItem(
          context,
          entry.metadata,
        );
    }
  }

  // --------------------------------------------------------------------------
  // INLINE ITEM
  // --------------------------------------------------------------------------

  /// Construit une métadonnée compacte sur une ligne.
  Widget _buildInlineItem(
    BuildContext context,
    CardMetadata item,
  ) {
    final _MetadataColors colors = _resolveColors(context, item);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (_shouldShowIcon(item)) ...<Widget>[
          Icon(
            item.icon,
            size: iconSize,
            color: colors.icon,
          ),
          const SizedBox(width: 5),
        ],
        //if (showLabels && (item.label?.isNotEmpty ?? false))
        if (showLabels && (item.label?.trim().isNotEmpty ?? false))
        ...<Widget>[
          Text(
            '${item.label} : ',
            style: _resolveLabelStyle(context, colors),
            maxLines: maxLines,
            overflow: overflow,
          ),
        ],
        Flexible(
          child: _buildValueText(
            context,
            item,
            colors,
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------------------------------
  // LIST ITEM
  // --------------------------------------------------------------------------

  /// Construit une métadonnée détaillée pour une liste verticale.
  Widget _buildListItem(
    BuildContext context,
    CardMetadata item,
  ) {
    final _MetadataColors colors = _resolveColors(context, item);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (_shouldShowIcon(item)) ...<Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              item.icon,
              size: iconSize,
              color: colors.icon,
            ),
          ),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (showLabels && (item.label?.trim().isNotEmpty ?? false))
                Text(
                  item.label!.trim(),
                  style: _resolveLabelStyle(context, colors),
                  maxLines: maxLines,
                  overflow: overflow,
                ),
              const SizedBox(height: 2),
              _buildValueText(
                context,
                item,
                colors,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------------------------------
  // CHIP ITEM
  // --------------------------------------------------------------------------

  /// Construit un badge pour une métadonnée.
  Widget _buildChipItem(
    BuildContext context,
    CardMetadata item,
  ) {
    final ThemeData theme = Theme.of(context);
    final _MetadataColors colors = _resolveColors(context, item);

    final Color background = item.backgroundColor ??
        (item.isBadge
            ? colors.value.withValues(alpha: 0.14)
            : theme.colorScheme.surfaceContainerHighest);

    final Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (_shouldShowIcon(item)) ...<Widget>[
          Icon(
            item.icon,
            size: iconSize,
            color: colors.icon,
          ),
          const SizedBox(width: 5),
        ],
        if (showLabels && (item.label?.trim().isNotEmpty ?? false)) 
        
        ...<Widget>[
          Flexible(
            child: Text(
              '${item.label} : ',
              style: _resolveLabelStyle(context, colors),
              maxLines: maxLines,
              overflow: overflow,
            ),
          ),
        ],
        Flexible(
          child: _buildValueText(
            context,
            item,
            colors,
          ),
        ),
      ],
    );

    return Container(
      padding: chipPadding,
      decoration: BoxDecoration(
        color: showBadgeBackground ? background : null,
        borderRadius: BorderRadius.circular(chipBorderRadius),
        border: Border.all(
          color: item.isBadge
              ? colors.value.withValues(alpha: 0.25)
              : theme.colorScheme.outlineVariant,
        ),
      ),
      child: content,
    );
  }

  // --------------------------------------------------------------------------
  // GRID ITEM
  // --------------------------------------------------------------------------

  /// Construit une cellule pour une grille de caractéristiques.
  Widget _buildGridItem(
    BuildContext context,
    CardMetadata item,
  ) {
    final ThemeData theme = Theme.of(context);
    final _MetadataColors colors = _resolveColors(context, item);

    final Widget content = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (_shouldShowIcon(item)) ...<Widget>[
          Icon(
            item.icon,
            size: iconSize,
            color: colors.icon,
          ),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (showLabels && (item.label?.trim().isNotEmpty ?? false))
                Text(
                  item.label??'',
                  style: _resolveLabelStyle(context, colors),
                  maxLines: maxLines,
                  overflow: overflow,
                ),
              const SizedBox(height: 3),
              _buildValueText(
                context,
                item,
                colors,
              ),
            ],
          ),
        ),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: item.isHighlighted
            ? highlightedBackgroundColor ??
                theme.colorScheme.primaryContainer.withValues(alpha: 0.65)
            : item.isBadge && item.backgroundColor != null
                ? item.backgroundColor
                : theme.colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.45,
                  ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: item.isHighlighted
              ? theme.colorScheme.primary.withValues(alpha: 0.25)
              : theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: content,
    );
  }

  // --------------------------------------------------------------------------
  // VALUE TEXT
  // --------------------------------------------------------------------------

  /// Construit le texte d'une valeur en tenant compte de son importance.
  Widget _buildValueText(
    BuildContext context,
    CardMetadata item,
    _MetadataColors colors,
  ) {
    final TextStyle baseStyle =
        valueStyle ?? Theme.of(context).textTheme.bodyMedium ?? const TextStyle();

    final TextStyle effectiveStyle = item.isHighlighted
        ? highlightedValueStyle ??
            baseStyle.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: (baseStyle.fontSize ?? 14) + 2,
            )
        : baseStyle;

    final TextStyle styledValue = effectiveStyle.copyWith(
      color: colors.value,
    );

    final Widget text = Text(
      item.value,
      style: styledValue,
      maxLines: maxLines,
      overflow: overflow,
    );

    if (item.isBadge) {
      return _buildAvailabilityBadge(
        context,
        item,
        text,
        colors,
      );
    }

    if (item.isHighlighted && showHighlightedBackground) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: highlightedBackgroundColor ??
              Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 4,
          ),
          child: text,
        ),
      );
    }

    return text;
  }

  // --------------------------------------------------------------------------
  // AVAILABILITY BADGE
  // --------------------------------------------------------------------------

  /// Construit un badge de disponibilité ou de statut.
  Widget _buildAvailabilityBadge(
    BuildContext context,
    CardMetadata item,
    Widget text,
    _MetadataColors colors,
  ) {
    final ThemeData theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: showBadgeBackground
            ? item.backgroundColor ??
                colors.value.withValues(alpha: 0.14)
            : null,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.value.withValues(alpha: 0.3),
        ),
      ),
      child: DefaultTextStyle(
        style: (valueStyle ?? theme.textTheme.bodySmall ?? const TextStyle())
            .copyWith(
          color: colors.value,
          fontWeight: FontWeight.w600,
        ),
        child: text,
      ),
    );
  }

  // --------------------------------------------------------------------------
  // COLOR RESOLUTION
  // --------------------------------------------------------------------------

  /// Détermine les couleurs effectives d'une métadonnée.
  _MetadataColors _resolveColors(
    BuildContext context,
    CardMetadata item,
  ) {
    final ThemeData theme = Theme.of(context);

    final Color effectiveValueColor =
        item.valueColor ?? valueColor ?? theme.colorScheme.onSurface;

    return _MetadataColors(
      icon: iconColor ?? effectiveValueColor,
      label: item.labelColor ?? labelColor ?? theme.colorScheme.onSurfaceVariant,
      value: effectiveValueColor,
    );
  }

  /// Résout le style du libellé.
  TextStyle _resolveLabelStyle(
    BuildContext context,
    _MetadataColors colors,
  ) {
    final TextStyle baseStyle =
        labelStyle ?? Theme.of(context).textTheme.bodySmall ?? const TextStyle();

    return baseStyle.copyWith(
      color: colors.label,
    );
  }

  /// Détermine si l'icône doit être affichée.
  bool _shouldShowIcon(CardMetadata item) {
    return showIcons && item.icon != null;
  }

  // --------------------------------------------------------------------------
  // SPACING
  // --------------------------------------------------------------------------

  /// Insère des espacements entre les éléments.
  List<Widget> _insertSpacing(
    List<Widget> children,
    double spacing,
    Axis axis,
  ) {
    if (children.length < 2) {
      return children;
    }

    final List<Widget> result = <Widget>[];

    for (int index = 0; index < children.length; index++) {
      if (index > 0) {
        result.add(
          axis == Axis.vertical
              ? SizedBox(height: spacing)
              : SizedBox(width: spacing),
        );
      }

      result.add(children[index]);
    }

    return result;
  }

  // --------------------------------------------------------------------------
  // WRAP ALIGNMENT
  // --------------------------------------------------------------------------

  WrapAlignment get _wrapAlignment {
    switch (mainAxisAlignment) {
      case MainAxisAlignment.start:
        return WrapAlignment.start;
      case MainAxisAlignment.end:
        return WrapAlignment.end;
      case MainAxisAlignment.center:
        return WrapAlignment.center;
      case MainAxisAlignment.spaceBetween:
        return WrapAlignment.spaceBetween;
      case MainAxisAlignment.spaceAround:
        return WrapAlignment.spaceAround;
      case MainAxisAlignment.spaceEvenly:
        return WrapAlignment.spaceEvenly;
    }
  }

  WrapCrossAlignment get _wrapCrossAxisAlignment {
    switch (crossAxisAlignment) {
      case CrossAxisAlignment.start:
      case CrossAxisAlignment.baseline:
        return WrapCrossAlignment.start;
      case CrossAxisAlignment.end:
        return WrapCrossAlignment.end;
      case CrossAxisAlignment.center:
        return WrapCrossAlignment.center;
      case CrossAxisAlignment.stretch:
        return WrapCrossAlignment.center;
    }
  }
}

// ============================================================================
// INTERNAL MODELS
// ============================================================================

/// Associe une métadonnée à son index d'origine.
///
/// L'index d'origine est conservé lorsque des valeurs vides sont ignorées,
/// afin de ne pas modifier le comportement des constructeurs personnalisés.
@immutable
class _IndexedMetadata {
  const _IndexedMetadata({
    required this.metadata,
    required this.originalIndex,
  });

  final CardMetadata metadata;
  final int originalIndex;
}

/// Regroupe les couleurs calculées pour une métadonnée.
@immutable
class _MetadataColors {
  const _MetadataColors({
    required this.icon,
    required this.label,
    required this.value,
  });

  final Color icon;
  final Color label;
  final Color value;
}