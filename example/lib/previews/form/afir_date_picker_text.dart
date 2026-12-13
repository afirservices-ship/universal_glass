import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/glass.dart';

import 'afir_date_picker_text_state.dart';

/// ============================================================================
/// AFIR DATE PICKER TEXT
/// ============================================================================
///
/// Adaptateur AfirServices autour de [GlassDatePickerTextField].
///
/// Cette classe constitue la couche applicative entre les réglages
/// d'apparence AfirServices et le composant Universal Glass.
///
/// Responsabilités :
///
/// - exposer l'API publique du DatePicker AfirServices ;
/// - transmettre les données fonctionnelles au State ;
/// - transmettre les états de validation pilotés par le parent ;
/// - créer [AfirDatePickerTextState].
///
/// La récupération du profil d'apparence, la conversion du style et la
/// validation centralisée sont gérées par [AfirDatePickerTextState].
///
/// Le sélecteur de date, le layout et le rendu Glass restent sous la
/// responsabilité de [GlassDatePickerTextField].
///
/// La participation au système [GlassValidatable] est assurée par le State.
/// Le widget lui-même n'a donc pas besoin d'implémenter ce contrat.
class AfirDatePickerText extends ConsumerStatefulWidget {
  // ==========================================================================
  // CONFIGURATION
  // ==========================================================================

  /// Hauteur du champ.
  final double fieldHeight;

  /// Largeur du champ.
  ///
  /// La valeur [double.infinity] permet au composant de suivre les contraintes
  /// horizontales de son parent.
  final double width;

  /// Libellé affiché sur le champ.
  final String label;

  /// Texte affiché lorsqu'aucune date n'est sélectionnée.
  final String hintText;

  /// Date actuellement sélectionnée.
  final DateTime? selectedDate;

  /// Callback appelé lorsqu'une date est sélectionnée.
  final void Function(DateTime date)? onDateSelected;

  /// Indique si le champ doit être affiché en état d'erreur.
  ///
  /// Cette valeur permet au parent de forcer explicitement l'état d'erreur.
  /// Elle est combinée avec la validation centralisée dans
  /// [AfirDatePickerTextState].
  final bool hasError;

  /// Indique si le champ doit être affiché en état de succès.
  ///
  /// Le State masque automatiquement cet état lorsqu'une erreur de validation
  /// est active.
  final bool hasSuccess;

  /// Layout explicite transmis au composant Universal Glass.
  ///
  /// Lorsque null, le layout courant est récupéré automatiquement depuis
  /// [GlassLayoutScope].
  final GlassLayoutContext? layout;

  // ==========================================================================
  // CONSTRUCTOR
  // ==========================================================================

  const AfirDatePickerText({
    super.key,
    this.fieldHeight = 55.0,
    this.width = double.infinity,
    this.label = 'Date',
    this.hintText = 'Sélectionner une date...',
    this.selectedDate,
    this.onDateSelected,
    this.hasError = false,
    this.hasSuccess = false,
    this.layout,
  });

  // ==========================================================================
  // STATE
  // ==========================================================================

  @override
  ConsumerState<AfirDatePickerText> createState() {
    return AfirDatePickerTextState();
  }
}