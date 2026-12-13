import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

/// Carte d'accueil de la page principale.
///
/// Délègue le rendu, les animations et les effets visuels
/// au composant GlassWelcomeCard.
class HomeWelcomeCard extends StatelessWidget {
  const HomeWelcomeCard({super.key});

  static const List<GlassWelcomeTickerItemData> _tickerItems = [
    GlassWelcomeTickerItemData(
      label: 'UNIVERSAL GLASS',
    ),
    GlassWelcomeTickerItemData(
      label: 'CONTROL CENTER',
    ),
    GlassWelcomeTickerItemData(
      label: 'GLASS SYSTEM',
    ),
  ];

  static const GlassWelcomeContentData _content =
      GlassWelcomeContentData(
    eyebrow: 'BIENVENUE',
    title: 'Votre espace de contrôle Glass',
    description: 'Accédez rapidement à vos contrôles, réglages et outils.',
  );

  @override
  Widget build(BuildContext context) {
    return GlassWelcomeCard(
      content: _content,
      icon: Icons.dashboard_customize_outlined,
      tickerItems: _tickerItems,
    );
  }
}