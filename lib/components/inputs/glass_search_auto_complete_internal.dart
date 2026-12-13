import 'package:flutter/material.dart';

import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/utils/glass_input_style.dart';
import 'package:universal_glass/theme/glass_effects.dart';
import 'package:universal_glass/utils/glass_field_notch_wrapper.dart';
import 'package:universal_glass/utils/glass_input_decoration.dart';
import 'package:universal_glass/utils/glass_input_state_style.dart';
import 'package:universal_glass/utils/glass_input_utils.dart';
import 'package:universal_glass/utils/glass_layout_calibrator.dart';
import 'package:universal_glass/utils/glass_text_formatter.dart';

import 'glass_suggestions_overlay.dart';

/// ============================================================================
/// GLASS SEARCH AUTO COMPLETE - INTERNAL
/// ============================================================================
///
/// Champ de recherche avec suggestions.
///
/// Architecture visuelle alignée sur :
/// - UniversalGlassTextFieldOutlined
/// - GlassFieldNotchWrapper
/// - GlassLayoutCalibrator
/// - GlassInputStyle
/// - GlassInputStateStyle
/// - GlassInputDecoration
/// - GlassInputUtils
///
/// Responsabilités spécifiques :
/// - filtrage des suggestions ;
/// - affichage de l'overlay ;
/// - sélection d'un élément ;
/// - synchronisation avec le TextEditingController ;
/// - bouton Clear du champ.
///
/// [GlassInputStyle] constitue la source de vérité pour l'apparence
/// et le comportement visuel du champ.
///
/// [GlassFieldNotchWrapper] est responsable de l'enveloppe visuelle
/// commune des champs Glass :
/// - surface ;
/// - bordure ;
/// - notch ;
/// - label flottant ;
/// - rayon ;
/// - effets.
///
/// Le contexte Glass reste responsable de la palette, du contexte global
/// et des utilitaires de rendu.
/// ============================================================================

class GlassSearchAutoCompleteInternal<T> extends StatefulWidget {
  // ==========================================================================
  // DIMENSIONS
  // ==========================================================================

  /// Hauteur historique du champ.
  ///
  /// Utilisée uniquement lorsque [style] n'est pas fourni.
  final double fieldHeight;

  /// Largeur demandée du champ.
  ///
  /// - [double.infinity] : utilise toute la largeur disponible ;
  /// - valeur finie : utilise cette largeur, limitée aux contraintes ;
  /// - la largeur réellement rendue devient la référence de l'overlay.
  final double width;

  // ==========================================================================
  // STYLE
  // ==========================================================================

  /// Style visuel et comportemental du champ.
  ///
  /// Lorsqu'il est fourni, il devient la source de vérité pour :
  /// - hauteur ;
  /// - typographie ;
  /// - espacements ;
  /// - rayon ;
  /// - forme ;
  /// - blur ;
  /// - bordure ;
  /// - ombre ;
  /// - état enabled.
  final GlassInputStyle? style;

  // ==========================================================================
  // TEXTES
  // ==========================================================================

  final String label;
  final String hintText;
  final IconData? prefixIcon;

  // ==========================================================================
  // AUTOCOMPLÉTION
  // ==========================================================================

  final List<T> suggestions;
  final String Function(T item) stringExtractor;

  final void Function(T selectedItem)? onSelected;

  final Widget Function(BuildContext context, T item, bool isHovered)?
  itemBuilder;

  // ==========================================================================
  // CONTROLLER
  // ==========================================================================

  final TextEditingController? controller;

  // ==========================================================================
  // OVERLAY
  // ==========================================================================

  final Color? overlayIconColor;
  final Color? overlayHighlightColor;

  // ==========================================================================
  // CONSTRUCTOR
  // ==========================================================================

