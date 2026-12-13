import 'package:flutter/widgets.dart';

import 'glass_validatable.dart';

/// Registre centralisé des champs validables d'un formulaire.
///
/// Les champs implémentant [GlassValidatable] s'enregistrent automatiquement
/// lorsqu'ils sont placés sous un [GlassValidationScope].
///
/// Exemple :
///
/// ```dart
/// final registry = GlassValidationRegistry();
///
/// GlassValidationScope(
///   registry: registry,
///   child: GlassForm(
///     children: [
///       AfirTextField(...),
///       AfirDropdownText(...),
///       AfirPhoneInput(...),
///     ],
///   ),
/// );
///
/// final isValid = registry.validateAll();
/// ```
///
/// Aucun [GlobalKey] individuel n'est nécessaire pour déclencher la
/// validation des champs.
class GlassValidationRegistry {
  final List<GlassValidatable> _fields = <GlassValidatable>[];

  /// Nombre de champs actuellement enregistrés.
  int get length => _fields.length;

  /// Enregistre un champ validable.
  ///
  /// Un même champ ne peut être enregistré qu'une seule fois.
  ///
  /// L'enregistrement est généralement effectué automatiquement par les
  /// composants qui implémentent [GlassValidatable].
  void register(GlassValidatable field) {
    if (_fields.contains(field)) {
      return;
    }

    _fields.add(field);
  }

  /// Retire un champ du registre.
  ///
  /// Cette méthode est généralement appelée automatiquement lorsque le champ
  /// quitte l'arbre des widgets.
  void unregister(GlassValidatable field) {
    _fields.remove(field);
  }

  /// Valide tous les champs actuellement enregistrés.
  ///
  /// Tous les champs sont validés, même lorsqu'un champ précédent est
  /// invalide, afin que toutes les erreurs puissent être affichées
  /// simultanément.
  ///
  /// Retourne `true` uniquement lorsque tous les champs sont valides.
  bool validateAll() {
    bool isValid = true;

    // Une copie protège le parcours si un champ modifie son enregistrement
    // pendant la validation.
    for (final GlassValidatable field
        in List<GlassValidatable>.of(_fields)) {
      if (!field.validate()) {
        isValid = false;
      }
    }

    return isValid;
  }

  /// Supprime tous les champs actuellement enregistrés.
  ///
  /// Utile notamment lors de la destruction du propriétaire du registre.
  void clear() {
    _fields.clear();
  }

  /// Réinitialise l'état de validation de tous les champs.
///
/// Cette méthode n'effectue aucune validation.
void resetValidation() {
  for (final GlassValidatable field
      in List<GlassValidatable>.of(_fields)) {
    field.resetValidation();
  }
}
}



/// Scope fournissant un [GlassValidationRegistry] aux champs descendants.
///
/// Les composants validables utilisent ce scope pour découvrir
/// automatiquement le registre auquel ils doivent s'enregistrer.
///
/// Exemple :
///
/// ```dart
/// final registry = GlassValidationRegistry();
///
/// GlassValidationScope(
///   registry: registry,
///   child: MyForm(),
/// );
/// ```
///
/// Un composant peut ensuite récupérer le registre avec :
///
/// ```dart
/// final registry = GlassValidationScope.maybeOf(context);
/// ```
///
/// ou, lorsqu'un registre est obligatoire :
///
/// ```dart
/// final registry = GlassValidationScope.of(context);
/// ```
class GlassValidationScope extends InheritedWidget {
  /// Registre associé au formulaire.
  final GlassValidationRegistry registry;

  const GlassValidationScope({
    required this.registry,
    required super.child,
    super.key,
  });

  /// Récupère le registre depuis le contexte.
  ///
  /// Retourne `null` lorsqu'aucun [GlassValidationScope] parent n'est
  /// disponible.
  static GlassValidationRegistry? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<GlassValidationScope>()
        ?.registry;
  }

  /// Récupère le registre depuis le contexte.
  ///
  /// Lance une assertion descriptive en mode debug lorsqu'aucun
  /// [GlassValidationScope] parent n'est disponible.
  ///
  /// Utiliser [maybeOf] lorsqu'un registre est optionnel.
  static GlassValidationRegistry of(BuildContext context) {
    final GlassValidationRegistry? registry = maybeOf(context);

    assert(
      registry != null,
      'GlassValidationScope.of() appelé sans GlassValidationScope parent.',
    );

    return registry!;
  }

  @override
  bool updateShouldNotify(GlassValidationScope oldWidget) {
    return !identical(registry, oldWidget.registry);
  }
}