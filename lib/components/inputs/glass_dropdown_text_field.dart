import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/components/inputs/fielddrop/glass_dropdown_text_field_state.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/utils/glass_input_style.dart';

/// ============================================================================
/// GLASS DROPDOWN TEXT FIELD
/// ============================================================================
///
/// Champ de sélection déroulant avec rendu Universal Glass.
///
/// Le widget public expose uniquement l'API du champ.
/// La gestion de l'état, du focus, du clavier, de l'overlay et de la
/// sélection est déléguée à [GlassDropdownTextFieldState].
///
/// Architecture :
///
/// ```text
/// GlassDropdownTextField
///          │
///          ▼
/// GlassDropdownTextFieldState
///          │
///          ├── FocusNode
///          ├── OverlayEntry
///          ├── LayerLink
///          ├── clavier
///          ├── état ouvert / fermé
///          ├── validation visuelle
///          └── largeur du champ
///                    │
///                    ▼
///           GlassDropdownOverlay
///                    │
///                    ├── SearchField
///                    ├── résultats
///                    └── sélection
/// ```
///
/// Le champ principal et son overlay partagent le même [GlassInputStyle].
///
/// La largeur du dropdown est définie par [width].
/// Lorsque [width] vaut [double.infinity], le State utilise les contraintes
/// disponibles du parent et l'overlay reprend la largeur réelle du champ.
///
/// Le champ utilise [GlassFieldNotchWrapper] dans son State afin de conserver
/// une surface de hauteur stable et de rendre le label flottant séparément.
///
/// Validation :
///
/// Le widget public ne contient pas de logique de validation interne.
///
/// L'état de validation visuel est fourni par [hasError] et [hasSuccess].
/// Le State expose [GlassDropdownTextFieldState.resetValidation] afin de
/// permettre au système de validation centralisé de supprimer temporairement
/// l'état visuel d'une validation précédente.
///
/// Exemple simple :
///
/// ```dart
/// GlassDropdownTextField<String>(
///   style: glassInputStyle,
///   label: 'Pays',
///   hintText: 'Sélectionner un pays...',
///   items: const [
///     'Burkina Faso',
///     'Côte d’Ivoire',
///     'Ghana',
///   ],
///   value: selectedCountry,
///   itemLabelExtractor: (String item) => item,
///   onChanged: (String? value) {
///     setState(() {
///       selectedCountry = value;
///     });
///   },
/// )
/// ```
///
/// Exemple avec recherche, tri et effacement :
///
/// ```dart
/// GlassDropdownTextField<String>(
///   style: glassInputStyle,
///   label: 'Pays',
///   items: countries,
///   value: selectedCountry,
///   itemLabelExtractor: (String item) => item,
///   onChanged: (String? value) {
///     setState(() {
///       selectedCountry = value;
///     });
///   },
///   enableSearch: true,
///   searchMinItems: 5,
///   sortMode: GlassDropdownSortMode.ascending,
///   allowClear: true,
/// )
/// ```
///
/// Exemple avec des éléments désactivés :
///
/// ```dart
/// GlassDropdownTextField<String>(
///   style: glassInputStyle,
///   label: 'Région',
///   items: regions,
///   value: selectedRegion,
///   itemLabelExtractor: (String item) => item,
///   itemEnabled: (String item) => item != 'Région indisponible',
///   onChanged: (String? value) {
///     setState(() {
///       selectedRegion = value;
///     });
///   },
/// )
/// ```
class GlassDropdownTextField<T> extends ConsumerStatefulWidget {
  /// Style Glass appliqué au champ et repris par l'overlay.
  final GlassInputStyle style;

  /// Largeur du champ.
  ///
  /// [double.infinity] utilise toute la largeur disponible du parent.
  /// L'overlay reprend alors automatiquement la largeur réelle du champ.
  final double width;

  /// Libellé du champ.
  ///
  /// Le label est affiché par le système de notch du champ.
  final String label;

  /// Texte affiché lorsqu'aucune valeur n'est sélectionnée.
  final String hintText;

  /// Liste des éléments disponibles dans le dropdown.
  final List<T> items;

  /// Valeur actuellement sélectionnée.
  final T? value;

  /// Convertit un élément en texte affichable.
  final String Function(T item) itemLabelExtractor;

  /// Callback appelé lorsqu'une valeur est sélectionnée.
  final void Function(T? value)? onChanged;

  /// Icône placée à gauche du champ.
  final IconData? prefixIcon;

  /// Indique que le champ est en erreur.
  ///
  /// La présentation de l'erreur reste contrôlée par le State et son
  /// intégration avec [GlassFieldNotchWrapper].
  final bool hasError;

  /// Indique que le champ est valide.
  final bool hasSuccess;

