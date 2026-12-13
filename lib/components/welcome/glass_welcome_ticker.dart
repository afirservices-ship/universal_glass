import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:universal_glass/components/welcome/glass_welcome_models.dart';
import 'package:universal_glass/components/welcome/glass_welcome_ticker_item.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';

/// Bandeau défilant générique pour les cartes Welcome.
///
/// Le ticker est conçu pour accepter un contenu horizontalement
/// plus large que son viewport sans provoquer de [RenderFlex overflow].
///
/// Fonctionnement :
/// - un groupe d'éléments est mesuré automatiquement ;
/// - le groupe est répété autant que nécessaire ;
/// - le contenu est déplacé exactement d'une largeur de groupe ;
/// - le viewport masque le contenu excédentaire avec [ClipRect] ;
/// - la boucle est donc continue et sans saut visible.
///
/// Exemple :
///
/// ```dart
/// GlassWelcomeTicker(
///   items: const [
///     GlassWelcomeTickerItemData(label: 'UNIVERSAL GLASS'),
///     GlassWelcomeTickerItemData(label: 'CONTROL CENTER'),
///     GlassWelcomeTickerItemData(label: 'GLASS SYSTEM'),
///   ],
///   controller: controller,
///   accent: Colors.cyan,
///   glass: glass,
/// )
/// ```
class GlassWelcomeTicker extends StatefulWidget {
  const GlassWelcomeTicker({
    super.key,
    required this.items,
    required this.controller,
    required this.accent,
    required this.glass,
    this.compact = false,
    this.repeatCount = 3,
  });

  /// Éléments affichés dans le bandeau.
  final List<GlassWelcomeTickerItemData> items;

  /// Contrôleur d'animation du défilement.
  ///
  /// Le contrôleur doit généralement être configuré avec
  /// [AnimationController.repeat].
  final AnimationController controller;

  /// Couleur d'accent du ticker.
  final Color accent;

  /// Contexte responsive Universal Glass.
  final GlassLayoutContext glass;

  /// Utilise le rendu compact.
  final bool compact;

  /// Nombre minimal de répétitions du groupe.
  ///
  /// Le composant augmente automatiquement ce nombre lorsque
  /// cela est nécessaire pour couvrir toute la largeur visible.
  final int repeatCount;

  @override
  State<GlassWelcomeTicker> createState() =>
      _GlassWelcomeTickerState();
}

class _GlassWelcomeTickerState extends State<GlassWelcomeTicker> {
  final GlobalKey _groupKey = GlobalKey();

  double _groupWidth = 0.0;

  @override
  void initState() {
    super.initState();

    _scheduleMeasurement();
  }

  @override
  void didUpdateWidget(
    covariant GlassWelcomeTicker oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    final bool itemsChanged = !_sameItems(
      oldWidget.items,
      widget.items,
    );

    final bool layoutChanged =
        oldWidget.compact != widget.compact;

    if (itemsChanged || layoutChanged) {
      _scheduleMeasurement();
    }
  }

  /// Vérifie si les données du ticker ont réellement changé.
  bool _sameItems(
    List<GlassWelcomeTickerItemData> first,
    List<GlassWelcomeTickerItemData> second,
  ) {
    if (identical(first, second)) {
      return true;
    }

    if (first.length != second.length) {
      return false;
    }

    for (int index = 0; index < first.length; index++) {
      if (first[index].label != second[index].label) {
        return false;
      }
    }

    return true;
  }

  /// Demande à Flutter de mesurer le premier groupe après layout.
  void _scheduleMeasurement() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      final BuildContext? groupContext =
          _groupKey.currentContext;

      if (groupContext == null) {
        return;
      }

      final RenderObject? renderObject =
          groupContext.findRenderObject();

      if (renderObject is! RenderBox) {
        return;
      }

      if (!renderObject.hasSize) {
        return;
      }

      final double width = renderObject.size.width;

      if (width <= 0.0) {
        return;
      }

      if ((_groupWidth - width).abs() < 0.5) {
        return;
      }

      setState(() {
        _groupWidth = width;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return const SizedBox.shrink();
    }

    final double bannerHeight = widget.glass.size(
      widget.compact ? 28.0 : 32.0,
    );

    final BorderRadius radius = BorderRadius.circular(
      widget.glass.radius(10.0),
    );

    return SizedBox(
      width: double.infinity,
      height: bannerHeight,
      child: ClipRRect(
        borderRadius: radius,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: widget.accent.withValues(
              alpha: 0.035,
            ),
            border: Border.all(
              color: widget.accent.withValues(
                alpha: 0.08,
              ),
              width: 1.0,
            ),
          ),
          child: ClipRect(
            child: LayoutBuilder(
              builder: (
                BuildContext context,
                BoxConstraints constraints,
              ) {
                final double viewportWidth =
                    constraints.maxWidth;

                final int repetitions =
                    _calculateRepetitions(
                  viewportWidth,
                );

                return AnimatedBuilder(
                  animation: widget.controller,
                  builder: (
                    BuildContext context,
                    Widget? child,
                  ) {
                    final double offset =
                        _calculateOffset();

                    return OverflowBox(
                      alignment: Alignment.centerLeft,
                      minWidth: viewportWidth,
                      maxWidth: double.infinity,
                      child: Transform.translate(
                        offset: Offset(
                          -offset,
                          0.0,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment:
                              MainAxisAlignment.start,
                          crossAxisAlignment:
                              CrossAxisAlignment.center,
                          children: [
                            for (
                              int index = 0;
                              index < repetitions;
                              index++
                            )
                              _buildTickerGroup(
                                key: index == 0
                                    ? _groupKey
                                    : null,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Calcule le nombre de groupes nécessaires pour couvrir
  /// le viewport sans jamais laisser de trou pendant le défilement.
  int _calculateRepetitions(
    double viewportWidth,
  ) {
    if (_groupWidth <= 0.0) {
      return math.max(
        3,
        widget.repeatCount,
      );
    }

    final int requiredGroups =
        (viewportWidth / _groupWidth).ceil() + 2;

    return math.max(
      widget.repeatCount,
      requiredGroups,
    );
  }

  /// Calcule le déplacement horizontal.
  ///
  /// Lorsque la valeur atteint 1.0, exactement un groupe
  /// complet a été parcouru. Le groupe suivant étant identique
  /// au premier, la répétition du contrôleur est imperceptible.
  double _calculateOffset() {
    if (_groupWidth <= 0.0) {
      return 0.0;
    }

    return widget.controller.value * _groupWidth;
  }

  /// Construit un groupe complet du ticker.
  Widget _buildTickerGroup({
    Key? key,
  }) {
    return KeyedSubtree(
      key: key,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          for (
            final GlassWelcomeTickerItemData item
                in widget.items
          )
            GlassWelcomeTickerItem(
              data: item,
              glass: widget.glass,
              accent: widget.accent,
              showSeparator: true,
            ),
        ],
      ),
    );
  }
}