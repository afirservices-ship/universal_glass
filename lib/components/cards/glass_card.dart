
import 'package:flutter/material.dart';

import 'package:universal_glass/components/surface/glass_surface_container.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/settings/widgets/glass_text.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';

import 'glass_card_config.dart';

/// Carte générique Universal Glass.
///
/// Fonctionnalités :
/// - contenu personnalisé ;
/// - titre et sous-titre ;
/// - icône avec relief décoratif ;
/// - trailing ;
/// - chevron avec relief décoratif ;
/// - interaction [onTap] ;
/// - image à gauche, à droite, en haut, en bas ou en arrière-plan ;
/// - rayon de carte personnalisable.
///
/// Le [borderRadius] fourni directement à la carte est prioritaire sur
/// [GlassCardConfig.borderRadius].
///
/// Aucun [IntrinsicHeight] ou [IntrinsicWidth] n'est utilisé.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    this.child,
    this.title,
    this.subtitle,
    this.icon,
    this.iconColor,
    this.trailing,
    this.showChevron = false,
    this.onTap,
    this.image,
    this.imageWidget,
    this.imagePosition,
    this.config = const GlassCardConfig(),
    this.borderRadius,
    this.accentColor,
    this.titleFontSize,
    this.subtitleFontSize,
    this.titleColor,
    this.subtitleColor,
    this.transform,
  });

  // ==========================================================================
  // CONTENU
  // ==========================================================================

  /// Contenu personnalisé de la carte.
  final Widget? child;

  /// Titre de la carte.
  final String? title;

  /// Sous-titre de la carte.
  final String? subtitle;

  /// Icône du header.
  final IconData? icon;

  /// Couleur personnalisée de l'icône.
  final Color? iconColor;

  /// Widget personnalisé placé à droite du header.
  final Widget? trailing;

  /// Affiche le chevron lorsque [trailing] n'est pas fourni.
  final bool showChevron;

  /// Callback exécuté lorsque la carte est activée.
  final VoidCallback? onTap;

  // ==========================================================================
  // IMAGE
  // ==========================================================================

  /// Chemin d'une image asset.
  final String? image;

  /// Widget image personnalisé, prioritaire sur [image].
  final Widget? imageWidget;

  /// Position de l'image.
  ///
  /// Si null, [GlassCardConfig.imagePosition] est utilisé.
  final GlassCardImagePosition? imagePosition;

  // ==========================================================================
  // APPARENCE
  // ==========================================================================

  /// Configuration visuelle et dimensionnelle.
  final GlassCardConfig config;

  /// Rayon des coins de la carte.
  final double? borderRadius;

  /// Couleur d'accent.
  final Color? accentColor;

  /// Taille du titre.
  final double? titleFontSize;

  /// Taille du sous-titre.
  final double? subtitleFontSize;

  /// Couleur du titre.
  final Color? titleColor;

  /// Couleur du sous-titre.
  final Color? subtitleColor;

  /// Transformation visuelle appliquée à la surface principale de la carte.
