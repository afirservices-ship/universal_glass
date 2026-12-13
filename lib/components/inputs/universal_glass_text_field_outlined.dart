import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/components/inputs/fieldoutlined/universal_glass_text_field_outlined_state.dart';
import 'package:universal_glass/utils/glass_input_style.dart';
import 'package:universal_glass/enums/glass_enums.dart';

/// ============================================================================
/// UNIVERSAL GLASS TEXT FIELD OUTLINED
/// ============================================================================
///
/// Champ de texte avec rendu Glass et structure outlined.
///
/// Le composant sépare volontairement :
///
/// - la saisie native Flutter ;
/// - la validation ;
/// - l'état visuel du champ ;
/// - le rendu de l'erreur ;
/// - les effets Glass.
///
/// La validation n'utilise pas le mécanisme d'erreur natif de
/// [TextFormField]. Les erreurs sont rendues par [GlassFieldNotchWrapper],
/// sous la surface du champ.
///
/// Cette architecture permet notamment de conserver une hauteur de surface
/// stable lorsque l'état du champ passe de normal à erreur.
///
/// Exemple :
///
/// ```dart
/// final GlobalKey<UniversalGlassTextFieldOutlinedState> validationKey =
///     GlobalKey<UniversalGlassTextFieldOutlinedState>();
///
/// UniversalGlassTextFieldOutlined(
///   key: validationKey,
///   controller: controller,
///   focusNode: focusNode,
///   style: style,
///   label: 'Nom',
///   validator: (String? value) {
///     if (value == null || value.trim().isEmpty) {
///       return 'Veuillez saisir votre nom.';
///     }
///
///     return null;
///   },
/// );
/// ```
///
/// Une validation explicite peut ensuite être déclenchée avec :
///
/// ```dart
/// final bool valid =
///     validationKey.currentState?.validate() ?? false;
/// ```
class UniversalGlassTextFieldOutlined extends ConsumerStatefulWidget {
  /// Contrôleur de texte utilisé par le champ.
  final TextEditingController controller;

  /// FocusNode utilisé par le champ.
  final FocusNode focusNode;

  /// Style Glass appliqué au champ.
  final GlassInputStyle style;

  /// Libellé du champ.
  final String label;

  /// Texte indicatif affiché lorsque le champ est vide.
  final String? hintText;

  /// Icône affichée avant le contenu du champ.
  final IconData? prefixIcon;

  /// Icône affichée après le contenu du champ.
  ///
  /// Lorsque [obscureText] est activé, cette icône est remplacée
  /// automatiquement par l'icône de visibilité correspondante.
  final IconData? suffixIcon;

  /// Callback appelé lorsque l'icône suffixe est pressée.
  final VoidCallback? onSuffixTap;

  /// Masque le contenu du champ.
  ///
  /// Lorsqu'il est activé, l'icône suffixe permet automatiquement
  /// d'afficher ou de masquer le texte.
  final bool obscureText;

  /// Type de clavier demandé au système.
  final TextInputType? keyboardType;

  /// Action du clavier système.
  final TextInputAction? textInputAction;

  /// Fonction de validation personnalisée.
  ///
  /// Retourne un message d'erreur lorsque la valeur est invalide,
  /// ou `null` lorsque la valeur est valide.
  final String? Function(String?)? validator;

  /// Définit le comportement de validation automatique.
  ///
  /// La validation reste interne au composant et n'utilise pas
  /// l'affichage d'erreur natif de [TextFormField].
  final AutovalidateMode autovalidateMode;

  /// Callback appelé lors de la modification de la valeur.
  final ValueChanged<String>? onChanged;

  /// Callback appelé lors de la soumission du champ.
  final ValueChanged<String>? onSubmitted;

  /// Empêche la modification du contenu du champ.
  final bool readOnly;

  /// Taille personnalisée de l'icône suffixe.
  final double? iconSize;

  /// Ratio interne de l'icône.
  ///
  /// Ce paramètre est conservé pour la compatibilité de l'API du composant.
  final double? iconInnerRatio;

  /// Transforme automatiquement la casse du texte saisi.
  final GlassTextCase textCase;

  /// Formateurs supplémentaires appliqués au texte.
  final List<TextInputFormatter>? inputFormatters;

  /// Largeur optionnelle du champ.
  final double? width;

  const UniversalGlassTextFieldOutlined({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.style,
    required this.label,
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixTap,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.onChanged,
    this.onSubmitted,
    this.readOnly = false,
    this.iconSize,
    this.iconInnerRatio,
    this.textCase = GlassTextCase.normal,
    this.inputFormatters,
    this.width,
  });

  @override
  ConsumerState<UniversalGlassTextFieldOutlined> createState() =>
      UniversalGlassTextFieldOutlinedState();
}
