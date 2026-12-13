import 'dart:collection';

import 'package:flutter/foundation.dart';

import 'glass_toast_entry.dart';

/// Gestionnaire interne des Toasts Universal Glass.
///
/// Le manager est responsable de la gestion globale des Toasts :
///
/// - file d'attente ;
/// - nombre maximum de Toasts visibles ;
/// - génération des identifiants ;
/// - fermeture individuelle ;
/// - fermeture globale ;
/// - promotion automatique de la file d'attente.
///
/// Le manager ne construit pas directement les widgets Toast.
/// Il délègue leur affichage à [showEntry].
class GlassToastManager {
  GlassToastManager({
    this.maxVisible = 3,
  }) : assert(maxVisible > 0);

  /// Nombre maximum de Toasts affichés simultanément.
  final int maxVisible;

  final Queue<GlassToastEntry> _queue =
      Queue<GlassToastEntry>();

  final Map<String, GlassToastEntry> _visible =
      <String, GlassToastEntry>{};

  int _nextId = 0;

  /// Nombre de Toasts actuellement visibles.
  int get visibleCount => _visible.length;

  /// Nombre de Toasts actuellement en attente.
  int get queuedCount => _queue.length;

  /// Indique si aucun Toast n'est visible ou en attente.
  bool get isEmpty =>
      _queue.isEmpty && _visible.isEmpty;

  /// Identifiants des Toasts visibles.
  List<String> get visibleIds =>
      List.unmodifiable(_visible.keys);

  /// Identifiants des Toasts en attente.
  List<String> get queuedIds => List.unmodifiable(
        _queue.map((GlassToastEntry entry) => entry.id),
      );

  /// Génère un identifiant unique.
  String generateId() {
    _nextId++;

    return 'toast_$_nextId';
  }

  /// Ajoute un Toast au gestionnaire.
  ///
  /// Si un emplacement est disponible, le Toast est affiché
  /// immédiatement.
  ///
  /// Sinon, il est ajouté à la file d'attente.
  String add(
    GlassToastEntry entry, {
    required void Function(GlassToastEntry entry) showEntry,
  }) {
    if (entry.controller.isDismissed) {
      return entry.id;
    }

    if (_visible.length < maxVisible) {
      _showEntry(
        entry,
        showEntry: showEntry,
      );
    } else {
      _queue.add(entry);
    }

    return entry.id;
  }

  /// Ferme un Toast à partir de son identifiant.
  ///
  /// Retourne `true` si un Toast correspondant a été trouvé.
  bool dismiss(String id) {
    final GlassToastEntry? visibleEntry = _visible[id];

    if (visibleEntry != null) {
      visibleEntry.controller.dismiss();
      return true;
    }

    final GlassToastEntry? queuedEntry = _removeQueued(id);

    if (queuedEntry != null) {
      queuedEntry.controller.dismiss();
      return true;
    }

    return false;
  }

  /// Ferme tous les Toasts visibles et supprime ceux en attente.
  void dismissAll() {
    final List<GlassToastEntry> visibleEntries =
        List<GlassToastEntry>.of(_visible.values);

    for (final GlassToastEntry entry in visibleEntries) {
      entry.controller.dismiss();
    }

    final List<GlassToastEntry> queuedEntries =
        List<GlassToastEntry>.of(_queue);

    _queue.clear();

    for (final GlassToastEntry entry in queuedEntries) {
      entry.controller.dismiss();
    }
  }

  /// Notifie le manager qu'un Toast visible vient d'être fermé.
  ///
  /// Le premier Toast disponible dans la file est alors affiché.
  void handleDismissed(
    String id, {
    required void Function(GlassToastEntry entry) showEntry,
  }) {
    final GlassToastEntry? removed = _visible.remove(id);

    if (removed == null) {
      return;
    }

    _showNextAvailable(
      showEntry: showEntry,
    );
  }

  GlassToastEntry? _removeQueued(String id) {
    GlassToastEntry? target;

    for (final GlassToastEntry entry in _queue) {
      if (entry.id == id) {
        target = entry;
        break;
      }
    }

    if (target == null) {
      return null;
    }

    _queue.remove(target);

    return target;
  }

  void _showEntry(
    GlassToastEntry entry, {
    required void Function(GlassToastEntry entry) showEntry,
  }) {
    if (_visible.containsKey(entry.id)) {
      return;
    }

    if (entry.controller.isDismissed) {
      return;
    }

    _visible[entry.id] = entry;

    showEntry(entry);
  }

  void _showNextAvailable({
    required void Function(GlassToastEntry entry) showEntry,
  }) {
    while (
        _visible.length < maxVisible &&
        _queue.isNotEmpty) {
      final GlassToastEntry next = _queue.removeFirst();

      if (next.controller.isDismissed) {
        continue;
      }

      _showEntry(
        next,
        showEntry: showEntry,
      );
    }
  }

  /// Vide complètement le manager sans déclencher d'animation.
  ///
  /// Cette méthode est destinée notamment au nettoyage interne.
  void clear() {
    for (final GlassToastEntry entry in _visible.values) {
      entry.controller.detach();
    }

    for (final GlassToastEntry entry in _queue) {
      entry.controller.detach();
    }

    _visible.clear();
    _queue.clear();
  }

  @visibleForTesting
  Queue<GlassToastEntry> get debugQueue =>
      Queue<GlassToastEntry>.from(_queue);

  @visibleForTesting
  Map<String, GlassToastEntry> get debugVisible =>
      Map<String, GlassToastEntry>.of(_visible);
}