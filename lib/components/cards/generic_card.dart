import 'package:flutter/material.dart';

import 'package:universal_glass/components/cards/core/card_effects.dart';
import 'package:universal_glass/components/cards/core/card_effects_preset.dart';
import 'package:universal_glass/components/cards/core/card_effects_resolver.dart';
import 'package:universal_glass/components/cards/effects/card_animation_config.dart';
import 'package:universal_glass/components/cards/renderers/card_action_renderer.dart';
import 'package:universal_glass/components/cards/renderers/card_glow_renderer.dart';
import 'package:universal_glass/components/cards/renderers/card_overlay_renderer.dart';
import 'package:universal_glass/components/cards/renderers/card_shadow_renderer.dart';
import 'package:universal_glass/components/cards/widgets/card_bubble_actions.dart';
import 'package:universal_glass/components/cards/models/card_metadata.dart';
import 'package:universal_glass/components/cards/widgets/card_metadata_view.dart';
import 'package:universal_glass/core/colors/app_colors.dart';
import 'package:universal_glass/enums/glass_enums.dart';

// ============================================================================
// GENERIC CARD
// ============================================================================

/// Carte générique réutilisable.
///
/// Fonctionnalités :
/// - image locale, distante ou widget personnalisé ;
/// - titre, sous-titre, catégorie et durée ;
/// - effets de survol configurables ;
/// - lueur, ombre, bordure et voile personnalisables ;
/// - badge DIRECT animé ;
/// - badge de découverte personnalisable ;
/// - bouton principal personnalisable ;
/// - action Suivre personnalisable ;
/// - actions flottantes configurables ;
/// - métadonnées complémentaires ;
/// - animations respectant la préférence système de réduction des animations.
///
/// Aucun modèle métier n'est imposé.
///
/// Exemple :
///
/// ```dart
/// GenericCard(
///   imageUrl: 'assets/images/villa.jpg',
///   title: 'Villa moderne',
///   subtitle: 'Ouagadougou',
///   category: 'Immobilier',
///   duration: 'Disponible',
///   effects: CardEffectsPreset.property,
///   playIcon: Icons.sell_rounded,
///   playButtonBackgroundColor: Colors.green,
///   discoverLabel: 'À VENDRE',
///   discoverIcon: Icons.home_work_rounded,
///   discoverBackgroundColor: Colors.green,
///   onTap: () {},
/// )
/// ```
class GenericCard extends StatefulWidget {
  // --------------------------------------------------------------------------
  // CONTENT
  // --------------------------------------------------------------------------

  /// URL réseau ou chemin d'un asset.
  final String? imageUrl;

  /// Widget personnalisé utilisé comme arrière-plan.
  final Widget? image;

  /// Titre principal.
  final String title;

  /// Sous-titre facultatif.
  final String? subtitle;

  /// Catégorie facultative.
  final String? category;

  /// Durée ou information complémentaire.
  final String? duration;

  // --------------------------------------------------------------------------
  // APPEARANCE
  // --------------------------------------------------------------------------

  /// Configuration des effets visuels.
  final CardEffects effects;

  /// Marge extérieure.
  final EdgeInsetsGeometry? margin;

  /// Rayon des coins.
  final double borderRadius;

  /// Hauteur.
  final double? height;

  /// Largeur.
  final double? width;

  /// Ajustement de l'image.
  final BoxFit imageFit;

  /// Couleur du badge DIRECT.
  final Color? liveBadgeColor;

  /// Couleur de fond de l'action REGARDER.
  final Color? watchButtonColor;

  /// Couleur de remplacement de l'image.
  final Color? placeholderColor;

  // --------------------------------------------------------------------------
  // LABELS
  // --------------------------------------------------------------------------

  /// Texte du badge DIRECT ou REGARDER.
  final String? badgeLabel;

  /// Texte de l'overlay de lecture.
  final String? watchOverlayLabel;

  /// Texte du badge de découverte.
  final String discoverLabel;

  /// Texte de l'action Suivre.
  final String followLabel;

  // --------------------------------------------------------------------------
  // PLAY BUTTON
  // --------------------------------------------------------------------------

  /// Icône du bouton principal.
  final IconData playIcon;

  /// Couleur de l'icône principale.
  final Color playIconColor;

