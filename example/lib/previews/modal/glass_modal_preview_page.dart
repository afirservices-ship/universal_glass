import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';
import 'package:universal_glass_example/previews/form/afir_modal.dart';
import 'package:universal_glass_example/previews/form/afir_modal_wizard.dart';
import 'package:universal_glass_example/previews/form/afir_tooltip.dart';
import 'package:universal_glass_example/previews/modal/modal_form_content.dart';
import 'package:universal_glass_example/previews/modal/payment_form_content.dart';

class GlassModalPreviewPage extends ConsumerStatefulWidget {
  const GlassModalPreviewPage({super.key});

  @override
  ConsumerState<GlassModalPreviewPage> createState() =>
      _GlassModalPreviewPageState();
}

class _GlassModalPreviewPageState extends ConsumerState<GlassModalPreviewPage> {
  bool _showCloseButton = true;
  bool _barrierDismissible = true;

  void _showBasicModal(BuildContext modalContext) {
    AfirModal.show<void>(
      context: modalContext,
      title: 'Modal Glass',
      subtitle: 'Exemple de fenêtre modale Universal Glass',
      leading: const Icon(Icons.layers_rounded),
      showCloseButton: _showCloseButton,
      barrierDismissible: _barrierDismissible,
      child: const Padding(
        padding: EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GlassText('Bienvenue dans Universal Glass.', fontSize: 18, fontWeight: FontWeight.w600),
            SizedBox(height: 12),
            GlassSubText('Cette fenêtre utilise directement le système de surface et les effets du thème courant.'),
          ],
        ),
      ),
      actions: [
        GlassAction.modal(label: 'Fermer', icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.of(modalContext).pop()),
        GlassAction.modal(label: 'Continuer', icon: const Icon(Icons.arrow_forward_rounded), isPrimary: true, colorRole: GlassActionColor.primary, onPressed: () => Navigator.of(modalContext).pop()),
      ],
    );
  }

  void _showFormModal(BuildContext modalContext, GlassLayoutContext glass) {
    final formKey = GlobalKey<ModalFormContentState>();
    final effects = glass.effects.copyWith(blur: 18.0, surfaceOpacity: 0.96, borderRadius: 24.0);

    AfirModal.show<void>(
      context: modalContext,
      title: 'Modifier le profil',
      subtitle: 'Exemple de formulaire responsive',
      leading: const Icon(Icons.person_outline_rounded),
      effects: effects,
      style: glass.effectiveGlassStyle,
      draggable: true,
      showCloseButton: true,
      barrierDismissible: false,
      maxWidth: 760,
      maxHeight: 680,
      backgroundOpacity: 1.0,
      headerOpacity: 1.0,
      bodyOpacity: 1.0,
      footerOpacity: 1.0,
      footerColor: GlassFooterColor.dark,
      footerHeight: 70,
      footerMinHeight: 65,
      alignment: Alignment.centerRight,
      borderRadius: BorderRadius.circular(24),
      child: ModalFormContent(key: formKey),
      actions: [
        GlassAction.modal(label: 'Annuler', icon: const Icon(Icons.close),colorRole:GlassActionColor.danger, onPressed: () => Navigator.pop(modalContext)),
        GlassAction.modal(label: 'Enregistrer', icon: const Icon(Icons.check), isPrimary: true, colorRole: GlassActionColor.success, onPressed: () => Navigator.pop(modalContext)),
      ],
    );
  }

  void _showWizardModal(BuildContext modalContext, GlassLayoutContext glass) {
    AfirModalWizard.show<void>(
      context: modalContext,
      footerHeight: 70,
      title: 'Advance Sign Up Form Wizard',
      leading: const Icon(Icons.shield_rounded),
      onNext: (c) async => true,
      onPrevious: (c) async => true,
      onCancel: () => Navigator.of(modalContext).pop(),
      onConfirm: (c) async => Navigator.of(modalContext).pop(true),
      steps: [
        GlassWizardStep(title: 'Account Information', subtitle: 'Enter your first time username\npassword details', icon: Icons.lock_rounded, builder: (ctx, ctrl) => const ModalFormContent(key: ValueKey('step1'))),
        GlassWizardStep(title: 'Personal Information', subtitle: 'Enter your first time username\npassword details', icon: Icons.person_rounded, builder: (ctx, ctrl) => const ModalFormContent(key: ValueKey('step2'))),
        GlassWizardStep(title: 'Payment Information', subtitle: 'Enter your first time username\npassword details', icon: Icons.credit_card_rounded, builder: (ctx, ctrl) => const PaymentFormContent()),
        GlassWizardStep(title: 'Confirm Your Details', subtitle: 'Enter your first time username\npassword details', icon: Icons.description_rounded, builder: (ctx, ctrl) => const Padding(padding: EdgeInsets.all(8), child: GlassSubText('Vérifiez vos informations avant de confirmer.'))),
      ],
    );
  }

  void _showWizardModal4(BuildContext modalContext, GlassLayoutContext glass) {
    AfirModalWizard.show<void>(
      context: modalContext,
      title: 'Advance Sign Up Form Wizard',
      leading: const Icon(Icons.shield_rounded),
      onNext: (c) async => true,
      onPrevious: (c) async => true,
      onCancel: () => Navigator.of(modalContext).pop(),
      onConfirm: (c) async => Navigator.of(modalContext).pop(true),
      steps: [
        GlassWizardStep(title: 'Account Information', subtitle: 'Enter your first time username\npassword details', icon: Icons.lock_rounded, canNext: () => true, builder: (ctx, ctrl) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [const Expanded(child: GlassSubText('Create your account credentials.')), AfirTooltip(title: 'Account Information', body: 'Votre nom utilisateur doit être unique', maxWidth: 320, child: const Icon(Icons.info_outline_rounded, size: 20))]), const SizedBox(height: 16), const ModalFormContent(key: ValueKey('step1'))])),
        GlassWizardStep(title: 'Personal Information', subtitle: 'Enter your first time username\npassword details', icon: Icons.person_rounded, canNext: () => true, builder: (ctx, ctrl) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [const Expanded(child: GlassSubText('Enter your personal information.')), AfirTooltip(title: 'Personal Information', body: 'Vérifiez vos infos', maxWidth: 320, child: const Icon(Icons.info_outline_rounded, size: 20))]), const SizedBox(height: 16), const ModalFormContent(key: ValueKey('step2'))])),
        GlassWizardStep(title: 'Payment Information', subtitle: 'Enter your first time username\npassword details', icon: Icons.credit_card_rounded, canNext: () => true, builder: (ctx, ctrl) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [const Expanded(child: GlassSubText('Enter your payment information.')), AfirTooltip(title: 'Payment Information', body: 'Vérifiez vos infos', iconType: GlassTooltipIcon.info, maxWidth: 320, child: const Icon(Icons.info_outline_rounded, size: 20))]), const SizedBox(height: 16), const PaymentFormContent()])),
        GlassWizardStep(title: 'Confirm Your Details', subtitle: 'Enter your first time username\npassword details', icon: Icons.description_rounded, canNext: () => true, builder: (ctx, ctrl) => const Padding(padding: EdgeInsets.all(8), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: GlassSubText('Vérifiez vos informations avant de confirmer.')), SizedBox(width: 8), AfirTooltip(title: 'Confirmation', body: 'Toutes les informations peuvent être confirmées.', iconType: GlassTooltipIcon.info, maxWidth: 320, child: Icon(Icons.info_outline_rounded, size: 20))])]))),
      ],
    );
  }

  void _showCustomEffectsModal(BuildContext modalContext, GlassLayoutContext glass) {
    final effects = glass.effects.copyWith(blur: 18.0, surfaceOpacity: 0.96);
    AfirModal.show<void>(
      context: modalContext,
    
      title: 'Effets personnalisés',
      subtitle: 'Modal avec GlassEffects personnalisé',
      leading: const Icon(Icons.auto_awesome_rounded),
      effects: effects,
      style: glass.effectiveGlassStyle,
      showCloseButton: true,
      barrierDismissible: true,
      child: const Padding(
        padding: EdgeInsets.all(8),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          GlassText('GlassEffects', fontSize: 17, fontWeight: FontWeight.w600),
          SizedBox(height: 8),
          GlassSubText('Le blur, la transparence et les autres effets proviennent du système Universal Glass.'),
        ]),
      ),
      actions: _buildModalActions(modalContext),
    );
  }

  List<GlassAction> _buildModalActions(BuildContext context) {
    return [
      GlassAction.modal(label: 'Réinitialiser', icon: const Icon(Icons.refresh_rounded), onPressed: () => Navigator.of(context).pop()),
      GlassAction.modal(label: 'Valider', icon: const Icon(Icons.check_rounded), isPrimary: true, colorRole: GlassActionColor.primary, onPressed: () => Navigator.of(context).pop()),
    ];
  }

  void _showCustomEffectsModalOptionA(BuildContext modalContext, GlassLayoutContext glass) {
    final effects = glass.effects.copyWith(blur: 18.0, surfaceOpacity: 0.96);
    AfirModal.show<void>(
      context: modalContext,
      title: 'Effets personnalisés',
      subtitle: 'Modal avec GlassEffects personnalisé',
      leading: const Icon(Icons.auto_awesome_rounded),
      effects: effects,
      style: glass.effectiveGlassStyle,
      showCloseButton: true,
      barrierDismissible: true,
      child: const Padding(
        padding: EdgeInsets.all(8),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          GlassText('GlassEffects', fontSize: 17, fontWeight: FontWeight.w600),
          SizedBox(height: 8),
          GlassSubText('Le blur, la transparence et les autres effets proviennent du système Universal Glass.'),
        ]),
      ),
      actions: [
        GlassAction.async(label: 'Bouton Custom Spécifique', loadingLabel: 'Traitement...', icon: const Icon(Icons.bolt_rounded), colorRole: GlassActionColor.primary, spinnerPosition: SpinnerPosition.right, onTap: () async { await Future.delayed(const Duration(seconds: 2)); if (modalContext.mounted) Navigator.of(modalContext).pop(); }),
      ],
    );
  }

  void _showCustomEffectsModalOptionB(BuildContext modalContext, GlassLayoutContext glass) {
    final effects = glass.effects.copyWith(blur: 18.0, surfaceOpacity: 0.1);
    AfirModal.show<void>(
      context: modalContext,
      title: 'Effets personnalisés',
      subtitle: 'Modal avec GlassEffects personnalisé',
      leading: const Icon(Icons.auto_awesome_rounded),
      effects: effects,
      style: glass.effectiveGlassStyle,
      showCloseButton: true,
      barrierDismissible: true,
      footerColor: GlassFooterColor.dark,
      footerMinHeight: 64,
      alignment: Alignment.centerRight,
      child: const Padding(
        padding: EdgeInsets.all(8),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          GlassText('GlassEffects', fontSize: 17, fontWeight: FontWeight.w600),
          SizedBox(height: 8),
          GlassSubText('Le blur, la transparence et les autres effets proviennent du système Universal Glass.'),
        ]),
      ),
      actions: [
        GlassAction.async(label: 'Enregistrer les effets', loadingLabel: 'Sauvegarde...', icon: const Icon(Icons.check_circle_outline_rounded), isPrimary: true, colorRole: GlassActionColor.success, spinnerPosition: SpinnerPosition.right, onTap: () async { await Future.delayed(const Duration(seconds: 2)); if (modalContext.mounted) Navigator.of(modalContext).pop(); }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(glassThemeProvider);
    return GlassScaffold(
      title: 'Glass Modal',
      subtitle: 'MODAL PREVIEW',
      showLogo: true,
      showBackButton: true,
      blur: theme.effectiveBlur,
      noise: theme.effectiveNoise,
      hideNavigation: true,
      child: Builder(builder: (modalContext) {
        final glass = GlassLayoutScope.of(modalContext);
        final compact = glass.isSmallMobile || glass.isMobile;
        final hp = compact ? 12.0 : 24.0;
        return SingleChildScrollView(
          padding: EdgeInsets.only(top: glass.spacing(12.0), bottom: glass.spacing(24.0), left: glass.spacing(hp), right: glass.spacing(hp)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const GlassSectionHeader(title: 'Glass Modal', subtitle: 'Testez la structure Header / Body / Footer, les actions et la grille responsive.', icon: Icons.layers_rounded),
            SizedBox(height: glass.spacing(24.0)),
            GlassSurfaceContainer(
              role: GlassSurfaceRole.card,
              style: glass.effectiveGlassStyle,
              effects: glass.effects,
              borderRadius: BorderRadius.circular(glass.radius(glass.theme.borderRadius)),
              padding: EdgeInsets.all(glass.spacing(20.0)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                GlassText('Configuration', fontSize: glass.fontSize(17.0), fontWeight: FontWeight.w600),
                SizedBox(height: glass.spacing(16.0)),
                GlassPreviewSwitch(label: 'Afficher le bouton fermer', subtitle: 'Affiche le bouton de fermeture dans le Header.', value: _showCloseButton, onChanged: (v) => setState(() => _showCloseButton = v), icon: Icons.close_rounded),
                SizedBox(height: glass.spacing(12.0)),
                GlassPreviewSwitch(label: 'Fermeture en cliquant à l’extérieur', subtitle: 'Autorise la fermeture en cliquant hors du Modal.', value: _barrierDismissible, onChanged: (v) => setState(() => _barrierDismissible = v), icon: Icons.touch_app_rounded),
              ]),
            ),
            SizedBox(height: glass.spacing(24.0)),
            GlassSurfaceContainer(
              role: GlassSurfaceRole.card,
              style: glass.effectiveGlassStyle,
              effects: glass.effects,
              borderRadius: BorderRadius.circular(glass.radius(glass.theme.borderRadius)),
              padding: EdgeInsets.all(glass.spacing(20.0)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                GlassText('Prévisualisations', fontSize: glass.fontSize(17.0), fontWeight: FontWeight.w600),
                SizedBox(height: glass.spacing(16.0)),
                GlassResponsiveGrid(spacing: glass.spacing(12.0), runSpacing: glass.spacing(12.0), mobileColumns: 1, tabletColumns: 2, desktopColumns: 3, expandItems: true, itemWidth: GlassGridItemWidth.fill, children: [
                  FilledButton.icon(onPressed: () => _showBasicModal(modalContext), icon: const Icon(Icons.open_in_new_rounded), label: const Text('Modal simple')),
                  FilledButton.tonalIcon(onPressed: () => _showFormModal(modalContext, glass), icon: const Icon(Icons.edit_rounded), label: const Text('Modal formulaire')),
                  FilledButton.icon(onPressed: () => _showWizardModal(modalContext, glass), icon: const Icon(Icons.alt_route_rounded), label: const Text('Modal Wizard')),
                  FilledButton.icon(onPressed: () => _showWizardModal4(modalContext, glass), icon: const Icon(Icons.all_inclusive_rounded), label: const Text('Modal Wizard 4 etapes')),
                  OutlinedButton.icon(onPressed: () => _showCustomEffectsModal(modalContext, glass), icon: const Icon(Icons.auto_awesome_rounded), label: const Text('Effets personnalisés')),
                  OutlinedButton.icon(onPressed: () => _showCustomEffectsModalOptionA(modalContext, glass), icon: const Icon(Icons.auto_awesome_rounded), label: const Text('show Custom Button Modal')),
                  OutlinedButton.icon(onPressed: () => _showCustomEffectsModalOptionB(modalContext, glass), icon: const Icon(Icons.auto_awesome_rounded), label: const Text('show Custom Aligned Button Modal')),
                ]),
              ]),
            ),
          ]),
        );
      }),
    );
  }
}

/*
class _ArchitectureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  const _ArchitectureCard({required this.icon, required this.title, required this.description});
  @override
  Widget build(BuildContext context) {
    return GlassSurfaceContainer(
      role: GlassSurfaceRole.card,
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 24),
        const SizedBox(height: 10),
        GlassText(title, fontSize: 15, fontWeight: FontWeight.w600),
        const SizedBox(height: 6),
        GlassSubText(description),
      ]),
    );
  }
}*/