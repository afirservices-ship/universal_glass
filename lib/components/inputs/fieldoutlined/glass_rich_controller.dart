
import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:universal_glass/enums/glass_enums.dart';

/// ============================================================================
/// GLASS STYLE RANGE
/// ============================================================================
///
/// Représente un style appliqué à une portion du texte.
///
/// [start] et [end] utilisent les offsets du [TextEditingController].
///
/// Exemple :
///
/// ```dart
/// GlassStyleRange(
///   start: 0,
///   end: 5,
///   type: GlassRichType.bold,
/// )
/// ```
///
/// Le style est alors appliqué aux caractères compris entre 0 et 5.
class GlassStyleRange {
  final int start;
  final int end;
  final GlassRichType type;
  final Color? color;

  const GlassStyleRange({
    required this.start,
    required this.end,
    required this.type,
    this.color,
  });

  // ==========================================================================
  // SERIALISATION
  // ==========================================================================

  Map<String, dynamic> toMap() {
    return {
      'start': start,
      'end': end,
      'type': type.index,
      'color': color?.toARGB32(),
    };
  }

  factory GlassStyleRange.fromMap(Map<String, dynamic> map) {
    final int typeIndex = map['type'] as int;

    return GlassStyleRange(
      start: map['start'] as int,
      end: map['end'] as int,
      type: GlassRichType.values[typeIndex],
      color: map['color'] != null
          ? Color(map['color'] as int)
          : null,
    );
  }
}

/// ============================================================================
/// GLASS RICH CONTROLLER
/// ============================================================================
///
/// Contrôleur complet du [UniversalGlassRichTextField].
///
/// Responsabilités :
///
/// - gérer le texte ;
/// - gérer les plages de styles ;
/// - appliquer les styles à une sélection ;
/// - gérer les styles actifs pendant la saisie ;
/// - gérer la couleur courante ;
/// - sérialiser le contenu en JSON ;
/// - restaurer un contenu depuis JSON ;
/// - construire les [TextSpan] nécessaires au rendu ;
/// - gérer la validation du champ.
///
/// La validation reste intégrée à ce contrôleur afin que le Rich Text utilise
/// un seul contrôleur public.
class GlassRichController extends TextEditingController {
  /// Crée un contrôleur Rich Text.
  GlassRichController({
    super.text,
    this.validator,
    this.autovalidateMode = AutovalidateMode.disabled,
  });

  /// Toutes les plages de styles actuellement appliquées au texte.
  List<GlassStyleRange> styles = [];

  /// Couleur utilisée lorsqu'un nouveau style couleur est appliqué.
  Color currentColor = Colors.white;

  /// Styles actifs pour les caractères qui seront saisis ensuite.
  final Set<GlassRichType> activeTypingStyles = {};

  // ==========================================================================
  // VALIDATION
  // ==========================================================================

  /// Fonction de validation du champ.
  ///
  /// Retourne :
  ///
  /// - `null` lorsque la valeur est valide ;
  /// - un message lorsque la valeur est invalide.
  final String? Function(String value)? validator;

  /// Mode de validation automatique.
  final AutovalidateMode autovalidateMode;

  bool _validationAttempted = false;
  bool _isValid = true;
  String? _errorText;

  /// Indique si la dernière validation est réussie.
  bool get isValid => _isValid;

  /// Message d'erreur courant.
  String? get errorText => _errorText;

  /// Indique si une erreur doit être affichée.
  bool get shouldShowError =>
      _validationAttempted && _errorText != null;

  /// Indique si l'état de succès doit être affiché.
  bool get shouldShowSuccess =>
      _validationAttempted &&
      _isValid &&
      _errorText == null &&
      validator != null;

  /// Indique si une validation a déjà été effectuée.
  bool get validationAttempted => _validationAttempted;

