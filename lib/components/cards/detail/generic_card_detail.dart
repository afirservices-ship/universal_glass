import 'package:flutter/material.dart';

import 'package:universal_glass/components/cards/detail/config/card_detail_config.dart';
import 'package:universal_glass/components/cards/detail/config/card_detail_icon_registry.dart';
import 'package:universal_glass/components/cards/detail/config/card_detail_section_config.dart';
import 'package:universal_glass/components/surface/glass_surface_container.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/settings/widgets/glass_text.dart';
import 'package:universal_glass/utils/generic_bubble.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';

import '../models/card_metadata.dart';

import 'models/card_detail_image.dart';
import 'models/card_detail_section.dart';

import 'widgets/card_detail_actions.dart';
import 'widgets/card_detail_gallery.dart';
import 'widgets/card_detail_header.dart';
import 'widgets/card_detail_metadata.dart';

// ============================================================================
// GENERIC CARD DETAIL
// ============================================================================

/// Affiche une fiche détaillée réutilisable.
///
/// Deux modes sont disponibles :
///
/// 1. Mode autonome (`embedded: false`) :
///    - crée son propre Scaffold ;
///    - utilise un CustomScrollView ;
///    - peut afficher sa propre barre d'application.
///
/// 2. Mode intégré (`embedded: true`) :
///    - ne crée aucun Scaffold ;
///    - ne crée aucun scroll view ;
///    - s'intègre dans le contenu d'une page existante ;
///    - laisse la page parente gérer le défilement.
///
/// La configuration [CardDetailConfig] permet de définir les données et
/// options de présentation sans modifier la structure du composant.
///
/// Les callbacks, les actions personnalisées et les paramètres d'intégration
/// restent gérés directement par [GenericCardDetail].
///
/// Exemple autonome :
///
/// ```dart
/// GenericCardDetail(
///   title: 'Villa moderne',
///   config: villaConfig,
/// )
/// ```
///
/// Exemple intégré :
///
/// ```dart
/// GenericCardDetail(
///   title: 'Villa moderne',
///   config: villaConfig,
///   embedded: true,
///   showAppBar: false,
///   showBack: false,
/// )
/// ```
class GenericCardDetail extends StatelessWidget {
  const GenericCardDetail({
    super.key,
    required this.title,
    this.appBarTitle = 'Détails',
    this.subtitle,
    this.category,
    this.categoryIcon,
    this.supportingText,
    this.description,
    this.images = const <CardDetailImage>[],
    this.metadata = const <CardMetadata>[],
    this.metadataLayout = CardMetadataLayout.grid,
    this.sections = const <CardDetailSection>[],
    this.customActions = const <CardDetailCustomAction>[],
    this.onShare,
    this.onFavorite,
    this.onBack,
    this.isFavorite = false,
    this.embedded = false,
    this.showAppBar = true,
    this.showGallery = true,
    this.showHeader = true,
    this.showMetadata = true,
    this.showMetadataTitle = true,
    this.showDescription = true,
    this.showActions = true,
    this.showShare = true,
    this.showFavorite = true,
    this.showBack = true,
    this.showGalleryNavigation = true,
    this.showGalleryCounter = true,
    this.showGalleryCaption = true,
    this.showGalleryDescription = false,
    this.showSectionDividers = true,
    this.galleryHeight = 360,
    this.maxContentWidth = 1100,
    this.contentPadding = const EdgeInsets.fromLTRB(0, 5, 0, 5),
    this.sectionSpacing = 24,
    this.backgroundColor,
    this.iconSize = 16,
    this.iconBubbleSize = 20,
    this.config,
    this.descriptionTitle = 'À propos',
    this.descriptionIcon = Icons.info_outline,
    this.bulletIconResolver,
  }) : assert(galleryHeight > 0),
       assert(maxContentWidth > 0),
       assert(sectionSpacing >= 0);

  // ==========================================================================
  // DONNÉES FOURNIES DIRECTEMENT
  // ==========================================================================

  /// Titre principal utilisé en l'absence de configuration.
  ///
  /// Lorsque [config] est fourni, son titre est prioritaire.
  final String title;

  /// Titre de la barre d'application utilisé sans configuration.
  final String appBarTitle;

