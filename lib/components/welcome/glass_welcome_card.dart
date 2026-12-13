
import 'package:flutter/material.dart';

import 'package:universal_glass/components/surface/glass_surface_container.dart';
import 'package:universal_glass/components/welcome/glass_welcome_content.dart';
import 'package:universal_glass/components/welcome/glass_welcome_icon.dart';
import 'package:universal_glass/components/welcome/glass_welcome_models.dart';
import 'package:universal_glass/components/welcome/glass_welcome_ticker.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_extensions.dart';

import 'package:universal_glass/provider/glass_theme_state.dart';
import 'package:universal_glass/utils/glass_luminous_separator.dart';

/// Carte d'accueil Glass générique et réutilisable.
///
/// La carte gère :
/// - apparition progressive ;
/// - animation du contenu ;
/// - animation de l'icône ;
/// - séparateur lumineux ;
/// - bandeau défilant ;
/// - responsive via [GlassLayoutContext] et la largeur réelle disponible ;
/// - rendu de surface via [GlassSurfaceContainer].
///
/// Le contenu métier est entièrement fourni par l'appelant.
///
/// Exemple :
///
/// ```dart
/// GlassWelcomeCard(
///   content: const GlassWelcomeContentData(
///     eyebrow: 'BIENVENUE',
///     title: 'Votre espace de contrôle Glass',
///     description:
///         'Accédez rapidement à vos contrôles, réglages et outils.',
///   ),
///   icon: Icons.dashboard_customize_outlined,
///   tickerItems: const [
///     GlassWelcomeTickerItemData(
///       label: 'UNIVERSAL GLASS',
///     ),
///     GlassWelcomeTickerItemData(
///       label: 'CONTROL CENTER',
///     ),
///     GlassWelcomeTickerItemData(
///       label: 'GLASS SYSTEM',
///     ),
///   ],
/// )
/// ```
///
/// Le ticker mesure automatiquement la largeur réelle de son contenu.
/// Aucune distance de défilement fixe n'est donc nécessaire.
class GlassWelcomeCard extends StatefulWidget {
  const GlassWelcomeCard({
    super.key,
    required this.content,
    required this.icon,
    this.tickerItems = const <GlassWelcomeTickerItemData>[],
    this.showTicker = true,
    this.showSeparator = true,
    this.compact = false,
    this.iconAnimationDuration = const Duration(milliseconds: 3200),
    this.entryAnimationDuration = const Duration(milliseconds: 850),
    this.tickerAnimationDuration = const Duration(seconds: 12),
    this.tickerRepeatCount = 3,
    this.borderRadius,
    this.liftOnHover,
  });

  /// Contenu textuel de la carte.
  final GlassWelcomeContentData content;

  /// Icône affichée dans le cercle animé.
  final IconData icon;

  /// Éléments du bandeau défilant.
  final List<GlassWelcomeTickerItemData> tickerItems;

  /// Affiche ou non le bandeau inférieur.
  ///
  /// Le ticker n'est rendu que si cette valeur est vraie
  /// et que [tickerItems] contient au moins un élément.
  final bool showTicker;

  /// Affiche ou non le séparateur animé.
  final bool showSeparator;

  /// Force le mode compact.
  ///
  /// Si false, le composant utilise automatiquement
  /// [GlassLayoutContext.isMobile] et
  /// [GlassLayoutContext.isSmallMobile].
  final bool compact;

  /// Durée de l'animation de l'icône.
  final Duration iconAnimationDuration;

  /// Durée de l'animation d'apparition.
  final Duration entryAnimationDuration;

  /// Durée d'un cycle complet du ticker.
  ///
  /// La distance parcourue est calculée automatiquement
  /// à partir de la largeur réelle du contenu.
  final Duration tickerAnimationDuration;

  /// Nombre minimal de répétitions du groupe ticker.
  ///
  /// Le ticker augmente automatiquement ce nombre si nécessaire
  /// pour remplir toute la largeur disponible.
  final int tickerRepeatCount;

