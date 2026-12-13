import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';

class GlassDialogPreviewPage extends ConsumerStatefulWidget {
  const GlassDialogPreviewPage({super.key});

  @override
  ConsumerState<GlassDialogPreviewPage> createState() =>
      _GlassDialogPreviewPageState();
}

class _GlassDialogPreviewPageState
    extends ConsumerState<GlassDialogPreviewPage> {
  // ===========================================================================
  // CONFIGURATION LOCALE DE LA GRILLE
  // ===========================================================================

  /// Nombre de colonnes desktop pour la grille de CET écran uniquement.
  int _desktopColumns = 2;

  /// Nombre de colonnes tablette pour la grille de CET écran uniquement.
  int _tabletColumns = 2;

  /// Nombre de colonnes mobile pour la grille de CET écran uniquement.
  int _mobileColumns = 1;

  // ===========================================================================
  // DIALOGUE SIMPLE
  // ===========================================================================

  void _showBasicDialog(BuildContext dialogContext) {
    GlassDialog.show<void>(
      context: dialogContext,
      title: 'Glass Dialog',
      subtitle: 'Dialogue standard Universal Glass',
      icon: Icons.info_outline_rounded,
      content: const GlassText(
        'Ce dialogue est construit avec le composant GlassDialog '
        'du package Universal Glass.',
      ),
      actions: [
        GlassAction.dialog(
          label: 'Fermer',
          onPressed: () {
            Navigator.of(dialogContext).pop();
          },
        ),
      ],
    );
  }

  // ===========================================================================
  // DIALOGUE DE CONFIRMATION
  // ===========================================================================

  void _showConfirmationDialog(BuildContext dialogContext) {
    GlassDialog.show<bool>(
      context: dialogContext,
      title: 'Confirmation',
      subtitle: 'Action nécessitant une confirmation',
      icon: Icons.warning_amber_rounded,
      content: const GlassText(
        'Voulez-vous réellement effectuer cette opération ? '
        'Cette action peut être irréversible.',
      ),
      actions: [
        GlassAction.dialog(
          label: 'Annuler',
          onPressed: () {
            Navigator.of(dialogContext).pop(false);
          },
        ),
        GlassAction.async(
          label: 'Confirmer',
          loadingLabel: 'Validation...',
          icon: const Icon(Icons.check_rounded),
          isPrimary: true,
          onTap: () async {
            await Future.delayed(
              const Duration(seconds: 2),
            );

            if (context.mounted) {
              Navigator.of(dialogContext).pop(true);
            }
          },
        ),
      ],
    );
  }

  // ===========================================================================
  // DIALOGUE DESTRUCTIF
  // ===========================================================================

  void _showDestructiveDialog(BuildContext dialogContext) {
    GlassDialog.show<void>(
      context: dialogContext,
      title: 'Supprimer',
      subtitle: 'Action destructive',
      icon: Icons.delete_outline_rounded,
      content: const GlassText(
        'Cette opération supprimera définitivement les données '
        'sélectionnées.',
      ),
      actions: [
        GlassAction.dialog(
          label: 'Annuler',
          onPressed: () {
            Navigator.of(dialogContext).pop();
          },
        ),
        GlassAction.async(
          label: 'Supprimer',
          loadingLabel: 'Suppression...',
          icon: const Icon(Icons.delete_outline_rounded),
          isPrimary: true,
          isDestructive: true,
          onTap: () async {
            await Future.delayed(
              const Duration(seconds: 2),
            );

            if (context.mounted) {
              Navigator.of(dialogContext).pop();
            }
          },
        ),
      ],
    );
  }

  // ===========================================================================
  // DIALOGUE PERSONNALISÉ
  // ===========================================================================

  void _showCustomDialog(
    BuildContext dialogContext,
    GlassLayoutContext glass,
  ) {
    final GlassEffects effects = glass.effects.copyWith(
      blur: 20.0,
      surfaceOpacity: 0.96,
    );

    GlassDialog.show<void>(
      context: dialogContext,
      title: 'Dialog personnalisé',
      subtitle: 'GlassEffects personnalisé',
      icon: Icons.tune_rounded,
      style: glass.effectiveGlassStyle,
      effects: effects,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassText(
            'Personnalisation',
            fontSize: glass.fontSize(17.0),
            fontWeight: FontWeight.w600,
          ),
          SizedBox(height: glass.spacing(10.0)),
          const GlassSubText(
            'Le dialogue reprend automatiquement le thème et la '
            'palette Universal Glass.',
          ),
        ],
      ),
      actions: [
        GlassAction.async(
          label: 'Fermer',
          loadingLabel: 'Fermeture...',
          spinnerPosition: SpinnerPosition.left,
          onTap: () async {
            await Future.delayed(
              const Duration(milliseconds: 800),
            );

            if (context.mounted) {
              Navigator.of(dialogContext).pop();
            }
          },
        ),
      ],
    );
  }

  // ===========================================================================
  // TOAST — INFO
  // ===========================================================================

  void _showInfoToast(
    BuildContext toastContext,
    GlassLayoutContext glass,
  ) {
    UniversalGlassToast.show(
      toastContext,
      layoutOverride: glass,
      title: 'Information',
      message: 'Les données ont été synchronisées avec succès.',
      type: GlassToastType.info,
    );
  }

  // ===========================================================================
  // TOAST — SUCCESS
  // ===========================================================================

  void _showSuccessToast(
    BuildContext toastContext,
    GlassLayoutContext glass,
  ) {
    UniversalGlassToast.show(
      toastContext,
      layoutOverride: glass,
      title: 'Succès',
      message: 'Votre opération a été effectuée avec succès.',
      type: GlassToastType.success,
      showCloseButton: true,
      showProgress: true,
      duration: const Duration(seconds: 5),
    );
  }

  // ===========================================================================
  // TOAST — WARNING
  // ===========================================================================

  void _showWarningToast(
    BuildContext toastContext,
    GlassLayoutContext glass,
  ) {
    UniversalGlassToast.show(
      toastContext,
      layoutOverride: glass,
      title: 'Attention',
      message: 'Cette opération nécessite votre attention.',
      type: GlassToastType.warning,
      showProgress: true,
      duration: const Duration(seconds: 5),
    );
  }

  // ===========================================================================
  // TOAST — ERROR
  // ===========================================================================

  void _showErrorToast(
    BuildContext toastContext,
    GlassLayoutContext glass,
  ) {
    UniversalGlassToast.show(
      toastContext,
      layoutOverride: glass,
      title: 'Erreur',
      message: 'Impossible de terminer cette opération.',
      type: GlassToastType.error,
      showCloseButton: true,
      persistent: true,
    );
  }

  // ===========================================================================
  // TOAST — SANS ICÔNE
  // ===========================================================================

  void _showToastWithoutIcon(
    BuildContext toastContext,
    GlassLayoutContext glass,
  ) {
    UniversalGlassToast.show(
      toastContext,
      layoutOverride: glass,
      title: 'Sans icône',
      message: 'L’identité du Toast reste visible sans son icône.',
      type: GlassToastType.info,
      showIcon: false,
    );
  }

  // ===========================================================================
  // TOAST — AVEC ACTION
  // ===========================================================================

  void _showToastWithAction(
    BuildContext toastContext,
    GlassLayoutContext glass,
  ) {
    UniversalGlassToast.show(
      toastContext,
      layoutOverride: glass,
      title: 'Document supprimé',
      message: 'Le document a été placé dans la corbeille.',
      type: GlassToastType.success,
      showCloseButton: true,
      action: GlassToastAction(
        label: 'ANNULER',
        onPressed: () {
          debugPrint('Restauration du document');
        },
      ),
    );
  }

  // ===========================================================================
  // TOAST — PERSISTENT
  // ===========================================================================

  void _showPersistentToast(
    BuildContext toastContext,
    GlassLayoutContext glass,
  ) {
    final GlassToastController controller =
        UniversalGlassToast.show(
      toastContext,
      layoutOverride: glass,
      title: 'Traitement',
      message: 'Ce Toast est contrôlé manuellement.',
      type: GlassToastType.info,
      persistent: true,
      showCloseButton: true,
    );

    debugPrint(
      'Toast créé : ${controller.id}',
    );
  }

  // ===========================================================================
  // TOAST — DISMISS PAR ID
  // ===========================================================================

  void _showToastForIdDismiss(
    BuildContext toastContext,
    GlassLayoutContext glass,
  ) {
    final GlassToastController controller =
        UniversalGlassToast.show(
      toastContext,
      layoutOverride: glass,
      title: 'Dismiss par ID',
      message: 'Ce Toast sera fermé automatiquement dans 4 secondes.',
      type: GlassToastType.warning,
      persistent: true,
      showCloseButton: true,
    );

    Future<void>.delayed(
      const Duration(seconds: 4),
      () {
        if (!controller.isDismissed) {
          UniversalGlassToast.dismiss(
            controller.id,
          );
        }
      },
    );
  }

  // ===========================================================================
  // TOAST — FILE D'ATTENTE
  // ===========================================================================

  void _showToastQueue(
    BuildContext toastContext,
    GlassLayoutContext glass,
  ) {
    for (int i = 1; i <= 6; i++) {
      final GlassToastType type = switch (i % 4) {
        0 => GlassToastType.info,
        1 => GlassToastType.success,
        2 => GlassToastType.warning,
        _ => GlassToastType.error,
      };

      UniversalGlassToast.show(
        toastContext,
        layoutOverride: glass,
        title: 'Toast $i',
        message: 'Test de la file d’attente — Toast numéro $i.',
        type: type,
        duration: const Duration(seconds: 4),
        showCloseButton: true,
        showProgress: true,
      );
    }
  }

  // ===========================================================================
  // TOAST — FILE RAPIDE
  // ===========================================================================

  void _showQuickQueue(
    BuildContext toastContext,
    GlassLayoutContext glass,
  ) {
    for (int i = 1; i <= 10; i++) {
      UniversalGlassToast.show(
        toastContext,
        layoutOverride: glass,
        message: 'Toast en file #$i',
        type: GlassToastType.info,
        duration: const Duration(seconds: 2),
      );
    }
  }

  // ===========================================================================
  // TOAST — DISMISS ALL
  // ===========================================================================

  void _dismissAllToasts() {
    UniversalGlassToast.dismissAll();
  }

  // ===========================================================================
  // COMPTEUR DES TOASTS
  // ===========================================================================

  Widget _buildToastCounter(GlassLayoutContext glass) {
    return Wrap(
      spacing: glass.spacing(8.0),
      runSpacing: glass.spacing(8.0),
      children: [
        Chip(
          avatar: const Icon(
            Icons.visibility_outlined,
            size: 16.0,
          ),
          label: Text(
            'Visibles : ${UniversalGlassToast.visibleCount}',
          ),
        ),
        Chip(
          avatar: const Icon(
            Icons.queue_outlined,
            size: 16.0,
          ),
          label: Text(
            'En attente : ${UniversalGlassToast.queuedCount}',
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // SÉLECTEUR DE COLONNES
  // ===========================================================================

  Widget _buildColumnSelector(GlassLayoutContext glass) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GlassText(
          'Configuration de la grille',
          fontSize: glass.fontSize(15.0),
          fontWeight: FontWeight.w600,
        ),
        SizedBox(height: glass.spacing(6.0)),
        const GlassSubText(
          'Configuration locale à cette page uniquement. '
          'Elle ne modifie aucune autre GlassResponsiveGrid.',
        ),
        SizedBox(height: glass.spacing(16.0)),
        _buildColumnSelectorRow(
          glass: glass,
          label: 'Desktop',
          value: _desktopColumns,
          values: const [2, 3, 4, 5, 6, 7, 8],
          onChanged: (int value) {
            setState(() {
              _desktopColumns = value;
            });
          },
        ),
        SizedBox(height: glass.spacing(12.0)),
        _buildColumnSelectorRow(
          glass: glass,
          label: 'Tablette',
          value: _tabletColumns,
          values: const [1, 2, 3, 4],
          onChanged: (int value) {
            setState(() {
              _tabletColumns = value;
            });
          },
        ),
        SizedBox(height: glass.spacing(12.0)),
        _buildColumnSelectorRow(
          glass: glass,
          label: 'Mobile',
          value: _mobileColumns,
          values: const [1, 2, 3],
          onChanged: (int value) {
            setState(() {
              _mobileColumns = value;
            });
          },
        ),
      ],
    );
  }

  // ===========================================================================
  // LIGNE DU SÉLECTEUR
  // ===========================================================================

  Widget _buildColumnSelectorRow({
    required GlassLayoutContext glass,
    required String label,
    required int value,
    required List<int> values,
    required ValueChanged<int> onChanged,
  }) {
    return Wrap(
      spacing: glass.spacing(8.0),
      runSpacing: glass.spacing(8.0),
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: glass.size(80.0),
          child: GlassSubText(
            label,
            fontSize: glass.fontSize(13.0),
          ),
        ),
        for (final int columnCount in values)
          ChoiceChip(
            label: Text('$columnCount'),
            selected: value == columnCount,
            onSelected: (bool selected) {
              if (!selected) {
                return;
              }

              onChanged(columnCount);
            },
          ),
      ],
    );
  }

  // ===========================================================================
  // HEADER DE LA PAGE
  // ===========================================================================

  Widget _buildPageHeader(GlassLayoutContext glass) {
    return const GlassSectionHeader(
      title: 'Glass Dialog',
      subtitle: 'Testez les dialogues, actions et variantes destructives.',
      icon: Icons.chat_bubble_outline_rounded,
    );
  }

  // ===========================================================================
  // SECTION TOAST
  // ===========================================================================

  Widget _buildToastSection(GlassLayoutContext glass) {
    return GlassSurfaceContainer(
      role: GlassSurfaceRole.card,
      style: glass.effectiveGlassStyle,
      effects: glass.effects,
      borderRadius: BorderRadius.circular(
        glass.radius(glass.theme.borderRadius),
      ),
      padding: EdgeInsets.all(
        glass.spacing(20.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassText(
            'Glass Toast',
            fontSize: glass.fontSize(17.0),
            fontWeight: FontWeight.w600,
          ),
          SizedBox(height: glass.spacing(8.0)),
          const GlassSubText(
            'Testez les différents types de Toasts, les actions, '
            'le contrôle manuel et la file d’attente.',
          ),
          SizedBox(height: glass.spacing(16.0)),
          _buildToastCounter(glass),
          SizedBox(height: glass.spacing(16.0)),
          Wrap(
            spacing: glass.spacing(10.0),
            runSpacing: glass.spacing(10.0),
            children: [
              FilledButton.icon(
                onPressed: () {
                  _showInfoToast(context, glass);
                },
                icon: const Icon(
                  Icons.info_outline_rounded,
                ),
                label: const Text('Info'),
              ),
              FilledButton.icon(
                onPressed: () {
                  _showSuccessToast(context, glass);
                },
                icon: const Icon(
                  Icons.check_circle_outline_rounded,
                ),
                label: const Text('Success'),
              ),
              FilledButton.icon(
                onPressed: () {
                  _showWarningToast(context, glass);
                },
                icon: const Icon(
                  Icons.warning_amber_rounded,
                ),
                label: const Text('Warning'),
              ),
              FilledButton.icon(
                onPressed: () {
                  _showErrorToast(context, glass);
                },
                icon: const Icon(
                  Icons.error_outline_rounded,
                ),
                label: const Text('Error'),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  _showToastWithoutIcon(context, glass);
                },
                icon: const Icon(
                  Icons.visibility_off_outlined,
                ),
                label: const Text('Sans icône'),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  _showToastWithAction(context, glass);
                },
                icon: const Icon(
                  Icons.touch_app_outlined,
                ),
                label: const Text('Avec action'),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  _showPersistentToast(context, glass);
                },
                icon: const Icon(
                  Icons.push_pin_outlined,
                ),
                label: const Text('Persistent'),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  _showToastForIdDismiss(context, glass);
                },
                icon: const Icon(
                  Icons.close_rounded,
                ),
                label: const Text('Dismiss par ID'),
              ),
            ],
          ),
          SizedBox(height: glass.spacing(16.0)),
          const Divider(),
          SizedBox(height: glass.spacing(12.0)),
          GlassText(
            'File d’attente',
            fontSize: glass.fontSize(15.0),
            fontWeight: FontWeight.w600,
          ),
          SizedBox(height: glass.spacing(6.0)),
          const GlassSubText(
            'Le manager autorise 3 Toasts visibles simultanément. '
            'Les suivants sont automatiquement placés en attente.',
          ),
          SizedBox(height: glass.spacing(12.0)),
          Wrap(
            spacing: glass.spacing(10.0),
            runSpacing: glass.spacing(10.0),
            children: [
              FilledButton.icon(
                onPressed: () {
                  _showToastQueue(context, glass);
                },
                icon: const Icon(
                  Icons.queue_play_next_rounded,
                ),
                label: const Text('6 Toasts'),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  _showQuickQueue(context, glass);
                },
                icon: const Icon(
                  Icons.bolt_rounded,
                ),
                label: const Text('10 Toasts rapides'),
              ),
              OutlinedButton.icon(
                onPressed: _dismissAllToasts,
                icon: const Icon(
                  Icons.clear_all_rounded,
                ),
                label: const Text('Dismiss All'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // BODY DE LA PAGE
  // ===========================================================================

  Widget _buildPageBody(
    BuildContext dialogContext,
    GlassLayoutContext glass,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildColumnSelector(glass),
        SizedBox(height: glass.spacing(20.0)),
        GlassResponsiveGrid(
          spacing: glass.spacing(20.0),
          runSpacing: glass.spacing(20.0),
          mobileColumns: _mobileColumns,
          tabletColumns: _tabletColumns,
          desktopColumns: _desktopColumns,
          itemWidth: GlassGridItemWidth.fill,
          expandItems: true,
          children: [
            // =================================================================
            // DIALOGUES
            // =================================================================

            GlassSurfaceContainer(
              role: GlassSurfaceRole.card,
              style: glass.effectiveGlassStyle,
              effects: glass.effects,
              borderRadius: BorderRadius.circular(
                glass.radius(glass.theme.borderRadius),
              ),
              padding: EdgeInsets.all(
                glass.spacing(20.0),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlassText(
                    'Dialogues',
                    fontSize: glass.fontSize(17.0),
                    fontWeight: FontWeight.w600,
                  ),
                  SizedBox(height: glass.spacing(8.0)),
                  const GlassSubText(
                    'Chaque bouton ouvre une variante différente '
                    'de GlassDialog.',
                  ),
                  SizedBox(height: glass.spacing(20.0)),
                  Wrap(
                    spacing: glass.spacing(12.0),
                    runSpacing: glass.spacing(12.0),
                    children: [
                      FilledButton.icon(
                        onPressed: () {
                          _showBasicDialog(dialogContext);
                        },
                        icon: const Icon(
                          Icons.info_outline_rounded,
                        ),
                        label: const Text('Dialogue simple'),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () {
                          _showConfirmationDialog(dialogContext);
                        },
                        icon: const Icon(
                          Icons.help_outline_rounded,
                        ),
                        label: const Text('Confirmation'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          _showDestructiveDialog(dialogContext);
                        },
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                        ),
                        label: const Text('Destructif'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          _showCustomDialog(
                            dialogContext,
                            glass,
                          );
                        },
                        icon: const Icon(
                          Icons.tune_rounded,
                        ),
                        label: const Text('Personnalisé'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // =================================================================
            // TOASTS
            // =================================================================

            _buildToastSection(glass),

            // =================================================================
            // ACTIONS
            // =================================================================

            GlassSurfaceContainer(
              role: GlassSurfaceRole.card,
              style: glass.effectiveGlassStyle,
              effects: glass.effects,
              borderRadius: BorderRadius.circular(
                glass.radius(glass.theme.borderRadius),
              ),
              padding: EdgeInsets.all(
                glass.spacing(20.0),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlassText(
                    'Actions',
                    fontSize: glass.fontSize(17.0),
                    fontWeight: FontWeight.w600,
                  ),
                  SizedBox(height: glass.spacing(12.0)),
                  const GlassSubText(
                    'GlassDialogAction permet de gérer les actions '
                    'principales, secondaires et destructives.',
                  ),
                ],
              ),
            ),

            // =================================================================
            // API
            // =================================================================

            GlassSurfaceContainer(
              role: GlassSurfaceRole.card,
              style: glass.effectiveGlassStyle,
              effects: glass.effects,
              borderRadius: BorderRadius.circular(
                glass.radius(glass.theme.borderRadius),
              ),
              padding: EdgeInsets.all(
                glass.spacing(20.0),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlassText(
                    'API utilisée',
                    fontSize: glass.fontSize(17.0),
                    fontWeight: FontWeight.w600,
                  ),
                  SizedBox(height: glass.spacing(12.0)),
                  const GlassSubText(
                    'GlassDialog • '
                    'GlassDialogAction • '
                    'UniversalGlassToast • '
                    'GlassToastController • '
                    'GlassToastAction • '
                    'GlassSurfaceContainer • '
                    'GlassEffects • '
                    'GlassSectionHeader • '
                    'GlassResponsiveGrid • '
                    'GlassSectionLayout',
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ===========================================================================
  // FOOTER DE LA PAGE
  // ===========================================================================

  Widget _buildPageFooter(GlassLayoutContext glass) {
    return Row(
      children: [
        Icon(
          Icons.layers_outlined,
          size: glass.size(18.0),
          color: glass.palette.textSecondary,
        ),
        SizedBox(width: glass.spacing(8.0)),
        Expanded(
          child: GlassSubText(
            'GlassSectionLayout — structure Header / Body / Footer',
            fontSize: glass.fontSize(12.0),
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    final GlassThemeState theme = ref.watch(
      glassThemeProvider,
    );

    return GlassScaffold(
      title: 'Glass Dialog',
      subtitle: 'DIALOG PREVIEW',
      showLogo: true,
      showBackButton: true,
      blur: theme.effectiveBlur,
      noise: theme.effectiveNoise,
      hideNavigation: true,
      maxWidth: 1200.0,
      child: Builder(
        builder: (BuildContext dialogContext) {
          // -------------------------------------------------------------------
          // IMPORTANT
          //
          // Ce contexte est sous GlassLayoutScope.
          //
          // On capture le GlassLayoutContext ici et on le transmet
          // explicitement aux composants rendus dans l'Overlay.
          // -------------------------------------------------------------------

          final GlassLayoutContext glass =
              GlassLayoutScope.of(dialogContext);

          final bool compact =
              glass.isSmallMobile || glass.isMobile;

          final double horizontalPadding =
              compact ? 12.0 : 24.0;

          return SingleChildScrollView(
            padding: EdgeInsets.only(
              top: glass.spacing(12.0),
              bottom: glass.spacing(24.0),
              left: glass.spacing(horizontalPadding),
              right: glass.spacing(horizontalPadding),
            ),
            child: GlassSurfaceContainer(
              role: GlassSurfaceRole.card,
              style: glass.effectiveGlassStyle,
              effects: glass.effects,
              borderRadius: BorderRadius.circular(
                glass.radius(
                  glass.theme.borderRadius,
                ),
              ),
              padding: EdgeInsets.all(
                glass.spacing(
                  compact ? 14.0 : 24.0,
                ),
              ),
              child: GlassSectionLayout(
                preset: GlassSectionLayoutPreset
                    .twentyFiveFiftyTwentyFive,
                showHeaderSeparator: true,
                showFooterSeparator: true,
                separatorTopSpacing: glass.spacing(12.0),
                separatorBottomSpacing: glass.spacing(12.0),
                bodyPadding: EdgeInsets.zero,
                scrollBody: false,
                header: _buildPageHeader(glass),
                body: _buildPageBody(
                  dialogContext,
                  glass,
                ),
                footer: _buildPageFooter(glass),
              ),
            ),
          );
        },
      ),
    );
  }
}