  /// Sous-titre utilisé sans configuration.
  final String? subtitle;

  /// Catégorie utilisée sans configuration.
  final String? category;

  /// Icône de catégorie utilisée sans configuration.
  final IconData? categoryIcon;

  /// Texte complémentaire utilisé sans configuration.
  final String? supportingText;

  /// Description utilisée sans configuration.
  final String? description;

  // ==========================================================================
  // CONFIGURATION DÉCLARATIVE
  // ==========================================================================

  /// Configuration déclarative de la fiche.
  ///
  /// Lorsqu'elle est présente, elle fournit les données et options de
  /// présentation prioritaires.
  ///
  /// Les callbacks et actions personnalisées restent ceux du constructeur.
  final CardDetailConfig? config;

  /// Titre de la section de description.
  ///
  /// Utilisé lorsque le modèle de configuration ne définit pas de titre
  /// spécifique à cette section.
  final String descriptionTitle;

  /// Icône de la section de description.
  final IconData descriptionIcon;

  // ==========================================================================
  // MODE D'AFFICHAGE
  // ==========================================================================

  /// Indique si la fiche est intégrée dans une page existante.
  ///
  /// `false` : crée un Scaffold et un CustomScrollView.
  ///
  /// `true` : construit uniquement le contenu visuel.
  final bool embedded;

  /// Affiche la barre d'application en mode autonome.
  final bool showAppBar;

  /// Couleur de fond de la page en mode autonome.
  final Color? backgroundColor;

  // ==========================================================================
  // GALERIE
  // ==========================================================================

  /// Images de la fiche.
  final List<CardDetailImage> images;

  /// Affiche ou masque la galerie.
  final bool showGallery;

  /// Hauteur de la galerie.
  final double galleryHeight;

  /// Affiche les commandes de navigation.
  final bool showGalleryNavigation;

  /// Affiche le compteur d'images.
  final bool showGalleryCounter;

  /// Affiche la légende de l'image.
  final bool showGalleryCaption;

  /// Affiche la description de l'image.
  final bool showGalleryDescription;

  // ==========================================================================
  // MÉTADONNÉES
  // ==========================================================================

  /// Métadonnées utilisées sans configuration.
  final List<CardMetadata> metadata;

  /// Disposition des métadonnées.
  final CardMetadataLayout metadataLayout;

  /// Affiche ou masque les métadonnées.
  final bool showMetadata;

  /// Affiche ou masque le titre des métadonnées.
  final bool showMetadataTitle;

  // ==========================================================================
  // EN-TÊTE ET DESCRIPTION
  // ==========================================================================

  /// Affiche ou masque l'en-tête.
  final bool showHeader;

  /// Affiche ou masque la description.
  final bool showDescription;

  // ==========================================================================
  // SECTIONS
  // ==========================================================================

  /// Sections utilisées sans configuration.
  final List<CardDetailSection> sections;

  /// Affiche les séparateurs entre les blocs.
  final bool showSectionDividers;

  /// Espacement vertical entre les blocs.
  final double sectionSpacing;

  // ==========================================================================
  // ACTIONS
  // ==========================================================================

  /// Action de partage.
  final VoidCallback? onShare;

  /// Action d'ajout ou de retrait des favoris.
  final VoidCallback? onFavorite;

  /// Action personnalisée de retour.
  final VoidCallback? onBack;

  /// Indique si le contenu est dans les favoris.
  final bool isFavorite;

  /// Affiche ou masque la zone des actions.
  final bool showActions;

  /// Affiche ou masque l'action de partage.
  final bool showShare;

  /// Affiche ou masque l'action des favoris.
  final bool showFavorite;

  /// Affiche ou masque l'action de retour dans la zone des actions.
  final bool showBack;

  /// Actions supplémentaires.
  final List<CardDetailCustomAction> customActions;

  // ==========================================================================
  // MISE EN PAGE
  // ==========================================================================

  /// Largeur maximale du contenu.
  final double maxContentWidth;

  /// Marge intérieure du contenu.
  ///
  /// Conservée pour compatibilité avec l'API existante.
  ///
  /// Le rendu actuel ne l'applique volontairement pas afin de ne pas modifier
  /// les espacements horizontaux déjà ajustés dans la fiche.
  final EdgeInsetsGeometry contentPadding;

