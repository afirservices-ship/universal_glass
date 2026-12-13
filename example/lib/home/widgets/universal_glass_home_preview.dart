import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';
import 'package:universal_glass_example/previews/form/afir_button.dart';


/// ============================================================================
/// UNIVERSAL GLASS BUTTON PREVIEW
/// Widget intégrable dans HomePage. Pas de Scaffold.
/// ============================================================================

class UniversalGlassHomePreview extends ConsumerWidget {
  const UniversalGlassHomePreview({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GlassLayoutContext glass = GlassLayoutScope.of(
      context,
    ); // <- RECUP CONTEXTE

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Universal Glass Button',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Test de tous les états et styles',
          style: TextStyle(
            color: glass.palette.textSecondary.withValues(alpha: 0.7),
            fontSize: 13,
          ), // <- COULEUR DU CONTEXTE
        ),
        const SizedBox(height: 24),

        // ==================================================================
        // 1. STYLES DE BASE
        // ==================================================================
        _sectionTitle(glass, 'Styles de base'),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 12,
         children: [
  UniversalGlassButton(
    buttonId: 'btn_transparent',
    width: 150,
    height: 48,
    effects: glass.effects,
    shape: GlassShapeType.squareRounded,
    style: GlassStyle.transparentAqua,
    label: 'Transparent',
    icon: Icons.blur_on,
    simpleOnTap: () {
      UniversalGlassToast.show(
        context,
        title: 'Transparent',
        message: 'Toast avec une surface transparente.',
        style: GlassStyle.transparentAqua,
      );
    },
  ),

AfirButton(
  label: 'Custom',
  style: GlassStyle.transparentAqua, // force aqua même si profil est classic
  shape: GlassShapeType.pill,
  borderRadius: 12.0,
  backgroundColor: Colors.red,
  onTap: () {},
),

  UniversalGlassButton(
    buttonId: 'btn_solid',
    width: 150,
    height: 48,
    effects: glass.effects,
    shape: GlassShapeType.squareRounded,
    style: GlassStyle.solidAqua,
    label: 'Solid Aqua',
    icon: Icons.water_drop,
    simpleOnTap: () {
      UniversalGlassToast.show(
        context,
        title: 'Solid Aqua',
        message: 'Toast avec une surface Aqua solide.',
        style: GlassStyle.solidAqua,
      );
    },
  ),

  UniversalGlassButton(
    buttonId: 'btn_opaque',
    width: 150,
    height: 48,
    effects: glass.effects,
    shape: GlassShapeType.squareRounded,
    style: GlassStyle.opaqueHeavy,
    label: 'Opaque',
    icon: Icons.layers,
    simpleOnTap: () {
      UniversalGlassToast.show(
        context,
        title: 'Opaque',
        message: 'Toast avec une surface fortement opaque.',
        style: GlassStyle.opaqueHeavy,
        backgroundOpacity: 0.96,
      );
    },
  ),

  UniversalGlassButton(
    buttonId: 'btn_gradient',
    width: 150,
    height: 48,
    effects: glass.effects,
    shape: GlassShapeType.squareRounded,
    style: GlassStyle.gradientOpaque,
    label: 'Gradient',
    icon: Icons.gradient,
    iconColor: const Color(0xFFFF5252),
    simpleOnTap: () {
      UniversalGlassToast.show(
        context,
        title: 'Gradient',
        message: 'Toast avec une surface en gradient.',
        style: GlassStyle.gradientOpaque,
      );
    },
  ),

  UniversalGlassButton(
  buttonId: 'action',
  height: 48,
  width: 190,
  effects: glass.effects,
  shape: GlassShapeType.pill,
  label: 'Action',
  icon: Icons.ac_unit,
  simpleOnTap: () {
    UniversalGlassToast.show(
      context,
      title: 'Action',
      message: 'Action exécutée avec succès.',
      type: GlassToastType.success,
       backgroundColor: Colors.blue,
      duration: const Duration(seconds: 4),
      showCloseButton: true,
      showProgress: true,
    );
  },
  tooltipTitle: 'Action',
  tooltipBody: 'Description de l’action. Exemple de tooltip.',
  showTooltip: true,
),

  GlassButton(
    effects: glass.effects,
    shape: GlassShapeType.squareRounded,
    label: 'Enregistrer',
    onTap: () {
      UniversalGlassToast.show(
  context,
  title: 'Document supprimé',
  message: 'Le document a été placé dans la corbeille.',
  type: GlassToastType.success,
  duration: const Duration(seconds: 5),
  action: GlassToastAction(
    label: 'ANNULER',
    onPressed: () {
      debugPrint('Restauration du document');
    },
  ),
);
    },
    tooltipTitle: 'Enregistrer',
    tooltipBody: 'Enregistre les modifications.',
    tooltipPosition: GlassTooltipPosition.bottom,
  ),
],
        ),
        const SizedBox(height: 28),

