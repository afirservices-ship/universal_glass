import 'package:flutter/material.dart';

import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/enums/glass_enums.dart';

import 'glass_toast.dart';
import 'glass_toast_action.dart';
import 'glass_toast_controller.dart';
import 'glass_toast_entry.dart';
import 'glass_toast_manager.dart';
import 'glass_toast_visuals.dart';

/// API publique des Toasts Universal Glass.
///
/// Cette classe est responsable de :
///
/// - récupérer le [GlassLayoutContext] actif ;
/// - créer l'entrée interne du Toast ;
/// - déléguer la gestion de la file au [GlassToastManager] ;
/// - insérer le Toast dans l'[Overlay] lorsqu'un emplacement est disponible ;
/// - retirer l'[OverlayEntry] lorsque le Toast est fermé ;
/// - promouvoir automatiquement les Toasts en attente.
class UniversalGlassToast {
  const UniversalGlassToast._();

  // ===========================================================================
  // MANAGER
  // ===========================================================================

  /// Gestionnaire global des Toasts.
  ///
  /// Par défaut, trois Toasts peuvent être visibles simultanément.
  static final GlassToastManager _manager =
      GlassToastManager(
    maxVisible: 3,
  );

  /// Nombre de Toasts actuellement visibles.
  static int get visibleCount => _manager.visibleCount;

  /// Nombre de Toasts actuellement en attente.
  static int get queuedCount => _manager.queuedCount;

  /// Affiche un Toast Glass.
  ///
  /// Si le nombre maximal de Toasts visibles est atteint, le Toast
  /// est automatiquement placé dans la file d'attente.
  ///
  /// [persistent] empêche la fermeture automatique du Toast.
  /// Le Toast devra alors être fermé manuellement avec :
  ///
  /// ```dart
  /// controller.dismiss();
  /// ```
  ///
  /// ou :
  ///
  /// ```dart
  /// UniversalGlassToast.dismiss(controller.id);
  /// ```
  ///
  /// ou avec le bouton de fermeture si [showCloseButton] est activé.
  ///
  /// [showIcon] permet de masquer l'icône de statut tout en
  /// conservant le reste de l'identité visuelle du Toast.
  ///
  /// [action] permet d'afficher une action optionnelle sous
  /// le contenu principal du Toast.
  ///
  /// Exemple :
  ///
  /// ```dart
  /// final controller = UniversalGlassToast.show(
  ///   context,
  ///   title: 'Document supprimé',
  ///   message: 'Le document a été placé dans la corbeille.',
  ///   type: GlassToastType.success,
  ///   showIcon: false,
  ///   action: GlassToastAction(
  ///     label: 'ANNULER',
  ///     onPressed: () {
  ///       debugPrint('Restauration du document');
  ///     },
  ///   ),
  /// );
  /// ```
  ///
  /// [onDismiss] est appelé une seule fois après l'animation
  /// de fermeture du Toast.
  static GlassToastController show(
    BuildContext context, {
    required String message,
    String? title,
    GlassToastType type = GlassToastType.info,
    GlassToastPosition position = GlassToastPosition.topCenter,
    GlassStyle? style,
    Color? backgroundColor,
    Duration duration = const Duration(seconds: 3),
    double backgroundOpacity = 0.90,
    double? width,
    double maxWidth = 420.0,
    bool showIcon = true,
    bool showCloseButton = false,
    bool showProgress = false,
    bool persistent = false,
    GlassToastAction? action,
    VoidCallback? onTap,
    VoidCallback? onDismiss,
    GlassLayoutContext? layoutOverride,
  }) {
    // =========================================================================
    // LAYOUT
    // =========================================================================

    final GlassLayoutContext glass =
        layoutOverride ?? GlassLayoutScope.of(context);

    // =========================================================================
    // OVERLAY
    // =========================================================================

    final OverlayState overlayState = Overlay.of(context);

    // =========================================================================
    // CONTROLLER
    // =========================================================================

    final String id = _manager.generateId();

    final GlassToastController controller =
        GlassToastController(
      id: id,
    );

    // =========================================================================
    // ENTRY
    // =========================================================================

    final GlassToastEntry entry = GlassToastEntry(
      glass: glass,
      overlayState: overlayState,
      title: title,
      message: message,
      type: type,
      position: position,
      style: style,
      backgroundColor: backgroundColor,
      duration: duration,
      backgroundOpacity: backgroundOpacity,
      width: width,
      maxWidth: maxWidth,
      showIcon: showIcon,
      showCloseButton: showCloseButton,
      showProgress: showProgress,
      persistent: persistent,
      action: action,
      onTap: onTap,
      onDismiss: onDismiss,
      controller: controller,
    );

    // =========================================================================
    // MANAGER
    // =========================================================================

    _manager.add(
      entry,
      showEntry: _showEntry,
    );

    return controller;
  }

  // ===========================================================================
  // DISMISS
  // ===========================================================================

  /// Ferme un Toast à partir de son identifiant.
  ///
  /// Retourne `true` lorsqu'un Toast correspondant existe,
  /// qu'il soit visible ou encore dans la file d'attente.
  ///
  /// Exemple :
  ///
  /// ```dart
  /// final controller = UniversalGlassToast.show(
  ///   context,
  ///   message: 'Traitement en cours...',
  ///   persistent: true,
  /// );
  ///
  /// UniversalGlassToast.dismiss(controller.id);
  /// ```
  static bool dismiss(String id) {
    return _manager.dismiss(id);
  }

  /// Ferme tous les Toasts visibles et supprime ceux encore en attente.
  ///
  /// Les Toasts visibles conservent leur animation normale de fermeture.
  static void dismissAll() {
    _manager.dismissAll();
  }

  // ===========================================================================
  // INTERNAL OVERLAY
  // ===========================================================================

  /// Affiche une entrée gérée par le manager.
  ///
  /// Cette méthode est appelée aussi bien pour un Toast immédiat
  /// que pour un Toast provenant de la file d'attente.
  static void _showEntry(
    GlassToastEntry entry,
  ) {
    final GlassToastVisuals visuals =
        GlassToastVisuals.resolve(
      type: entry.type,
      glass: entry.glass,
      style: entry.style,
      backgroundColor: entry.backgroundColor,
    );

    late final OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (BuildContext _) {
        return GlassToast(
          glass: entry.glass,
          title: entry.title,
          message: entry.message,
          icon: visuals.icon,
          statusColor: visuals.statusColor,
          duration: entry.duration,
          position: entry.position,
          style: visuals.style,
          backgroundColor: visuals.backgroundColor,
          backgroundOpacity: entry.backgroundOpacity,
          width: entry.width,
          maxWidth: entry.maxWidth,
          showIcon: entry.showIcon,
          showCloseButton: entry.showCloseButton,
          showProgress: entry.showProgress,
          persistent: entry.persistent,
          action: entry.action,
          onTap: entry.onTap,
          onDismiss: entry.onDismiss,
          controller: entry.controller,
          onOverlayDismiss: () {
            // -----------------------------------------------------------------
            // OVERLAY
            // -----------------------------------------------------------------

            if (overlayEntry.mounted) {
              overlayEntry.remove();
            }

            // -----------------------------------------------------------------
            // MANAGER
            // -----------------------------------------------------------------
            //
            // Une fois l'OverlayEntry retirée, le manager libère le slot
            // et affiche automatiquement le prochain Toast en attente.

            _manager.handleDismissed(
              entry.id,
              showEntry: _showEntry,
            );
          },
        );
      },
    );

    entry.overlayState.insert(overlayEntry);
  }
}