  /// Taille des icônes en mode classique.
  final double iconSize;

  /// Taille des bulles d'icônes.
  final double iconBubbleSize;

  /// Fonction externe de résolution des icônes.
///
/// Permet à l'application cliente de fournir ses propres règles.
final IconData Function(String text)? bulletIconResolver;

  // ==========================================================================
  // VALEURS EFFECTIVES
  // ==========================================================================

  String get _effectiveTitle => config?.title ?? title;

  String get _effectiveAppBarTitle => config?.appBarTitle ?? appBarTitle;

  String? get _effectiveSubtitle => config?.subtitle ?? subtitle;

  String? get _effectiveCategory => config?.category ?? category;

  String? get _effectiveSupportingText =>
      config?.supportingText ?? supportingText;

  String? get _effectiveDescription => config?.description ?? description;

  List<CardDetailImage> get _effectiveImages => config?.images ?? images;

  List<CardMetadata> get _effectiveMetadata => config?.toMetadata() ?? metadata;

  CardMetadataLayout get _effectiveMetadataLayout =>
      config?.metadataLayout ?? metadataLayout;

  /// Sections effectives de la fiche.
  ///
  /// Lorsque la configuration déclarative est présente, chaque section est
  /// convertie en modèle de rendu et son contenu est construit à partir de
  /// contentType et contentConfig.
  /// Construit les sections à afficher.
  ///
  /// Les sections déclaratives sont converties en modèles d'affichage.
  /// Leur contenu est construit à partir de `contentType` et `contentConfig`.
  ///
  /// Les sections fournies directement sous forme de `CardDetailSection`
  /// sont conservées telles quelles.
  List<CardDetailSection> _buildEffectiveSections(BuildContext context) {
    final CardDetailConfig? detailConfig = config;

    if (detailConfig == null) {
      return sections;
    }

    return detailConfig.toSections(
      contentBuilder: (CardDetailSectionConfig sectionConfig) {
        return _buildConfiguredSectionContent(context, sectionConfig);
      },
    );
  }

  bool get _effectiveShowAppBar => config?.showAppBar ?? showAppBar;

  bool get _effectiveShowGallery => config?.showGallery ?? showGallery;

  bool get _effectiveShowHeader => config?.showHeader ?? showHeader;

  bool get _effectiveShowMetadata => config?.showMetadata ?? showMetadata;

  bool get _effectiveShowMetadataTitle =>
      config?.showMetadataTitle ?? showMetadataTitle;

  bool get _effectiveShowDescription =>
      config?.showDescription ?? showDescription;

  bool get _effectiveShowActions => config?.showActions ?? showActions;

  bool get _effectiveShowShare => config?.showShare ?? showShare;

  bool get _effectiveShowFavorite => config?.showFavorite ?? showFavorite;

  bool get _effectiveShowBack => config?.showBack ?? showBack;

  bool get _effectiveShowGalleryNavigation =>
      config?.showGalleryNavigation ?? showGalleryNavigation;

  bool get _effectiveShowGalleryCounter =>
      config?.showGalleryCounter ?? showGalleryCounter;

  bool get _effectiveShowGalleryCaption =>
      config?.showGalleryCaption ?? showGalleryCaption;

  bool get _effectiveShowGalleryDescription =>
      config?.showGalleryDescription ?? showGalleryDescription;

  bool get _effectiveShowSectionDividers =>
      config?.showSectionDividers ?? showSectionDividers;

  double get _effectiveGalleryHeight => config?.galleryHeight ?? galleryHeight;

  double get _effectiveMaxContentWidth =>
      config?.maxContentWidth ?? maxContentWidth;

  double get _effectiveSectionSpacing =>
      config?.sectionSpacing ?? sectionSpacing;

  double get _effectiveIconSize => config?.iconSize ?? iconSize;

  double get _effectiveIconBubbleSize =>
      config?.iconBubbleSize ?? iconBubbleSize;

