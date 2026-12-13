import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/favorite_item.dart';

// ============================================================================
// FAVORITE REPOSITORY
// ============================================================================

/// Gère la lecture et l'enregistrement des favoris.
///
/// Les données sont stockées dans SharedPreferences sous la forme d'un tableau
/// JSON.
///
/// Le repository ne contient aucune logique d'interface et ne dépend pas
/// de Riverpod.
class FavoriteRepository {
  FavoriteRepository(this._preferences);

  final SharedPreferences _preferences;

  /// Clé de stockage dédiée aux favoris de l'application exemple.
  static const String storageKey = 'universal_glass_example_favorites_v1';

  /// Charge les favoris enregistrés.
  ///
  /// Retourne une liste vide si aucune donnée n'existe ou si le document JSON
  /// est invalide.
  ///
  /// Les éléments individuellement invalides sont ignorés afin de préserver
  /// les autres favoris valides.
  List<FavoriteItem> loadFavorites() {
    final String? rawData = _preferences.getString(storageKey);

    if (rawData == null || rawData.trim().isEmpty) {
      return const <FavoriteItem>[];
    }

    try {
      final dynamic decoded = jsonDecode(rawData);

      if (decoded is! List) {
        return const <FavoriteItem>[];
      }

      final Map<String, FavoriteItem> uniqueItems =
          <String, FavoriteItem>{};

      for (final dynamic entry in decoded) {
        if (entry is! Map) {
          continue;
        }

        try {
          final FavoriteItem item = FavoriteItem.fromJson(
            Map<String, dynamic>.from(entry),
          );

          uniqueItems[item.id] = item;
        } on FormatException {
          // Ignore uniquement l'élément invalide.
          continue;
        } on TypeError {
          // Ignore les données dont les types sont incompatibles.
          continue;
        }
      }

      return List<FavoriteItem>.unmodifiable(uniqueItems.values);
    } on FormatException {
      return const <FavoriteItem>[];
    }
  }

  /// Enregistre la liste complète des favoris.
  ///
  /// Retourne false si SharedPreferences n'a pas confirmé l'enregistrement.
  Future<bool> saveFavorites(List<FavoriteItem> favorites) async {
    final String encoded = jsonEncode(
      favorites.map((FavoriteItem item) => item.toJson()).toList(),
    );

    return _preferences.setString(storageKey, encoded);
  }

  /// Supprime tous les favoris enregistrés.
  Future<bool> clearFavorites() {
    return _preferences.remove(storageKey);
  }
}