        // ==================================================================
        // 2. ÉTAT ACTIF
        // ==================================================================
        _sectionTitle(glass, 'État Actif / Toggle'),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            UniversalGlassButton(
              buttonId: 'btn_active_1',
              width: 130,
              height: 46,
              effects: glass.effects,
              shape: GlassShapeType.pillHorizontal,
              style: GlassStyle.transparentAqua,
              defaultActive: true,
              label: 'Actif',
              icon: Icons.check_circle,
              simpleOnTap: () => ref
                  .read(glassButtonProvider.notifier)
                  .toggleActive('btn_active_1'),
            ),
            UniversalGlassButton(
              buttonId: 'btn_active_2',
              width: 130,
              height: 46,
              effects: glass.effects,
              shape: GlassShapeType.pillHorizontal,
              style: GlassStyle.transparentAqua,
              label: 'Toggle',
              icon: Icons.toggle_on,
              simpleOnTap: () => ref
                  .read(glassButtonProvider.notifier)
                  .toggleActive('btn_active_2'),
            ),
          ],
        ),
        const SizedBox(height: 28),

        // ==================================================================
        // 3. LOADING
        // ==================================================================
        _sectionTitle(glass, 'Loading Asynchrone'),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            UniversalGlassButton(
              buttonId: 'btn_loading_left',
              width: 170,
              height: 48,
              effects: glass.effects,
              shape: GlassShapeType.squareRounded,
              style: GlassStyle.solidAqua,
              label: 'Loading Gauche',
              icon: Icons.download,
              spinnerPosition: SpinnerPosition.left,
              iconColor: const Color(0xFF4DD0E1),
              futureOnTap: () async {
                // <- ENLEVE (ref)
                await Future.delayed(const Duration(seconds: 2));
                if (context.mounted) _toast(context, 'Terminé !');
              },
            ),
            UniversalGlassButton(
              buttonId: 'btn_loading_right',
              width: 170,
              height: 48,
              effects: glass.effects,
              shape: GlassShapeType.squareRounded,
              style: GlassStyle.solidAqua,
              label: 'Loading Droite',
              icon: Icons.upload,
              spinnerPosition: SpinnerPosition.right,
              iconColor: const Color(0xFFFF5252),
              futureOnTap: () async {
                // <- ENLEVE (ref)
                await Future.delayed(const Duration(seconds: 2));
                if (context.mounted) _toast(context, 'Upload OK');
              },
            ),
          ],
        ),
        const SizedBox(height: 28),

        // ==================================================================
        // 4. ICONE SEUL
        // ==================================================================
        _sectionTitle(glass, 'Icône Seul'),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            UniversalGlassButton(
              buttonId: 'btn_icon_1',
              height: 52,
              width: 52,
              effects: glass.effects,
              shape: GlassShapeType.circle,
              style: GlassStyle.transparentAqua,
              icon: Icons.favorite,
              iconColor: Colors.redAccent,
              simpleOnTap: () => _toast(context, 'Like'),
            ),
            UniversalGlassButton(
              buttonId: 'btn_icon_2',
              height: 52,
              width: 52,
              effects: glass.effects,
              shape: GlassShapeType.circle,
              style: GlassStyle.solidAqua,
              icon: Icons.share,
              iconColor: Colors.white,
              simpleOnTap: () => _toast(context, 'Share'),
            ),
            UniversalGlassButton(
              buttonId: 'btn_icon_3',
              height: 52,
              width: 52,
              effects: glass.effects,
              shape: GlassShapeType.circle,
              style: GlassStyle.opaqueMat,
              icon: Icons.settings,
              iconColor: Colors.white,
              simpleOnTap: () => _toast(context, 'Settings'),
            ),
          ],
        ),
        const SizedBox(height: 28),

        // ==================================================================
        // 5. DESACTIVE
        // ==================================================================
        _sectionTitle(glass, 'Désactivé'),
        const SizedBox(height: 14),
        UniversalGlassButton(
          buttonId: 'btn_disabled',
          width: 200,
          height: 48,
          effects: glass.effects,
          shape: GlassShapeType.squareRounded,
          style: GlassStyle.transparentAqua,
          enabled: false,
          label: 'Désactivé',
          icon: Icons.block,
          simpleOnTap: () {},
        ),
        const SizedBox(height: 40),

        GlassGrid(
          children: [
            GlassCard(title: 'Carte 1', child: const Text('Contenu 1')),
            GlassCard(title: 'Carte 2', child: const Text('Contenu 2')),
            GlassCard(title: 'Carte 3', child: const Text('Contenu 3')),
            GlassCard(title: 'Carte 4', child: const Text('Contenu 4')),
          ],
        ),
 const SizedBox(height: 28),
 GlassCard(
  image: 'assets/images/home/glass_components.jpeg',
  imagePosition: GlassCardImagePosition.left,
  title: 'Universal Glass',
  icon: Icons.computer_outlined,
  subtitle: "Une bibliothèque d'interface moderne.",
  config: const GlassCardConfig(
    minHeight: 180,
    padding: EdgeInsets.all(20),
    backgroundImageOpacity: 0.65,
    backgroundOverlayColor: Colors.black,
    backgroundOverlayOpacity: 0.35,
    
  ),
  onTap:() {
    
  },
  showChevron: true,
),
 const SizedBox(height: 28),
 GlassCard(
  image: 'assets/images/home/glass_components.jpeg',
  imagePosition: GlassCardImagePosition.background,
  title: 'Composants',
  subtitle: 'Découvrez les composants Universal Glass.',

  icon: Icons.abc_sharp,
  showChevron: true,
  onTap: () {
    debugPrint('Composants');
  },
  config: const GlassCardConfig(
    imageWidth: 220,
     borderRadius: 20,
    padding: EdgeInsets.all(16),
    minHeight: 250,
  ),
),
const SizedBox(height: 28),
GenericCard(
  imageUrl: 'https://example.com/article.jpg',
  title: 'Mon article',
  subtitle: 'Description de mon article',
  category: 'Culture',
  height: 200,
  effects: CardEffectsPreset.standard,
  onTap: () {
    debugPrint('Article sélectionné');
  },
)
      ],
    );
    //assets/images/home/glass_components.jpeg
  }

  Widget _sectionTitle(GlassLayoutContext glass, String title) => Text(
    // <- AJOUT glass en param
    title,
    style: TextStyle(
      color: glass.palette.textPrimary,
      fontSize: 15,
      fontWeight: FontWeight.w700,
    ), // <- COULEUR DU CONTEXTE
  );

  void _toast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: const Color(0xFF4DD0E1),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 800),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