  /// L'icône déclarée dans la configuration est prioritaire.
  ///
  /// Si une configuration est présente sans clé d'icône, aucune icône de
  /// catégorie n'est imposée par le composant.
  IconData? get _effectiveCategoryIcon {
    if (config == null) {
      return categoryIcon;
    }

    return CardDetailIconRegistry.instance.resolve(config!.categoryIconKey);
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final List<CardDetailImage> effectiveImages = _effectiveImages;

    final bool hasGallery =
        _effectiveShowGallery &&
        effectiveImages.any((CardDetailImage image) => !image.isEmpty);

    // ------------------------------------------------------------------------
    // MODE INTÉGRÉ
    // ------------------------------------------------------------------------
    // Aucun Scaffold ni CustomScrollView :
    // le parent conserve le contrôle du défilement.
    if (embedded) {
      return _buildDetailContent(context, hasGallery: hasGallery);
    }

    // ------------------------------------------------------------------------
    // MODE AUTONOME
    // ------------------------------------------------------------------------
    return Scaffold(
      backgroundColor: backgroundColor ?? theme.scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: <Widget>[
          if (_effectiveShowAppBar)
            SliverAppBar(
              pinned: true,
              title: Text(_effectiveAppBarTitle),
              leading: _effectiveShowBack
                  ? IconButton(
                      tooltip: 'Retour',
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => _handleBack(context),
                    )
                  : null,
            ),
          SliverToBoxAdapter(
            child: _buildDetailContent(context, hasGallery: hasGallery),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // CONTENU DE LA FICHE
  // ==========================================================================

  /// Construit le contenu commun aux deux modes d'affichage.
  ///
  /// Cette méthode ne crée ni Scaffold ni scroll view.
  Widget _buildDetailContent(BuildContext context, {required bool hasGallery}) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: _effectiveMaxContentWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (hasGallery)
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 16, 0, 16),
                child: CardDetailGallery(
                  images: _effectiveImages,
                  height: _effectiveGalleryHeight,
                  showNavigation: _effectiveShowGalleryNavigation,
                  showCounter: _effectiveShowGalleryCounter,
                  showCaption: _effectiveShowGalleryCaption,
                  showDescription: _effectiveShowGalleryDescription,
                ),
              ),
            Padding(
              // Le padding reste volontairement nul pour préserver le rendu
              // actuel et éviter de réintroduire les marges horizontales.
              padding: EdgeInsets.zero,
              child: _buildContent(context),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // NAVIGATION
  // ==========================================================================

  /// Exécute le retour personnalisé ou revient à la route précédente.
  void _handleBack(BuildContext context) {
    final VoidCallback? callback = onBack;

    if (callback != null) {
      callback();
      return;
    }

    final NavigatorState navigator = Navigator.of(context);

    if (navigator.canPop()) {
      navigator.maybePop();
    }
  }

  // ==========================================================================
  // BLOCS PRINCIPAUX
  // ==========================================================================

  /// Construit les blocs de contenu dans leur ordre d'affichage.
  Widget _buildContent(BuildContext context) {
    final List<Widget> blocks = <Widget>[];

    // ------------------------------------------------------------------------
    // EN-TÊTE
    // ------------------------------------------------------------------------
    if (_effectiveShowHeader) {
      blocks.add(
        CardDetailHeader(
          title: _effectiveTitle,
          subtitle: _effectiveSubtitle,
          category: _effectiveCategory,
          icon: _effectiveCategoryIcon,
          supportingText: _effectiveSupportingText,
        ),
      );
    }

    // ------------------------------------------------------------------------
    // MÉTADONNÉES
    // ------------------------------------------------------------------------
    final List<CardMetadata> effectiveMetadata = _effectiveMetadata;

    if (_effectiveShowMetadata && effectiveMetadata.isNotEmpty) {
      blocks.add(
        CardDetailMetadata(
          metadata: effectiveMetadata,
          layout: _effectiveMetadataLayout,
          showTitle: _effectiveShowMetadataTitle,
          useGlassCards: true,
          minItemWidth: 160,
          cardMinHeight: 50,
          spacing: 12,
          runSpacing: 12,
        ),
      );
    }

    // ------------------------------------------------------------------------
    // DESCRIPTION
    // ------------------------------------------------------------------------
    final String? effectiveDescription = _effectiveDescription;

    if (_effectiveShowDescription && _hasText(effectiveDescription)) {
      blocks.add(_buildDescriptionSection(context, effectiveDescription!));
    }

    // ------------------------------------------------------------------------
    // SECTIONS PERSONNALISÉES
    // ------------------------------------------------------------------------
    for (final CardDetailSection section in _buildEffectiveSections(context)) {
      if (section.hasContentToDisplay) {
        blocks.add(_buildCustomSection(context, section));
      }
    }

    // ------------------------------------------------------------------------
    // ACTIONS
    // ------------------------------------------------------------------------
    if (_effectiveShowActions) {
      blocks.add(
        CardDetailActions(
          onShare: onShare,
          onFavorite: onFavorite,
          onBack: _effectiveShowBack ? () => _handleBack(context) : null,
          isFavorite: isFavorite,
          showShare: _effectiveShowShare,
          showFavorite: _effectiveShowFavorite,
          showBack: _effectiveShowBack,
          customActions: customActions,
        ),
      );
    }

    if (blocks.isEmpty) {
      return const SizedBox.shrink();
    }

    final List<Widget> children = <Widget>[];

    for (int index = 0; index < blocks.length; index++) {
      if (index > 0) {
        children.add(SizedBox(height: _effectiveSectionSpacing));

        final bool isLastActionBlock =
            index == blocks.length - 1 &&
            _effectiveShowActions &&
            blocks.length > 1;

        if (_effectiveShowSectionDividers && !isLastActionBlock) {
          children
            ..add(const Divider(height: 1))
            ..add(const SizedBox(height: 8));
        }
      }

      children.add(blocks[index]);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }

  // ==========================================================================
  // DESCRIPTION PRINCIPALE
  // ==========================================================================

  /// Construit la section de description principale.
  ///
  /// Les couleurs et dimensions s'adaptent au contexte Glass lorsqu'il existe.
  Widget _buildDescriptionSection(
    BuildContext context,
    String descriptionText,
  ) {
    final GlassLayoutContext? glass = GlassLayoutScope.maybeOf(context);
    final ThemeData materialTheme = Theme.of(context);

    final Color accent;
    final Color primaryText;
    final Color secondaryText;
    final double titleFontSize;
    final double descriptionFontSize;
    final double spacing;
    final double effectiveTitleIconSize;

    if (glass != null) {
      final palette = glass.palette;

      accent = palette.accent;
      primaryText = palette.textPrimary;
      secondaryText = palette.textSecondary;
      titleFontSize = glass.isSmallMobile ? 15 : 18;
      descriptionFontSize = glass.isSmallMobile ? 12 : 14;
      spacing = glass.spacing(12);
      effectiveTitleIconSize = glass.size(_effectiveIconSize);
    } else {
      accent = materialTheme.colorScheme.primary;
      primaryText = materialTheme.colorScheme.onSurface;
      secondaryText = materialTheme.colorScheme.onSurface.withValues(
        alpha: 0.82,
      );
      titleFontSize = 18;
      descriptionFontSize = 14;
      spacing = 12;
      effectiveTitleIconSize = _effectiveIconSize;
    }

    final Color bubbleBackground = accent.withValues(alpha: 0.07);
    final Color bubbleBorder = accent.withValues(alpha: 0.16);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(descriptionIcon, size: effectiveTitleIconSize, color: accent),
            const SizedBox(width: 9),
            Flexible(
              child: Text(
                descriptionTitle,
                style: TextStyle(
                  fontSize: titleFontSize,
                  fontWeight: FontWeight.w700,
                  color: primaryText,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: spacing),
        GenericBubble(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          borderRadius: 14,
          backgroundColor: bubbleBackground,
          borderColor: bubbleBorder,
          child: Text(
            descriptionText.trim(),
            style: TextStyle(
              fontSize: descriptionFontSize,
              height: 1.6,
              color: secondaryText,
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================================
  // SECTION PERSONNALISÉE
  // ==========================================================================

  /// Construit une section complémentaire extensible.
  ///
  /// Avec un contexte Glass, la section utilise la palette et les dimensions
  /// responsives actives. Sans ce contexte, un rendu Material est utilisé.
  Widget _buildCustomSection(BuildContext context, CardDetailSection section) {
    final GlassLayoutContext? glass = GlassLayoutScope.maybeOf(context);

    if (glass == null) {
      return _buildClassicCustomSection(context, section);
    }

    final palette = glass.palette;
    final theme = glass.theme;
    final bool compact = glass.isSmallMobile;

    final Color bubbleBackground = palette.accent.withValues(alpha: 0.07);

    final Color bubbleBorder = palette.accent.withValues(alpha: 0.16);

    final double effectiveIconSize = glass.size(
      compact ? _effectiveIconSize : 18,
    );

    final double effectiveIconBubbleSize = glass.size(
      compact ? _effectiveIconBubbleSize : 25,
    );

    final List<Widget> sectionChildren = <Widget>[];

    // ------------------------------------------------------------------------
    // DESCRIPTION DE SECTION
    // ------------------------------------------------------------------------
    if (_hasText(section.description)) {
      sectionChildren.add(
        Padding(
          padding: EdgeInsets.fromLTRB(
            glass.spacing(12),
            0,
            glass.spacing(12),
            glass.spacing(12),
          ),
          child: GenericBubble(
            width: double.infinity,
            padding: EdgeInsets.all(glass.spacing(12)),
            borderRadius: glass.size(12),
            backgroundColor: bubbleBackground,
            borderColor: bubbleBorder,
            child: GlassText(
              section.description!.trim(),
              fontSize: compact ? 12 : 14,
              color: palette.textSecondary,
              maxLines: null,
            ),
          ),
        ),
      );
    }

    // ------------------------------------------------------------------------
    // CONTENU PERSONNALISÉ
    // ------------------------------------------------------------------------
    if (section.content != null) {
      sectionChildren.add(
        Padding(
          padding: EdgeInsets.fromLTRB(
            glass.spacing(12),
            0,
            glass.spacing(12),
            glass.spacing(16),
          ),
          child: section.content!,
        ),
      );
    }

    // ------------------------------------------------------------------------
    // SURFACE GLASS
    // ------------------------------------------------------------------------
    return GlassSurfaceContainer(
      role: GlassSurfaceRole.card,
      style: theme.glassStyle,
      effects: glass.effects,
      width: double.infinity,
      borderRadius: BorderRadius.circular(glass.size(compact ? 12 : 16)),
      liftOnHover: theme.enableHover,
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
          splashColor: palette.accent.withValues(alpha: 0.08),
          highlightColor: palette.accent.withValues(alpha: 0.04),
          colorScheme: Theme.of(context).colorScheme.copyWith(
            primary: palette.accent,
            onSurface: palette.textPrimary,
          ),
        ),
        child: ExpansionTile(
          initiallyExpanded: section.initiallyExpanded,
          tilePadding: EdgeInsets.symmetric(
            horizontal: glass.spacing(12),
            vertical: glass.spacing(6),
          ),
          childrenPadding: EdgeInsets.zero,
          collapsedIconColor: palette.textSecondary,
          iconColor: palette.accent,
          leading: section.icon == null
              ? null
              : GenericBubble(
                  width: effectiveIconBubbleSize,
                  height: effectiveIconBubbleSize,
                  padding: EdgeInsets.zero,
                  circle: true,
                  transform: GlassControlTransform.extrudedLong(),
                  backgroundColor: bubbleBackground,
                  borderColor: bubbleBorder,
                  child: Icon(
                    section.icon,
                    size: effectiveIconSize,
                    color: palette.accent,
                  ),
                ),
          title: GlassText(
            section.title,
            fontSize: compact ? 13 : 15,
            fontWeight: FontWeight.w600,
            color: palette.textPrimary,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          children: sectionChildren,
        ),
      ),
    );
  }

  // ==========================================================================
  // RENDU CLASSIQUE
  // ==========================================================================

  /// Construit le rendu Material lorsqu'aucun contexte Glass n'est disponible.
  Widget _buildClassicCustomSection(
    BuildContext context,
    CardDetailSection section,
  ) {
    final ThemeData theme = Theme.of(context);

    final List<Widget> sectionChildren = <Widget>[];

    if (_hasText(section.description)) {
      sectionChildren.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Text(
            section.description!.trim(),
            style: theme.textTheme.bodyMedium?.copyWith(
              height: 1.5,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.82),
            ),
          ),
        ),
      );
    }

    if (section.content != null) {
      sectionChildren.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: section.content!,
        ),
      );
    }

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        initiallyExpanded: section.initiallyExpanded,
        leading: section.icon == null ? null : Icon(section.icon),
        title: Text(
          section.title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        children: sectionChildren,
      ),
    );
  }

  /// Construit le contenu d'une section déclarative.
  ///
  /// Les widgets ne sont pas stockés dans la configuration JSON : ils sont
  /// créés ici à partir du type de contenu et de ses paramètres.
  Widget? _buildConfiguredSectionContent(
    BuildContext context,
    CardDetailSectionConfig sectionConfig,
  ) {
    switch (sectionConfig.normalizedContentType) {
      case 'bulletlist':
      case 'bullet_list':
      case 'bullet-list':
        return _buildBulletListContent(context, sectionConfig);

      case 'text':
        return _buildTextContent(context, sectionConfig);

      default:
        // Un type inconnu ne doit pas provoquer d'erreur.
        // Il pourra être pris en charge ultérieurement.
        return null;
    }
  }

  /// Construit une liste à puces à partir de `contentConfig['items']`.
  ///
  /// L'icône et sa taille sont configurables depuis [CardDetailSectionConfig].
  /// La taille de l'icône s'adapte à l'échelle du layout Universal Glass.
 
/// Construit une liste à puces à partir de `contentConfig['items']`.
///
/// Fonctionnement :
/// - Si `bulletIconKey` est renseigné, toutes les puces utilisent cette icône.
/// - Sinon, l'icône est déterminée automatiquement à partir du texte.
/// - Si aucun mot-clé ne correspond, `Icons.check` est utilisé.
/// - La taille de l'icône respecte l'échelle Universal Glass.
Widget? _buildBulletListContent(
  BuildContext context,
  CardDetailSectionConfig sectionConfig,
) {
  // ---------------------------------------------------------------------------
  // Récupération et validation des éléments.
  // ---------------------------------------------------------------------------
  final dynamic rawItems = sectionConfig.contentConfig['items'];

  if (rawItems is! List) {
    return null;
  }

  final List<String> items = rawItems
      .where((dynamic item) => item != null)
      .map((dynamic item) => item.toString().trim())
      .where((String item) => item.isNotEmpty)
      .toList(growable: false);

  if (items.isEmpty) {
    return null;
  }

  // ---------------------------------------------------------------------------
  // Contexte visuel.
  // ---------------------------------------------------------------------------
  final GlassLayoutContext? glass = GlassLayoutScope.maybeOf(context);
  final ThemeData theme = Theme.of(context);

  final Color accent =
      glass?.palette.accent ?? theme.colorScheme.primary;

  final Color textColor =
      glass?.palette.textPrimary ?? theme.colorScheme.onSurface;

  final TextStyle textStyle =
      (theme.textTheme.bodyMedium ?? const TextStyle()).copyWith(
    color: textColor,
  );

  // ---------------------------------------------------------------------------
  // Taille de l'icône.
  // ---------------------------------------------------------------------------
  final double bulletIconSize = glass != null
      ? glass.size(sectionConfig.bulletIconSize)
      : sectionConfig.bulletIconSize;

  // ---------------------------------------------------------------------------
  // Icône commune facultative.
  // Une clé vide active la détection automatique selon le texte.
  // ---------------------------------------------------------------------------
  final String configuredIconKey =
      sectionConfig.bulletIconKey.trim();

  final bool hasConfiguredIcon = configuredIconKey.isNotEmpty;

  final IconData? configuredIcon = hasConfiguredIcon
      ? sectionConfig.resolveBulletIconOr(Icons.check)
      : null;

  // ---------------------------------------------------------------------------
  // Construction de la liste.
  // ---------------------------------------------------------------------------
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: items.map((String item) {
      // L'icône est déterminée individuellement pour chaque élément.
    final IconData itemIcon =
    configuredIcon ??
    bulletIconResolver?.call(item) ??
    _resolveBulletIconFromText(item);

      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: bulletIconSize + 2,
              height: bulletIconSize + 7,
              child: Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Icon(
                    itemIcon,
                    size: bulletIconSize,
                    color: accent,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                item,
                style: textStyle,
              ),
            ),
          ],
        ),
      );
    }).toList(growable: false),
  );
}



