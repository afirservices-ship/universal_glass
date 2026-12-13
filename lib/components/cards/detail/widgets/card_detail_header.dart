
import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

/// ============================================================================
/// CARD DETAIL HEADER
/// ============================================================================
///
/// En-tête réutilisable pour GenericCardDetail.
///
/// Responsabilités :
/// - afficher la catégorie du contenu ;
/// - afficher le titre principal ;
/// - afficher le sous-titre ;
/// - afficher une information complémentaire facultative ;
/// - appliquer le style Glass actif lorsqu'un GlassLayoutScope est disponible ;
/// - adapter les dimensions à la largeur disponible ;
/// - conserver un rendu Material classique sans contexte Glass.
///
/// La surface Glass reprend les conventions de GenericCardDetail :
/// - GlassSurfaceRole.card ;
/// - style et effets du thème actif ;
/// - coins arrondis adaptatifs ;
/// - palette Glass ;
/// - espacement horizontal réduit.
///
/// Exemple :
///
/// ```dart
/// const CardDetailHeader(
///   title: 'Villa moderne à Ouagadougou',
///   subtitle: 'Une villa familiale dans un quartier résidentiel.',
///   category: 'Immobilier',
///   supportingText: 'Disponible immédiatement',
///   icon: Icons.home_outlined,
/// )
/// ```
class CardDetailHeader extends StatelessWidget {
  /// Crée un en-tête de fiche détaillée.
  const CardDetailHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.category,
    this.supportingText,
    this.icon,
    this.alignment = CrossAxisAlignment.start,
    this.titleMaxLines = 3,
    this.subtitleMaxLines = 4,
    this.showCategory = true,
    this.showIcon = true,
    this.categoryColor,
    this.titleStyle,
    this.subtitleStyle,
    this.padding = EdgeInsets.zero,
    this.spacing = 12,
    this.surfacePadding,
    this.categoryHorizontalPadding = 8,
    this.categoryVerticalPadding = 6,
    this.iconSpacing = 5,
    this.useGlassSurface = true,
  })  : assert(titleMaxLines > 0),
        assert(subtitleMaxLines > 0),
        assert(spacing >= 0),
        assert(categoryHorizontalPadding >= 0),
        assert(categoryVerticalPadding >= 0),
        assert(iconSpacing >= 0);

  /// Titre principal.
  final String title;

  /// Sous-titre ou résumé.
  final String? subtitle;

  /// Catégorie du contenu.
  final String? category;

  /// Information complémentaire facultative.
  final String? supportingText;

  /// Icône associée à la catégorie.
  final IconData? icon;

  /// Alignement des éléments.
  final CrossAxisAlignment alignment;

  /// Nombre maximal de lignes du titre.
  final int titleMaxLines;

  /// Nombre maximal de lignes du sous-titre.
  final int subtitleMaxLines;

  /// Affiche ou masque la catégorie.
  final bool showCategory;

  /// Affiche ou masque l'icône de catégorie.
  final bool showIcon;

  /// Couleur personnalisée de la catégorie.
  ///
  /// Par défaut, utilise la couleur d'accent Glass ou la couleur primaire
  /// Material lorsque le contexte Glass est absent.
  final Color? categoryColor;

  /// Style personnalisé du titre.
  ///
  /// Lorsqu'il est fourni, ce style est prioritaire sur le style par défaut.
  final TextStyle? titleStyle;

  /// Style personnalisé du sous-titre.
  final TextStyle? subtitleStyle;

  /// Padding extérieur du composant.
  ///
  /// Par défaut, aucun padding extérieur n'est ajouté.
  final EdgeInsetsGeometry padding;

  /// Espacement vertical entre les éléments.
  final double spacing;

  /// Padding intérieur de la surface Glass.
  ///
  /// Si null, une valeur responsive est calculée.
  /// Cette propriété ne modifie pas le padding du fallback Material.
  final EdgeInsetsGeometry? surfacePadding;

  /// Padding horizontal du badge de catégorie.
  final double categoryHorizontalPadding;

  /// Padding vertical du badge de catégorie.
  final double categoryVerticalPadding;

  /// Espacement entre l'icône et son texte.
  final double iconSpacing;

  /// Active ou désactive la surface Glass.
  ///
  /// Si false, le contenu est rendu sans surface Glass, même si un contexte
  /// Glass est disponible.
  final bool useGlassSurface;

  @override
  Widget build(BuildContext context) {
    final GlassLayoutContext? glass = GlassLayoutScope.maybeOf(context);

    final Widget header;

    if (useGlassSurface && glass != null) {
      header = _buildGlassHeader(context, glass);
    } else {
      header = _buildClassicHeader(context);
    }

    return Padding(
      padding: padding,
      child: header,
    );
  }

  // ==========================================================================
  // HEADER GLASS
  // ==========================================================================

  /// Construit l'en-tête avec la surface et la palette Glass actives.
  Widget _buildGlassHeader(
    BuildContext context,
    GlassLayoutContext glass,
  ) {
    final palette = glass.palette;
    final theme = glass.theme;

    final bool compact = glass.isSmallMobile;

    final Color effectiveCategoryColor =
        categoryColor ?? palette.accent;

    final EdgeInsetsGeometry effectiveSurfacePadding = surfacePadding ??
        EdgeInsets.symmetric(
          horizontal: glass.spacing(compact ? 8.0 : 12.0),
          vertical: glass.spacing(compact ? 12.0 : 16.0),
        );

    return GlassSurfaceContainer(
      role: GlassSurfaceRole.card,
      style: theme.glassStyle,
      effects: glass.effects,
      width: double.infinity,
      padding: effectiveSurfacePadding,
      borderRadius: BorderRadius.circular(
        glass.size(compact ? 12.0 : 16.0),
      ),
      liftOnHover: theme.enableHover,
      child: _buildHeaderContent(
        context,
        compact: compact,
        categoryColor: effectiveCategoryColor,
        titleColor: palette.textPrimary,
        subtitleColor: palette.textSecondary,
        supportingColor: palette.textSecondary,
        accentColor: palette.accent,
        glass: glass,
      ),
    );
  }

  // ==========================================================================
  // HEADER MATERIAL
  // ==========================================================================

  /// Construit un en-tête classique sans surface Glass.
  Widget _buildClassicHeader(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final Color effectiveCategoryColor =
        categoryColor ?? colors.primary;

    return _buildHeaderContent(
      context,
      compact: false,
      categoryColor: effectiveCategoryColor,
      titleColor: colors.onSurface,
      subtitleColor: colors.onSurface.withValues(alpha: 0.72),
      supportingColor: colors.onSurface.withValues(alpha: 0.75),
      accentColor: colors.primary,
      glass: null,
    );
  }

  // ==========================================================================
  // CONTENU COMMUN
  // ==========================================================================

  /// Construit le contenu de l'en-tête.
  ///
  /// Le contenu est partagé entre les modes Glass et Material afin de conserver
  /// les mêmes fonctionnalités et la même hiérarchie visuelle.
  Widget _buildHeaderContent(
    BuildContext context, {
    required bool compact,
    required Color categoryColor,
    required Color titleColor,
    required Color subtitleColor,
    required Color supportingColor,
    required Color accentColor,
    required GlassLayoutContext? glass,
  }) {
    final ThemeData materialTheme = Theme.of(context);

    final String normalizedTitle = title.trim();
    final String normalizedSubtitle = subtitle?.trim() ?? '';
    final String normalizedCategory = category?.trim() ?? '';
    final String normalizedSupportingText = supportingText?.trim() ?? '';

    final double effectiveSpacing = glass == null
        ? spacing
        : glass.spacing(compact ? spacing * 0.8 : spacing);

    final double titleFontSize = glass == null
        ? (compact ? 24.0 : 28.0)
        : glass.size(compact ? 22.0 : 28.0);

    final double subtitleFontSize = glass == null
        ? (compact ? 14.0 : 16.0)
        : glass.size(compact ? 13.0 : 16.0);

    final double supportingFontSize = glass == null
        ? 14.0
        : glass.size(compact ? 12.0 : 14.0);

    return Column(
      crossAxisAlignment: alignment,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        // --------------------------------------------------------------------
        // CATEGORY
        // --------------------------------------------------------------------
        if (showCategory && normalizedCategory.isNotEmpty) ...<Widget>[
          _buildCategory(
            label: normalizedCategory,
            color: categoryColor,
            compact: compact,
            glass: glass,
          ),
          SizedBox(height: effectiveSpacing),
        ],

        // --------------------------------------------------------------------
        // TITLE
        // --------------------------------------------------------------------
        SizedBox(
          width: double.infinity,
          child: _buildTitle(
            normalizedTitle.isEmpty ? 'Sans titre' : normalizedTitle,
            color: titleColor,
            fontSize: titleFontSize,
            fallbackStyle: materialTheme.textTheme.headlineMedium,
          ),
        ),

        // --------------------------------------------------------------------
        // SUBTITLE
        // --------------------------------------------------------------------
        if (normalizedSubtitle.isNotEmpty) ...<Widget>[
          SizedBox(height: effectiveSpacing),
          SizedBox(
            width: double.infinity,
            child: _buildSubtitle(
              normalizedSubtitle,
              color: subtitleColor,
              fontSize: subtitleFontSize,
              fallbackStyle: materialTheme.textTheme.titleMedium,
            ),
          ),
        ],

        // --------------------------------------------------------------------
        // SUPPORTING TEXT
        // --------------------------------------------------------------------
        if (normalizedSupportingText.isNotEmpty) ...<Widget>[
          SizedBox(height: effectiveSpacing),
          SizedBox(
            width: double.infinity,
            child: _buildSupportingText(
              normalizedSupportingText,
              color: supportingColor,
              iconColor: accentColor,
              fontSize: supportingFontSize,
              glass: glass,
            ),
          ),
        ],
      ],
    );
  }

  // ==========================================================================
  // CATEGORY BADGE
  // ==========================================================================

  /// Construit le badge de catégorie.
  Widget _buildCategory({
    required String label,
    required Color color,
    required bool compact,
    required GlassLayoutContext? glass,
  }) {
    final double horizontalPadding = glass == null
        ? categoryHorizontalPadding
        : glass.spacing(categoryHorizontalPadding);

    final double verticalPadding = glass == null
        ? categoryVerticalPadding
        : glass.spacing(categoryVerticalPadding);

    final double effectiveIconSpacing =
        glass == null ? iconSpacing : glass.spacing(iconSpacing);

    final double effectiveIconSize =
        glass == null ? 16.0 : glass.size(compact ? 14.0 : 16.0);

    return Align(
      alignment: _alignment,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: verticalPadding,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: color.withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (showIcon && icon != null) ...<Widget>[
              Icon(
                icon,
                size: effectiveIconSize,
                color: color,
              ),
              SizedBox(width: effectiveIconSpacing),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: compact ? 11.0 : 12.0,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // TITLE
  // ==========================================================================

  /// Construit le titre principal.
  Widget _buildTitle(
    String text, {
    required Color color,
    required double fontSize,
    required TextStyle? fallbackStyle,
  }) {
    final TextStyle effectiveStyle = titleStyle ??
        fallbackStyle?.copyWith(
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          height: 1.2,
          color: color,
        ) ??
        TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          height: 1.2,
          color: color,
        );

    return Text(
      text,
      maxLines: titleMaxLines,
      overflow: TextOverflow.ellipsis,
      textAlign: _textAlign,
      style: effectiveStyle,
    );
  }

  // ==========================================================================
  // SUBTITLE
  // ==========================================================================

  /// Construit le sous-titre.
  Widget _buildSubtitle(
    String text, {
    required Color color,
    required double fontSize,
    required TextStyle? fallbackStyle,
  }) {
    final TextStyle effectiveStyle = subtitleStyle ??
        fallbackStyle?.copyWith(
          fontSize: fontSize,
          color: color,
          height: 1.5,
        ) ??
        TextStyle(
          fontSize: fontSize,
          color: color,
          height: 1.5,
        );

    return Text(
      text,
      maxLines: subtitleMaxLines,
      overflow: TextOverflow.ellipsis,
      textAlign: _textAlign,
      style: effectiveStyle,
    );
  }

  // ==========================================================================
  // SUPPORTING TEXT
  // ==========================================================================

  /// Construit une information complémentaire.
  Widget _buildSupportingText(
    String text, {
    required Color color,
    required Color iconColor,
    required double fontSize,
    required GlassLayoutContext? glass,
  }) {
    final double effectiveIconSize =
        glass == null ? 16.0 : glass.size(16.0);

    final double effectiveIconSpacing =
        glass == null ? iconSpacing : glass.spacing(iconSpacing);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(
          Icons.info_outline_rounded,
          size: effectiveIconSize,
          color: iconColor,
        ),
        SizedBox(width: effectiveIconSpacing),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: fontSize,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================================
  // ALIGNMENT
  // ==========================================================================

  /// Convertit l'alignement de la colonne en alignement horizontal.
  AlignmentGeometry get _alignment {
    switch (alignment) {
      case CrossAxisAlignment.center:
        return Alignment.center;
      case CrossAxisAlignment.end:
        return Alignment.centerRight;
      case CrossAxisAlignment.start:
      case CrossAxisAlignment.stretch:
      case CrossAxisAlignment.baseline:
        return Alignment.centerLeft;
    }
  }

  /// Convertit l'alignement de la colonne en alignement du texte.
  TextAlign get _textAlign {
    switch (alignment) {
      case CrossAxisAlignment.center:
        return TextAlign.center;
      case CrossAxisAlignment.end:
        return TextAlign.end;
      case CrossAxisAlignment.start:
      case CrossAxisAlignment.stretch:
      case CrossAxisAlignment.baseline:
        return TextAlign.start;
    }
  }
}

