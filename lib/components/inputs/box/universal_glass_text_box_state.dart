import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/components/inputs/universal_glass_text_box.dart';
import 'package:universal_glass/components/surface/glass_surface_container.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/utils/glass_input_style.dart';
import 'package:universal_glass/utils/glass_input_decoration.dart';
import 'package:universal_glass/utils/glass_input_state_style.dart';
import 'package:universal_glass/utils/glass_input_utils.dart';
import 'package:universal_glass/utils/glass_layout_calibrator.dart';

/// ============================================================================
/// UNIVERSAL GLASS TEXT BOX STATE
/// ============================================================================
///
/// État et rendu interne de [UniversalGlassTextBox].
///
/// Le composant reprend le comportement visuel des champs Glass :
///
/// - hover ;
/// - focus ;
/// - erreur ;
/// - état disabled ;
/// - glow externe de la bubble ;
/// - couleur dynamique des icônes ;
/// - dimensionnement responsive bubble → icône ;
/// - curseur hand lorsque le composant est interactif.
///
/// Contrairement à [UniversalGlassTextFieldOutlined], ce composant est
/// uniquement visuel et non éditable.
class UniversalGlassTextBoxState extends ConsumerState<UniversalGlassTextBox> {
  // ==========================================================================
  // HOVER
  // ==========================================================================

  bool _isHovered = false;

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final GlassLayoutContext glass = GlassLayoutScope.of(context);

    // =========================================================================
    // STYLE INPUT
    // =========================================================================

    final GlassInputStyle inputStyle = widget.style;

    // =========================================================================
    // CONTENU
    // =========================================================================

    final bool hasText = widget.text != null && widget.text!.trim().isNotEmpty;

    final String displayedText = hasText
        ? widget.text!
        : (widget.hintText ?? '');

    // =========================================================================
    // DÉCORATION
    // =========================================================================

    final GlassInputDecoration effectiveDecoration =
        widget.decoration ??
        glass.inputDecoration(
          hasError: widget.hasError,
          isFocused: widget.isFocused,
        );

    // =========================================================================
    // ÉTAT VISUEL
    // =========================================================================

    final GlassInputStateStyle inputState = GlassInputStateStyle.resolve(
      decoration: effectiveDecoration,
      hasError: widget.hasError,
      isFocused: widget.isFocused,
      isHovered: _isHovered,
      enabled: widget.enabled,
    );

    // =========================================================================
    // STYLE GLASS
    // =========================================================================
    //
    // GlassInputStyle décrit le champ.
    // GlassStyle décrit la surface Glass.
    //
    // Ils restent volontairement séparés.
    //

    final GlassStyle effectiveGlassStyle = glass.effectiveGlassStyle;

    // =========================================================================
    // CALIBRATION RESPONSIVE
    // =========================================================================

    final double baseFontSize = inputStyle.fontSize <= 0.0
        ? 1.0
        : inputStyle.fontSize;

    final double textScaleFactor =
        MediaQuery.textScalerOf(context).scale(baseFontSize) / baseFontSize;

    final double effectiveTextScale = textScaleFactor
        .clamp(0.5, 3.0)
        .toDouble();

    // ==========================================================================
    // CALIBRATION
    // ==========================================================================

    final GlassLayoutCalibrator geo = GlassLayoutCalibrator(
      fieldHeight: inputStyle.fieldHeight,
      fontSize: inputStyle.fontSize,
      hasPrefixIcon: widget.prefixIcon != null,
      textScaleFactor: effectiveTextScale,
      textOffsetY: inputStyle.textOffsetY,
      hintOffsetY: inputStyle.hintOffsetY,
      textOffsetX: inputStyle.textOffsetX,
    );

    // =========================================================================
    // TAILLE ICÔNE
    // =========================================================================

    final double iconRatio = widget.iconSize != null && widget.iconSize! > 0.0
        ? widget.iconSize! / geo.iconSize
        : 0.66;

    // =========================================================================
    // COULEURS
    // =========================================================================

    final Color textColor = hasText
        ? inputState.textColor
        : inputState.hintColor;

    final double contentOpacity = widget.enabled ? 1.0 : 0.40;

    // =========================================================================
    // HAUTEUR EFFECTIVE
    // =========================================================================

    final double effectiveHeight = widget.height ?? widget.style.fieldHeight;

    // =========================================================================
    // INTERACTION
    // =========================================================================
    //
    // Le curseur est indépendant de l'existence d'un callback onTap.
    //
    // Cela permet à un wrapper comme AfirTextBox d'indiquer qu'un TextBox
    // actif doit visuellement être considéré comme interactif, sans créer
    // artificiellement un callback.
    //
    // Le MouseRegion principal est placé directement autour du contenu
    // réellement visible afin d'éviter qu'un MouseRegion descendant de
    // GlassSurfaceContainer ne puisse remplacer son curseur.
    //

