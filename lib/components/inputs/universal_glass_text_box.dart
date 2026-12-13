import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/components/inputs/box/universal_glass_text_box_state.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/utils/glass_input_style.dart';
import 'package:universal_glass/utils/glass_input_decoration.dart';

/// ============================================================================
/// UNIVERSAL GLASS TEXT BOX
/// ============================================================================
///
/// Champ de texte visuel non éditable.
///
/// Le widget public expose uniquement l'API du composant.
/// La logique de rendu est implémentée dans
/// [UniversalGlassTextBoxState].
class UniversalGlassTextBox extends ConsumerStatefulWidget {
  // ==========================================================================
  // CONTENU
  // ==========================================================================

  final String? text;
  final String? hintText;

  // ==========================================================================
  // ICÔNES
  // ==========================================================================

  final IconData? prefixIcon;
  final IconData? suffixIcon;

  final VoidCallback? onSuffixTap;

  /// Override optionnel de la taille de l'icône.
  ///
  /// `0.0` = dimensionnement automatique depuis [fieldHeight].
  final double? iconSize;

  // ==========================================================================
  // DIMENSIONS
  // ==========================================================================

  final double fieldHeight;

  final double prefixSpacing;
  final double suffixSpacing;

  final double? width;
  final double? height;

  // ==========================================================================
  // ÉTAT
  // ==========================================================================

  final bool enabled;
  final bool isFocused;
  final bool hasError;

  final String? errorText;

  /// Callback exécuté lors du clic sur le champ.
  final VoidCallback? onTap;

  /// Indique si le curseur doit être affiché comme un curseur de clic.
  ///
  /// Cette propriété est indépendante de [onTap].
  ///
  /// Elle permet notamment aux wrappers comme [AfirTextBox] de conserver
  /// l'apparence interactive du composant sans créer artificiellement
  /// un callback [onTap].
  final bool showClickCursor;

  // ==========================================================================
  // APPARENCE
  // ==========================================================================

  final GlassInputDecoration? decoration;

  /// Style Glass appliqué au champ.
  final GlassInputStyle style;

  final GlassShapeType shape;

  // ==========================================================================
  // TEXTE
  // ==========================================================================

  final int maxLines;

  // ==========================================================================
  // CONSTRUCTEUR
  // ==========================================================================

  const UniversalGlassTextBox({
    super.key,
    this.text,
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixTap,
    this.iconSize = 0.0,
    this.fieldHeight = 55.0,
    this.prefixSpacing = 12.0,
    this.suffixSpacing = 12.0,
    this.enabled = true,
    this.isFocused = false,
    this.hasError = false,
    this.errorText,
    this.onTap,
    this.showClickCursor = false,
    this.width,
    this.height,
    this.decoration,
    required this.style,
    this.shape = GlassShapeType.squareRounded,
    this.maxLines = 1,
  });

  @override
  ConsumerState<UniversalGlassTextBox> createState() =>
      UniversalGlassTextBoxState();
}