  const GlassSearchAutoCompleteInternal({
    super.key,
    required this.fieldHeight,
    required this.width,
    this.style,
    required this.label,
    required this.hintText,
    this.prefixIcon,
    required this.suggestions,
    required this.stringExtractor,
    required this.onSelected,
    required this.itemBuilder,
    required this.controller,
    this.overlayIconColor,
    this.overlayHighlightColor,
  });

  @override
  State<GlassSearchAutoCompleteInternal<T>> createState() =>
      _GlassSearchAutoCompleteInternalState<T>();
}

class _GlassSearchAutoCompleteInternalState<T>
    extends State<GlassSearchAutoCompleteInternal<T>> {
  // ==========================================================================
  // CONTROLLER / FOCUS
  // ==========================================================================

  TextEditingController? _localController;

  TextEditingController? _listenedController;

  final FocusNode _focusNode = FocusNode();

  final LayerLink _layerLink = LayerLink();

  final OverlayPortalController _overlayController = OverlayPortalController();

  // ==========================================================================
  // STATE
  // ==========================================================================

  List<T> _filteredResults = <T>[];

  bool _hasFocus = false;

  bool _isHovered = false;

  // ==========================================================================
  // CONTROLLER EFFECTIF
  // ==========================================================================

  TextEditingController get _effectiveController {
    return widget.controller ?? (_localController ??= TextEditingController());
  }

  // ==========================================================================
  // STYLE EFFECTIF
  // ==========================================================================

  GlassInputStyle get _effectiveStyle {
    return widget.style ?? GlassInputStyle(fieldHeight: widget.fieldHeight);
  }

  // ==========================================================================
  // INIT
  // ==========================================================================

  @override
  void initState() {
    super.initState();

    _focusNode.addListener(_onFocusChanged);

    _attachController(_effectiveController);

    _filterResults();
  }

  // ==========================================================================
  // UPDATE WIDGET
  // ==========================================================================

  @override
  void didUpdateWidget(covariant GlassSearchAutoCompleteInternal<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    // ==========================================================================
    // CONTROLLER
    // ==========================================================================

    if (oldWidget.controller != widget.controller) {
      final TextEditingController newController = _effectiveController;

      _detachController();
      _attachController(newController);

      _filterResults();
      return;
    }

    // ==========================================================================
    // SUGGESTIONS
    // ==========================================================================
    //
    // Ne pas appeler _filterResults() ici.
    //
    // Le parent peut reconstruire la liste des suggestions ou la fonction
    // stringExtractor pendant la saisie. Une comparaison d'identité peut alors
    // déclencher un filtrage supplémentaire et perturber le champ.
    //
    // Le filtrage est déjà déclenché par le listener du TextEditingController.
    // ==========================================================================
  }

  // ==========================================================================
  // CONTROLLER LISTENER
  // ==========================================================================

  void _attachController(TextEditingController controller) {
    if (identical(_listenedController, controller)) {
      return;
    }

    _detachController();

    _listenedController = controller;
    _listenedController!.addListener(_onTextChanged);
  }

  void _detachController() {
    _listenedController?.removeListener(_onTextChanged);
    _listenedController = null;
  }

  // ==========================================================================
  // FOCUS
  // ==========================================================================

  void _onFocusChanged() {
    if (!mounted) {
      return;
    }

    final bool hasFocus = _focusNode.hasFocus;
    final bool hasQuery = _effectiveController.text.trim().isNotEmpty;

    setState(() {
      _hasFocus = hasFocus;
    });

    // L'overlay est affiché pour toute recherche non vide.
    // GlassSuggestionsOverlay gère ensuite le cas "Aucun résultat".
    if (hasFocus && hasQuery) {
      _showOverlay();
    } else {
      _hideOverlay();
    }
  }

  // ==========================================================================
  // TEXT CHANGED
  // ==========================================================================

  void _onTextChanged() {
    if (!mounted) {
      return;
    }

    _filterResults();
  }

  void _filterResults() {
    final String query = _effectiveController.text;
    final bool hasQuery = query.trim().isNotEmpty;

    final List<T> results = GlassSearchEngine.filterCustomObjects<T>(
      query: query,
      candidates: widget.suggestions,
      searchFieldExtractor: widget.stringExtractor,
      maxResults: 6,
    );

    if (!mounted) {
      _filteredResults = results;
      return;
    }

    setState(() {
      _filteredResults = results;
    });

    // L'overlay reste visible dès qu'une recherche est active,
    // même si aucun résultat n'a été trouvé.
    if (_hasFocus && hasQuery) {
      _showOverlay();
    } else {
      _hideOverlay();
    }
  }

  // ==========================================================================
  // OVERLAY
  // ==========================================================================

  void _showOverlay() {
    if (!_overlayController.isShowing) {
      _overlayController.show();
    }
  }

  void _hideOverlay() {
    if (_overlayController.isShowing) {
      _overlayController.hide();
    }
  }

  // ==========================================================================
  // SELECTION
  // ==========================================================================

  /// Sélectionne un élément de la liste.
  ///
  /// Le champ est immédiatement synchronisé avec la valeur sélectionnée.
  /// Le callback public [widget.onSelected] est ensuite appelé afin que
  /// le parent puisse réagir à la sélection.
  void _handleSelection(T item) {
    final String value = widget.stringExtractor(item);

    final TextEditingController controller = _effectiveController;

    controller.value = controller.value.copyWith(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
      composing: TextRange.empty,
    );

    _hideOverlay();

    _focusNode.unfocus();

    widget.onSelected?.call(item);
  }

  // ==========================================================================
  // WIDTH
  // ==========================================================================

  /// Résout la largeur réellement utilisée par le champ.
  ///
  /// Cette valeur devient la largeur de référence du
  /// [CompositedTransformTarget].
  ///
  /// L'overlay peut ainsi récupérer exactement la même largeur via
  /// [LayerLink.leaderSize].
  double _resolveWidth(BoxConstraints constraints, BuildContext context) {
    final double availableWidth = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : MediaQuery.sizeOf(context).width;

    if (availableWidth <= 0.0) {
      return 1.0;
    }

    // ------------------------------------------------------------------------
    // Largeur infinie / non définie.
    // ------------------------------------------------------------------------

    if (!widget.width.isFinite || widget.width <= 0.0) {
      return availableWidth;
    }

    // ------------------------------------------------------------------------
    // Largeur explicite.
    // ------------------------------------------------------------------------

    return widget.width.clamp(1.0, availableWidth);
  }

  // ==========================================================================
  // DISPOSE
  // ==========================================================================

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);

    _detachController();

    _focusNode.dispose();

    _localController?.dispose();

    super.dispose();
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final GlassLayoutContext glass = GlassLayoutScope.of(context);

    final GlassInputStyle style = _effectiveStyle;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double resolvedWidth = _resolveWidth(constraints, context);

        return _buildField(
          context: context,
          glass: glass,
          style: style,
          resolvedWidth: resolvedWidth,
        );
      },
    );
  }

  // ==========================================================================
  // FIELD
  // ==========================================================================

  Widget _buildField({
    required BuildContext context,
    required GlassLayoutContext glass,
    required GlassInputStyle style,
    required double resolvedWidth,
  }) {
    final GlassInputStyle s = style;

    // =========================================================================
    // FIELD STATE
    // =========================================================================

    final bool hasText = _effectiveController.text.isNotEmpty;

    final bool isFloating = _hasFocus || hasText;

    final GlassInputDecoration decoration = glass.inputDecoration(
      hasError: false,
      isFocused: _hasFocus,
    );

    // =========================================================================
    // INPUT STATE STYLE
    // =========================================================================

    final GlassInputStateStyle inputStyle = GlassInputStateStyle.resolve(
      decoration: decoration,
      hasError: false,
      hasSuccess: false,
      isFocused: _hasFocus,
      isHovered: _isHovered,
      enabled: s.enabled,
    );

    // =========================================================================
    // TEXT SCALE
    // =========================================================================

    final double baseFontSize = s.fontSize <= 0.0 ? 1.0 : s.fontSize;

    final double textScaleFactor =
        MediaQuery.textScalerOf(context).scale(baseFontSize) / baseFontSize;

    final double effectiveTextScale = textScaleFactor.clamp(0.5, 3.0);

    // =========================================================================
    // LAYOUT CALIBRATOR
    // =========================================================================

    /*
    final GlassLayoutCalibrator calibrator = GlassLayoutCalibrator(
      fieldHeight: s.fieldHeight,
      fontSize: s.fontSize,
      hasPrefixIcon: widget.prefixIcon != null,
      textScaleFactor: effectiveTextScale,
    );*/

    final GlassLayoutCalibrator calibrator = GlassLayoutCalibrator(
      fieldHeight: style.fieldHeight,
      fontSize: style.fontSize,
      hasPrefixIcon: widget.prefixIcon != null,
      textScaleFactor: effectiveTextScale,
      textOffsetY: style.textOffsetY,
      hintOffsetY: style.hintOffsetY,
      textOffsetX: style.textOffsetX,
    );

    // =========================================================================
    // BORDER RADIUS
    // =========================================================================
    //
    // Source de vérité unique du rayon.
    //
    // Le même BorderRadius est transmis :
    // - au GlassFieldNotchWrapper ;
    // - au GlassSuggestionsOverlay.
    //
    // Ainsi l'overlay suit automatiquement le rayon configuré dans
    // GlassInputStyle.
    // =========================================================================

    final BorderRadius borderRadius = BorderRadius.circular(s.borderRadius);

    // =========================================================================
    // EFFECTS
    // =========================================================================

    final GlassEffects baseEffects = GlassEffects.fromTheme(glass.palette);

    final GlassEffects effectiveEffects = baseEffects.copyWith(
      bgBlur: s.enableBlur ? s.blur : 0,
      blur: s.enableBlur ? s.blur : 0,
      bgNoise: 0,
      noise: 0,
      surfaceOpacity: inputStyle.backgroundOpacity,
      enableBorder: s.enableBorder,
      borderRadius: s.borderRadius,
      borderOpacity: s.borderOpacity,
      borderWidth: s.borderWidth,
      enableShadow: s.enableShadow && inputStyle.isActive,
      shadowOpacity: s.shadowOpacity,
      shadowBlur: s.shadowBlur,
      shadowOffsetY: s.shadowOffsetY,
    );

    // =========================================================================
    // FIELD CONTENT
    // =========================================================================

    final Widget fieldContent = MouseRegion(
      onEnter: (_) {
        if (!mounted || _isHovered) {
          return;
        }

        setState(() {
          _isHovered = true;
        });
      },
      onExit: (_) {
        if (!mounted || !_isHovered) {
          return;
        }

        setState(() {
          _isHovered = false;
        });
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ===================================================================
          // SEARCH ICON
          // ===================================================================
          context.buildInputIcon(
            icon: Icons.search_rounded,
            isActive: inputStyle.isActive,
            enabled: s.enabled,
            onTap: s.enabled ? () => _focusNode.requestFocus() : null,
            glowColor: inputStyle.borderColor,
            fieldHeight: s.fieldHeight,
            bubbleRatio: calibrator.isVeryCompact ? 0.70 : 0.65,
            showGlow: inputStyle.shouldShowGlow,
            hasError: inputStyle.hasError,
            hasSuccess: inputStyle.showSuccess,
          ),

          SizedBox(width: calibrator.isVeryCompact ? 6.0 : 8.0),

          // ===================================================================
          // TEXT FIELD
          // ===================================================================
          Expanded(
            child: TextField(
              controller: _effectiveController,
              focusNode: _focusNode,
              enabled: s.enabled,
              textAlignVertical: TextAlignVertical.center,
              style: TextStyle(
                color: inputStyle.textColor,
                fontSize: s.fontSize,
                fontWeight: decoration.fontWeight,
                leadingDistribution: TextLeadingDistribution.even,
                letterSpacing: decoration.letterSpacing,
              ),
              cursorColor: inputStyle.borderColor,
              decoration: InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                isDense: true,
                // 1. INDISPENSABLE pour supprimer les hauteurs minimales imposées par Flutter
                isCollapsed: true,
                // 2. Le calibrateur gère maintenant l'espace à 100% de manière fluide
                contentPadding: calibrator.contentPadding,
                hintText: widget.hintText,
                hintStyle: TextStyle(
                  color: inputStyle.hintColor,
                  fontSize: calibrator.hintFontSize,
                  fontWeight: FontWeight.w400,
                  letterSpacing: decoration.letterSpacing,
                  leadingDistribution: TextLeadingDistribution.even,
                ),
                counterText: '',
              ),
            ),
          ),

          // ===================================================================
          // CLEAR BUTTON
          // ===================================================================
          if (hasText) ...[
            const SizedBox(width: 4.0),

            context.buildInputIcon(
              icon: Icons.close_rounded,
              isActive: false,
              enabled: s.enabled,
              onTap: s.enabled
                  ? () {
                      _effectiveController.clear();
                      _focusNode.requestFocus();
                    }
                  : null,
              glowColor: inputStyle.borderColor,
              fieldHeight: s.fieldHeight,
              iconRatio: 0.55,
              bubbleRatio: calibrator.isVeryCompact ? 0.70 : 0.65,
              showGlow: inputStyle.shouldShowGlow,
              hasError: inputStyle.hasError,
              hasSuccess: inputStyle.showSuccess,
              onlyIcon: true,
            ),
          ],
        ],
      ),
    );

    // =========================================================================
    // FIELD + NOTCH
    // =========================================================================
    //
    // GlassFieldNotchWrapper centralise toute l'enveloppe visuelle commune :
    // - surface ;
    // - notch ;
    // - label flottant ;
    // - bordure ;
    // - rayon ;
    // - effets ;
    // - largeur.
    //
    // Le Search conserve uniquement son contenu fonctionnel et son overlay.
    // =========================================================================

    return CompositedTransformTarget(
      link: _layerLink,
      child: OverlayPortal(
        controller: _overlayController,

        // =====================================================================
        // SUGGESTIONS OVERLAY
        // =====================================================================
        overlayChildBuilder: (BuildContext overlayContext) {
          return GlassSuggestionsOverlay<T>(
            layerLink: _layerLink,

            // null signifie que l'overlay utilise la largeur réelle
            // du leader via LayerLink.leaderSize.
            width: null,

            // ------------------------------------------------------------------
            // RAYON DYNAMIQUE
            // ------------------------------------------------------------------
            //
            // Même BorderRadius que le champ de saisie.
            //
            borderRadius: borderRadius,

            filteredResults: _filteredResults,
            stringExtractor: widget.stringExtractor,
            onSelected: _handleSelection,
            itemBuilder: widget.itemBuilder,
            glass: glass,
            currentQuery: _effectiveController.text,
            iconColor: widget.overlayIconColor,
            highlightColor: widget.overlayHighlightColor,
          );
        },

        // =====================================================================
        // FIELD
        // =====================================================================
        child: GlassFieldNotchWrapper(
          label: widget.label,
          isFloating: isFloating,
          inputStyle: inputStyle,
          enabled: s.enabled,
          fieldHeight: s.fieldHeight,
          fontSize: s.fontSize,
          borderRadius: borderRadius,
          decoration: decoration,
          geo: calibrator,
          style: glass.effectiveGlassStyle,
          effects: effectiveEffects,
          shape: s.shape,
          width: resolvedWidth,
          child: fieldContent,
        ),
      ),
    );
  }
}