  /// Couleur de fond du bouton principal.
  final Color playButtonBackgroundColor;

  /// Couleur de la bordure du bouton principal.
  final Color playButtonBorderColor;

  /// Diamètre du bouton principal.
  final double playButtonSize;

  /// Taille de l'icône principale.
  final double playIconSize;

  /// Épaisseur de la bordure du bouton principal.
  final double playButtonBorderWidth;

  // --------------------------------------------------------------------------
  // FOLLOW BUTTON
  // --------------------------------------------------------------------------

  /// Icône lorsque le suivi est désactivé.
  final IconData followIcon;

  /// Icône lorsque le suivi est activé.
  final IconData followingIcon;

  /// Couleur de fond du bouton de suivi.
  final Color followButtonBackgroundColor;

  /// Couleur de l'icône lorsque le suivi est désactivé.
  final Color followIconColor;

  /// Couleur de l'icône lorsque le suivi est activé.
  final Color followingIconColor;

  /// Diamètre du bouton de suivi.
  final double followButtonSize;

  /// Taille de l'icône de suivi.
  final double followIconSize;

  // --------------------------------------------------------------------------
// FAVORITE BUTTON
// --------------------------------------------------------------------------

/// Indique si le bouton de favoris doit être affiché.
final bool showFavoriteAction;

/// État initial du favori.
final bool initiallyFavorite;

/// Callback appelé lorsque l'état du favori change.
final ValueChanged<bool>? onFavoriteChanged;

/// Icône lorsque l'élément n'est pas en favori.
final IconData favoriteIcon;

/// Icône lorsque l'élément est en favori.
final IconData favoritedIcon;

/// Couleur de fond du bouton de favoris.
final Color favoriteButtonBackgroundColor;

/// Couleur de l'icône lorsque l'élément n'est pas en favori.
final Color favoriteIconColor;

/// Couleur de l'icône lorsque l'élément est en favori.
final Color favoritedIconColor;

/// Diamètre du bouton de favoris.
final double favoriteButtonSize;

/// Taille de l'icône de favoris.
final double favoriteIconSize;


  // --------------------------------------------------------------------------
  // DISCOVER BADGE
  // --------------------------------------------------------------------------

  /// Icône du badge de découverte.
  final IconData discoverIcon;

  /// Couleur de fond du badge de découverte.
  final Color discoverBackgroundColor;

  /// Couleur du texte du badge de découverte.
  final Color discoverForegroundColor;

  /// Couleur de l'icône du badge de découverte.
  final Color discoverIconColor;

  /// Style de texte personnalisé du badge de découverte.
  final TextStyle? discoverTextStyle;

  // --------------------------------------------------------------------------
  // ANIMATED BADGE
  // --------------------------------------------------------------------------

  /// Icône du badge animé.
  final IconData badgeIcon;

  /// Couleur du texte du badge animé.
  final Color badgeForegroundColor;

  /// Couleur de l'icône du badge animé.
  final Color badgeIconColor;

  /// Style de texte personnalisé du badge animé.
  final TextStyle? badgeTextStyle;

  // --------------------------------------------------------------------------
  // WATCH OVERLAY
  // --------------------------------------------------------------------------

  /// Icône de l'action REGARDER.
  final IconData watchIcon;

  /// Couleur de l'icône REGARDER.
  final Color watchIconColor;

  /// Couleur du texte REGARDER.
  final Color watchTextColor;

  /// Style de texte personnalisé de l'action REGARDER.
  final TextStyle? watchOverlayTextStyle;

  // --------------------------------------------------------------------------
  // TYPOGRAPHY
  // --------------------------------------------------------------------------

  /// Police utilisée par défaut pour les actions et les badges.
  final String? actionFontFamily;

  // --------------------------------------------------------------------------
  // INTERACTIONS
  // --------------------------------------------------------------------------

  /// Action principale de la carte.
  final VoidCallback? onTap;

  /// Action de lecture.
  ///
  /// Si elle est absente, le bouton principal utilise [onTap].
  final VoidCallback? onPlay;

  /// Callback de changement de suivi.
  final ValueChanged<bool>? onFollowChanged;

  /// État initial du suivi.
  final bool initiallyFollowing;

  /// Active ou désactive les interactions.
  final bool enabled;