  /// Valide le contenu actuel.
  ///
  /// Retourne `true` lorsque le contenu est valide.
  ///
  /// Un validator absent considère le champ comme valide.
  bool validate() {
    _validationAttempted = true;

    if (validator == null) {
      _isValid = true;
      _errorText = null;

      notifyListeners();

      return true;
    }

    final String? result = validator!(text);

    _errorText = result;
    _isValid = result == null;

    notifyListeners();

    return _isValid;
  }

  /// Réinitialise complètement l'état de validation.
  void resetValidation() {
    _validationAttempted = false;
    _isValid = true;
    _errorText = null;

    notifyListeners();
  }

  /// Applique le mode de validation automatique après une modification
  /// du contenu.
  void _handleAutovalidation() {
    switch (autovalidateMode) {
      case AutovalidateMode.disabled:
        return;

      case AutovalidateMode.always:
        validate();

      case AutovalidateMode.onUserInteraction:
        if (_validationAttempted) {
          validate();
        }

      case AutovalidateMode.onUnfocus:
        // La validation au moment de la perte du focus est gérée par
        // UniversalGlassRichTextField.
        return;
    }
  }

  /// Valide le champ lorsque le focus est perdu.
  ///
  /// Cette méthode est appelée par le widget uniquement lorsque le mode est
  /// [AutovalidateMode.onUnfocus].
  void validateOnUnfocus() {
    if (autovalidateMode == AutovalidateMode.onUnfocus) {
      validate();
    }
  }

  // ==========================================================================
  // VALEUR / SAISIE
  // ==========================================================================

  @override
  set value(TextEditingValue newValue) {
    final String oldText = text;
    final String newText = newValue.text;

    final bool insertedSingleCharacter =
        newText.length == oldText.length + 1;

    if (insertedSingleCharacter && activeTypingStyles.isNotEmpty) {
      final int offset = newValue.selection.start;

      if (offset >= 0) {
        for (final GlassRichType type in activeTypingStyles) {
          styles.add(
            GlassStyleRange(
              start: offset,
              end: offset + 1,
              type: type,
              color: type == GlassRichType.color
                  ? currentColor
                  : null,
            ),
          );
        }
      }
    }

    super.value = newValue;

    _handleAutovalidation();
  }

  // ==========================================================================
  // APPLICATION D'UN STYLE
  // ==========================================================================

  /// Applique ou retire [type] de la sélection courante.
  ///
  /// Si aucune sélection n'est active, le style devient un style de saisie
  /// actif pour les prochains caractères.
  ///
  /// Pour les styles couleur et highlight, [color] peut être fourni.
  void apply(
    GlassRichType type, {
    Color? color,
  }) {
    final TextSelection sel = selection;

    // ------------------------------------------------------------------------
    // Aucun texte sélectionné :
    // le style devient actif pour la prochaine saisie.
    // ------------------------------------------------------------------------

    if (!sel.isValid || sel.isCollapsed) {
      if (activeTypingStyles.contains(type)) {
        activeTypingStyles.remove(type);
      } else {
        activeTypingStyles.add(type);

        if (type == GlassRichType.color && color != null) {
          currentColor = color;
        }
      }

      notifyListeners();
      return;
    }

    // ------------------------------------------------------------------------
    // Texte sélectionné :
    // on ajoute ou retire le style de cette sélection.
    // ------------------------------------------------------------------------

    final List<GlassStyleRange> existing = styles
        .where(
          (GlassStyleRange style) =>
              style.start == sel.start &&
              style.end == sel.end &&
              style.type == type,
        )
        .toList();

    if (existing.isNotEmpty) {
      styles.removeWhere(
        (GlassStyleRange style) =>
            style.start == sel.start &&
            style.end == sel.end &&
            style.type == type,
      );
    } else {
      styles.add(
        GlassStyleRange(
          start: sel.start,
          end: sel.end,
          type: type,
          color: color ?? currentColor,
        ),
      );
    }

    notifyListeners();
  }

  // ==========================================================================
  // SUPPRESSION DES STYLES
  // ==========================================================================

