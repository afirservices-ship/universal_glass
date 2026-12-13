// ignore_for_file: curly_braces_in_flow_control_structures

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/components/surface/glass_surface_container.dart';
import 'package:universal_glass/components/tooltip/glass_balloon_wrapper.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';

import '../enums/glass_enums.dart';
import '../provider/glass_button_provider.dart';
import '../theme/glass_effects.dart';

/// ============================================================================
/// UNIVERSAL GLASS BUTTON
/// ============================================================================
///
/// Bouton Universal Glass basé sur [GlassSurfaceContainer].
///
/// Responsabilités :
/// - gérer l'état actif via Riverpod ;
/// - gérer l'état de chargement ;
/// - gérer les actions synchrones et asynchrones ;
/// - afficher une icône ou un label ;
/// - afficher un spinner pendant une action asynchrone ;
/// - gérer l'animation de pression ;
/// - gérer le tooltip Universal Glass de manière optionnelle ;
/// - garantir des contraintes de largeur finies même dans un Row non borné.
///
/// ---------------------------------------------------------------------------
/// TOOLTIP
/// ---------------------------------------------------------------------------
///
/// Le tooltip est optionnel.
///
/// Exemple :
///
/// UniversalGlassButton(
///   buttonId: 'save',
///   height: 50,
///   width: 180,
///   effects: effects,
///   shape: GlassShapeType.pill,
///   label: 'Enregistrer',
///   simpleOnTap: _save,
///   tooltipTitle: 'Enregistrer',
///   tooltipBody: 'Enregistre les modifications.',
/// )
///
/// Exemple avec une action asynchrone :
///
/// UniversalGlassButton(
///   buttonId: 'submit',
///   height: 50,
///   effects: effects,
///   shape: GlassShapeType.pill,
///   label: 'Valider',
///   futureOnTap: _submit,
///   tooltipTitle: 'Valider',
///   tooltipBody: 'Valide les informations saisies.',
/// )
///
/// Le positionnement, le hover, le focus, le long press, l'Overlay et
/// l'animation sont entièrement gérés par [GlassBalloonWrapper].
///
/// Le tooltip est automatiquement masqué lorsque le bouton est désactivé
/// ou lorsqu'une action asynchrone est en cours.
///
/// ---------------------------------------------------------------------------
/// ACTION
/// ---------------------------------------------------------------------------
///
/// Priorité des callbacks :
///
/// 1. [futureOnTap]
/// 2. [simpleOnTap]
///
/// Un bouton ne déclenche donc jamais les deux actions pour une même pression.
class UniversalGlassButton extends ConsumerStatefulWidget {
  // ==========================================================================
  // IDENTIFICATION
  // ==========================================================================

  final String buttonId;

  // ==========================================================================
  // DIMENSIONS
  // ==========================================================================

  final double? width;

  final double height;

  final double borderRadius;

  // ==========================================================================
  // APPARENCE GLASS
  // ==========================================================================

  final GlassEffects effects;

  final GlassShapeType shape;

  final GlassStyle style;

  // ==========================================================================
  // ETAT
  // ==========================================================================

  final bool defaultActive;

  final bool enabled;

  // ==========================================================================
  // CONTENU
  // ==========================================================================

  final String? label;

  final IconData? icon;

  final Color iconColor;

  final double? iconSize;

  final SpinnerPosition spinnerPosition;

  // ==========================================================================
  // ACTIONS
  // ==========================================================================

  /// Callback synchrone.
  ///
  /// Utilisé pour une action immédiate qui ne nécessite
  /// pas d'état de chargement.
  final VoidCallback? simpleOnTap;

  /// Callback asynchrone.
  ///
  /// Lorsqu'il est fourni, le bouton passe automatiquement
  /// en état de chargement pendant l'exécution de l'action.
  final Future<void> Function()? futureOnTap;

  // ==========================================================================
  // TOOLTIP
  // ==========================================================================

