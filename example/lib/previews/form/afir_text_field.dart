import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/glass.dart';

import 'afir_text_field_state.dart';

/// ============================================================================
/// AFIR TEXT FIELD
/// ============================================================================
///
/// Champ texte AfirServices connecté au système d'apparence.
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
/// UniversalGlassTextFieldOutlined
/// ```
///
/// RESPONSABILITÉS
/// ---------------
///
/// [AfirTextField] est la couche d'intégration AfirServices.
///
/// Il :
///
/// - récupère le mode d'apparence actif ;
/// - récupère le profil correspondant ;
/// - récupère les réglages input ;
/// - convertit [AppearanceInputSettings] en [GlassInputStyle] ;
/// - transmet les propriétés fonctionnelles au composant Universal Glass ;
/// - gère les contrôleurs et FocusNode appartenant au widget ;
/// - réutilise le [GlassLayoutScope] fourni par le parent.
///
/// [AfirTextField] ne gère pas :
///
/// - le stockage des préférences ;
/// - la persistance des profils ;
/// - le rendu graphique interne du champ ;
/// - la logique visuelle interne de [UniversalGlassTextFieldOutlined].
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
/// AfirTextField
///      ↓
/// UniversalGlassTextFieldOutlined
/// ```
///
/// Lorsqu'aucun layout n'existe :
///
/// ```text
/// AfirTextField
///      ↓
/// GlassLayoutScope
///      ↓
/// UniversalGlassTextFieldOutlined
/// ```
///
/// IMPORTANT
/// ---------
///
/// [GlassLayoutScope] n'est pas un conteneur visuel.
///
/// Il fournit uniquement le contexte de layout utilisé par les composants
/// Universal Glass.
///
/// Il ne remplace donc ni [GlassSurfaceContainer], ni
/// [GlassResponsiveGrid].
class AfirTextField extends ConsumerStatefulWidget {
  /// Contrôleur optionnel du champ.
  ///
  /// Lorsqu'il n'est pas fourni, le widget en crée automatiquement un.
  final TextEditingController? controller;

  /// FocusNode optionnel.
  ///
  /// Lorsqu'il n'est pas fourni, le widget en crée automatiquement un.
  final FocusNode? focusNode;

  /// Libellé du champ.
  final String label;

  /// Texte indicatif affiché dans le champ lorsqu'il est disponible.
  final String? hintText;

  /// Icône placée à gauche du champ.
  final IconData? prefixIcon;

  /// Icône placée à droite du champ.
  final IconData? suffixIcon;

  /// Callback lors du clic sur l'icône de droite.
  final VoidCallback? onSuffixTap;

  /// Champ de mot de passe.
  final bool obscureText;

  /// Type clavier.
  final TextInputType? keyboardType;

  /// Action du clavier.
  final TextInputAction? textInputAction;

  /// Validation du champ.
  final String? Function(String?)? validator;

  /// Mode d'autovalidation.
  final AutovalidateMode autovalidateMode;

  /// Callback de modification.
  final ValueChanged<String>? onChanged;

  /// Callback de soumission.
  final ValueChanged<String>? onSubmitted;

  /// Rend le champ non éditable.
  final bool readOnly;

  /// Taille personnalisée des icônes.
  final double? iconSize;

  /// Ratio interne des icônes.
  final double? iconInnerRatio;

  /// Casse automatique du texte.
  final GlassTextCase textCase;

  /// Formateurs du champ.
  final List<TextInputFormatter>? inputFormatters;

  /// Largeur du champ.
  final double? width;

  const AfirTextField({
    super.key,
    this.controller,
    this.focusNode,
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
  ConsumerState<AfirTextField> createState() => AfirTextFieldState();
}
