
import 'package:flutter/material.dart';

import '../app_bar/mobile_menu/app_mobile_menu_controller.dart';

/// ============================================================================
/// APP REFRESH LISTENER
/// ============================================================================
///
/// Écoute les demandes d'actualisation émises par le menu mobile.
///
/// Le contenu est reconstruit lorsque le signal change.
///
/// Attention : reconstruire un widget ne recharge pas automatiquement les
/// données métier. Pour recharger des données, le contenu doit effectuer son
/// chargement dans le callback fourni.
/// ============================================================================
class AppRefreshListener extends StatefulWidget {
  const AppRefreshListener({
    super.key,
    required this.builder,
    this.onRefreshRequested,
  });

  /// Construit le contenu à afficher.
  final WidgetBuilder builder;

  /// Callback facultatif appelé à chaque demande d'actualisation.
  ///
  /// Utilise-le pour relancer une requête réseau, recharger une liste ou
  /// actualiser des données provenant d'une source externe.
  final VoidCallback? onRefreshRequested;

  @override
  State<AppRefreshListener> createState() => _AppRefreshListenerState();
}

class _AppRefreshListenerState extends State<AppRefreshListener> {
  late final ValueNotifier<int> _refreshSignal;

  int _lastRefreshValue = 0;

  @override
  void initState() {
    super.initState();

    _refreshSignal =
        AppMobileMenuController.instance.refreshSignal;

    _lastRefreshValue = _refreshSignal.value;
    _refreshSignal.addListener(_handleRefresh);
  }

  void _handleRefresh() {
    if (!mounted) return;

    final currentValue = _refreshSignal.value;

    if (currentValue == _lastRefreshValue) return;

    _lastRefreshValue = currentValue;

    widget.onRefreshRequested?.call();

    setState(() {});
  }

  @override
  void dispose() {
    _refreshSignal.removeListener(_handleRefresh);

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context);
  }
}

