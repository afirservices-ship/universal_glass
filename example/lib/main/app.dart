import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/core/routing/app_router.dart';
import 'package:universal_glass_example/core/routing/app_routes.dart';

/// Application de démonstration Universal Glass.
///
/// Responsabilités :
/// - écouter les changements du thème Material ;
/// - écouter les changements du thème Glass ;
/// - configurer les thèmes clair et sombre de Material ;
/// - initialiser la navigation à partir de [AppRouter] ;
/// - fournir le point d'entrée visuel de l'application.
///
/// L'initialisation de Riverpod et de SharedPreferences reste
/// dans `main.dart`.
class GlassExampleApp extends ConsumerWidget {
  const GlassExampleApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ========================================================================
    // THÈME MATERIAL
    // ========================================================================
    //
    // Seul le ThemeMode Material est sélectionné ici.
    // Le reste de l'état du thème Glass n'est pas nécessaire pour cette valeur.

    final ThemeMode themeMode = ref.watch(
      themeProvider.select(
        (state) => state.materialThemeMode,
      ),
    );

    // ========================================================================
    // THÈME UNIVERSAL GLASS
    // ========================================================================
    //
    // L'écoute globale permet à l'application de réagir aux changements
    // de l'état du thème Glass, même si certaines pages ne lisent pas
    // directement tous les paramètres du thème.
    //
    // Si les dépendances du projet permettent une écoute plus ciblée,
    // cette écoute pourra ensuite être optimisée.

    ref.watch(glassThemeProvider);

    // ========================================================================
    // APPLICATION MATERIAL
    // ========================================================================

    return MaterialApp(
      title: 'Glass UI Showcase',
      debugShowCheckedModeBanner: false,

      // Thème Material clair.
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
      ),

      // Thème Material sombre.
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
      ),

      // Le mode Material est piloté par Universal Glass.
      themeMode: themeMode,

      // Route affichée au démarrage.
      initialRoute: AppRoutes.home,

      // Génération centralisée des routes.
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}