/// Détermine l'icône d'une puce selon son contenu.
///
/// Les règles sont évaluées dans l'ordre.
/// Une icône par défaut est utilisée si aucun mot-clé ne correspond.
IconData _resolveBulletIconFromText(
  String text, {
  IconData fallback = Icons.check,
}) {
  final String normalized = text
      .toLowerCase()
      .trim()
      .replaceAll('é', 'e')
      .replaceAll('è', 'e')
      .replaceAll('ê', 'e')
      .replaceAll('ë', 'e')
      .replaceAll('à', 'a')
      .replaceAll('â', 'a')
      .replaceAll('ù', 'u')
      .replaceAll('û', 'u')
      .replaceAll('ô', 'o')
      .replaceAll('î', 'i')
      .replaceAll('ï', 'i')
      .replaceAll('ç', 'c');

  if (normalized.contains('residentiel') ||
      normalized.contains('residence') ||
      normalized.contains('logement') ||
      normalized.contains('habitation')) {
    return Icons.home_work;
  }

  if (normalized.contains('routier') ||
      normalized.contains('route') ||
      normalized.contains('acces') ||
      normalized.contains('autoroute')) {
    return Icons.route;
  }

  if (normalized.contains('commerce') ||
      normalized.contains('boutique') ||
      normalized.contains('magasin') ||
      normalized.contains('marche')) {
    return Icons.store;
  }

  if (normalized.contains('ecole') ||
      normalized.contains('enseignement') ||
      normalized.contains('universite')) {
    return Icons.school;
  }

  if (normalized.contains('hopital') ||
      normalized.contains('sante') ||
      normalized.contains('clinique') ||
      normalized.contains('pharmacie')) {
    return Icons.local_hospital;
  }

  if (normalized.contains('transport') ||
      normalized.contains('bus') ||
      normalized.contains('gare')) {
    return Icons.directions_bus;
  }

  if (normalized.contains('securite') ||
      normalized.contains('police') ||
      normalized.contains('gardien')) {
    return Icons.security;
  }

  if (normalized.contains('jardin') ||
      normalized.contains('espace vert') ||
      normalized.contains('parc')) {
    return Icons.park;
  }

  if (normalized.contains('parking') ||
      normalized.contains('stationnement')) {
    return Icons.local_parking;
  }

  if (normalized.contains('eau') ||
      normalized.contains('forage')) {
    return Icons.water_drop;
  }

  if (normalized.contains('electricite') ||
      normalized.contains('energie')) {
    return Icons.electric_bolt;
  }

  return fallback;
}


  /// Construit un contenu textuel à partir de `contentConfig`.
  ///
  /// Les clés `text` et `value` sont acceptées pour faciliter la déclaration
  /// des sections dans le code ou dans un fichier JSON.
  Widget? _buildTextContent(
    BuildContext context,
    CardDetailSectionConfig sectionConfig,
  ) {
    final dynamic rawText =
        sectionConfig.contentConfig['text'] ??
        sectionConfig.contentConfig['value'];

    if (rawText == null) {
      return null;
    }

    final String text = rawText.toString().trim();

    if (text.isEmpty) {
      return null;
    }

    final GlassLayoutContext? glass = GlassLayoutScope.maybeOf(context);
    final ThemeData theme = Theme.of(context);

    return Text(
      text,
      style: (theme.textTheme.bodyMedium ?? const TextStyle()).copyWith(
        color: glass?.palette.textPrimary ?? theme.colorScheme.onSurface,
        height: 1.5,
      ),
    );
  }

  // ==========================================================================
  // UTILITAIRES
  // ==========================================================================

  /// Vérifie qu'un texte contient une valeur exploitable.
  bool _hasText(String? value) {
    return value != null && value.trim().isNotEmpty;
  }
}