  // --------------------------------------------------------------------------
  // BUBBLE ACTIONS
  // --------------------------------------------------------------------------

  /// Actions flottantes affichées sur l'image de la carte.
  final List<CardBubbleAction> bubbleActions;

  /// Orientation des boutons-bulles.
  ///
  /// - [Axis.horizontal] : boutons alignés horizontalement.
  /// - [Axis.vertical] : boutons empilés verticalement.
  final Axis bubbleActionsDirection;

  /// Alignement des boutons sur l'axe principal.
  final MainAxisAlignment bubbleActionsAlignment;

  /// Alignement des boutons sur l'axe transversal.
  final CrossAxisAlignment bubbleActionsCrossAxisAlignment;

  /// Espacement entre les boutons.
  final double bubbleActionsSpacing;

  /// Espacement complémentaire entre les lignes ou colonnes.
  final double bubbleActionsRunSpacing;

  /// Marge intérieure du groupe de boutons.
  final EdgeInsetsGeometry bubbleActionsPadding;

  /// Position verticale du groupe.
  final double bubbleActionsTop;

  /// Position horizontale du groupe par rapport au bord droit.
  final double bubbleActionsRight;

  // --------------------------------------------------------------------------
  // METADATA
  // --------------------------------------------------------------------------

  /// Métadonnées complémentaires affichées sur la carte.
  final List<CardMetadata> metadata;

  /// Style de présentation des métadonnées.
  final CardMetadataLayout metadataLayout;

  /// Indique si les métadonnées doivent être affichées.
  final bool showMetadata;

  // --------------------------------------------------------------------------
  // CONSTRUCTOR
  // --------------------------------------------------------------------------

  const GenericCard({
    super.key,

    // CONTENT
    this.imageUrl,
    this.image,
    required this.title,
    this.subtitle,
    this.category,
    this.duration,

    // APPEARANCE
    this.effects = CardEffectsPreset.standard,
    this.margin,
    this.borderRadius = 16,
    this.height,
    this.width,
    this.imageFit = BoxFit.cover,
    this.liveBadgeColor,
    this.watchButtonColor,
    this.placeholderColor,

    // LABELS
    this.badgeLabel,
    this.watchOverlayLabel,
    this.discoverLabel = 'DÉCOUVRIR',
    this.followLabel = 'Suivre',

    // PLAY BUTTON
    this.playIcon = Icons.play_arrow_rounded,
    this.playIconColor = Colors.white,
    this.playButtonBackgroundColor = const Color(0x4D000000),
    this.playButtonBorderColor = const Color(0xCCFFFFFF),
    this.playButtonSize = 44,
    this.playIconSize = 30,
    this.playButtonBorderWidth = 1.4,

    // FOLLOW BUTTON
    this.followIcon = Icons.notifications_none_rounded,
    this.followingIcon = Icons.notifications_active_rounded,
    this.followButtonBackgroundColor = const Color(0x73000000),
    this.followIconColor = Colors.white,
    this.followingIconColor = Colors.amber,
    this.followButtonSize = 38,
    this.followIconSize = 21,


// FAVORITE BUTTON
this.showFavoriteAction = false,
this.initiallyFavorite = false,
this.onFavoriteChanged,
this.favoriteIcon = Icons.favorite_border_rounded,
this.favoritedIcon = Icons.favorite_rounded,
this.favoriteButtonBackgroundColor = const Color(0x73000000),
this.favoriteIconColor = Colors.white,
this.favoritedIconColor = Colors.redAccent,
this.favoriteButtonSize = 38,
this.favoriteIconSize = 21,


    // DISCOVER BADGE
    this.discoverIcon = Icons.explore_rounded,
    this.discoverBackgroundColor = Colors.deepPurple,
    this.discoverForegroundColor = Colors.white,
    this.discoverIconColor = Colors.white,
    this.discoverTextStyle,

    // ANIMATED BADGE
    this.badgeIcon = Icons.play_arrow_rounded,
    this.badgeForegroundColor = Colors.white,
    this.badgeIconColor = Colors.white,
    this.badgeTextStyle,

    // WATCH OVERLAY
    this.watchIcon = Icons.play_arrow_rounded,
    this.watchIconColor = Colors.white,
    this.watchTextColor = Colors.white,
    this.watchOverlayTextStyle,

    // TYPOGRAPHY
    this.actionFontFamily = 'Trebuchet MS',

    // INTERACTIONS
    this.onTap,
    this.onPlay,
    this.onFollowChanged,
    this.initiallyFollowing = false,
    this.enabled = true,

    // BUBBLE ACTIONS
    this.bubbleActions = const <CardBubbleAction>[],
    this.bubbleActionsDirection = Axis.vertical,
    this.bubbleActionsAlignment = MainAxisAlignment.start,
    this.bubbleActionsCrossAxisAlignment = CrossAxisAlignment.center,
    this.bubbleActionsSpacing = 8,
    this.bubbleActionsRunSpacing = 8,
    this.bubbleActionsPadding = EdgeInsets.zero,
    this.bubbleActionsTop = 48,
    this.bubbleActionsRight = 12,

    // METADATA
    this.metadata = const <CardMetadata>[],
    this.metadataLayout = CardMetadataLayout.inline,
    this.showMetadata = true,
  }) : assert(
         image != null || imageUrl != null,
         'Fournissez image ou imageUrl.',
       );

