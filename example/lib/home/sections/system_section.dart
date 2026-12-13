import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';

import '../widgets/status_card.dart';

/// Section présentant les informations générales du système.
///
/// Fonctionnalités :
/// - détection de la plateforme ;
/// - affichage du système d'exploitation et de sa version ;
/// - présentation du moteur Universal Glass ;
/// - disposition responsive des cartes ;
/// - utilisation de la palette active.
class SystemSection extends ConsumerWidget {
  const SystemSection({super.key});

  static const double _spacing = 16.0;
  static const double _runSpacing = 12.0;
  static const double _twoColumnBreakpoint = 480.0;
  static const double _threeColumnBreakpoint = 750.0;

  // ===========================================================================
  // PLATFORM
  // ===========================================================================

  /// Renvoie un nom de plateforme compatible avec Flutter Web.
  String _getOsName() {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'Android';
      case TargetPlatform.iOS:
        return 'iOS';
      case TargetPlatform.macOS:
        return 'macOS';
      case TargetPlatform.windows:
        return 'Windows';
      case TargetPlatform.linux:
        return 'Linux';
      case TargetPlatform.fuchsia:
        return 'Fuchsia';
    }
  }

  /// Renvoie une version disponible sans dépendre de dart:io.
  ///
  /// Flutter ne fournit pas de manière universelle la version exacte
  /// du système sur toutes les plateformes. Cette méthode utilise
  /// donc les informations accessibles via [defaultTargetPlatform].
  String _getOsVersion() {
    if (kIsWeb) {
      return 'Browser';
    }

    // La version détaillée du système n'est pas exposée ici de manière
    // portable pour toutes les plateformes.
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'Android',
      TargetPlatform.iOS => 'iOS',
      TargetPlatform.macOS => 'macOS',
      TargetPlatform.windows => 'Windows',
      TargetPlatform.linux => 'Linux',
      TargetPlatform.fuchsia => 'Fuchsia',
    };
  }

  // ===========================================================================
  // RESPONSIVE GRID
  // ===========================================================================

  int _calculateCrossAxisCount(double maxWidth) {
    if (maxWidth >= _threeColumnBreakpoint) {
      return 3;
    }

    if (maxWidth >= _twoColumnBreakpoint) {
      return 2;
    }

    return 1;
  }

  double _calculateCardWidth({
    required double maxWidth,
    required int crossAxisCount,
  }) {
    final double totalSpacing = _spacing * (crossAxisCount - 1);

    return (maxWidth - totalSpacing) / crossAxisCount;
  }

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GlassLayoutContext glass = GlassLayoutScope.of(context);
    final palette = glass.palette;

    final bool isSmallMobile = glass.isSmallMobile;

    final String osName = kIsWeb ? 'Web' : _getOsName();
    final String osVersion = _getOsVersion();

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double maxWidth = constraints.maxWidth;

        // Une largeur infinie ne permet pas de calculer une grille.
        // On laisse alors les cartes occuper la largeur disponible
        // déterminée par leur parent.
        if (!maxWidth.isFinite) {
          return _buildSection(
            glass: glass,
            isSmallMobile: isSmallMobile,
            cards: _buildCards(
              glass: glass,
              palette: palette,
              osName: osName,
              osVersion: osVersion,
            ),
            cardWidth: null,
          );
        }

        if (maxWidth <= 0) {
          return const SizedBox.shrink();
        }

        final int crossAxisCount = _calculateCrossAxisCount(maxWidth);

        final double cardWidth = _calculateCardWidth(
          maxWidth: maxWidth,
          crossAxisCount: crossAxisCount,
        );

        return _buildSection(
          glass: glass,
          isSmallMobile: isSmallMobile,
          cards: _buildCards(
            glass: glass,
            palette: palette,
            osName: osName,
            osVersion: osVersion,
          ),
          cardWidth: cardWidth,
        );
      },
    );
  }

  // ===========================================================================
  // CARDS
  // ===========================================================================

  List<Widget> _buildCards({
    required GlassLayoutContext glass,
    required dynamic palette,
    required String osName,
    required String osVersion,
  }) {
    final Color accentColor = palette.accent;

    final String engineStatus = glass.theme.useAquaStyle
        ? 'Aqua Live'
        : 'Classic Live';

    return [
      HomeStatusCard(
        icon: kIsWeb ? Icons.web_outlined : Icons.devices_outlined,
        iconColor: accentColor,
        title: 'Device OS',
        value: osName,
        active: true,
      ),
      HomeStatusCard(
        icon: Icons.settings_applications_outlined,
        iconColor: accentColor,
        title: 'OS Version',
        value: osVersion,
        active: true,
      ),
      HomeStatusCard(
        icon: Icons.auto_awesome_outlined,
        iconColor: accentColor,
        title: 'Glass Engine',
        value: engineStatus,
        active: true,
      ),
    ];
  }

  // ===========================================================================
  // SECTION
  // ===========================================================================

  Widget _buildSection({
    required GlassLayoutContext glass,
    required bool isSmallMobile,
    required List<Widget> cards,
    required double? cardWidth,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GlassText(
          'SYSTEM',
          fontSize: isSmallMobile ? 12 : 13,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.3,
          alpha: 0.7,
        ),
        SizedBox(
          height: isSmallMobile ? 10 : 14,
        ),
        Wrap(
          spacing: _spacing,
          runSpacing: _runSpacing,
          children: [
            for (final Widget card in cards)
              SizedBox(
                width: cardWidth,
                child: card,
              ),
          ],
        ),
      ],
    );
  }
}