  /// Rayon personnalisé de la carte.
  ///
  /// Si null, le rayon est déterminé automatiquement
  /// selon le mode responsive.
  final double? borderRadius;

  /// Active ou désactive le lift au survol.
  ///
  /// Si null, la valeur de [GlassThemeState.enableHover]
  /// est utilisée.
  final bool? liftOnHover;

  @override
  State<GlassWelcomeCard> createState() => _GlassWelcomeCardState();
}

class _GlassWelcomeCardState extends State<GlassWelcomeCard>
    with TickerProviderStateMixin {
  late final AnimationController _entryController;
  late final AnimationController _iconController;
  late final AnimationController _tickerController;

  late final Animation<double> _cardFade;
  late final Animation<Offset> _cardSlide;

  late final Animation<double> _contentFade;
  late final Animation<Offset> _contentSlide;

  late final Animation<double> _iconScale;
  late final Animation<double> _iconRotation;
  late final Animation<double> _iconGlow;

  @override
  void initState() {
    super.initState();

    // -----------------------------------------------------------------------
    // ENTRY ANIMATION
    // -----------------------------------------------------------------------

    _entryController = AnimationController(
      vsync: this,
      duration: widget.entryAnimationDuration,
    );

    _cardFade = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(
        0.0,
        0.65,
        curve: Curves.easeOutCubic,
      ),
    );

    _cardSlide = Tween<Offset>(
      begin: const Offset(0.0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(
          0.0,
          0.75,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    _contentFade = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(
        0.20,
        0.90,
        curve: Curves.easeOut,
      ),
    );

    _contentSlide = Tween<Offset>(
      begin: const Offset(-0.035, 0.0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(
          0.15,
          0.90,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    // -----------------------------------------------------------------------
    // ICON ANIMATION
    // -----------------------------------------------------------------------

    _iconController = AnimationController(
      vsync: this,
      duration: widget.iconAnimationDuration,
    )..repeat(reverse: true);

    _iconScale = Tween<double>(
      begin: 0.94,
      end: 1.04,
    ).animate(
      CurvedAnimation(
        parent: _iconController,
        curve: Curves.easeInOut,
      ),
    );

    _iconRotation = Tween<double>(
      begin: -0.018,
      end: 0.018,
    ).animate(
      CurvedAnimation(
        parent: _iconController,
        curve: Curves.easeInOut,
      ),
    );

    _iconGlow = Tween<double>(
      begin: 0.12,
      end: 0.28,
    ).animate(
      CurvedAnimation(
        parent: _iconController,
        curve: Curves.easeInOut,
      ),
    );

    // -----------------------------------------------------------------------
    // TICKER ANIMATION
    // -----------------------------------------------------------------------

    _tickerController = AnimationController(
      vsync: this,
      duration: widget.tickerAnimationDuration,
    )..repeat();

    // -----------------------------------------------------------------------
    // START
    // -----------------------------------------------------------------------

    _entryController.forward();
  }

  @override
  void dispose() {
    _entryController.dispose();
    _iconController.dispose();
    _tickerController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final GlassLayoutContext glass = context.glassLayout;
    final GlassThemeState theme = glass.theme;

    final Color accent = glass.focusColor;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double availableWidth = constraints.maxWidth;

        // -------------------------------------------------------------------
        // RESPONSIVE MODE
        // -------------------------------------------------------------------
        //
        // On ne se base plus uniquement sur isMobile.
        //
        // Une carte peut être placée dans :
        // - une grille ;
        // - une colonne ;
        // - un panneau ;
        // - un dialog ;
        // - un espace desktop très étroit.
        //
        // Dans ces situations, isMobile peut rester false alors que la
        // largeur réelle de la carte est insuffisante pour un Row.
        //
        final bool layoutCompact =
            widget.compact ||
            glass.isSmallMobile ||
            glass.isMobile ||
            availableWidth < 520.0;

        // -------------------------------------------------------------------
        // DIMENSIONS
        // -------------------------------------------------------------------

        final double horizontalPadding = glass.spacing(
          layoutCompact ? 18.0 : 30.0,
        );

        final double verticalPadding = glass.spacing(
          layoutCompact ? 18.0 : 26.0,
        );

        final double cardRadius = widget.borderRadius ??
            glass.radius(
              layoutCompact ? 22.0 : 28.0,
            );

        final double textIconSpacing = glass.spacing(
          layoutCompact ? 18.0 : 28.0,
        );

        final EdgeInsets contentPadding = EdgeInsets.fromLTRB(
          horizontalPadding,
          verticalPadding,
          horizontalPadding,
          glass.spacing(
            layoutCompact ? 14.0 : 18.0,
          ),
        );

        // -------------------------------------------------------------------
        // OPTIONS
        // -------------------------------------------------------------------

        final bool liftOnHover =
            widget.liftOnHover ?? theme.enableHover;

        final bool hasTicker =
            widget.showTicker && widget.tickerItems.isNotEmpty;

        final bool hasBottomContent =
            widget.showSeparator || hasTicker;

        // -------------------------------------------------------------------
        // CARD
        // -------------------------------------------------------------------

        return FadeTransition(
          opacity: _cardFade,
          child: SlideTransition(
            position: _cardSlide,
            child: GlassSurfaceContainer(
              style: theme.glassStyle,
              effects: glass.effects,
              borderRadius: BorderRadius.circular(cardRadius),
              padding: contentPadding,
              liftOnHover: liftOnHover,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ===========================================================
                  // HEADER
                  // ===========================================================
                  //
                  // Le choix Row / Column dépend maintenant de la largeur
                  // réellement disponible.
                  //
                  if (layoutCompact)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FadeTransition(
                          opacity: _contentFade,
                          child: SlideTransition(
                            position: _contentSlide,
                            child: GlassWelcomeContent(
                              data: widget.content,
                              glass: glass,
                              accent: accent,
                              compact: true,
                            ),
                          ),
                        ),

                        SizedBox(
                          height: textIconSpacing,
                        ),

                        Center(
                          child: GlassWelcomeIcon(
                            glass: glass,
                            icon: widget.icon,
                            accent: accent,
                            scale: _iconScale,
                            rotation: _iconRotation,
                            glow: _iconGlow,
                            compact: true,
                          ),
                        ),
                      ],
                    )
                  else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: FadeTransition(
                            opacity: _contentFade,
                            child: SlideTransition(
                              position: _contentSlide,
                              child: GlassWelcomeContent(
                                data: widget.content,
                                glass: glass,
                                accent: accent,
                                compact: false,
                              ),
                            ),
                          ),
                        ),

                        SizedBox(
                          width: textIconSpacing,
                        ),

                        GlassWelcomeIcon(
                          glass: glass,
                          icon: widget.icon,
                          accent: accent,
                          scale: _iconScale,
                          rotation: _iconRotation,
                          glow: _iconGlow,
                          compact: false,
                        ),
                      ],
                    ),

                  // ===========================================================
                  // SPACE BEFORE BOTTOM CONTENT
                  // ===========================================================

                  if (hasBottomContent)
                    SizedBox(
                      height: glass.spacing(
                        layoutCompact ? 16.0 : 22.0,
                      ),
                    ),

                  // ===========================================================
                  // SEPARATOR
                  // ===========================================================

                  if (widget.showSeparator)
                    GlassLuminousSeparator(
                      color: accent,
                      opacity: 0.72,
                      height: 1.0,
                      glowOpacity: 0.28,
                      glowBlur: 8.0,
                      glowSpread: 0.0,
                      enableGlow: true,
                      enableGradient: true,
                    ),

                  // ===========================================================
                  // SPACE BETWEEN SEPARATOR AND TICKER
                  // ===========================================================

                  if (widget.showSeparator && hasTicker)
                    SizedBox(
                      height: glass.spacing(10.0),
                    ),

                  // ===========================================================
                  // TICKER
                  // ===========================================================

                  if (hasTicker)
                    GlassWelcomeTicker(
                      items: widget.tickerItems,
                      controller: _tickerController,
                      accent: accent,
                      glass: glass,
                      compact: layoutCompact,
                      repeatCount: widget.tickerRepeatCount,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

