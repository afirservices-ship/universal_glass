
import 'package:flutter/material.dart';
import 'package:universal_glass/components/menus/animations/glass_sidebar_menu_animation.dart';


import '../core/glass_menu_config.dart';
import '../core/glass_menu_item.dart';
import '../core/glass_menu_types.dart';
import 'glass_sidebar_menu_controller.dart';
import 'glass_sidebar_menu_panel.dart';

/// ============================================================================
/// GLASS SIDEBAR MENU
/// ============================================================================
///
/// Menu latéral responsive et animé du package Universal Glass.
///
/// Responsabilités :
/// - afficher le contenu principal ;
/// - synchroniser le menu avec son contrôleur externe ;
/// - gérer la visibilité du panneau ;
/// - déléguer les animations à GlassSidebarMenuAnimation ;
/// - gérer le fond sombre et les interactions extérieures.
///
/// Le rendu du panneau est délégué à [GlassSidebarMenuPanel].
class GlassSidebarMenu extends StatefulWidget {
  const GlassSidebarMenu({
    super.key,
    required this.items,
    this.config = const GlassMenuConfig(
      type: GlassMenuType.sidebar,
    ),
    this.controller,
    this.title,
    this.header,
    this.footer,
    this.onItemSelected,
    this.child,
    this.scrimColor = const Color(0x66000000),

    // -----------------------------------------------------------------------
    // SÉPARATEUR ENTRE GROUPES
    // -----------------------------------------------------------------------

    this.separatorBeforeIndex,
    this.showGroupSeparator = true,
    this.separatorColor,
    this.separatorThickness = 1.0,
    this.separatorVerticalMargin = 8.0,
    this.separatorHorizontalMargin = 16.0,
    this.separatorGlow = 0.65,
  });

  /// Éléments du menu.
  final List<GlassMenuItem> items;

  /// Configuration visuelle et comportementale.
  final GlassMenuConfig config;

  /// Contrôleur externe facultatif.
  ///
  /// Lorsqu'il est absent, le widget crée et possède son propre contrôleur.
  final GlassSidebarMenuController? controller;

  /// Titre affiché dans le panneau.
  final String? title;

  /// Contenu facultatif placé avant le titre.
  final Widget? header;

  /// Contenu facultatif placé après les éléments.
  final Widget? footer;

  /// Callback déclenché lorsqu'un élément est sélectionné.
  final ValueChanged<GlassMenuItem>? onItemSelected;

  /// Contenu principal affiché derrière le menu.
  final Widget? child;

  /// Couleur du fond affiché derrière le panneau.
  final Color scrimColor;

  /// Index du premier élément du second groupe après filtrage des éléments
  /// invisibles.
  ///
  /// Utiliser null pour désactiver le séparateur.
  final int? separatorBeforeIndex;

  /// Active ou désactive le séparateur lumineux.
  final bool showGroupSeparator;

  /// Couleur personnalisée du séparateur.
  final Color? separatorColor;

  /// Épaisseur du séparateur lumineux.
  final double separatorThickness;

  /// Marge verticale autour du séparateur.
  final double separatorVerticalMargin;

  /// Marge horizontale du séparateur.
  final double separatorHorizontalMargin;

  /// Intensité de la lueur, comprise entre 0 et 1.
  final double separatorGlow;

  @override
  State<GlassSidebarMenu> createState() => _GlassSidebarMenuState();
}

