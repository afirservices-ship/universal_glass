
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/glass.dart';

import 'afir_rich_text_state.dart';

/// ============================================================================
/// AFIR RICH TEXT
/// ============================================================================
///
/// Champ Rich Text AfirServices connecté au système d'apparence.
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
/// UniversalGlassRichTextField
/// ```
///
/// RESPONSABILITÉS
/// ---------------
///
/// [AfirRichText] est la couche d'intégration AfirServices.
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
/// La hauteur du Rich Text n'est volontairement pas exposée ici.
/// Elle reste définie par [UniversalGlassRichTextField], qui possède la
/// géométrie spécifique à un champ multiligne.
///
/// IMPORTANT
/// ---------
///
/// La validation appartient au [GlassRichController].
///
/// Il n'y a donc pas de contrôleur de validation secondaire.
///
/// ```dart
/// final controller = GlassRichController(
///   validator: (value) {
///     if (value.trim().isEmpty) {
///       return 'Message requis';
///     }
///
///     return null;
///   },
///   autovalidateMode: AutovalidateMode.onUnfocus,
/// );
/// ```
///
/// Puis :
///
/// ```dart
/// AfirRichText(
///   controller: controller,
///   focusNode: focusNode,
///   label: 'Message',
///   hintText: 'Saisissez votre message...',
/// );
/// ```
class AfirRichText extends ConsumerStatefulWidget {
  /// Contrôleur Rich Text.
  ///
  /// Il centralise le contenu, les styles Rich Text et la validation.
  final GlassRichController controller;

  /// FocusNode du champ.
  final FocusNode focusNode;

  /// Libellé du champ.
  final String label;

  /// Texte indicatif.
  final String? hintText;

  /// Texte d'aide affiché sous le champ.
  final String? helperText;

  /// Largeur du champ.
  final double? width;

  const AfirRichText({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.label,
    this.hintText,
    this.helperText,
    this.width,
  });

  @override
  ConsumerState<AfirRichText> createState() => AfirRichTextState();
}