  /// Titre affiché dans le tooltip.
  ///
  /// Le tooltip n'est affiché que si [tooltipTitle] et [tooltipBody]
  /// contiennent tous les deux un texte non vide.
  final String? tooltipTitle;

  /// Description affichée dans le tooltip.
  final String? tooltipBody;

  /// Icône sémantique du tooltip.
  final GlassTooltipIcon tooltipIconType;

  /// Position préférentielle du tooltip.
  ///
  /// [GlassBalloonWrapper] peut automatiquement basculer vers une autre
  /// position si l'espace disponible est insuffisant.
  final GlassTooltipPosition tooltipPosition;

  /// Permet de désactiver explicitement le tooltip.
  ///
  /// Par défaut true.
  final bool showTooltip;

  // ==========================================================================
  // CONSTRUCTEUR
  // ==========================================================================

  const UniversalGlassButton({
    super.key,
    required this.buttonId,
    this.width,
    required this.height,
    this.borderRadius = 20.0,
    required this.effects,
    required this.shape,
    this.style = GlassStyle.transparentAqua,
    this.defaultActive = false,
    this.enabled = true,
    this.label,
    this.icon,
    this.iconColor = Colors.white,
    this.iconSize,
    this.spinnerPosition = SpinnerPosition.right,
    this.simpleOnTap,
    this.futureOnTap,
    this.tooltipTitle,
    this.tooltipBody,
    this.tooltipIconType = GlassTooltipIcon.info,
    this.tooltipPosition = GlassTooltipPosition.top,
    this.showTooltip = true,
  });

  @override
  ConsumerState<UniversalGlassButton> createState() =>
      _UniversalGlassButtonState();
}

