import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/glass.dart';
import 'package:universal_glass_example/previews/form/afir_text_box_state.dart';

/// ============================================================================
/// AFIR TEXT BOX
/// ============================================================================
///
/// Champ texte statique / affichage de valeur AfirServices connecté au système
/// d'apparence.
///
/// Architecture :
///
/// ```text
/// glassThemeProvider
///        ↓
/// AppThemeMode actif
///        ↓
/// appearanceProfileProvider(mode)
///        ↓
/// AppearanceSettings
///        ↓
/// AppearanceInputSettings
///        ↓
/// toGlassStyle()
///        ↓
/// GlassInputStyle
///        ↓
/// GlassLayoutScope existant
///        │
///        └── ou scope local
///        ↓
/// UniversalGlassTextBox
/// ```
///
/// RESPONSABILITÉS
/// ---------------
///
/// [AfirTextBox] est la couche d'intégration AfirServices.
///
/// Il :
///
/// - récupère le mode d'apparence actif ;
/// - récupère le profil correspondant ;
/// - récupère les réglages input ;
/// - convertit [AppearanceInputSettings] en [GlassInputStyle] ;
/// - transmet les propriétés fonctionnelles à [UniversalGlassTextBox] ;
/// - réutilise le [GlassLayoutScope] fourni par le parent.
///
/// [AfirTextBox] ne gère pas :
///
/// - le stockage des préférences ;
/// - la persistance des profils ;
/// - le rendu graphique interne ;
/// - la logique visuelle interne de [UniversalGlassTextBox].
///
/// Ces responsabilités restent séparées dans leurs couches respectives.
///
/// HIÉRARCHIE VISUELLE
/// -------------------
///
/// Lorsqu'un parent fournit déjà un layout :
///
/// ```text
/// GlassScaffold
///      ↓
/// GlassLayoutScope
///      ↓
/// AfirTextBox
///      ↓
/// UniversalGlassTextBox
/// ```
///
/// IMPORTANT
/// ---------
///
/// [GlassLayoutScope] n'est pas un conteneur visuel.
///
/// Il fournit uniquement le contexte de layout utilisé par les composants
/// Universal Glass.
class AfirTextBox extends ConsumerStatefulWidget {
  /// Texte affiché dans le champ.
  final String? text;

  /// Texte indicatif affiché lorsque [text] est vide.
  final String? hintText;

  /// Icône placée à gauche du champ.
  final IconData? prefixIcon;

  /// Icône placée à droite du champ.
  final IconData? suffixIcon;

  /// Callback lors du clic sur l'icône de droite.
  final VoidCallback? onSuffixTap;

  /// Taille personnalisée des icônes.
  ///
  /// Une valeur nulle ou <= 0 laisse Universal Glass calculer automatiquement
  /// la taille selon la hauteur du champ.
  final double? iconSize;

  /// Hauteur du champ.
  final double fieldHeight;

  /// Espacement entre l'icône gauche et le contenu.
  final double prefixSpacing;

  /// Espacement entre le contenu et l'icône droite.
  final double suffixSpacing;

  /// Largeur du champ.
  final double? width;

  /// Hauteur globale du composant.
  final double? height;

  /// Indique si le champ est actif.
  ///
  /// Lorsque [enabled] est `true`, le composant Afir affiche également le
  /// curseur main afin d'indiquer que le champ peut être sélectionné.
  final bool enabled;

  /// Indique si le champ est actuellement focalisé.
  final bool isFocused;

  /// Indique si le champ est en erreur.
  final bool hasError;

  /// Message d'erreur affiché sous le champ.
  final String? errorText;

  /// Callback lors du clic sur le champ.
  final VoidCallback? onTap;

  /// Nombre maximal de lignes.
  final int maxLines;

  const AfirTextBox({
    super.key,
    this.text,
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixTap,
    this.iconSize,
    this.fieldHeight = 55.0,
    this.prefixSpacing = 12.0,
    this.suffixSpacing = 12.0,
    this.width,
    this.height,
    this.enabled = true,
    this.isFocused = false,
    this.hasError = false,
    this.errorText,
    this.onTap,
    this.maxLines = 1,
  });

  @override
  ConsumerState<AfirTextBox> createState() => AfirTextBoxState();
}