///
/// Permet de personnaliser le relief et l'apparence de la surface.
///
/// Si cette propriété vaut null, GlassSurfaceContainer utilise
/// la transformation définie par le thème.
///
/// Cette propriété ne modifie pas les transformations décoratives
/// de l'icône et du chevron.
final GlassControlTransform? transform;

  // ==========================================================================
  // TRANSFORMATIONS DÉCORATIVES
  // ==========================================================================

  /// Relief appliqué à la bulle de l'icône.
  ///
  /// Cette transformation concerne uniquement la décoration de l'icône,
  /// et non la surface principale de la carte.
  static const GlassControlTransform _iconTransform =
      GlassControlTransform.convex(
    depth: 4,
    bevel: 2,
  );

  /// Relief léger appliqué à la décoration du chevron.
  static const GlassControlTransform _chevronTransform =
      GlassControlTransform.convex(
    depth: 2,
    bevel: 1,
  );

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final GlassLayoutContext glass = GlassLayoutScope.of(context);

    final GlassCardImagePosition position =
        imagePosition ?? config.imagePosition;

    final Color accent = accentColor ?? glass.palette.accent;

    final double effectiveBorderRadius =
        borderRadius ?? config.borderRadius;

    return GlassSurfaceContainer(
      transform: transform,
      style: glass.theme.glassStyle,
      effects: glass.effects,

      // Le parent détermine la largeur si config.width est null.
      width: config.width,

      // Contraintes dimensionnelles de la carte.
      constraints: config.buildConstraints(),

      // Le padding est géré par les méthodes de contenu.
      padding: EdgeInsets.zero,

      // Le rayon fourni directement est prioritaire.
      borderRadius: BorderRadius.circular(
        effectiveBorderRadius,
      ),

      liftOnHover: glass.theme.enableHover,
      clipBehavior: config.clipBehavior,
      enabled: config.enabled,
      onTap: onTap,
      child: _buildContent(
        glass,
        accent,
        position,
      ),
    );
  }

  // ==========================================================================
  // CONTENT DISPATCH
  // ==========================================================================

  Widget _buildContent(
    GlassLayoutContext glass,
    Color accent,
    GlassCardImagePosition position,
  ) {
    switch (position) {
      case GlassCardImagePosition.none:
        return _buildNormalCard(glass, accent);

      case GlassCardImagePosition.left:
        return _buildSideImageCard(
          glass,
          accent,
          imageOnLeft: true,
        );

      case GlassCardImagePosition.right:
        return _buildSideImageCard(
          glass,
          accent,
          imageOnLeft: false,
        );

      case GlassCardImagePosition.top:
        return _buildVerticalImageCard(
          glass,
          accent,
          imageOnTop: true,
        );

      case GlassCardImagePosition.bottom:
        return _buildVerticalImageCard(
          glass,
          accent,
          imageOnTop: false,
        );

      case GlassCardImagePosition.background:
        return _buildBackgroundCard(
          glass,
          accent,
        );
    }
  }

  // ==========================================================================
  // NORMAL CARD
  // ==========================================================================

  Widget _buildNormalCard(
    GlassLayoutContext glass,
    Color accent,
  ) {
    if (!_hasHeader) {
      return Padding(
        padding: config.padding,
        child: child ?? const SizedBox.shrink(),
      );
    }

    return Padding(
      padding: config.padding,
      child: _buildCardColumn(
        glass,
        accent,
      ),
    );
  }

  // ==========================================================================
  // LEFT / RIGHT IMAGE
  // ==========================================================================

  /// Construit une carte avec image latérale.
  ///
  /// Le contenu est le seul enfant non positionné du Stack : il détermine
  /// ainsi la taille réelle de la carte.
  ///
  /// L'image est ensuite positionnée sur toute la hauteur disponible.
  /// Cette architecture évite de dépendre d'une hauteur infinie dans les
  /// contextes comme SingleChildScrollView.
  Widget _buildSideImageCard(
    GlassLayoutContext glass,
    Color accent, {
    required bool imageOnLeft,
  }) {
    final double imageWidth = config.imageWidth;

    final Widget content = Padding(
      padding: _sideContentPadding(
        imageOnLeft: imageOnLeft,
      ),
      child: _buildCardColumn(
        glass,
        accent,
      ),
    );

    return Stack(
      fit: StackFit.loose,
      children: <Widget>[
        content,
        Positioned(
          top: 0,
          bottom: 0,
          left: imageOnLeft ? 0 : null,
          right: imageOnLeft ? null : 0,
          width: imageWidth,
          child: _buildDedicatedImage(),
        ),
      ],
    );
  }

  /// Calcule le padding du contenu pour éviter qu'il passe sous l'image.
  EdgeInsetsGeometry _sideContentPadding({
    required bool imageOnLeft,
  }) {
    final EdgeInsets base =
        config.padding.resolve(TextDirection.ltr);

    if (imageOnLeft) {
      return EdgeInsets.fromLTRB(
        base.left + config.imageWidth,
        base.top,
        base.right,
        base.bottom,
      );
    }

    return EdgeInsets.fromLTRB(
      base.left,
      base.top,
      base.right + config.imageWidth,
      base.bottom,
    );
  }

  // ==========================================================================
  // TOP / BOTTOM IMAGE
  // ==========================================================================

  Widget _buildVerticalImageCard(
    GlassLayoutContext glass,
    Color accent, {
    required bool imageOnTop,
  }) {
    final Widget imageWidget = SizedBox(
      width: double.infinity,
      height: config.imageHeight,
      child: _buildDedicatedImage(),
    );

    final Widget content = Padding(
      padding: config.padding,
      child: _buildCardColumn(
        glass,
        accent,
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: imageOnTop
          ? <Widget>[
              imageWidget,
              content,
            ]
          : <Widget>[
              content,
              imageWidget,
            ],
    );
  }

  // ==========================================================================
  // BACKGROUND IMAGE
  // ==========================================================================

  /// Construit une carte avec image en arrière-plan.
  ///
  /// Le contenu non positionné détermine la taille du Stack.
  /// L'image et l'overlay s'étendent ensuite sur cette taille.
  Widget _buildBackgroundCard(
    GlassLayoutContext glass,
    Color accent,
  ) {
    final Widget content = Padding(
      padding: config.padding,
      child: _buildCardColumn(
        glass,
        accent,
        background: true,
      ),
    );

    return Stack(
      fit: StackFit.loose,
      children: <Widget>[
        Positioned.fill(
          child: _buildBackgroundImage(),
        ),
        if (config.backgroundOverlayColor != null)
          Positioned.fill(
            child: ColoredBox(
              color: config.backgroundOverlayColor!.withValues(
                alpha: config.backgroundOverlayOpacity.clamp(0.0, 1.0),
              ),
            ),
          ),
        content,
      ],
    );
  }

  // ==========================================================================
  // CARD COLUMN
  // ==========================================================================

  Widget _buildCardColumn(
    GlassLayoutContext glass,
    Color accent, {
    bool background = false,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (_hasHeader)
          _buildHeader(
            glass,
            accent,
            background: background,
          ),
        if (child != null) ...<Widget>[
          if (_hasHeader)
            SizedBox(height: glass.spacing(8)),
          child!,
        ],
      ],
    );
  }

  // ==========================================================================
  // HEADER
  // ==========================================================================

  Widget _buildHeader(
    GlassLayoutContext glass,
    Color accent, {
    required bool background,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        if (icon != null) ...<Widget>[
          _buildIcon(
            accent,
            background: background,
          ),
          SizedBox(width: glass.spacing(10)),
        ],
        Expanded(
          child: _buildTextContent(
            glass,
            background: background,
          ),
        ),
        if (trailing != null) ...<Widget>[
          SizedBox(width: glass.spacing(6)),
          Flexible(child: trailing!),
        ] else if (showChevron) ...<Widget>[
          SizedBox(width: glass.spacing(6)),
          _buildChevron(
            glass,
            background: background,
          ),
        ],
      ],
    );
  }

  // ==========================================================================
  // ICON WITH DECORATIVE TRANSFORMATION
  // ==========================================================================

  Widget _buildIcon(
    Color accent, {
    required bool background,
  }) {
    final Color color = iconColor ?? accent;

    final Color bubbleBackground = color.withValues(
      alpha: background ? 0.20 : 0.15,
    );

    final BoxDecoration baseDecoration = BoxDecoration(
      color: bubbleBackground,
      shape: BoxShape.circle,
    );

    final BoxDecoration decoration = _iconTransform.decorate(
      baseDecoration,
      color,
      bubbleBackground,
    );

    return Container(
      width: 42,
      height: 42,
      decoration: decoration,
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: 21,
        color: color,
      ),
    );
  }

  // ==========================================================================
  // TEXT
  // ==========================================================================

  Widget _buildTextContent(
    GlassLayoutContext glass, {
    required bool background,
  }) {
    if (title == null && subtitle == null) {
      return const SizedBox.shrink();
    }

    final Color? resolvedTitleColor =
        titleColor ?? (background ? Colors.white : null);

    final Color? resolvedSubtitleColor =
        subtitleColor ?? (background ? Colors.white : null);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (title != null)
          GlassText(
            title!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            fontSize: titleFontSize ?? (glass.isSmallMobile ? 14 : 16),
            fontWeight: FontWeight.bold,
            color: resolvedTitleColor,
            alpha: 1.0,
          ),
        if (title != null && subtitle != null)
          const SizedBox(height: 4),
        if (subtitle != null)
          GlassText(
            subtitle!,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            fontSize: subtitleFontSize ?? (glass.isSmallMobile ? 10 : 11),
            height: 1.25,
            alpha: background ? 0.78 : 0.7,
            color: resolvedSubtitleColor,
          ),
      ],
    );
  }

  // ==========================================================================
  // CHEVRON WITH DECORATIVE TRANSFORMATION
  // ==========================================================================

  Widget _buildChevron(
    GlassLayoutContext glass, {
    required bool background,
  }) {
    final Color color = background
        ? glass.palette.accent.withValues(alpha: 0.75)
        : Colors.white.withValues(alpha: 0.3);

    final Color bubbleBackground = color.withValues(alpha: 0.08);

    final BoxDecoration baseDecoration = BoxDecoration(
      color: bubbleBackground,
      shape: BoxShape.circle,
    );

    final BoxDecoration decoration = _chevronTransform.decorate(
      baseDecoration,
      color,
      bubbleBackground,
    );

    final double iconSize = glass.isSmallMobile ? 18 : 20;

    return Container(
      width: iconSize,
      height: iconSize,
      decoration: decoration,
      alignment: Alignment.center,
      child: Icon(
        Icons.chevron_right_rounded,
        size: iconSize,
        color: color,
      ),
    );
  }

  // ==========================================================================
  // DEDICATED IMAGE
  // ==========================================================================

  /// Construit une image intégrée à la carte.
  ///
  /// Le clipping global reste assuré par GlassSurfaceContainer.
  Widget _buildDedicatedImage() {
    final Widget? source = _buildImageSource();

    if (source == null) {
      return const SizedBox.shrink();
    }

    return Opacity(
      opacity: config.imageOpacity.clamp(0.0, 1.0),
      child: source,
    );
  }

  // ==========================================================================
  // BACKGROUND IMAGE
  // ==========================================================================

  Widget _buildBackgroundImage() {
    final Widget? source = _buildImageSource();

    if (source == null) {
      return const SizedBox.shrink();
    }

    return Opacity(
      opacity: config.backgroundImageOpacity.clamp(0.0, 1.0),
      child: source,
    );
  }

  // ==========================================================================
  // IMAGE SOURCE
  // ==========================================================================

  Widget? _buildImageSource() {
    if (imageWidget != null) {
      return ClipRect(
        child: imageWidget!,
      );
    }

    final String? asset = image?.trim();

    if (asset != null && asset.isNotEmpty) {
      return Image.asset(
        asset,
        fit: config.imageFit,
      );
    }

    return null;
  }

  // ==========================================================================
  // HELPERS
  // ==========================================================================

  bool get _hasHeader {
    return icon != null ||
        title != null ||
        subtitle != null ||
        trailing != null ||
        showChevron;
  }
}