  /// Supprime les styles appliqués à la sélection courante.
  ///
  /// Lorsqu'aucune sélection n'est active, les styles de saisie actifs sont
  /// simplement désactivés.
  void clearSelectionStyles() {
    final TextSelection sel = selection;

    if (!sel.isValid || sel.isCollapsed) {
      activeTypingStyles.clear();
      notifyListeners();
      return;
    }

    styles.removeWhere(
      (GlassStyleRange style) =>
          (style.start >= sel.start && style.start < sel.end) ||
          (style.end > sel.start && style.end <= sel.end),
    );

    notifyListeners();
  }

  // ==========================================================================
  // JSON
  // ==========================================================================

  /// Sérialise le contenu riche actuel en JSON.
  ///
  /// Le JSON contient :
  ///
  /// - le texte ;
  /// - toutes les plages de styles.
  String toJson() {
    return jsonEncode({
      'text': text,
      'styles': styles.map((GlassStyleRange style) => style.toMap()).toList(),
    });
  }

  /// Recharge le contenu riche depuis une chaîne JSON.
  ///
  /// En cas de JSON invalide ou de structure incorrecte, le contenu actuel
  /// reste inchangé et l'erreur est envoyée au debug console.
  void loadFromJson(String jsonString) {
    try {
      final dynamic decoded = jsonDecode(jsonString);

      if (decoded is! Map<String, dynamic>) {
        throw const FormatException(
          'Le JSON du Rich Text doit être un objet.',
        );
      }

      final dynamic jsonText = decoded['text'];
      final dynamic jsonStyles = decoded['styles'];

      if (jsonText is! String) {
        throw const FormatException(
          'La propriété "text" est invalide.',
        );
      }

      if (jsonStyles is! List) {
        throw const FormatException(
          'La propriété "styles" est invalide.',
        );
      }

      final List<GlassStyleRange> loadedStyles = jsonStyles
          .map(
            (dynamic item) => GlassStyleRange.fromMap(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();

      text = jsonText;
      styles = loadedStyles;
      activeTypingStyles.clear();

      resetValidation();
    } catch (error) {
      debugPrint(
        'GlassRichController.loadFromJson error: $error',
      );
    }
  }

  // ==========================================================================
  // RENDU RICHE
  // ==========================================================================

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final TextStyle baseStyle = style ?? const TextStyle();

    if (text.isEmpty) {
      return TextSpan(
        text: '',
        style: baseStyle,
      );
    }

    final List<InlineSpan> spans = [];

    for (int i = 0; i < text.length; i++) {
      FontWeight? fontWeight;
      FontStyle? fontStyle;
      TextDecoration? decoration;
      Color? foregroundColor;
      Color? backgroundColor;

      for (final GlassStyleRange range in styles) {
        if (i < range.start || i >= range.end) {
          continue;
        }

        switch (range.type) {
          case GlassRichType.bold:
            fontWeight = FontWeight.w700;

          case GlassRichType.italic:
            fontStyle = FontStyle.italic;

          case GlassRichType.underline:
            decoration = TextDecoration.combine([
              decoration ?? TextDecoration.none,
              TextDecoration.underline,
            ]);

          case GlassRichType.strike:
            decoration = TextDecoration.combine([
              decoration ?? TextDecoration.none,
              TextDecoration.lineThrough,
            ]);

          case GlassRichType.color:
            foregroundColor = range.color;

          case GlassRichType.highlight:
            backgroundColor =
                range.color?.withValues(alpha: 0.3) ??
                Colors.yellow.withValues(alpha: 0.3);
        }
      }

      spans.add(
        TextSpan(
          text: text[i],
          style: baseStyle.copyWith(
            fontWeight: fontWeight,
            fontStyle: fontStyle,
            decoration: decoration,
            color: foregroundColor,
            backgroundColor: backgroundColor,
          ),
        ),
      );
    }

    return TextSpan(
      children: spans,
    );
  }
}

