import 'dart:math';

import 'package:flutter/services.dart';
import 'package:universal_glass/enums/glass_enums.dart';

/// ============================================================================
/// FORMATTEURS TEXTE UNIVERSAL GLASS
/// ============================================================================
///
/// Utilitaires de formatage et de saisie pour tous les champs Glass.
///
/// ### Exemple global :
/// ```dart
/// final style = GlassInputStyle(fontSize: 16);
/// ```
class GlassTextFormatter {
  // ==========================================================================
  // TEXTE
  // ==========================================================================

  /// Transforme la première lettre de chaque mot en majuscule.
  ///
  /// ### Exemple :
  /// ```dart
  /// GlassTextFormatter.toCapitalize("jean dupont"); // "Jean Dupont"
  /// "mohamed ali".toGlassCapitalize; // "Mohamed Ali"
  /// ```
  static String toCapitalize(String text) {
    if (text.trim().isEmpty) {
      return text;
    }

    return text
        .split(' ')
        .map((String word) {
          if (word.trim().isEmpty) {
            return '';
          }

          return '${word[0].toUpperCase()}'
              '${word.substring(1).toLowerCase()}';
        })
        .join(' ');
  }

  /// Applique une transformation de texte selon [GlassTextCase].
  ///
  /// ### Exemples :
  /// ```dart
  /// GlassTextFormatter.format("bonjour", GlassTextCase.uppercase); // "BONJOUR"
  /// GlassTextFormatter.format("BONJOUR", GlassTextCase.lowercase); // "bonjour"
  /// GlassTextFormatter.format(" bonjour le monde ", GlassTextCase.trimSpace); // "bonjour le monde"
  /// ```
  static String format(String text, GlassTextCase textCase) {
    switch (textCase) {
      case GlassTextCase.uppercase:
        return text.toUpperCase();

      case GlassTextCase.lowercase:
        return text.toLowerCase();

      case GlassTextCase.capitalize:
        return toCapitalize(text);

      case GlassTextCase.trimSpace:
        return text.replaceAll(RegExp(r'\s+'), ' ').trim();

      case GlassTextCase.normal:
        return text;
    }
  }

  // ==========================================================================
  // CURRENCY
  // ==========================================================================

  /// Supprime tout sauf les chiffres.
  ///
  /// ### Exemple :
  /// ```dart
  /// clearCurrencyString("1 000 000 FCFA"); // "1000000"
  /// "1 234".toGlassCleanCurrency; // "1234"
  /// ```
  static String clearCurrencyString(String text) {
    return text.replaceAll(RegExp(r'[^\d]'), '');
  }

  /// Formate un nombre avec séparateur de milliers.
  ///
  /// ### Exemples :
  /// ```dart
  /// formatToCurrency("1000000"); // "1 000 000"
  /// formatToCurrency("1000000", separator: "."); // "1.000.000"
  /// "1000000".toGlassCurrencyFormat; // "1 000 000"
  /// ```
  static String formatToCurrency(String text, {String separator = ' '}) {
    final String digits = clearCurrencyString(text);

    if (digits.isEmpty) {
      return '';
    }

    final int intValue = int.tryParse(digits) ?? 0;
    final String value = intValue.toString();

    final StringBuffer buffer = StringBuffer();

    for (int i = 0; i < value.length; i++) {
      if (i > 0 && (value.length - i) % 3 == 0) {
        buffer.write(separator);
      }

      buffer.write(value[i]);
    }

    return buffer.toString();
  }

  // ==========================================================================
  // PHONE
  // ==========================================================================

  /// Nettoie un numéro de téléphone.
  ///
  /// ### Exemples :
  /// ```dart
  /// clearPhoneString("07 12 34 56 78"); // "0712345678"
  /// clearPhoneString("+226 07 12 34 56", maxDigits: 8); // "22607123"
  /// ```
  static String clearPhoneString(String text, {int? maxDigits}) {
    String digits = text.replaceAll(RegExp(r'\D'), '');

    if (maxDigits != null && maxDigits >= 0 && digits.length > maxDigits) {
      digits = digits.substring(0, maxDigits);
    }

    return digits;
  }

  /// Formate les chiffres selon les groupes.
  ///
  /// ### Exemple :
  /// ```dart
  /// formatPhone("07123456", groups: [2,2,2,2]); // "07 12 34 56"
  /// "07010203".toGlassPhoneFormat(groups: [2,2,2,2]); // "07 01 02 03"
  /// ```
  static String formatPhone(
    String text, {
    required List<int> groups,
    int? maxDigits,
    bool enabled = true,
  }) {
    String digits = clearPhoneString(text, maxDigits: maxDigits);

    if (!enabled || digits.isEmpty) {
      return digits;
    }

    return _formatPhoneDigits(digits, groups);
  }

