import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/components/inputs/datepicker/glass_date_picker_text_field_state.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/utils/glass_input_style.dart';

/// ============================================================================
/// GLASS DATE PICKER TEXT FIELD
/// ============================================================================
///
/// Champ Universal Glass permettant de sélectionner ou saisir une date.
///
/// Fonctionnalités :
///
/// - sélection d'une date depuis le calendrier Glass ;
/// - saisie directe d'une date ;
/// - formatage automatique `dd/mm/yyyy` ;
/// - acceptation d'une saisie compacte `ddmmyyyy` ;
/// - validation de la date saisie ;
/// - synchronisation avec [selectedDate] ;
/// - callback via [onDateSelected] ;
/// - personnalisation via [GlassInputStyle] ;
/// - gestion des états [hasError] et [hasSuccess] ;
/// - support d'un [GlassLayoutContext] explicite.
///
/// Architecture :
///
/// - ce widget expose uniquement l'API publique ;
/// - [GlassDatePickerTextFieldState] gère l'état et le rendu ;
/// - [GlassDateInputFormatter] gère le formatage de la saisie ;
/// - [GlassDatePickerOverlay] gère l'overlay du calendrier ;
/// - [GlassDateCalendar] gère le calendrier.
///
/// Le composant reste indépendant du système d'apparence de
/// l'application cliente. L'application fournit simplement le
/// [GlassInputStyle] correspondant à son profil d'apparence.
class GlassDatePickerTextField extends ConsumerStatefulWidget {
  // ==========================================================================
  // CONFIGURATION
  // ==========================================================================

  /// Style visuel du champ.
  ///
  /// Lorsqu'il est null, un style Glass par défaut est utilisé.
  final GlassInputStyle? style;

  /// Hauteur du champ lorsque aucun style explicite n'est fourni.
  final double fieldHeight;

  /// Largeur du champ.
  ///
  /// Cette valeur est utilisée lorsque le composant reçoit une largeur
  /// explicite.
  ///
  /// Lorsque `double.infinity` est utilisé, la largeur réellement occupée
  /// par le champ parent est utilisée comme référence pour l'overlay.
  final double width;

  /// Libellé flottant du champ.
  final String label;

  /// Texte affiché lorsque le champ ne contient aucune date.
  final String hintText;

  /// Icône placée à gauche du champ.
  final IconData? prefixIcon;

  /// Date actuellement sélectionnée.
  ///
  /// Lorsqu'elle est définie, elle est affichée au format `dd/mm/yyyy`.
  final DateTime? selectedDate;

  /// Callback appelé lorsqu'une date valide est sélectionnée.
  ///
  /// Le callback peut provenir :
  ///
  /// - d'une sélection dans le calendrier ;
  /// - d'une saisie directe valide dans le champ.
  final void Function(DateTime date)? onDateSelected;

  /// Indique si le champ doit être affiché en état d'erreur.
  final bool hasError;

  /// Indique si le champ doit être affiché en état de succès.
  final bool hasSuccess;

  /// Layout explicite utilisé pour le composant.
  ///
  /// Utile notamment lorsqu'un contrôle est affiché dans une route séparée,
  /// un Dialog ou un Modal.
  ///
  /// Lorsque cette valeur est null, le composant récupère automatiquement
  /// le layout depuis [GlassLayoutScope].
  final GlassLayoutContext? layout;

  // ==========================================================================
  // CONSTRUCTOR
  // ==========================================================================

  const GlassDatePickerTextField({
    super.key,
    this.style,
    this.fieldHeight = 55.0,
    this.width = double.infinity,
    this.label = 'Date',
    this.hintText = 'Sélectionner une date...',
    this.selectedDate,
    this.onDateSelected,
    this.prefixIcon,
    this.hasError = false,
    this.hasSuccess = false,
    this.layout,
  });

  // ==========================================================================
  // EFFECTIVE STYLE
  // ==========================================================================

  /// Style effectivement utilisé par le composant.
  ///
  /// Le style explicite reste prioritaire.
  ///
  /// Lorsque aucun style n'est fourni, on crée un style par défaut dont
  /// la hauteur respecte [fieldHeight].
  GlassInputStyle get effectiveStyle {
    return style ?? GlassInputStyle(fieldHeight: fieldHeight);
  }

  // ==========================================================================
  // STATE
  // ==========================================================================

  @override
  ConsumerState<GlassDatePickerTextField> createState() =>
      GlassDatePickerTextFieldState();
}
