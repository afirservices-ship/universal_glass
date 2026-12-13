
import 'package:flutter/material.dart';

import '../core/glass_menu_config.dart';
import '../core/glass_menu_controller.dart';
import '../core/glass_menu_option.dart';
import '../core/glass_menu_item.dart';
import 'glass_popup_menu.dart';

/// ============================================================================
/// GLASS MENU
/// ============================================================================
///
/// Menu popup générique de Universal Glass.
///
/// Fonctionnalités :
// ignore: unintended_html_in_doc_comment
/// - options typées avec GlassMenuOption<T> ;
/// - valeur typée retournée après sélection ;
/// - déclencheur entièrement personnalisable ;
/// - configuration visuelle partagée avec le moteur popup existant ;
/// - contrôle externe facultatif ;
/// - prise en charge des options invisibles et désactivées ;
/// - notification de l'ouverture et de la fermeture du popup.
class GlassMenu<T> extends StatefulWidget {
  const GlassMenu({
    super.key,
    required this.options,
    required this.builder,
    this.config = const GlassMenuConfig(),
    this.controller,
    this.initialValue,
    this.onSelected,
    this.onOpened,
    this.onClosed,
    this.onOpenStateChanged,
  });

  /// Options proposées dans le menu.
  final List<GlassMenuOption<T>> options;

  /// Construit le déclencheur.
  ///
  /// [openMenu] ouvre le popup associé à ce déclencheur.
  final Widget Function(BuildContext context, VoidCallback openMenu) builder;

  /// Configuration visuelle et comportementale du menu.
  final GlassMenuConfig config;

  /// Contrôleur facultatif permettant de demander l'ouverture ou la fermeture.
  final GlassMenuController? controller;

  /// Valeur initialement considérée comme sélectionnée.
  final T? initialValue;

  /// Appelé lorsqu'une option est sélectionnée.
  final ValueChanged<T>? onSelected;

  /// Appelé lorsque le menu est ouvert.
  final VoidCallback? onOpened;

  /// Appelé lorsque le menu est fermé.
  final VoidCallback? onClosed;

  /// Signale chaque changement d'état réel du popup.
  ///
  /// true : popup ouvert.
  /// false : popup fermé.
  final ValueChanged<bool>? onOpenStateChanged;

  @override
  State<GlassMenu<T>> createState() => _GlassMenuState<T>();
}

class _GlassMenuState<T> extends State<GlassMenu<T>> {
  final GlobalKey _triggerKey = GlobalKey();

  bool _isOpening = false;
  bool _disposed = false;
  bool _isMenuOpen = false;

  RawDialogRoute<GlassMenuItem>? _activeRoute;
  NavigatorState? _activeNavigator;

  @override
  void initState() {
    super.initState();

    widget.controller?.addListener(_handleControllerChanged);

    if (widget.controller?.isOpen ?? false) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_disposed) {
          _openMenu();
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant GlassMenu<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_handleControllerChanged);
      widget.controller?.addListener(_handleControllerChanged);