    final bool isFieldClickable =
        widget.enabled && (widget.onTap != null || widget.showClickCursor);

    // =========================================================================
    // CONTENU INTERNE
    // =========================================================================

    final Widget content = MouseRegion(
      cursor: isFieldClickable
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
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
          // ICÔNE PRÉFIXE
          // ===================================================================
          if (widget.prefixIcon != null) ...[
            context.buildInputIcon(
              icon: widget.prefixIcon!,
              isActive: inputState.isActive,
              enabled: widget.enabled,
              onTap: null,
              glowColor: inputState.borderColor,
              fieldHeight: inputStyle.fieldHeight,
              bubbleRatio: geo.isVeryCompact ? 0.70 : 0.65,
              iconRatio: iconRatio,
              hasError: inputState.hasError,
              hasSuccess: inputState.showSuccess,
            ),
            SizedBox(
              width: (widget.prefixSpacing - 4.0).clamp(0.0, double.infinity),
            ),
          ],

          // ===================================================================
          Expanded(
            child: geo.alignAndTranslateDisplayBox(
              hasText: hasText,
              child: Text(
                displayedText,
                maxLines: widget.maxLines,
                overflow: widget.maxLines == 1
                    ? TextOverflow.ellipsis
                    : TextOverflow.fade,
                style: TextStyle(
                  color: textColor.withValues(alpha: contentOpacity),
                  fontSize: baseFontSize,
                  fontWeight: hasText
                      ? effectiveDecoration.fontWeight
                      : FontWeight.w400,
                  letterSpacing: effectiveDecoration.letterSpacing,
                  leadingDistribution: TextLeadingDistribution.even,
                  height:
                      1.0, // Indispensable pour supprimer l'espace invisible de la police
                ),
              ),
            ),
          ),

          /*
           Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                left: geo.textOffsetX,
                top: hasText ? geo.textOffsetY : geo.hintOffsetY,
              ),
              child: Text(
                displayedText,
                maxLines: widget.maxLines,
                overflow: widget.maxLines == 1 ? TextOverflow.ellipsis : TextOverflow.fade,
                style: TextStyle(
                  color: textColor.withValues(alpha: contentOpacity),
                  fontSize: baseFontSize,
                  fontWeight: hasText ? effectiveDecoration.fontWeight : FontWeight.w400,
                  letterSpacing: effectiveDecoration.letterSpacing,
                  leadingDistribution: TextLeadingDistribution.even,
                ),
              ),
            ),
          ),*/
          // ===================================================================
          // ICÔNE SUFFIXE
          // ===================================================================
          if (widget.suffixIcon != null) ...[
            SizedBox(
              width: (widget.suffixSpacing - 4.0).clamp(0.0, double.infinity),
            ),
            MouseRegion(
              cursor:
                  widget.enabled &&
                      (widget.onSuffixTap != null ||
                          widget.onTap != null ||
                          widget.showClickCursor)
                  ? SystemMouseCursors.click
                  : SystemMouseCursors.basic,
              child: context.buildInputIcon(
                icon: widget.suffixIcon!,
                isActive: inputState.isActive,
                enabled: widget.enabled,
                onTap: widget.enabled
                    ? (widget.onSuffixTap ?? widget.onTap)
                    : null,
                glowColor: inputState.borderColor,
                fieldHeight: inputStyle.fieldHeight,
                bubbleRatio: geo.isVeryCompact ? 0.65 : 0.60,
                iconRatio: iconRatio,
                showGlow: inputState.shouldShowGlow,
                hasError: inputState.hasError,
                hasSuccess: inputState.showSuccess,
                onlyIcon: true,
              ),
            ),
          ],
        ],
      ),
    );

    // =========================================================================
    // CONTAINER GLASS
    // =========================================================================

    final Widget glassContainer = GlassSurfaceContainer(
      style: effectiveGlassStyle,
      effects: glass.effects,
      decoration: effectiveDecoration,
      shape: widget.shape,
      isFocused: widget.isFocused,
      hasError: widget.hasError,
      errorText: widget.errorText,
      enabled: widget.enabled,
      onTap: widget.enabled ? widget.onTap : null,
      width: widget.width,
      height: effectiveHeight,
      borderRadius: BorderRadius.circular(inputStyle.borderRadius),
      padding: EdgeInsets.symmetric(
        horizontal: 12.0,
        vertical: widget.fieldHeight <= 48.0 ? 2.0 : 6.0,
      ),
      liftOnHover: true,
      child: content,
    );

    // =========================================================================
    // RENDU FINAL
    // =========================================================================

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        glassContainer,

        // =====================================================================
        // MESSAGE D'ERREUR
        // =====================================================================
        if (widget.hasError &&
            widget.errorText != null &&
            widget.errorText!.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6.0, left: 12.0),
            child: Text(
              widget.errorText!,
              style: TextStyle(
                color: inputState.borderColor,
                fontSize: glass.isSmallMobile ? 11.0 : 12.0,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }
}
