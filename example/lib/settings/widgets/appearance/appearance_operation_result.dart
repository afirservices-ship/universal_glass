/// ============================================================================
/// APPEARANCE OPERATION RESULT
/// ============================================================================
///
/// Résultat explicite d'une opération d'import/export d'apparence.
///
/// Permet de distinguer proprement :
/// - succès
/// - annulation utilisateur
/// - erreur
///
/// Le résultat peut également transporter une valeur retournée par
/// l'opération, par exemple le chemin du fichier exporté/importé.
/// ============================================================================

enum AppearanceOperationStatus {
  success,
  cancelled,
  error,
}

class AppearanceOperationResult<T> {
  final AppearanceOperationStatus status;
  final T? data;
  final String? message;
  final Object? error;
  final StackTrace? stackTrace;

  const AppearanceOperationResult._({
    required this.status,
    this.data,
    this.message,
    this.error,
    this.stackTrace,
  });

  /// ==========================================================================
  /// SUCCESS
  /// ==========================================================================

  const AppearanceOperationResult.success({
    T? data,
    String? message,
  }) : this._(
          status: AppearanceOperationStatus.success,
          data: data,
          message: message,
        );

  /// ==========================================================================
  /// CANCELLED
  /// ==========================================================================

  const AppearanceOperationResult.cancelled({
    T? data,
    String? message,
  }) : this._(
          status: AppearanceOperationStatus.cancelled,
          data: data,
          message: message,
        );

  /// ==========================================================================
  /// ERROR
  /// ==========================================================================

  const AppearanceOperationResult.error({
    String? message,
    Object? error,
    StackTrace? stackTrace,
  }) : this._(
          status: AppearanceOperationStatus.error,
          message: message,
          error: error,
          stackTrace: stackTrace,
        );

  /// ==========================================================================
  /// HELPERS
  /// ==========================================================================

  bool get isSuccess => status == AppearanceOperationStatus.success;

  bool get isCancelled => status == AppearanceOperationStatus.cancelled;

  bool get isError => status == AppearanceOperationStatus.error;

  bool get hasData => data != null;

  bool get hasMessage => message != null && message!.trim().isNotEmpty;
}