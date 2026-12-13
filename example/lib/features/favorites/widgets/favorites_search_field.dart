
import 'package:flutter/material.dart';

import 'package:universal_glass_example/previews/form/search/afir_search_field.dart';

/// Champ de recherche des favoris utilisant le composant AfirSearchField.
///
/// AfirSearchField reste responsable du rendu Glass, de son contrôleur
/// interne et du bouton d'effacement intégré.
class FavoritesSearchField extends StatelessWidget {
  const FavoritesSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.suggestions,
    this.hintText = 'Rechercher un favori...',
    this.enabled = true,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final List<String> suggestions;
  final String hintText;
  final bool enabled;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return AfirSearchField<String>(
      controller: controller,
      fieldHeight: 52,
      width: double.infinity,
      label: 'Rechercher un favori',
      hintText: hintText,
      suggestions: suggestions,
      stringExtractor: (String item) => item,
      onQueryChanged: onChanged,
    );
  }
}