  /// Taille du texte utilisée dans les items de l'overlay.
  ///
  /// Lorsque cette valeur est [null], l'overlay reprend automatiquement
  /// la taille de texte du champ parent.
  final double? itemFontSize;

  /// Hauteur d'une ligne d'item dans l'overlay.
  ///
  /// Cette valeur permet de contrôler directement la densité verticale
  /// de la liste.
  final double itemHeight;

  /// Nombre minimum d'items visibles avant activation du scroll.
  ///
  /// En mode [GlassDropdownDisplayMode.drop], la hauteur maximale de
  /// l'overlay est calculée à partir de cette valeur et de [itemHeight].
  final int visibleItemCount;

  /// Mode d'affichage vertical de l'overlay.
  ///
  /// [GlassDropdownDisplayMode.drop] limite la hauteur de l'overlay
  /// et active le scroll lorsque le nombre d'items dépasse
  /// [visibleItemCount].
  ///
  /// [GlassDropdownDisplayMode.list] laisse la liste suivre son contenu,
  /// dans les limites disponibles.
  final GlassDropdownDisplayMode displayMode;

  /// Active ou désactive le champ de recherche dans l'overlay.
  ///
  /// Lorsque `false`, aucun champ de recherche n'est affiché.
  final bool enableSearch;

  /// Nombre minimum d'items à partir duquel le champ de recherche est affiché.
  ///
  /// Exemple :
  ///
  /// ```dart
  /// searchMinItems: 6,
  /// ```
  ///
  /// Avec moins de 6 items, la recherche est masquée.
  /// Avec 6 items ou plus, elle est affichée si [enableSearch] vaut `true`.
  final int searchMinItems;

  /// Mode de tri des éléments du Dropdown.
  ///
  /// [GlassDropdownSortMode.none] conserve l'ordre original de [items].
  ///
  /// [GlassDropdownSortMode.ascending] trie les éléments de A à Z
  /// selon [itemLabelExtractor].
  ///
  /// [GlassDropdownSortMode.descending] trie les éléments de Z à A
  /// selon [itemLabelExtractor].
  final GlassDropdownSortMode sortMode;

  /// Détermine si le Dropdown se ferme automatiquement après une sélection.
  ///
  /// Lorsque `true`, le Dropdown est fermé après la sélection d'un item.
  ///
  /// Lorsque `false`, le Dropdown reste ouvert après la sélection.
  ///
  /// La valeur par défaut `true` conserve le comportement classique actuel.
  final bool closeOnSelect;

  /// Détermine si la valeur actuellement sélectionnée peut être effacée.
  ///
  /// Lorsque `true`, une action d'effacement est disponible lorsque le champ
  /// contient une valeur.
  ///
  /// L'effacement déclenche [onChanged] avec une valeur `null`.
  ///
  /// Lorsque `false`, aucune action d'effacement n'est proposée.
  final bool allowClear;

  /// Détermine si chaque élément du Dropdown peut être sélectionné.
  ///
  /// Lorsque le callback est `null`, tous les éléments sont activés.
  ///
  /// Lorsque le callback retourne `false` pour un élément, celui-ci reste
  /// visible dans le Dropdown mais ne peut pas être sélectionné.
  final bool Function(T item)? itemEnabled;

  /// Détermine si le numéro de chaque ligne est affiché dans le Dropdown.
  ///
  /// Lorsque `true`, chaque élément affiche son numéro à droite.
  ///
  /// La numérotation suit l'ordre actuellement affiché dans l'overlay,
  /// après filtrage et tri éventuel.
  final bool showItemNumbers;

  /// Type d'animation utilisé lors de l'ouverture de l'overlay.
  final GlassDropdownAnimType animationType;

  const GlassDropdownTextField({
    super.key,
    required this.style,
    this.width = double.infinity,
    this.label = 'Sélectionner',
    this.hintText = 'Choisissez une option...',
    required this.items,
    this.value,
    required this.itemLabelExtractor,
    this.onChanged,
    this.prefixIcon,
    this.hasError = false,
    this.hasSuccess = false,
    this.itemFontSize,
    this.itemHeight = 48.0,
    this.visibleItemCount = 5,
    this.displayMode = GlassDropdownDisplayMode.drop,
    this.enableSearch = true,
    this.searchMinItems = 0,
    this.sortMode = GlassDropdownSortMode.none,
    this.closeOnSelect = true,
    this.allowClear = false,
    this.itemEnabled,
    this.showItemNumbers = false,
    this.animationType = GlassDropdownAnimType.fadeScale,
  });

  @override
  ConsumerState<GlassDropdownTextField<T>> createState() =>
      GlassDropdownTextFieldState<T>();
}