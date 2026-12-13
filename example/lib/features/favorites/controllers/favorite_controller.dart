
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/glass.dart';

import '../data/favorite_repository.dart';
import '../models/favorite_detail.dart';
import '../models/favorite_item.dart';

// ============================================================================
// FAVORITE CONTROLLER
// ============================================================================

/// Centralise l'état et les opérations des favoris.
///
/// Les widgets observent le même état partagé : une modification peut ainsi
/// être répercutée sur une carte, une fiche détaillée et la page des favoris.
///
/// La persistance reste déléguée à FavoriteRepository.
class FavoriteController extends Notifier<List<FavoriteItem>> {
  late FavoriteRepository _repository;

  @override
  List<FavoriteItem> build() {
    final preferences = ref.watch(sharedPreferencesProvider);

    _repository = FavoriteRepository(preferences);

    final List<FavoriteItem> favorites = _repository.loadFavorites();

    debugPrint('========== CHARGEMENT DES FAVORIS ==========');
    debugPrint('Nombre de favoris chargés : ${favorites.length}');

    for (final FavoriteItem item in favorites) {
      debugPrint('--------------------------------------------');
      debugPrint('ID : ${item.id}');
      debugPrint('Titre : ${item.title}');
      debugPrint('Type : ${item.type}');
      debugPrint('Date de création : ${item.createdAt ?? 'inconnue'}');
      debugPrint('Nombre de détails : ${item.details.length}');

      for (final FavoriteDetail detail in item.details) {
        debugPrint('  ${detail.label} : ${detail.value}');
      }
    }

    debugPrint('============================================');

    return favorites;
  }

  // ===========================================================================
  // CONSULTATION
  // ===========================================================================

  /// Indique si l'identifiant donné figure dans les favoris.
  bool isFavorite(String id) {
    return state.any((FavoriteItem item) => item.id == id);
  }

  /// Retourne un favori à partir de son identifiant.
  FavoriteItem? findById(String id) {
    for (final FavoriteItem item in state) {
      if (item.id == id) {
        return item;
      }
    }

    return null;
  }

  // ===========================================================================
  // AJOUT
  // ===========================================================================

  /// Ajoute un élément aux favoris.
  ///
  /// Si son identifiant existe déjà, les données existantes sont conservées.
  ///
  /// Si aucune date n'est fournie, la date actuelle est attribuée.
  Future<void> add(FavoriteItem item) async {
    if (isFavorite(item.id)) {
      debugPrint(
        '[FavoriteController] Ajout ignoré : '
        '${item.id} existe déjà.',
      );
      return;
    }

    final FavoriteItem itemToSave = item.createdAt == null
        ? item.copyWith(createdAt: DateTime.now())
        : item;

    final List<FavoriteItem> updated = <FavoriteItem>[
      ...state,
      itemToSave,
    ];

    await _persistAndUpdate(updated);
  }

  // ===========================================================================
  // MISE À JOUR
  // ===========================================================================

  /// Met à jour un favori existant sans modifier son identifiant.
  ///
  /// La date de création d'origine est conservée lorsque le nouvel objet
  /// ne possède pas de date.
  Future<void> update(FavoriteItem item) async {
    final int index = state.indexWhere(
      (FavoriteItem current) => current.id == item.id,
    );

    if (index == -1) {
      debugPrint(
        '[FavoriteController] Mise à jour impossible : '
        '${item.id} est absent des favoris.',
      );
      return;
    }

    final FavoriteItem existing = state[index];

    final FavoriteItem itemToSave = item.createdAt == null
        ? item.copyWith(createdAt: existing.createdAt)
        : item;

    final List<FavoriteItem> updated = List<FavoriteItem>.of(state);

    updated[index] = itemToSave;

    await _persistAndUpdate(updated);
  }

  /// Ajoute un élément s'il est absent ou actualise ses données s'il existe.
  ///
  /// Contrairement à [toggle], cette méthode ne supprime jamais un favori.
  Future<void> addOrUpdate(FavoriteItem item) async {
    final int index = state.indexWhere(
      (FavoriteItem current) => current.id == item.id,
    );

    if (index == -1) {
      await add(item);
      return;
    }

    await update(item);
  }

  // ===========================================================================
  // SUPPRESSION
  // ===========================================================================

  /// Retire un élément des favoris.
  Future<void> remove(String id) async {
    if (!isFavorite(id)) {
      return;
    }

    final List<FavoriteItem> updated = state
        .where((FavoriteItem item) => item.id != id)
        .toList(growable: false);

    await _persistAndUpdate(updated);
  }

  /// Ajoute ou retire un élément selon son état actuel.
  Future<void> toggle(FavoriteItem item) async {
    if (isFavorite(item.id)) {
      await remove(item.id);
    } else {
      await add(item);
    }
  }

  /// Supprime tous les favoris.
  Future<void> clear() async {
    final bool saved = await _repository.clearFavorites();

    if (!saved) {
      throw StateError(
        'Impossible de supprimer les favoris du stockage.',
      );
    }

    state = const <FavoriteItem>[];

    debugPrint('[FavoriteController] Tous les favoris ont été supprimés.');
  }

  // ===========================================================================
  // PERSISTANCE
  // ===========================================================================

  /// Enregistre la nouvelle liste avant de publier le nouvel état.
  Future<void> _persistAndUpdate(
    List<FavoriteItem> updated,
  ) async {
    final List<FavoriteItem> immutableUpdated =
        List<FavoriteItem>.unmodifiable(updated);

    debugPrint('========== ENREGISTREMENT DES FAVORIS ==========');

    for (final FavoriteItem item in immutableUpdated) {
      debugPrint('ID : ${item.id}');
      debugPrint('Titre : ${item.title}');
      debugPrint('Date de création : ${item.createdAt ?? 'inconnue'}');
      debugPrint('Nombre de détails : ${item.details.length}');
    }

    final bool saved = await _repository.saveFavorites(immutableUpdated);

    if (!saved) {
      throw StateError(
        'Impossible d’enregistrer les favoris.',
      );
    }

    state = immutableUpdated;

    debugPrint('[FavoriteController] Enregistrement réussi.');
    debugPrint('================================================');
  }
}