  /// Version interne purement algorithmique.
  static String _formatPhoneDigits(String digits, List<int> groups) {
    if (digits.isEmpty) {
      return '';
    }

    final StringBuffer result = StringBuffer();
    int index = 0;

    for (final int groupSize in groups) {
      if (groupSize <= 0 || index >= digits.length) {
        continue;
      }
      final int end = min(index + groupSize, digits.length);
      if (result.isNotEmpty) {
        result.write(' ');
      }
      result.write(digits.substring(index, end));
      index = end;
    }

    if (index < digits.length) {
      if (result.isNotEmpty) {
        result.write(' ');
      }
      result.write(digits.substring(index));
    }

    return result.toString();
  }

  // ==========================================================================
  // POSITION CURSEUR
  // ==========================================================================

  /// Compte les chiffres présents avant une position donnée.
  ///
  /// ### Exemple :
  /// ```dart
  /// countDigitsBeforeCursor("07 12 34", 5); // 4 (0,7,1,2)
  /// ```
  static int countDigitsBeforeCursor(String text, int cursorOffset) {
    final int safeOffset = cursorOffset.clamp(0, text.length);
    int count = 0;
    for (int i = 0; i < safeOffset; i++) {
      if (_isDigit(text[i])) {
        count++;
      }
    }
    return count;
  }

  /// Calcule la position du curseur après formatage.
  ///
  /// ### Exemple :
  /// ```dart
  /// calculateCursorPosition(formatted: "07 12 34", digitCountBeforeCursor: 3); // 4
  /// ```
  static int calculateCursorPosition({
    required String formatted,
    required int digitCountBeforeCursor,
  }) {
    if (digitCountBeforeCursor <= 0) {
      return 0;
    }
    int foundDigits = 0;
    for (int i = 0; i < formatted.length; i++) {
      if (_isDigit(formatted[i])) {
        foundDigits++;
        if (foundDigits >= digitCountBeforeCursor) {
          return i + 1;
        }
      }
    }
    return formatted.length;
  }

  static bool _isDigit(String character) {
    return character.codeUnitAt(0) >= 48 && character.codeUnitAt(0) <= 57;
  }

  // ==========================================================================
  // INPUT FORMATTERS
  // ==========================================================================

  /// Majuscules en temps réel.
  ///
  /// ### Exemple dans TextField :
  /// ```dart
  /// UniversalGlassTextFieldOutlined(
  /// textCase: GlassTextCase.uppercase,
  /// inputFormatters: [GlassTextFormatter.uppercaseFormatter],
  /// )
  /// ```
  static TextInputFormatter get uppercaseFormatter =>
      TextInputFormatter.withFunction((
        TextEditingValue oldValue,
        TextEditingValue newValue,
      ) {
        return newValue.copyWith(text: newValue.text.toUpperCase());
      });

  /// Minuscules en temps réel.
  static TextInputFormatter get lowercaseFormatter =>
      TextInputFormatter.withFunction((
        TextEditingValue oldValue,
        TextEditingValue newValue,
      ) {
        return newValue.copyWith(text: newValue.text.toLowerCase());
      });

  /// Capitalisation en temps réel.
  static TextInputFormatter get capitalizeFormatter =>
      TextInputFormatter.withFunction((
        TextEditingValue oldValue,
        TextEditingValue newValue,
      ) {
        return newValue.copyWith(text: toCapitalize(newValue.text));
      });

