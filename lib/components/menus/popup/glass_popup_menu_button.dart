
import 'package:flutter/material.dart';

import '../core/glass_menu_config.dart';
import '../core/glass_menu_controller.dart';
import '../core/glass_menu_item.dart';
import 'glass_popup_menu.dart';

/// ============================================================================
/// GLASS POPUP MENU BUTTON
/// ============================================================================
///
/// Bouton déclencheur d'un menu popup Glass.
///
/// Le menu peut être ouvert avec le bouton ou depuis un
/// [GlassMenuController].
///
/// Il peut être fermé par sélection, clic extérieur ou appel à
/// [GlassMenuController.close].
///
/// Le cycle de vie du contrôleur appartient au parent.
class GlassPopupMenuButton extends StatefulWidget {
  const GlassPopupMenuButton({
    super.key,
    required this.items,
    this.config = const GlassMenuConfig(),
    this.controller,
    this.child,
    this.icon = const Icon(Icons.more_vert),
    this.tooltip = 'Open menu',
    this.onItemSelected,
  });

  /// Éléments proposés dans le menu.
  final List<GlassMenuItem> items;

  /// Configuration visuelle et comportementale.
  final GlassMenuConfig config;

  /// Contrôleur facultatif.
  ///
  /// Le parent reste responsable de son cycle de vie.
  final GlassMenuController? controller;

  /// Widget personnalisé du déclencheur.
  final Widget? child;

  /// Icône utilisée lorsque [child] est absent.
  final Widget icon;

  /// Texte d'accessibilité.
  final String? tooltip;

  /// Callback de sélection.
  final ValueChanged<GlassMenuItem>? onItemSelected;

  @override
  State<GlassPopupMenuButton> createState() =>
      _GlassPopupMenuButtonState();
}

class _GlassPopupMenuButtonState extends State<GlassPopupMenuButton> {
  final GlobalKey _buttonKey = GlobalKey();

  bool _isOpening = false;
  bool _isClosingFromController = false;

  /// Route exacte du popup ouvert par cette instance.
  ModalRoute<dynamic>? _popupRoute;

  /// Navigator ayant reçu la route du popup.
  NavigatorState? _popupNavigator;

  @override
  void initState() {
    super.initState();

    widget.controller?.addListener(_handleControllerChanged);

    if (widget.controller?.isOpen ?? false) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && (widget.controller?.isOpen ?? false)) {
          _openMenu();
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant GlassPopupMenuButton oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_handleControllerChanged);
      widget.controller?.addListener(_handleControllerChanged);

      if (widget.controller?.isOpen ?? false) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && (widget.controller?.isOpen ?? false)) {
            _openMenu();
          }
        });
      }
    }
  }

  /// Réagit aux changements du contrôleur externe.
  void _handleControllerChanged() {
    if (!mounted) return;

    final GlassMenuController? controller = widget.controller;

    if (controller == null) return;

    if (controller.isOpen) {
      if (!_isOpening) {
        _openMenu();
      }

      return;
    }

    if (_isOpening && !_isClosingFromController) {
      _closeMenuFromController();
    }
  }

  /// Ferme exclusivement la route popup associée à cette instance.
  void _closeMenuFromController() {
    if (!mounted || !_isOpening || _isClosingFromController) {
      return;
    }

    final ModalRoute<dynamic>? route = _popupRoute;
    final NavigatorState? navigator = _popupNavigator;

    if (route == null || navigator == null || !navigator.mounted) {
      return;
    }

    if (!route.isActive || !route.isCurrent) {
      return;
    }

    _isClosingFromController = true;

    try {
      navigator.pop<GlassMenuItem>();
    } finally {
      _isClosingFromController = false;
    }
  }

  /// Ouvre le menu et attend sa fermeture.
  Future<void> _openMenu() async {
    if (!mounted || _isOpening) return;

    _isOpening = true;

    final GlassMenuController? controller = widget.controller;

    // Synchronise l'état lorsque l'ouverture provient du bouton.
    if (controller != null && !controller.isOpen) {
      controller.open();
    }

    try {
      final BuildContext? buttonContext = _buttonKey.currentContext;

      if (buttonContext == null || !buttonContext.mounted) {
        return;
      }

      final RenderObject? buttonObject =
          buttonContext.findRenderObject();

      if (buttonObject is! RenderBox || !buttonObject.hasSize) {
        return;
      }

      final OverlayState overlay = Overlay.of(buttonContext);
      final RenderObject? overlayObject =
          overlay.context.findRenderObject();

      if (overlayObject is! RenderBox || !overlayObject.hasSize) {
        return;
      }

      final Offset origin = buttonObject.localToGlobal(
        Offset.zero,
        ancestor: overlayObject,
      );

      final Rect buttonRect = Rect.fromLTWH(
        origin.dx,
        origin.dy,
        buttonObject.size.width,
        buttonObject.size.height,
      );

      final RelativeRect position = RelativeRect.fromRect(
        buttonRect,
        Offset.zero & overlayObject.size,
      );

      final NavigatorState navigator = Navigator.of(buttonContext);

      final GlassPopupMenuRouteResult result = openGlassPopupMenuRoute(
        context: buttonContext,
        position: position,
        items: widget.items,
        config: widget.config,
        onItemSelected: widget.onItemSelected,
      );

      _popupRoute = result.route;
      _popupNavigator = navigator;

      await result.completed;
    } finally {
      _popupRoute = null;
      _popupNavigator = null;

      if (mounted) {
        _isOpening = false;
      }

      // La fermeture par sélection, clic extérieur ou contrôleur doit
      // remettre le contrôleur dans son état fermé.
      final GlassMenuController? currentController = widget.controller;

      if (currentController != null && currentController.isOpen) {
        currentController.close();
      }
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_handleControllerChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: _buttonKey,
      tooltip: widget.tooltip,
      onPressed: _isOpening ? null : _openMenu,
      icon: widget.child ?? widget.icon,
    );
  }
}

