import 'package:flutter/services.dart';

/// ============================================================================
/// GLASS DATE INPUT FORMATTER
/// ============================================================================
///
/// Formatter dédié à la saisie des dates Universal Glass.
///
/// Format affiché :
///
///     JJ/MM/AAAA
///
/// Saisie compacte acceptée :
///
///     21092026
///
/// Devient automatiquement :
///
///     21/09/2026
///
/// Saisie avec séparateurs acceptée :
///
///     21/09/2026
///
/// Responsabilités :
///
/// - accepter uniquement les chiffres ;
/// - accepter une saisie avec ou sans `/` ;
/// - insérer automatiquement les `/` ;
/// - limiter la saisie à 8 chiffres ;
/// - conserver un curseur cohérent ;
/// - gérer correctement la suppression autour des `/` ;
/// - gérer le collage de dates compactes ou formatées.
///
/// La validation réelle de la date reste du ressort de
/// [GlassDatePickerTextFieldState].
class GlassDateInputFormatter extends TextInputFormatter {
  const GlassDateInputFormatter();

  // ==========================================================================
  // FORMAT
  // ==========================================================================

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final String newDigits = _extractDigits(newValue.text);

    // ------------------------------------------------------------------------
    // EMPTY
    // ------------------------------------------------------------------------

    if (newDigits.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
        composing: TextRange.empty,
      );
    }

    // ------------------------------------------------------------------------
    // LIMIT
    // ------------------------------------------------------------------------

    final String limitedDigits = newDigits.length > 8
        ? newDigits.substring(0, 8)
        : newDigits;

    // ------------------------------------------------------------------------
    // FORMAT
    // ------------------------------------------------------------------------

    final String formatted = _formatDigits(limitedDigits);

    // ------------------------------------------------------------------------
    // CURSOR
    // ------------------------------------------------------------------------

    final int cursorPosition = _calculateCursorPosition(
      newValue: newValue,
      formattedValue: formatted,
    );

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(
        offset: cursorPosition.clamp(0, formatted.length),
      ),
      composing: TextRange.empty,
    );
  }

  // ==========================================================================
  // EXTRACTION
  // ==========================================================================

  String _extractDigits(String value) {
    return value.replaceAll(RegExp(r'[^0-9]'), '');
  }

  // ==========================================================================
  // FORMAT
  // ==========================================================================

  String _formatDigits(String digits) {
    if (digits.isEmpty) {
      return '';
    }

    if (digits.length <= 2) {
      return digits;
    }

    if (digits.length <= 4) {
      return '${digits.substring(0, 2)}/${digits.substring(2)}';
    }

    return '${digits.substring(0, 2)}/'
        '${digits.substring(2, 4)}/'
        '${digits.substring(4)}';
  }

  // ==========================================================================
  // CURSOR
  // ==========================================================================

  int _calculateCursorPosition({
    required TextEditingValue newValue,
    required String formattedValue,
  }) {
    final int rawCursor = newValue.selection.baseOffset;

    // ------------------------------------------------------------------------
    // INVALID / START POSITION
    // ------------------------------------------------------------------------

    if (rawCursor <= 0) {
      return 0;
    }

    // ------------------------------------------------------------------------
    // SAFE CURSOR
    // ------------------------------------------------------------------------

    final int safeCursor = rawCursor.clamp(0, newValue.text.length);

    // ------------------------------------------------------------------------
    // DIGITS BEFORE CURSOR
    // ------------------------------------------------------------------------

    final String beforeCursor = newValue.text.substring(0, safeCursor);

    final int digitsBeforeCursor = _extractDigits(beforeCursor).length;

    if (digitsBeforeCursor <= 0) {
      return 0;
    }

    // ------------------------------------------------------------------------
    // END
    // ------------------------------------------------------------------------

    if (digitsBeforeCursor >= 8) {
      return formattedValue.length;
    }

    // ------------------------------------------------------------------------
    // POSITION IN FORMATTED VALUE
    // ------------------------------------------------------------------------

    int cursor = digitsBeforeCursor;

    if (digitsBeforeCursor > 2) {
      cursor++;
    }

    if (digitsBeforeCursor > 4) {
      cursor++;
    }

    // ------------------------------------------------------------------------
    // SAFETY
    // ------------------------------------------------------------------------

    return cursor.clamp(0, formattedValue.length);
  }
}