  /// Formatter email.
  ///
  /// ### Exemple :
  /// ```dart
  /// TextField(inputFormatters: [GlassTextFormatter.emailFormatter])
  /// ```
  static TextInputFormatter get emailFormatter =>
      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9@._\-+]'));

  /// Formatter mot de passe (interdit les espaces).
  static TextInputFormatter get passwordFormatter =>
      FilteringTextInputFormatter.deny(RegExp(r'\s'));

  // ==========================================================================
  // CURRENCY FORMATTER
  // ==========================================================================

  /// Formatter monétaire avec curseur intelligent.
  ///
  /// ### Exemple :
  /// ```dart
  /// UniversalGlassTextFieldOutlined(
  /// inputFormatters: [GlassTextFormatter.currencyFormatter(separator: ' ')],
  /// keyboardType: TextInputType.number,
  /// )
  /// // Saisie: 1000000 -> Affiche: 1 000 000
  /// ```
  static TextInputFormatter currencyFormatter({String separator = ' '}) {
    return TextInputFormatter.withFunction((
      TextEditingValue oldValue,
      TextEditingValue newValue,
    ) {
      if (newValue.text.isEmpty) {
        return const TextEditingValue();
      }

      final int digitsBeforeCursor = countDigitsBeforeCursor(
        newValue.text,
        newValue.selection.baseOffset,
      );

      final String formattedText = formatToCurrency(
        newValue.text,
        separator: separator,
      );

      final int cursorPosition = calculateCursorPosition(
        formatted: formattedText,
        digitCountBeforeCursor: digitsBeforeCursor,
      );

      return TextEditingValue(
        text: formattedText,
        selection: TextSelection.collapsed(offset: cursorPosition),
        composing: TextRange.empty,
      );
    });
  }

  // ==========================================================================
  // PHONE FORMATTER
  // ==========================================================================

  /// Formatter téléphone Universal Glass.
  ///
  /// ### Exemples :
  /// ```dart
  /// // Burkina: 07 12 34 56
  /// TextField(
  /// inputFormatters: [
  /// GlassTextFormatter.phoneFormatter(groups: [2,2,2,2], maxDigits: 8)
  /// ]
  /// )
  ///
  /// // International: +226 07 12 34 56
  /// TextField(
  /// inputFormatters: [
  /// GlassTextFormatter.phoneFormatter(groups: [3,2,2,2,2])
  /// ]
  /// )
  /// ```
  static TextInputFormatter phoneFormatter({
    required List<int> groups,
    int? maxDigits,
  }) {
    return TextInputFormatter.withFunction((
      TextEditingValue oldValue,
      TextEditingValue newValue,
    ) {
      if (newValue.text.isEmpty) {
        return const TextEditingValue(
          text: '',
          selection: TextSelection.collapsed(offset: 0),
          composing: TextRange.empty,
        );
      }

      int rawOffset = newValue.selection.baseOffset;
      if (rawOffset < 0) {
        rawOffset = newValue.text.length;
      }
      rawOffset = rawOffset.clamp(0, newValue.text.length);

      int digitsBeforeCursor = countDigitsBeforeCursor(
        newValue.text,
        rawOffset,
      );

      String digits = clearPhoneString(newValue.text, maxDigits: maxDigits);
      digitsBeforeCursor = digitsBeforeCursor.clamp(0, digits.length);

      final String formatted = _formatPhoneDigits(digits, groups);

      int cursorPosition = calculateCursorPosition(
        formatted: formatted,
        digitCountBeforeCursor: digitsBeforeCursor,
      );

      cursorPosition = cursorPosition.clamp(0, formatted.length);

      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: cursorPosition),
        composing: TextRange.empty,
      );
    });
  }
}

/// ============================================================================
/// SEARCH ENGINE
/// ============================================================================

/// Moteur de recherche pour suggestions.
///
/// ### Exemples :
/// ```dart
/// // Liste simple
/// GlassSearchEngine.filterSuggestions(
/// query: "burk",
/// candidates: ["Burkina", "Mali", "Niger"],
/// ); // ["Burkina"]
///
/// // Objets custom
/// GlassSearchEngine.filterCustomObjects(
/// query: "oua",
/// candidates: villes,
/// searchFieldExtractor: (v) => v.nom,
/// );
/// ```
class GlassSearchEngine {
  static List<String> filterSuggestions({
    required String query,
    required List<String> candidates,
    int maxResults = 5,
  }) {
    if (query.trim().isEmpty) {
      return const [];
    }
    final String cleanQuery = query.toLowerCase().trim();
    return candidates
        .where((String element) => element.toLowerCase().contains(cleanQuery))
        .take(maxResults)
        .toList();
  }

  static List<T> filterCustomObjects<T>({
    required String query,
    required List<T> candidates,
    required String Function(T object) searchFieldExtractor,
    int maxResults = 5,
  }) {
    if (query.trim().isEmpty) {
      return const [];
    }
    final String cleanQuery = query.toLowerCase().trim();
    return candidates
        .where(
          (T element) =>
              searchFieldExtractor(element).toLowerCase().contains(cleanQuery),
        )
        .take(maxResults)
        .toList();
  }
}

/// ============================================================================
/// STRING EXTENSION
/// ============================================================================
///
/// ### Exemples d'utilisation :
/// ```dart
/// "jean dupont".toGlassCapitalize; // "Jean Dupont"
/// " hello world ".toGlassTrimSpace; // "hello world"
/// "1 000 000".toGlassCleanCurrency; // "1000000"
/// "1000000".toGlassCurrencyFormat; // "1 000 000"
/// "07123456".toGlassPhoneFormat(groups: [2,2,2,2]); // "07 12 34 56"
/// "test@mail.com".isValidGlassEmail; // true
/// ```
extension GlassStringExtension on String {
  String get toGlassCapitalize => GlassTextFormatter.toCapitalize(this);
  String get toGlassTrimSpace => replaceAll(RegExp(r'\s+'), ' ').trim();
  String get toGlassCleanCurrency =>
      GlassTextFormatter.clearCurrencyString(this);
  String get toGlassCurrencyFormat => GlassTextFormatter.formatToCurrency(this);

  String toGlassPhoneFormat({required List<int> groups, int? maxDigits}) {
    return GlassTextFormatter.formatPhone(
      this,
      groups: groups,
      maxDigits: maxDigits,
    );
  }

  bool get isValidGlassEmail {
    return RegExp(r'^[\w\-.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(this);
  }
}