      if (widget.controller?.isOpen ?? false) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && !_disposed) {
            _openMenu();
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    widget.controller?.removeListener(_handleControllerChanged);
    super.dispose();
  }

  void _handleControllerChanged() {
    final controller = widget.controller;

    if (controller == null || !mounted || _disposed) {
      return;
    }

    if (controller.isOpen) {
      _openMenu();
    } else {
      _closeMenu();
    }
  }

  /// Notifie les consommateurs uniquement lorsque l'état change.
  void _setMenuOpen(bool value) {
    if (_isMenuOpen == value) {
      return;
    }

    _isMenuOpen = value;

    widget.onOpenStateChanged?.call(value);

    if (value) {
      widget.onOpened?.call();
    } else {
      widget.onClosed?.call();
    }
  }

  /// Ferme uniquement la route associée à cette instance.
  void _closeMenu() {
    final route = _activeRoute;
    final navigator = _activeNavigator;

    if (route == null || navigator == null || !route.isActive) {
      return;
    }

    if (route.isCurrent) {
      navigator.removeRoute(route);
    }
  }

  /// Ouvre le menu sous le déclencheur.
  Future<void> _openMenu() async {
    if (!mounted || _disposed || _isOpening || _isMenuOpen) {
      return;
    }

    final visibleOptions = widget.options
        .where((option) => option.visible)
        .toList(growable: false);

    if (visibleOptions.isEmpty) {
      return;
    }

    final triggerContext = _triggerKey.currentContext;

    if (triggerContext == null) {
      return;
    }

    final triggerObject = triggerContext.findRenderObject();

    if (triggerObject is! RenderBox || !triggerObject.hasSize) {
      return;
    }

    final overlay = Overlay.of(context).context.findRenderObject();

    if (overlay is! RenderBox || !overlay.hasSize) {
      return;
    }

    final triggerRect = Rect.fromPoints(
      triggerObject.localToGlobal(
        Offset.zero,
        ancestor: overlay,
      ),
      triggerObject.localToGlobal(
        triggerObject.size.bottomRight(Offset.zero),
        ancestor: overlay,
      ),
    );

    final position = RelativeRect.fromRect(
      triggerRect,
      Offset.zero & overlay.size,
    );

    _isOpening = true;

    try {
      final Map<GlassMenuItem, T> valuesByItem =
          <GlassMenuItem, T>{};

      final items = visibleOptions.map((option) {
        final item = option.toMenuItem(
          onPressed: () {},
        );

        valuesByItem[item] = option.value;
        return item;
      }).toList(growable: false);

      final result = openGlassPopupMenuRoute(
        context: context,
        position: position,
        items: items,
        config: widget.config.copyWith(
          openBelowTrigger: true,
        ),
        onItemSelected: (item) {
          if (!valuesByItem.containsKey(item) || !item.isEnabled) {
            return;
          }

          widget.onSelected?.call(valuesByItem[item] as T);
        },
      );

      _activeRoute = result.route;
      _activeNavigator = Navigator.of(context);

      widget.controller?.setOpen(true);
      _setMenuOpen(true);

      await result.completed;

      if (!mounted || _disposed) {
        return;
      }

      _activeRoute = null;
      _activeNavigator = null;

      widget.controller?.setOpen(false);
      _setMenuOpen(false);
    } finally {
      _isOpening = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: _triggerKey,
      child: widget.builder(context, _openMenu),
    );
  }
}

/// ============================================================================
/// SHOW GLASS MENU
/// ============================================================================
///
/// Ouvre un menu Glass générique et retourne la valeur sélectionnée.
///
/// Renvoie null si le menu est fermé sans sélection.
Future<T?> showGlassMenu<T>({
  required BuildContext context,
  required List<GlassMenuOption<T>> options,
  GlassMenuConfig config = const GlassMenuConfig(),
  RelativeRect? position,
  ValueChanged<T>? onSelected,
}) async {
  final visibleOptions = options
      .where((option) => option.visible)
      .toList(growable: false);

  if (visibleOptions.isEmpty) {
    return null;
  }

  final triggerPosition = position ??
      RelativeRect.fromLTRB(
        MediaQuery.sizeOf(context).width / 2,
        MediaQuery.sizeOf(context).height / 2,
        MediaQuery.sizeOf(context).width / 2,
        MediaQuery.sizeOf(context).height / 2,
      );

  final Map<GlassMenuItem, T> valuesByItem =
      <GlassMenuItem, T>{};

  final items = visibleOptions.map((option) {
    final item = option.toMenuItem(
      onPressed: () {},
    );

    valuesByItem[item] = option.value;
    return item;
  }).toList(growable: false);

  T? selectedValue;
  bool hasSelection = false;

  final result = openGlassPopupMenuRoute(
    context: context,
    position: triggerPosition,
    items: items,
    config: config,
    onItemSelected: (item) {
      if (!valuesByItem.containsKey(item) || !item.isEnabled) {
        return;
      }

      selectedValue = valuesByItem[item] as T;
      hasSelection = true;
      onSelected?.call(selectedValue as T);
    },
  );

  await result.completed;

  return hasSelection ? selectedValue : null;
}