  @override
  State<GenericCard> createState() => _GenericCardState();
}

// ============================================================================
// STATE
// ============================================================================

class _GenericCardState extends State<GenericCard>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  late bool _isFollowing;

  late final AnimationController _badgeAnimationController;
  late final Animation<double> _badgeOpacity;

late bool _isFavorite;
  // --------------------------------------------------------------------------
  // INITIALIZATION
  // --------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();

    _isFollowing = widget.initiallyFollowing;

    _isFavorite = widget.initiallyFavorite;

    _badgeAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _badgeOpacity = Tween<double>(
      begin: 0.65,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _badgeAnimationController,
        curve: Curves.easeInOut,
      ),
    );

    if (widget.enabled && widget.effects.showLiveBadge) {
      _badgeAnimationController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant GenericCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initiallyFollowing != widget.initiallyFollowing) {
      _isFollowing = widget.initiallyFollowing;
    }

    if (oldWidget.initiallyFavorite != widget.initiallyFavorite) {
  _isFavorite = widget.initiallyFavorite;
}

    final bool shouldAnimateBadge =
        widget.enabled && widget.effects.showLiveBadge;

    if (shouldAnimateBadge && !_badgeAnimationController.isAnimating) {
      _badgeAnimationController.repeat(reverse: true);
    } else if (!shouldAnimateBadge && _badgeAnimationController.isAnimating) {
      _badgeAnimationController.stop();
    }

    if (!widget.enabled && _isHovered) {
      _isHovered = false;
    }
  }

  @override
  void dispose() {
    _badgeAnimationController.dispose();
    super.dispose();
  }

  // --------------------------------------------------------------------------
  // BUILD
  // --------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    final double screenWidth = MediaQuery.sizeOf(context).width;
    final bool isMobileDevice = screenWidth < 650;
    final bool disableAnimations = MediaQuery.of(context).disableAnimations;

    // ------------------------------------------------------------------------
    // EFFECT RESOLUTION
    // ------------------------------------------------------------------------

    final ResolvedCardEffects resolved = CardEffectsResolver.resolve(
      effects: widget.effects,
      isMobileDevice: isMobileDevice,
      isHovered: _isHovered,
      disableAnimations: disableAnimations,
    );

    final CardAnimationConfig animation = resolved.animation;

    final double radius = resolved.border.radius ?? widget.borderRadius;
    final BorderRadius borderRadius = BorderRadius.circular(radius);

    final bool showHover = widget.enabled && _isHovered;

    final Duration scaleDuration = resolved.durationFor(
      animation.scale,
      disableAnimations: disableAnimations,
    );

    final Duration translationDuration = resolved.durationFor(
      animation.translation,
      disableAnimations: disableAnimations,
    );

    final Duration tiltDuration = resolved.durationFor(
      animation.tilt,
      disableAnimations: disableAnimations,
    );

    final Duration borderDuration = resolved.durationFor(
      animation.border,
      disableAnimations: disableAnimations,
    );

    final Duration shadowDuration = resolved.durationFor(
      animation.shadow,
      disableAnimations: disableAnimations,
    );

    // ------------------------------------------------------------------------
    // COLORS
    // ------------------------------------------------------------------------

    final Color glowColor = resolved.glow.color ?? theme.colorScheme.primary;

    final Color shadowFallbackColor = theme.colorScheme.shadow.withValues(
      alpha: isDark ? 0.36 : 0.20,
    );

    // ------------------------------------------------------------------------
    // MOBILE WATCH BADGE
    // ------------------------------------------------------------------------

    final bool showMobileWatchBadge =
        isMobileDevice &&
        resolved.glowEnabled &&
        !resolved.showLiveBadge &&
        resolved.showPlayIcon;

    // ------------------------------------------------------------------------
    // CONTENT
    // ------------------------------------------------------------------------

    final Widget cardContent = _buildCardContent(
      resolved: resolved,
      isMobileDevice: isMobileDevice,
      borderRadius: borderRadius,
      showMobileWatchBadge: showMobileWatchBadge,
    );

    // ------------------------------------------------------------------------
    // SHADOWS
    // ------------------------------------------------------------------------

    final List<BoxShadow> shadows = <BoxShadow>[
      ...CardShadowRenderer.buildShadows(
        effect: resolved.shadow,
        fallbackColor: shadowFallbackColor,
        enabled: resolved.shadowEnabled,
      ),
      ..._buildGlowShadows(
        resolved: resolved,
        color: glowColor,
        isDark: isDark,
        isHovered: showHover,
      ),
    ];

    // ------------------------------------------------------------------------
    // CARD SURFACE
    // ------------------------------------------------------------------------

    final Widget decoratedCard = AnimatedContainer(
      duration: borderDuration > shadowDuration
          ? borderDuration
          : shadowDuration,
      curve: animation.border.curve,
      width: widget.width,
      height: widget.height,
      margin: widget.margin ??
          const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        border: resolved.borderEnabled
            ? Border.all(
                color: showHover
                    ? resolved.border.hoverColor ??
                        resolved.border.color ??
                        theme.colorScheme.primary
                    : resolved.border.color ?? theme.colorScheme.outline,
                width: resolved.border.width,
              )
            : null,
        boxShadow: shadows,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.enabled ? widget.onTap : null,
          borderRadius: borderRadius,
          child: cardContent,
        ),
      ),
    );

    // ------------------------------------------------------------------------
    // TILT
    // ------------------------------------------------------------------------

    final Widget tiltedCard = TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: 0,
        end: showHover && resolved.hoverEnabled ? resolved.hover.tilt : 0,
      ),
      duration: tiltDuration,
      curve: animation.tilt.curve,
      builder: (BuildContext context, double tilt, Widget? child) {
        return Transform.rotate(
          angle: tilt,
          alignment: Alignment.center,
          child: child,
        );
      },
      child: decoratedCard,
    );

    // ------------------------------------------------------------------------
    // ANIMATED TRANSFORMATIONS
    // ------------------------------------------------------------------------

    final Widget animatedCard = AnimatedScale(
      scale: resolved.scaleEnabled && showHover ? resolved.hover.scale : 1,
      duration: scaleDuration,
      curve: animation.scale.curve,
      child: AnimatedSlide(
        offset: Offset(
          0,
          resolved.translationEnabled && showHover
              ? resolved.hover.translateY / 100
              : 0,
        ),
        duration: translationDuration,
        curve: animation.translation.curve,
        child: tiltedCard,
      ),
    );

    // ------------------------------------------------------------------------
    // INTERACTIONS
    // ------------------------------------------------------------------------

    return MouseRegion(
      onEnter: widget.enabled ? (_) => _setHovered(true) : null,
      onExit: (_) => _setHovered(false),
      child: animatedCard,
    );
  }

  // --------------------------------------------------------------------------
  // CARD CONTENT
  // --------------------------------------------------------------------------

  Widget _buildCardContent({
    required ResolvedCardEffects resolved,
    required bool isMobileDevice,
    required BorderRadius borderRadius,
    required bool showMobileWatchBadge,
  }) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        // IMAGE
        _buildImage(),

        // GRADIENT
        _buildGradient(),

        // CONFIGURED OVERLAY
        if (resolved.overlayVisible)
          Positioned.fill(
            child: IgnorePointer(
              child: CardOverlayRenderer.build(
                effect: resolved.overlay,
                fallbackColor: resolved.overlay.color,
                isHovered: _isHovered,
                enabled: true,
                borderRadius: borderRadius,
              ),
            ),
          ),

        // CATEGORY
        if (_hasText(widget.category)) _buildCategoryBadge(widget.category!),

        // DURATION
        if (_hasText(widget.duration)) _buildDurationBadge(widget.duration!),

        // BUBBLE ACTIONS
        if (widget.bubbleActions.isNotEmpty)
          Positioned(
            top: widget.bubbleActionsTop,
            right: widget.bubbleActionsRight,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {},
              child: CardBubbleActions(
                actions: widget.bubbleActions,
                direction: widget.bubbleActionsDirection,
                alignment: widget.bubbleActionsAlignment,
                crossAxisAlignment: widget.bubbleActionsCrossAxisAlignment,
                spacing: widget.bubbleActionsSpacing,
                runSpacing: widget.bubbleActionsRunSpacing,
                padding: widget.bubbleActionsPadding,
              ),
            ),
          ),

        // METADATA
        if (widget.showMetadata && widget.metadata.isNotEmpty) _buildMetadata(),

        // TITLE
        _buildTitle(resolved),

        // WATCH OVERLAY
        if (!isMobileDevice &&
            _isHovered &&
            widget.enabled &&
            resolved.overlay.enabled &&
            resolved.overlay.onHoverOnly)
          _buildWatchOverlay(resolved),

        // PLAY BUTTON
        if (resolved.showPlayIcon && (isMobileDevice || !_isHovered))
          _buildPlayButton(),

        // FOLLOW
        if (resolved.showFollowAction) _buildFollowButton(),

        // FAVORITE
        if (widget.showFavoriteAction) _buildFavoriteButton(),

        // DISCOVER
        if (resolved.showDiscoverBadge) _buildDiscoverBadge(),

        // LIVE
        if (resolved.showLiveBadge)
          _buildAnimatedBadge(
            label: widget.badgeLabel ?? 'DIRECT',
            backgroundColor: widget.liveBadgeColor ?? Colors.red.shade700,
            showIcon: resolved.showPlayIcon,
          ),

        // MOBILE WATCH BADGE
        if (showMobileWatchBadge)
          _buildAnimatedBadge(
            label: widget.badgeLabel ?? 'REGARDER',
            backgroundColor: widget.liveBadgeColor ?? AppColors.primaryRed,
            showIcon: true,
          ),
      ],
    );
  }

  // --------------------------------------------------------------------------
  // GLOW SHADOWS
  // --------------------------------------------------------------------------

  List<BoxShadow> _buildGlowShadows({
    required ResolvedCardEffects resolved,
    required Color color,
    required bool isDark,
    required bool isHovered,
  }) {
    if (!resolved.glowEnabled) {
      return const <BoxShadow>[];
    }

    final double intensity = resolved.glow.intensity.clamp(0, 1).toDouble();

    if (intensity <= 0) {
      return const <BoxShadow>[];
    }

    final double alpha = intensity * (isDark ? 0.65 : 0.40);

    final BoxDecoration? decoration = CardGlowRenderer.buildDecoration(
      effect: resolved.glow.copyWith(
        intensity: alpha * (isHovered ? 1.25 : 1),
        blurRadius: resolved.glow.blurRadius * (isHovered ? 1.25 : 1),
        spreadRadius: resolved.glow.spreadRadius + (isHovered ? 1 : 0),
      ),
      color: color,
      enabled: true,
      borderRadius: BorderRadius.circular(
        resolved.border.radius ?? widget.borderRadius,
      ),
    );

    return decoration?.boxShadow ?? const <BoxShadow>[];
  }

  // --------------------------------------------------------------------------
  // HOVER
  // --------------------------------------------------------------------------

  void _setHovered(bool value) {
    if (_isHovered == value || !mounted) {
      return;
    }

    setState(() {
      _isHovered = value;
    });
  }

  // --------------------------------------------------------------------------
  // HELPERS
  // --------------------------------------------------------------------------

  bool _hasText(String? value) {
    return value != null && value.trim().isNotEmpty;
  }

  void _handlePlay() {
    if (!widget.enabled) {
      return;
    }

    if (widget.onPlay != null) {
      widget.onPlay!.call();
    } else {
      widget.onTap?.call();
    }
  }

  // --------------------------------------------------------------------------
  // IMAGE
  // --------------------------------------------------------------------------

  Widget _buildImage() {
    if (widget.image != null) {
      return SizedBox.expand(child: widget.image!);
    }

    final String? source = widget.imageUrl?.trim();

    if (source == null || source.isEmpty) {
      return _buildImagePlaceholder();
    }

    final bool isNetworkImage =
        source.startsWith('https://') || source.startsWith('http://');

    if (!isNetworkImage) {
      return Image.asset(
        source,
        fit: widget.imageFit,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          debugPrint(
            'GenericCard : impossible de charger l’asset.\n'
            'Chemin : $source\n'
            'Erreur : $error',
          );

          return _buildImagePlaceholder();
        },
      );
    }

    return Image.network(
      source,
      fit: widget.imageFit,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stackTrace) {
        debugPrint(
          'GenericCard : impossible de charger l’image distante.\n'
          'URL : $source\n'
          'Erreur : $error',
        );

        return _buildImagePlaceholder();
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }

        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            _buildImagePlaceholder(),
            const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white70,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      color: widget.placeholderColor ?? AppColors.surfaceVariant,
      alignment: Alignment.center,
      child: Icon(
        widget.playIcon,
        size: 50,
        color: widget.playIconColor.withValues(alpha: 0.24),
      ),
    );
  }

  // --------------------------------------------------------------------------
  // GRADIENT
  // --------------------------------------------------------------------------

  Widget _buildGradient() {
    return const IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: <Color>[
              Color(0xD9000000),
              Color(0x33000000),
              Color(0x66000000),
            ],
            stops: <double>[0, 0.5, 1],
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------------------------------
  // CATEGORY
  // --------------------------------------------------------------------------

  Widget _buildCategoryBadge(String category) {
    return Positioned(
      top: 12,
      left: 12,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.18),
          ),
        ),
        child: Text(
          category,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
            fontFamily: widget.actionFontFamily,
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------------------------------
  // DURATION
  // --------------------------------------------------------------------------

  Widget _buildDurationBadge(String duration) {
    return Positioned(
      top: 12,
      right: 12,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 100),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          duration,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w600,
            fontFamily: widget.actionFontFamily,
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------------------------------
  // TITLE AND SUBTITLE
  // --------------------------------------------------------------------------

  Widget _buildTitle(ResolvedCardEffects resolved) {
    return Positioned(
      left: 12,
      right: resolved.showFollowAction ? widget.followButtonSize + 24 : 12,
      bottom: 12,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            widget.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              fontFamily: widget.actionFontFamily,
            ),
          ),
          if (_hasText(widget.subtitle)) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              widget.subtitle!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.78),
                fontSize: 11,
                fontWeight: FontWeight.w500,
                fontFamily: widget.actionFontFamily,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // --------------------------------------------------------------------------
  // METADATA
  // --------------------------------------------------------------------------

  /// Affiche les métadonnées complémentaires de la carte.
  Widget _buildMetadata() {
    return Positioned(
      left: 12,
      right: 12,
      bottom: 76,
      child: CardMetadataView(
        metadata: widget.metadata,
        layout: widget.metadataLayout,
        spacing: 8,
        runSpacing: 6,
        iconSize: 15,
        showIcons: true,
        showLabels: true,
        labelStyle: TextStyle(
          color: Colors.white70,
          fontSize: 10,
          fontWeight: FontWeight.w500,
          fontFamily: widget.actionFontFamily,
        ),
        valueStyle: TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          fontFamily: widget.actionFontFamily,
        ),
        highlightedValueStyle: TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w800,
          fontFamily: widget.actionFontFamily,
        ),
      ),
    );
  }

  // --------------------------------------------------------------------------
  // PLAY BUTTON
  // --------------------------------------------------------------------------

  Widget _buildPlayButton() {
    return CardActionRenderer.playButton(
      onTap: widget.enabled ? _handlePlay : null,
      icon: widget.playIcon,
      iconColor: widget.playIconColor,
      backgroundColor: widget.playButtonBackgroundColor,
      borderColor: widget.playButtonBorderColor,
      buttonSize: widget.playButtonSize,
      iconSize: widget.playIconSize,
      borderWidth: widget.playButtonBorderWidth,
    );
  }

  // --------------------------------------------------------------------------
  // FOLLOW BUTTON
  // --------------------------------------------------------------------------

  Widget _buildFollowButton() {
    return CardActionRenderer.followButton(
      isFollowing: _isFollowing,
      tooltip: _isFollowing ? 'Ne plus suivre' : widget.followLabel,
      onTap: widget.enabled
          ? () {
              final bool nextValue = !_isFollowing;

              setState(() {
                _isFollowing = nextValue;
              });

              widget.onFollowChanged?.call(nextValue);
            }
          : null,
      followIcon: widget.followIcon,
      followingIcon: widget.followingIcon,
      backgroundColor: widget.followButtonBackgroundColor,
      iconColor: widget.followIconColor,
      followingIconColor: widget.followingIconColor,
      buttonSize: widget.followButtonSize,
      iconSize: widget.followIconSize,
    );
  }


