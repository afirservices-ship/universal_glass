
import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';



/// Résout les icônes des listes à puces.
///
/// Les règles personnalisées sont prioritaires sur les règles intégrées.
class CardDetailBulletIconResolver {
  CardDetailBulletIconResolver({
    List<CardDetailBulletIconRule> customRules =
        const <CardDetailBulletIconRule>[],
  }) : _customRules = List<CardDetailBulletIconRule>.unmodifiable(
          customRules,
        );

  final List<CardDetailBulletIconRule> _customRules;

  /// Règles intégrées à Universal Glass.
  static final List<CardDetailBulletIconRule> defaultRules =
      <CardDetailBulletIconRule>[
    CardDetailBulletIconRule(
      keywords: <String>[
        'résidentiel',
        'résidence',
        'logement',
        'habitation',
      ],
      icon: Icons.home_work,
    ),
    CardDetailBulletIconRule(
      keywords: <String>[
        'routier',
        'route',
        'accès',
        'autoroute',
      ],
      icon: Icons.route,
    ),
    CardDetailBulletIconRule(
      keywords: <String>[
        'commerce',
        'boutique',
        'magasin',
        'marché',
      ],
      icon: Icons.store,
    ),
    CardDetailBulletIconRule(
      keywords: <String>[
        'école',
        'enseignement',
        'université',
      ],
      icon: Icons.school,
    ),
    CardDetailBulletIconRule(
      keywords: <String>[
        'hôpital',
        'santé',
        'clinique',
        'pharmacie',
      ],
      icon: Icons.local_hospital,
    ),
    CardDetailBulletIconRule(
      keywords: <String>[
        'transport',
        'bus',
        'gare',
      ],
      icon: Icons.directions_bus,
    ),
    CardDetailBulletIconRule(
      keywords: <String>[
        'sécurité',
        'police',
        'gardien',
      ],
      icon: Icons.security,
    ),
    CardDetailBulletIconRule(
      keywords: <String>[
        'jardin',
        'espace vert',
        'parc',
      ],
      icon: Icons.park,
    ),
    CardDetailBulletIconRule(
      keywords: <String>[
        'parking',
        'stationnement',
      ],
      icon: Icons.local_parking,
    ),
    CardDetailBulletIconRule(
      keywords: <String>[
        'eau',
        'forage',
      ],
      icon: Icons.water_drop,
    ),
    CardDetailBulletIconRule(
      keywords: <String>[
        'électricité',
        'énergie',
      ],
      icon: Icons.electric_bolt,
    ),
  ];

  /// Détermine l'icône correspondant au texte.
  ///
  /// Les règles personnalisées sont examinées en premier.
  /// L'icône de secours est utilisée si aucune règle ne correspond.
  IconData resolve(
    String text, {
    IconData fallback = Icons.check,
  }) {
    final String normalizedText = _normalize(text);

    // Les règles de l'application sont prioritaires.
    final IconData? customIcon = _findIcon(
      normalizedText,
      _customRules,
    );

    if (customIcon != null) {
      return customIcon;
    }

    // Recherche dans les règles intégrées.
    return _findIcon(
          normalizedText,
          defaultRules,
        ) ??
        fallback;
  }

  IconData? _findIcon(
    String normalizedText,
    List<CardDetailBulletIconRule> rules,
  ) {
    for (final CardDetailBulletIconRule rule in rules) {
      for (final String keyword in rule.keywords) {
        final String normalizedKeyword = _normalize(keyword);

        if (normalizedKeyword.isNotEmpty &&
            normalizedText.contains(normalizedKeyword)) {
          return rule.icon;
        }
      }
    }

    return null;
  }

  static String _normalize(String text) {
    return text
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'[éèêë]'), 'e')
        .replaceAll(RegExp(r'[àâ]'), 'a')
        .replaceAll(RegExp(r'[ùû]'), 'u')
        .replaceAll(RegExp(r'[ôö]'), 'o')
        .replaceAll(RegExp(r'[îï]'), 'i')
        .replaceAll('ç', 'c');
  }
}