class _GlassSidebarMenuState extends State<GlassSidebarMenu>
    with SingleTickerProviderStateMixin {
  late GlassSidebarMenuAnimation _animation;

  late GlassSidebarMenuController _controller;
  late bool _ownsController;

  /// Le panneau reste monté jusqu'à la fin de sa fermeture.
  bool _isPanelVisible = false;


@override
void initState() {
  super.initState();

  // 1. Initialiser le contrôleur logique.
  _controller = widget.controller ?? GlassSidebarMenuController();
  _ownsController = widget.controller == null;

  // 2. Définir la visibilité initiale.
  _isPanelVisible = _controller.isOpen;

  // 3. Créer l'animation après l'initialisation du contrôleur logique.
  _animation = _createAnimation();

  // 4. Enregistrer les écouteurs après l'initialisation des deux contrôleurs.
  _controller.addListener(_handleControllerChanged);
  _animation.controller.addStatusListener(_handleAnimationStatus);
}



  /// Crée le gestionnaire d'animation avec la configuration actuelle.
  GlassSidebarMenuAnimation _createAnimation() {
  return GlassSidebarMenuAnimation(
    vsync: this,
    side: widget.config.side,
    duration: widget.config.animationDuration,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
    enabled: widget.config.enableAnimation,
    initiallyOpen: _controller.isOpen,
  );
}

  @override
  void didUpdateWidget(covariant GlassSidebarMenu oldWidget) {
    super.didUpdateWidget(oldWidget);

    // -----------------------------------------------------------------------
    // CONTRÔLEUR EXTERNE
    // -----------------------------------------------------------------------

    if (oldWidget.controller != widget.controller) {
      _controller.removeListener(_handleControllerChanged);

      if (_ownsController) {
        _controller.dispose();
      }

      _controller = widget.controller ?? GlassSidebarMenuController();
      _ownsController = widget.controller == null;

      _controller.addListener(_handleControllerChanged);

      _synchronizeWithController();
    }

    // -----------------------------------------------------------------------
    // CONFIGURATION DE L'ANIMATION
    // -----------------------------------------------------------------------

    if (oldWidget.config.side != widget.config.side ||
        oldWidget.config.animationDuration !=
            widget.config.animationDuration ||
        oldWidget.config.enableAnimation !=
            widget.config.enableAnimation) {
      _animation.configure(
        side: widget.config.side,
        duration: widget.config.animationDuration,
        enabled: widget.config.enableAnimation,
      );

      _synchronizeWithController();
    }
  }

  /// Réagit aux changements du contrôleur logique.
  void _handleControllerChanged() {
    if (!mounted) return;

    _synchronizeWithController();
  }


/// Synchronise la visibilité et l'animation avec le contrôleur.
void _synchronizeWithController() {
  if (!mounted) return;

  final bool shouldOpen = _controller.isOpen;

  // Le panneau doit être monté avant le démarrage de son ouverture.
  if (shouldOpen && !_isPanelVisible) {
    setState(() {
      _isPanelVisible = true;
    });
  }

  // Sans animation, synchroniser immédiatement l'état visuel.
  if (!widget.config.enableAnimation) {
    _animation.setOpen(
      shouldOpen,
      animate: false,
    );

    if (!shouldOpen && _isPanelVisible) {
      setState(() {
        _isPanelVisible = false;
      });
    }

    return;
  }

  // Animer explicitement l'ouverture ou la fermeture.
  if (shouldOpen) {
    _animation.open();
  } else {
    _animation.close();
  }
}



  /// Démonte le panneau et le fond lorsque la fermeture est terminée.
  void _handleAnimationStatus(AnimationStatus status) {
    if (!mounted) return;

    if (status == AnimationStatus.dismissed && !_controller.isOpen) {
      if (_isPanelVisible) {
        setState(() {
          _isPanelVisible = false;
        });
      }
    }
  }

  /// Ferme le menu après un clic extérieur.
  void _handleScrimTap() {
    if (!widget.config.closeOnOutsideTap) return;

    _controller.close();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // -------------------------------------------------------------------
        // CONTENU PRINCIPAL
        // -------------------------------------------------------------------

        if (widget.child != null) widget.child!,

        // -------------------------------------------------------------------
        // FOND SOMBRE ANIMÉ
        // -------------------------------------------------------------------

        if (_isPanelVisible)
          Positioned.fill(
            child: FadeTransition(
              opacity: _animation.scrimOpacity,
              child: IgnorePointer(
                // Le fond ne doit plus intercepter les clics lorsque le menu
                // est fermé ou pendant la fermeture.
                ignoring: !_controller.isOpen,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.config.closeOnOutsideTap
                      ? _handleScrimTap
                      : null,
                  child: ColoredBox(
                    color: widget.scrimColor,
                  ),
                ),
              ),
            ),
          ),

        // -------------------------------------------------------------------
        // PANNEAU LATÉRAL ANIMÉ
        // -------------------------------------------------------------------

        if (_isPanelVisible)
          Positioned.fill(
            child: SlideTransition(
              position: _animation.slide,
              child: IgnorePointer(
                // Empêche les interactions avec le panneau pendant sa
                // fermeture, tout en le conservant monté pour l'animation.
                ignoring: !_controller.isOpen,
                child: GlassSidebarMenuPanel(
                  items: widget.items,
                  config: widget.config,
                  title: widget.title,
                  header: widget.header,
                  footer: widget.footer,
                  onItemSelected: widget.onItemSelected,
                  onClose: _controller.close,

                  // ---------------------------------------------------------
                  // SÉPARATEUR ENTRE GROUPES
                  // ---------------------------------------------------------

                  separatorBeforeIndex: widget.separatorBeforeIndex,
                  showGroupSeparator: widget.showGroupSeparator,
                  separatorColor: widget.separatorColor,
                  separatorThickness: widget.separatorThickness,
                  separatorVerticalMargin: widget.separatorVerticalMargin,
                  separatorHorizontalMargin: widget.separatorHorizontalMargin,
                  separatorGlow: widget.separatorGlow,
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _controller.removeListener(_handleControllerChanged);

    _animation.controller.removeStatusListener(_handleAnimationStatus);
    _animation.dispose();

    if (_ownsController) {
      _controller.dispose();
    }

    super.dispose();
  }
}
