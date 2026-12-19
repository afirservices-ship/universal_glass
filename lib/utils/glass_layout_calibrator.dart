import 'package:flutter/material.dart';
import 'package:universal_glass/utils/glass_input_style.dart';

/// ============================================================================
/// GLASS LAYOUT CALIBRATOR
/// ============================================================================
///
/// Calcule les positions, tailles et offsets optiques d'un champ glass
/// à partir de [fieldHeight] et [fontSize].
///
/// Tous les décalages fins sont désormais exposés via [GlassInputStyle]
/// et injectés ici, au lieu d'être en dur à 0.0.
class GlassLayoutCalibrator {
  // --------------------------------------------------------------------------
  // INPUTS
  // --------------------------------------------------------------------------
  /// Hauteur du champ, pilotée par AppearanceInputSettings → GlassInputStyle.
  final double fieldHeight;

  /// Taille de police du texte saisi.
  final double fontSize;

  /// Présence d'une icône préfixe à gauche (change notch et padding).
  final bool hasPrefixIcon;

  /// Facteur d'échelle texte système.
  final double textScaleFactor;

  // --------------------------------------------------------------------------
  // OFFSETS EXPOSÉS
  // --------------------------------------------------------------------------
  /// Décalage vertical fin du texte (corrige centrage optique).
  final double textOffsetY;

  /// Décalage vertical fin du hint / placeholder.
  final double hintOffsetY;

  /// Décalage horizontal fin du texte + hint.
  final double textOffsetX;

  const GlassLayoutCalibrator({
    required this.fieldHeight,
    required this.fontSize,
    this.hasPrefixIcon = false,
    this.textScaleFactor = 1.0,
    this.textOffsetY = 0.0,
    this.hintOffsetY = 0.0,
    this.textOffsetX = 0.0,
  });

  /// Crée un calibrateur directement à partir d'un objet [GlassInputStyle]
  /// exposé publiquement par votre package.
  factory GlassLayoutCalibrator.fromStyle({
    required GlassInputStyle style,
    bool hasPrefixIcon = false,
    double textScaleFactor = 1.0,
  }) {
    return GlassLayoutCalibrator(
      fieldHeight: style.fieldHeight,
      fontSize: style.fontSize,
      hasPrefixIcon: hasPrefixIcon,
      textScaleFactor: textScaleFactor,
      textOffsetY: style.textOffsetY,
      hintOffsetY: style.hintOffsetY,
      textOffsetX: style.textOffsetX,
    );
  }

  // ===========================================================================
  // MODE
  // ===========================================================================
  /// Champ très compact (hauteur <= 48).
  bool get isVeryCompact => fieldHeight <= 48.0;

  // ===========================================================================
  // ICON / BUBBLE
  // ===========================================================================
  /// Taille de l'icône / bulle selon compacité.
  double get iconSize => isVeryCompact ? 26.0 : 36.0;

  // ===========================================================================
  // NOTCH
  // ===========================================================================
  /// Début du notch pour le label flottant.
  double get notchStart => hasPrefixIcon ? iconSize + 20.0 : 18.0;

  /// Largeur du label mesurée (pour le notch).
  double getLabelWidth(String label) {
    final double effectiveScale = textScaleFactor.clamp(0.5, 3.0);
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontSize: 10.5 * effectiveScale,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    return painter.width + 16.0;
  }

  // ===========================================================================
  // LABEL
  // ===========================================================================
  /// Position verticale du label au repos (avec offset).
  double get labelTopAtRest {
    final double effectiveFontSize = fontSize * textScaleFactor.clamp(0.5, 3.0);
    if (isVeryCompact) {
      return (fieldHeight - 14.0) / 2.0 - 1.0 + 3.0 + textOffsetY;
    }
    return (fieldHeight - effectiveFontSize) / 2.0 - 1.5 + 3.0 + textOffsetY;
  }

  /// Position horizontale du label (flottant ou non) avec offset X.
  double getLabelLeft(bool isFloating) {
    if (isFloating) {
      return notchStart + 6.0 + textOffsetX;
    }
    return hasPrefixIcon ? iconSize + 28.0 + textOffsetX : 16.0 + textOffsetX;
  }