/// ============================================================================
/// UNIVERSAL GLASS BUTTON STATE
/// ============================================================================
class _UniversalGlassButtonState
    extends ConsumerState<UniversalGlassButton> {
  bool _isPressed = false;

  // ==========================================================================
  // TOOLTIP
  // ==========================================================================

  bool _hasTooltip(bool isDisabled) {
    if (!widget.showTooltip || isDisabled) {
      return false;
    }

    final String? title = widget.tooltipTitle;
    final String? body = widget.tooltipBody;

    return title != null &&
        title.trim().isNotEmpty &&
        body != null &&
        body.trim().isNotEmpty;
  }

  Widget _wrapWithTooltip({
    required Widget child,
    required bool isDisabled,
  }) {
    if (!_hasTooltip(isDisabled)) {
      return child;
    }

    return GlassBalloonWrapper(
      title: widget.tooltipTitle!.trim(),
      body: widget.tooltipBody!.trim(),
      iconType: widget.tooltipIconType,
      position: widget.tooltipPosition,
      enabled: widget.showTooltip && !isDisabled,
      child: child,
    );
  }

  // ==========================================================================
  // WIDTH
  // ==========================================================================

  double _resolveFinalWidth(
    BoxConstraints constraints, {
    required bool isCircle,
  }) {
    // ------------------------------------------------------------------------
    // CERCLE
    // ------------------------------------------------------------------------

    if (isCircle) {
      return widget.height;
    }

    // ------------------------------------------------------------------------
    // CONTRAINTE TIGHT
    // ------------------------------------------------------------------------

    final bool isTight =
        constraints.hasBoundedWidth &&
        constraints.minWidth == constraints.maxWidth;

    if (isTight) {
      return constraints.maxWidth;
    }

    // ------------------------------------------------------------------------
    // LARGEUR EXPLICITE
    // ------------------------------------------------------------------------

    final double? requestedWidth = widget.width;

    if (requestedWidth != null && requestedWidth.isFinite) {
      final double requested = math.max(
        1.0,
        requestedWidth,
      );

      if (constraints.hasBoundedWidth) {
        return requested.clamp(
          constraints.minWidth,
          constraints.maxWidth,
        );
      }

      return requested;
    }

    // ------------------------------------------------------------------------
    // PARENT BORNE
    // ------------------------------------------------------------------------

    if (constraints.hasBoundedWidth &&
        constraints.minWidth > 0.0) {
      return constraints.maxWidth;
    }

    // ------------------------------------------------------------------------
    // CONTEXTE NON BORNÉ
    // ------------------------------------------------------------------------

    return 300.0;
  }

  // ==========================================================================
  // INIT
  // ==========================================================================

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      if (!mounted) {
        return;
      }

      ref
          .read(glassButtonProvider.notifier)
          .initButton(
            widget.buttonId,
            widget.defaultActive,
          );
    });
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final GlassLayoutContext glass =
        GlassLayoutScope.of(context);

    final GlassButtonState state = ref.watch(
      glassButtonProvider.select(
        (states) =>
            states[widget.buttonId] ??
            const GlassButtonState(),
      ),
    );

    final bool isLoading = state.isLoading;
    final bool isActive = state.isActive;

    // ------------------------------------------------------------------------
    // ETAT DESACTIVE
    // ------------------------------------------------------------------------

    final bool isDisabled =
        !widget.enabled || isLoading;

    // ------------------------------------------------------------------------
    // FORME
    // ------------------------------------------------------------------------

    final bool isCircle =
        widget.shape == GlassShapeType.circle;

    final bool isRoundShape =
        isCircle ||
        widget.shape == GlassShapeType.stadium ||
        widget.shape == GlassShapeType.pill;

    final BorderRadius radius =
        isRoundShape
            ? BorderRadius.circular(
                widget.height / 2,
              )
            : BorderRadius.circular(
                widget.borderRadius,
              );

    // ------------------------------------------------------------------------
    // APPARENCE
    // ------------------------------------------------------------------------

    final GlassStyle effectiveStyle =
        widget.style;

    final GlassEffects effectiveEffects =
        isActive
            ? widget.effects.copyWith(
                glowOpacity:
                    (widget.effects.glowOpacity + 0.20)
                        .clamp(0.0, 1.0),
              )
            : widget.effects;

    // ------------------------------------------------------------------------
    // DIMENSIONS DU CONTENU
    // ------------------------------------------------------------------------

    final double bubbleSize =
        widget.height * 0.60;

    final double resolvedIconSize =
        (widget.iconSize ??
                bubbleSize * 0.66)
            .clamp(16.0, 28.0);

    final double fontSize =
        (widget.height * 0.32)
            .clamp(11.0, 18.0);

    // ------------------------------------------------------------------------
    // COULEURS
    // ------------------------------------------------------------------------

    final Color finalIconColor =
        isDisabled
            ? widget.iconColor.withValues(
                alpha: 0.40,
              )
            : isActive
                ? glass.focusColor
                : widget.iconColor;

    final Color textColor =
        isDisabled
            ? Colors.white.withValues(
                alpha: 0.40,
              )
            : Colors.white;

    // =========================================================================
    // LAYOUT
    // =========================================================================

    return LayoutBuilder(
      builder: (
        BuildContext context,
        BoxConstraints constraints,
      ) {
        final double effectiveWidth =
            _resolveFinalWidth(
          constraints,
          isCircle: isCircle,
        );

        // ----------------------------------------------------------------------
        // LARGEUR INTERNE DISPONIBLE
        // ----------------------------------------------------------------------

        final double horizontalPadding =
            isCircle ? 0.0 : 12.0;

        final double availableContentWidth =
            math.max(
              1.0,
              effectiveWidth -
                  horizontalPadding * 2,
            );

        // ----------------------------------------------------------------------
        // CONTENU
        // ----------------------------------------------------------------------

        final Widget content =
            SizedBox(
          width: availableContentWidth,
          height: widget.height,
          child: _content(
            isLoading,
            isActive,
            state.customText,
            isCircle,
            resolvedIconSize,
            fontSize,
            finalIconColor,
            textColor,
          ),
        );

        // ----------------------------------------------------------------------
        // BOUTON
        // ----------------------------------------------------------------------

        final Widget button = Semantics(
          button: true,
          enabled: !isDisabled,
          label: widget.label,
          child: AnimatedScale(
            scale: _isPressed ? 0.94 : 1.0,
            duration: const Duration(
              milliseconds: 140,
            ),
            curve: Curves.easeOutCubic,
            child: SizedBox(
              width: effectiveWidth,
              height: widget.height,
              child: GlassSurfaceContainer(
                role: GlassSurfaceRole.card,
                style: effectiveStyle,
                effects: effectiveEffects,
                shape: widget.shape,
                borderRadius: radius,
                padding: EdgeInsets.zero,
                enabled: !isDisabled,
                liftOnHover: true,
                onTap: isDisabled
                    ? null
                    : _handleTap,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                  ),
                  child: content,
                ),
              ),
            ),
          ),
        );

        // ----------------------------------------------------------------------
        // TOOLTIP
        // ----------------------------------------------------------------------

        return _wrapWithTooltip(
          child: button,
          isDisabled: isDisabled,
        );
      },
    );
  }

  // ==========================================================================
  // HANDLE TAP
  // ==========================================================================

  Future<void> _handleTap() async {
    if (_isPressed) {
      return;
    }

    // ------------------------------------------------------------------------
    // 1. Animation de pression
    // ------------------------------------------------------------------------

    setState(() {
      _isPressed = true;
    });

    await Future.delayed(
      const Duration(milliseconds: 100),
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _isPressed = false;
    });

    // ------------------------------------------------------------------------
    // 2. ACTION ASYNCHRONE
    // ------------------------------------------------------------------------

    final Future<void> Function()? futureAction =
        widget.futureOnTap;

    if (futureAction != null) {
      final notifier =
          ref.read(
        glassButtonProvider.notifier,
      );

      notifier.setLoading(
        widget.buttonId,
        true,
      );

      try {
        await futureAction();
      } catch (error, stackTrace) {
        debugPrint(
          '❌ UniversalGlassButton '
          '[${widget.buttonId}] : $error',
        );

        debugPrintStack(
          stackTrace: stackTrace,
        );
      } finally {
        if (mounted) {
          notifier.setLoading(
            widget.buttonId,
            false,
            clearCustomText: true,
          );
        }
      }

      return;
    }

    // ------------------------------------------------------------------------
    // 3. ACTION SYNCHRONE
    // ------------------------------------------------------------------------

    final VoidCallback? simpleAction =
        widget.simpleOnTap;

    if (simpleAction != null) {
      simpleAction();
    }
  }

  // ==========================================================================
  // CONTENT
  // ==========================================================================

  Widget _content(
    bool isLoading,
    bool isActive,
    String? customText,
    bool isCircle,
    double iconSize,
    double fontSize,
    Color iconColor,
    Color textColor,
  ) {
    final bool hasLabel =
        widget.label != null &&
        widget.label!.trim().isNotEmpty;

    // ------------------------------------------------------------------------
    // BOUTON CIRCULAIRE
    // ------------------------------------------------------------------------
    //
    // Un bouton circulaire ne possède pas de zone texte.
    // L'icône est remplacée par le spinner pendant le chargement.
    //

    if (isCircle) {
      if (isLoading) {
        return Center(
          child: _Spinner(
            color: iconColor,
          ),
        );
      }

      if (widget.icon != null) {
        return Center(
          child: AnimatedRotation(
            turns: isActive ? 0.25 : 0.0,
            duration: const Duration(
              milliseconds: 250,
            ),
            curve: Curves.easeInOut,
            child: Icon(
              widget.icon,
              color: iconColor,
              size: iconSize,
            ),
          ),
        );
      }

      return const SizedBox.shrink();
    }

    // ------------------------------------------------------------------------
    // ICÔNE SEULE
    // ------------------------------------------------------------------------
    //
    // Sans label :
    // - normal -> icône ;
    // - loading -> spinner.
    //

    if (!hasLabel) {
      if (isLoading) {
        return Center(
          child: _Spinner(
            color: iconColor,
          ),
        );
      }

      if (widget.icon != null) {
        return Center(
          child: AnimatedRotation(
            turns: isActive ? 0.25 : 0.0,
            duration: const Duration(
              milliseconds: 250,
            ),
            curve: Curves.easeInOut,
            child: Icon(
              widget.icon,
              color: iconColor,
              size: iconSize,
            ),
          ),
        );
      }

      return const SizedBox.shrink();
    }

    // ------------------------------------------------------------------------
    // TEXTE
    // ------------------------------------------------------------------------

    final String text = isLoading
        ? (customText ?? widget.label ?? 'Chargement...')
        : (widget.label ?? '');

    // ------------------------------------------------------------------------
    // TEXTE CENTRÉ
    // ------------------------------------------------------------------------
    //
    // Le texte reste toujours centré par rapport au bouton.
    //
    // L'icône et le spinner sont positionnés indépendamment du texte.
    //

    final Widget centeredText =
        Positioned.fill(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 44.0,
          ),
          child: AnimatedSwitcher(
            duration: const Duration(
              milliseconds: 180,
            ),
            transitionBuilder: (
              Widget child,
              Animation<double> animation,
            ) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(
                      0,
                      0.12,
                    ),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: Text(
              text,
              key: ValueKey<String>(text),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w900,
                fontSize: fontSize,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ),
      ),
    );

    // ------------------------------------------------------------------------
    // ÉLÉMENT GAUCHE
    // ------------------------------------------------------------------------
    //
    // Si le spinner est à gauche pendant le chargement :
    //     [spinner] [texte]
    //
    // Sinon, l'icône reste affichée :
    //     [icône] [texte]
    //

    Widget? leftWidget;

    if (isLoading &&
        widget.spinnerPosition ==
            SpinnerPosition.left) {
      leftWidget = _Spinner(
        color: iconColor,
      );
    } else if (widget.icon != null) {
      leftWidget = AnimatedRotation(
        turns: isActive ? 0.25 : 0.0,
        duration: const Duration(
          milliseconds: 250,
        ),
        curve: Curves.easeInOut,
        child: Icon(
          widget.icon,
          color: iconColor,
          size: iconSize,
        ),
      );
    }

    // ------------------------------------------------------------------------
    // ÉLÉMENT DROIT
    // ------------------------------------------------------------------------
    //
    // L'icône reste à gauche.
    // Le spinner vient à droite pendant le chargement.
    //
    // Résultat :
    //
    //     [icône] [texte] [spinner]
    //

    Widget? rightWidget;

    if (isLoading &&
        widget.spinnerPosition ==
            SpinnerPosition.right) {
      rightWidget = _Spinner(
        color: iconColor,
      );
    }

    // ------------------------------------------------------------------------
    // STACK FINAL
    // ------------------------------------------------------------------------

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        // ----------------------------------------------------------------------
        // TEXTE
        // ----------------------------------------------------------------------

        centeredText,

        // ----------------------------------------------------------------------
        // ICÔNE / SPINNER À GAUCHE
        // ----------------------------------------------------------------------

        if (leftWidget != null)
          Positioned(
            left: 12.0,
            top: 0.0,
            bottom: 0.0,
            child: Center(
              child: leftWidget,
            ),
          ),

        // ----------------------------------------------------------------------
        // SPINNER À DROITE
        // ----------------------------------------------------------------------

        if (rightWidget != null)
          Positioned(
            right: 12.0,
            top: 0.0,
            bottom: 0.0,
            child: Center(
              child: rightWidget,
            ),
          ),
      ],
    );
  }
}

/// ============================================================================
/// SPINNER
/// ============================================================================
class _Spinner extends StatelessWidget {
  final Color color;

  const _Spinner({
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 18,
      height: 18,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        color: color,
      ),
    );
  }
}