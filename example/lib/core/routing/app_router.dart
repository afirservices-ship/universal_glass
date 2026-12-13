import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/core/routing/app_route_definition.dart';
import 'package:universal_glass_example/core/routing/app_routes.dart';
import 'package:universal_glass_example/core/routing/registry/app_route_registry.dart';

import 'package:universal_glass_example/home/widgets/home_phone_input_preview.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_settings.dart';

/// Routeur central de l'application.
///
/// Responsabilités :
/// - initialiser les dépendances de navigation ;
/// - fournir les routes déclarées dans [AppRouteRegistry] ;
/// - exposer les routes d'accès rapide ;
/// - construire les routes Flutter ;
/// - charger les paramètres d'apparence enregistrés ;
/// - afficher une page de secours pour les routes inconnues.
///
/// Initialisation attendue dans `main.dart` :
///
/// ```dart
/// final SharedPreferences prefs =
///     await SharedPreferences.getInstance();
///
/// AppRouter.init(prefs);
///
/// runApp(const MyApp());
/// ```
abstract final class AppRouter {
  // ===========================================================================
  // DÉPENDANCES
  // ===========================================================================

  /// Contrôleur partagé des champs de saisie téléphonique.
  ///
  /// Il est initialisé par [init] et réutilisé dans les différentes pages.
  static late final PhoneInputController sharedPhoneController;

  /// Instance des préférences locales.
  static late final SharedPreferences _prefs;

  /// Indique si le routeur a été initialisé.
  static bool _initialized = false;

  /// Cache des routes pour éviter leur reconstruction répétée.
  static List<AppRouteDefinition>? _cachedRoutes;

  // ===========================================================================
  // INITIALISATION
  // ===========================================================================

  /// Indique si le routeur est initialisé.
  static bool get isInitialized => _initialized;

  /// Initialise les dépendances nécessaires au routeur.
  ///
  /// Cette méthode doit être appelée avant l'utilisation des routes,
  /// idéalement avant `runApp`.
  ///
  /// Un second appel est ignoré afin de préserver les dépendances partagées.
  static void init(SharedPreferences prefs) {
    if (_initialized) {
      return;
    }

    _prefs = prefs;

    sharedPhoneController = PhoneInputController(
      preferences: prefs,
    );

    _initialized = true;
  }

  /// Vérifie que le routeur a été initialisé.
  ///
  /// Une exception explicite est levée si une route est demandée
  /// avant l'appel à [init].
  static void _ensureInitialized() {
    if (!_initialized) {
      throw StateError(
        'AppRouter.init(prefs) doit être appelé avant d’utiliser les routes.',
      );
    }
  }

  // ===========================================================================
  // PARAMÈTRES D'APPARENCE
  // ===========================================================================

  /// Charge les paramètres d'apparence enregistrés localement.
  ///
  /// Si aucune configuration n'est disponible ou si le JSON est invalide,
  /// les paramètres par défaut sont utilisés.
  static AppearanceSettings _loadAppearanceSettings() {
    _ensureInitialized();

    final String? jsonString = _prefs.getString('appearance_settings');

    if (jsonString == null || jsonString.trim().isEmpty) {
      return const AppearanceSettings();
    }

    try {
      final Object? decoded = jsonDecode(jsonString);

      if (decoded is! Map) {
        throw const FormatException(
          'Les paramètres d’apparence doivent être un objet JSON.',
        );
      }

      return AppearanceSettings.fromJson(
        Map<String, dynamic>.from(decoded),
      );
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'AppRouter',
          context: ErrorDescription(
            'pendant le chargement des paramètres d’apparence',
          ),
        ),
      );

      return const AppearanceSettings();
    }
  }

  // ===========================================================================
  // REGISTRE DES ROUTES
  // ===========================================================================

  /// Fournit toutes les routes déclarées dans [AppRouteRegistry].
  ///
  /// La liste est construite une seule fois puis mise en cache.
  ///
  /// La page de prévisualisation téléphonique reçoit le contrôleur partagé
  /// et les paramètres d'apparence chargés depuis les préférences.
  static List<AppRouteDefinition> get routes {
    _ensureInitialized();

    return _cachedRoutes ??= List<AppRouteDefinition>.unmodifiable(
      AppRouteRegistry.routes(
        buildPhoneInputPreview: () {
          return HomePhoneInputPreview(
            phoneController: sharedPhoneController,
            settings: _loadAppearanceSettings(),
          );
        },
      ),
    );
  }

  /// Fournit uniquement les routes visibles dans les accès rapides.
  ///
  /// La liste retournée ne peut pas modifier la liste principale des routes.
  static List<AppRouteDefinition> get quickAccessRoutes {
    return List<AppRouteDefinition>.unmodifiable(
      routes.where(
        (AppRouteDefinition route) => route.showInQuickAccess,
      ),
    );
  }

  // ===========================================================================
  // NAVIGATION FLUTTER
  // ===========================================================================

  /// Génère une route Flutter à partir de son nom.
  ///
  /// Si aucune route ne correspond à [settings.name], une page de secours
  /// est affichée.
  static Route<dynamic> generateRoute(RouteSettings settings) {
    _ensureInitialized();

    for (final AppRouteDefinition route in routes) {
      if (route.route == settings.name) {
        return MaterialPageRoute<dynamic>(
          settings: settings,
          builder: route.builder,
        );
      }
    }

    return MaterialPageRoute<dynamic>(
      settings: settings,
      builder: (_) => const _UnknownRoutePage(),
    );
  }
}

// =============================================================================
// PAGE DE SECOURS
// =============================================================================

/// Page affichée lorsqu'une route demandée n'existe pas.
class _UnknownRoutePage extends StatelessWidget {
  const _UnknownRoutePage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 60,
              ),
              const SizedBox(height: 16),
              const Text(
                'Page introuvable',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    AppRoutes.home,
                    (Route<dynamic> route) => false,
                  );
                },
                child: const Text('Retour à l’accueil'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}