  // ===========================================================================
  // TEXT FIELD : CENTRAGE
  // ===========================================================================
  /// Padding interne calculé pour centrer optiquement le texte + hint.
  ///
  EdgeInsets get contentPadding {
    final double effectiveFontSize = fontSize * textScaleFactor.clamp(0.4, 3.0);

    final double vertical = (fieldHeight - effectiveFontSize) / 2.0;

    final double verticalPadding = (vertical - 1.0).clamp(0.0, 40.0);

    return EdgeInsets.only(
      left: hasPrefixIcon ? textOffsetX : 2.0 + textOffsetX,
      top: verticalPadding,
      bottom: verticalPadding,
    );
  }

  /// Taille du hint dérivée de fontSize.
  double get hintFontSize {
    final double effectiveFontSize = fontSize * textScaleFactor.clamp(0.5, 3.0);
    final double value = isVeryCompact
        ? effectiveFontSize - 2.0
        : effectiveFontSize - 1.0;
    return value.clamp(8.0, 100.0);
  }

  // ===========================================================================
  // OFFSETS EXPOSÉS - GETTERS
  // ===========================================================================
  /// Offset vertical du texte, désormais piloté par le style.
  double get textVerticalOffset => textOffsetY;

  /// Offset horizontal du texte.
  double get textHorizontalOffset => textOffsetX;

  /// Offset vertical du hint.
  double get hintVerticalOffset => hintOffsetY;

  /// Translation totale du texte.
  Offset get textTranslation =>
      Offset(textHorizontalOffset, textVerticalOffset);

  /// Translation totale du hint.
  Offset get hintTranslation =>
      Offset(textHorizontalOffset, hintVerticalOffset);

  // ===========================================================================
  // COUNTRY SELECTOR
  // ===========================================================================
  /// Offset vertical du sélecteur pays (suit le texte).
  double get countrySelectorVerticalOffset =>
      (isVeryCompact ? -0.5 : -1.5) + textOffsetY;

  /// Offset horizontal du sélecteur pays.
  double get countrySelectorHorizontalOffset => textOffsetX;

  /// Translation du sélecteur pays.
  Offset get countrySelectorTranslation =>
      Offset(countrySelectorHorizontalOffset, countrySelectorVerticalOffset);

  // ===========================================================================
  // CHEVRON
  // ===========================================================================
  /// Offset vertical du chevron (suit le texte).
  double get chevronVerticalOffset => (isVeryCompact ? 1.0 : 2.0) + textOffsetY;

  /// Offset horizontal du chevron.
  double get chevronHorizontalOffset => textOffsetX;

  /// Translation du chevron.
  Offset get chevronTranslation =>
      Offset(chevronHorizontalOffset, chevronVerticalOffset);

  // ===========================================================================
  // HELPERS
  // ===========================================================================
  /// Applique la translation globale du texte si nécessaire.
  Widget translateTextVertically(Widget child) {
    if (textTranslation == Offset.zero) return child;
    return Transform.translate(offset: textTranslation, child: child);
  }

  /// Applique la translation du sélecteur pays.
  Widget translateCountrySelector(Widget child) {
    if (countrySelectorTranslation == Offset.zero) return child;
    return Transform.translate(
      offset: countrySelectorTranslation,
      child: child,
    );
  }

  /// Applique la translation du chevron.
  Widget translateChevron(Widget child) {
    if (chevronTranslation == Offset.zero) return child;
    return Transform.translate(offset: chevronTranslation, child: child);
  }

  /// Centre verticalement et aligne à gauche un widget textuel statique
  /// (comme un Dropdown ou un affichage en lecture seule) en simulant
  /// l'alignement précis du TextFormField.
  Widget alignAndTranslateStaticText({
    required Widget child,
    required bool hasValue,
  }) {
    final double customOffsetY = hasValue ? textOffsetY : hintOffsetY;
    const double baselineCorrection = -1.5;

    return Align(
      alignment: Alignment.centerLeft,
      child: Transform.translate(
        offset: Offset(textOffsetX, customOffsetY + baselineCorrection),
        child: child,
      ),
    );
  }

  /// Centre verticalement et applique le décalage optique pour une boîte d'affichage
  /// (Display Box) en forçant le texte à monter pour s'aligner sur le TextFormField.
  Widget alignAndTranslateDisplayBox({
    required Widget child,
    required bool hasText,
  }) {
    final double targetOffsetY = hasText ? textOffsetY : hintOffsetY;
    const double baselineCorrection = -2.5;

    return Align(
      alignment: Alignment.centerLeft,
      child: Transform.translate(
        offset: Offset(textOffsetX, targetOffsetY + baselineCorrection),
        child: child,
      ),
    );
  }
}
