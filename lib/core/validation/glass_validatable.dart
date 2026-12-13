/// Contrat commun pour les composants Universal Glass validables.
///
/// Un composant qui implémente [GlassValidatable] peut participer
/// automatiquement à la validation centralisée d'un formulaire via
/// [GlassValidationRegistry].
///
/// Le composant reste responsable de sa propre validation et de son propre
/// état visuel de validation.
///
/// Exemple :
///
/// ```dart
/// class MyFieldState extends State<MyField>
///     implements GlassValidatable {
///   @override
///   bool validate() {
///     // Effectuer la validation du champ.
///     return true;
///   }
///
///   @override
///   void resetValidation() {
///     // Effacer l'état d'erreur du champ.
///   }
/// }
/// ```
///
/// Une fois placé sous un [GlassValidationScope], le composant peut être
/// enregistré automatiquement dans le registre et validé avec :
///
/// ```dart
/// registry.validateAll();
/// ```
///
/// Pour effacer les erreurs sans relancer la validation :
///
/// ```dart
/// registry.resetValidation();
/// ```
///
/// Le contrat ne dépend volontairement ni de [BuildContext], ni de
/// [FormState], ni d'un [GlobalKey]. Chaque composant reste ainsi responsable
/// de sa propre logique de validation.
abstract interface class GlassValidatable {
  /// Valide l'état courant du composant.
  ///
  /// Retourne `true` lorsque la valeur courante est valide.
  ///
  /// Retourne `false` lorsqu'une erreur de validation est détectée.
  ///
  /// L'implémentation peut mettre à jour son état interne afin d'afficher
  /// les erreurs de validation à l'utilisateur.
  bool validate();

  /// Réinitialise l'état de validation du composant.
  ///
  /// Cette méthode ne doit effectuer aucune validation.
  ///
  /// Elle doit uniquement :
  ///
  /// - effacer l'erreur courante ;
  /// - remettre l'état visuel de validation à son état neutre ;
  /// - réinitialiser les indicateurs internes liés à la validation.
  ///
  /// Elle ne doit pas modifier la valeur du champ.
  void resetValidation();
}