// --------------------------------------------------------------------------
// FAVORITE BUTTON
// --------------------------------------------------------------------------
// --------------------------------------------------------------------------
// FAVORITE BUTTON
// --------------------------------------------------------------------------

/// Construit le bouton favori.
///
/// Le composant gère immédiatement le retour visuel du bouton, puis transmet
/// le nouvel état au parent.
///
/// La persistance et la synchronisation entre les pages restent de la
/// responsabilité de l'application.
Widget _buildFavoriteButton() {
  return CardActionRenderer.favoriteButton(
    isFavorite: _isFavorite,
    tooltip: _isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
    onTap: widget.enabled ? _handleFavoritePressed : null,
    favoriteIcon: widget.favoriteIcon,
    favoritedIcon: widget.favoritedIcon,
    backgroundColor: widget.favoriteButtonBackgroundColor,
    iconColor: widget.favoriteIconColor,
    favoritedIconColor: widget.favoritedIconColor,
    buttonSize: widget.favoriteButtonSize,
    iconSize: widget.favoriteIconSize,
  );
}

void _handleFavoritePressed() {
  if (!widget.enabled) return;

  final bool nextValue = !_isFavorite;

  setState(() {
    _isFavorite = nextValue;
  });

  widget.onFavoriteChanged?.call(nextValue);
}

  // --------------------------------------------------------------------------
  // DISCOVER BADGE
  // --------------------------------------------------------------------------

  Widget _buildDiscoverBadge() {
    return CardActionRenderer.discoverBadge(
      label: widget.discoverLabel,
      icon: widget.discoverIcon,
      backgroundColor: widget.discoverBackgroundColor,
      foregroundColor: widget.discoverForegroundColor,
      iconColor: widget.discoverIconColor,
      textStyle: widget.discoverTextStyle,
      fontFamily: widget.actionFontFamily,
    );
  }

  // --------------------------------------------------------------------------
  // ANIMATED BADGE
  // --------------------------------------------------------------------------

  Widget _buildAnimatedBadge({
    required String label,
    required Color backgroundColor,
    required bool showIcon,
  }) {
    return CardActionRenderer.animatedBadge(
      label: label,
      backgroundColor: backgroundColor,
      opacityAnimation: _badgeOpacity,
      icon: widget.badgeIcon,
      foregroundColor: widget.badgeForegroundColor,
      iconColor: widget.badgeIconColor,
      textStyle: widget.badgeTextStyle,
      fontFamily: widget.actionFontFamily,
      showIcon: showIcon,
      animate: _badgeAnimationController.isAnimating,
    );
  }

  // --------------------------------------------------------------------------
  // WATCH OVERLAY
  // --------------------------------------------------------------------------

  Widget _buildWatchOverlay(ResolvedCardEffects resolved) {
    return CardActionRenderer.watchOverlay(
      overlay: resolved.overlay,
      isHovered: _isHovered,
      enabled: widget.enabled,
      borderRadius: BorderRadius.circular(
        resolved.border.radius ?? widget.borderRadius,
      ),
      onTap: widget.enabled ? _handlePlay : null,
      label: widget.watchOverlayLabel ?? 'REGARDER',
      icon: widget.watchIcon,
      backgroundColor: widget.watchButtonColor ?? AppColors.primaryRed,
      iconColor: widget.watchIconColor,
      textColor: widget.watchTextColor,
      textStyle: widget.watchOverlayTextStyle,
      fontFamily: widget.actionFontFamily,
    );
  }
}
