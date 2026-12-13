import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:universal_glass/glass.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_operation_result.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_settings.dart';

import 'appearance_profiles.dart';
import 'appearance_profiles_codec.dart';

class AppearanceProfilesService {
  AppearanceProfilesService._();

  static const String defaultFileName =
      'universal_glass_appearance_profiles.json';

  // ===========================================================================
  // CODEC
  // ===========================================================================

  static String encode({
    required AppearanceProfiles profiles,
    required AppThemeMode activeMode,
    required GlassVisualStyle activeVisual,
    bool pretty = true,
  }) {
    return AppearanceProfilesCodec.encode(
      profiles: profiles,
      activeMode: activeMode,
      activeVisual: activeVisual,
      pretty: pretty,
    );
  }

  static AppearanceProfilesDocument decode({
    required String source,
    required AppearanceProfiles fallback,
    AppThemeMode fallbackActiveMode = AppThemeMode.system,
    GlassVisualStyle fallbackActiveVisual = GlassVisualStyle.aqua,
  }) {
    return AppearanceProfilesCodec.decode(
      source: source,
      fallback: fallback,
      fallbackActiveMode: fallbackActiveMode,
      fallbackActiveVisual: fallbackActiveVisual,
    );
  }

  // ===========================================================================
  // FILE PICKER — IMPORT
  // ===========================================================================

  /// Importe le contenu d'un fichier JSON.
  ///
  /// Le résultat permet de distinguer explicitement :
  ///
  /// - [AppearanceOperationStatus.success]
  /// - [AppearanceOperationStatus.cancelled]
  /// - [AppearanceOperationStatus.error]
  ///
  /// En cas de succès, [AppearanceOperationResult.data] contient le JSON.
  static Future<AppearanceOperationResult<String>> importJson() async {
    try {
      final FilePickerResult? result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );

      if (result == null || result.files.isEmpty) {
        return const AppearanceOperationResult<String>.cancelled(
          message: 'Importation annulée.',
        );
      }

      final PlatformFile file = result.files.first;

      // -----------------------------------------------------------------------
      // WEB / MEMORY
      // -----------------------------------------------------------------------

      if (file.bytes != null) {
        final String json = utf8.decode(file.bytes!);

        if (json.trim().isEmpty) {
          return const AppearanceOperationResult<String>.error(
            message: 'Le fichier sélectionné est vide.',
          );
        }

        return AppearanceOperationResult<String>.success(
          data: json,
          message: 'Fichier importé avec succès.',
        );
      }

      // -----------------------------------------------------------------------
      // FILE SYSTEM
      // -----------------------------------------------------------------------

      if (file.path != null) {
        final String json = await File(file.path!).readAsString();

        if (json.trim().isEmpty) {
          return const AppearanceOperationResult<String>.error(
            message: 'Le fichier sélectionné est vide.',
          );
        }

        return AppearanceOperationResult<String>.success(
          data: json,
          message: 'Fichier importé avec succès.',
        );
      }

      return const AppearanceOperationResult<String>.error(
        message: 'Impossible de lire le fichier sélectionné.',
      );
    } on FormatException catch (error, stackTrace) {
      debugPrint('importJson FORMAT ERROR: $error');

      return AppearanceOperationResult<String>.error(
        message: 'Le fichier sélectionné contient des données invalides.',
        error: error,
        stackTrace: stackTrace,
      );
    } catch (error, stackTrace) {
      debugPrint('importJson ERROR: $error');

      return AppearanceOperationResult<String>.error(
        message: 'Impossible d’importer le fichier.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  static Future<AppearanceOperationResult<String>>
      importJsonFromPlatform() {
    return importJson();
  }

  // ===========================================================================
  // FILE PICKER — EXPORT
  // ===========================================================================

  /// Exporte un JSON vers le sélecteur de fichiers de la plateforme.
  ///
  /// Le résultat permet de distinguer explicitement :
  ///
  /// - succès ;
  /// - annulation ;
  /// - erreur.
  ///
  /// En cas de succès, [AppearanceOperationResult.data] contient :
  ///
  /// - le chemin du fichier sur les plateformes concernées ;
  /// - le nom du fichier sur Web.
  static Future<AppearanceOperationResult<String>> exportJsonToPlatform({
    required String jsonString,
    required String fileName,
  }) async {
    try {
      if (jsonString.trim().isEmpty) {
        return const AppearanceOperationResult<String>.error(
          message: 'Impossible d’exporter une configuration vide.',
        );
      }

      final Uint8List bytes = Uint8List.fromList(
        utf8.encode(jsonString),
      );

      final String normalizedFileName = _normalizeFileName(fileName);

      final String? path = await FilePicker.saveFile(
        dialogTitle: 'Exporter apparence',
        fileName: normalizedFileName,
        bytes: bytes,
      );

      // -----------------------------------------------------------------------
      // WEB
      // -----------------------------------------------------------------------
      //
      // Sur Web, saveFile peut retourner null alors que le téléchargement
      // a bien été déclenché.
      // -----------------------------------------------------------------------

      if (kIsWeb) {
        return AppearanceOperationResult<String>.success(
          data: normalizedFileName,
          message: 'Configuration exportée avec succès.',
        );
      }

      // -----------------------------------------------------------------------
      // ANNULATION
      // -----------------------------------------------------------------------

      if (path == null || path.trim().isEmpty) {
        return const AppearanceOperationResult<String>.cancelled(
          message: 'Exportation annulée.',
        );
      }

      // -----------------------------------------------------------------------
      // SUCCÈS
      // -----------------------------------------------------------------------

      return AppearanceOperationResult<String>.success(
        data: path,
        message: 'Configuration exportée avec succès.',
      );
    } catch (error, stackTrace) {
      debugPrint('exportJsonToPlatform ERROR: $error');

      return AppearanceOperationResult<String>.error(
        message: 'Impossible d’exporter la configuration.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  // ===========================================================================
  // LOCAL FILE
  // ===========================================================================

  static Future<String?> saveJsonToLocalFile({
    required String jsonString,
    required String fileName,
  }) async {
    final Directory directory =
        await getApplicationDocumentsDirectory();

    final File file = File(
      '${directory.path}/${_normalizeFileName(fileName)}',
    );

    await file.writeAsString(jsonString);

    return file.path;
  }

  static Future<String?> readLocalJsonFile({
    required String fileName,
  }) async {
    final Directory directory =
        await getApplicationDocumentsDirectory();

    final File file = File(
      '${directory.path}/${_normalizeFileName(fileName)}',
    );

    if (!await file.exists()) {
      return null;
    }

    return file.readAsString();
  }

  static Future<void> deleteLocalJsonFile({
    required String fileName,
  }) async {
    final Directory directory =
        await getApplicationDocumentsDirectory();

    final File file = File(
      '${directory.path}/${_normalizeFileName(fileName)}',
    );

    if (await file.exists()) {
      await file.delete();
    }
  }

  static Future<DateTime?> localJsonLastModified({
    required String fileName,
  }) async {
    final Directory directory =
        await getApplicationDocumentsDirectory();

    final File file = File(
      '${directory.path}/${_normalizeFileName(fileName)}',
    );

    if (!await file.exists()) {
      return null;
    }

    return file.lastModified();
  }

  // ===========================================================================
  // PROFILES IMPORT
  // ===========================================================================

  /// Importe directement un document d'apparence.
  ///
  /// Contrairement à l'ancienne version, l'annulation n'est plus transformée
  /// silencieusement en fallback.
  static Future<AppearanceOperationResult<AppearanceProfilesDocument>>
      importProfiles({
    required AppearanceProfiles fallback,
    AppThemeMode fallbackActiveMode = AppThemeMode.system,
    GlassVisualStyle fallbackActiveVisual = GlassVisualStyle.aqua,
  }) async {
    final AppearanceOperationResult<String> fileResult =
        await importJson();

    // -------------------------------------------------------------------------
    // ANNULATION
    // -------------------------------------------------------------------------

    if (fileResult.isCancelled) {
      return AppearanceOperationResult<AppearanceProfilesDocument>.cancelled(
        message: fileResult.message ?? 'Importation annulée.',
      );
    }

    // -------------------------------------------------------------------------
    // ERREUR DE LECTURE
    // -------------------------------------------------------------------------

    if (fileResult.isError) {
      return AppearanceOperationResult<AppearanceProfilesDocument>.error(
        message: fileResult.message ?? 'Impossible d’importer le fichier.',
        error: fileResult.error,
        stackTrace: fileResult.stackTrace,
      );
    }

    // -------------------------------------------------------------------------
    // VALIDATION / DÉCODAGE
    // -------------------------------------------------------------------------

    final String? jsonString = fileResult.data;

    if (jsonString == null || jsonString.trim().isEmpty) {
      return const AppearanceOperationResult<AppearanceProfilesDocument>.error(
        message: 'Le fichier importé est vide.',
      );
    }

    try {
      final AppearanceProfilesDocument document = decode(
        source: jsonString,
        fallback: fallback,
        fallbackActiveMode: fallbackActiveMode,
        fallbackActiveVisual: fallbackActiveVisual,
      );

      return AppearanceOperationResult<AppearanceProfilesDocument>.success(
        data: document,
        message: 'Configuration importée avec succès.',
      );
    } catch (error, stackTrace) {
      debugPrint('importProfiles DECODE ERROR: $error');

      return AppearanceOperationResult<AppearanceProfilesDocument>.error(
        message: 'Le fichier ne contient pas une configuration valide.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  // ===========================================================================
  // PROFILES EXPORT
  // ===========================================================================

  static Future<AppearanceOperationResult<String>> exportProfiles({
    required AppearanceProfiles profiles,
    required AppThemeMode activeMode,
    required GlassVisualStyle activeVisual,
    String? fileName,
    bool pretty = true,
  }) async {
    try {
      final String jsonString = encode(
        profiles: profiles,
        activeMode: activeMode,
        activeVisual: activeVisual,
        pretty: pretty,
      );

      return await exportJsonToPlatform(
        jsonString: jsonString,
        fileName: _normalizeFileName(fileName),
      );
    } catch (error, stackTrace) {
      debugPrint('exportProfiles ERROR: $error');

      return AppearanceOperationResult<String>.error(
        message: 'Impossible de préparer l’exportation.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  // ===========================================================================
  // LOCAL PROFILES
  // ===========================================================================

  static Future<String?> saveLocal({
    required AppearanceProfiles profiles,
    required AppThemeMode activeMode,
    required GlassVisualStyle activeVisual,
    String? fileName,
    bool pretty = true,
  }) async {
    final String jsonString = encode(
      profiles: profiles,
      activeMode: activeMode,
      activeVisual: activeVisual,
      pretty: pretty,
    );

    return saveJsonToLocalFile(
      jsonString: jsonString,
      fileName: _normalizeFileName(fileName),
    );
  }

  static Future<String?> readLocalJson({
    String? fileName,
  }) async {
    final String? source = await readLocalJsonFile(
      fileName: _normalizeFileName(fileName),
    );

    if (source == null || source.trim().isEmpty) {
      return null;
    }

    return source;
  }

  static Future<AppearanceProfilesDocument> readLocal({
    required AppearanceProfiles fallback,
    AppThemeMode fallbackActiveMode = AppThemeMode.system,
    GlassVisualStyle fallbackActiveVisual = GlassVisualStyle.aqua,
    String? fileName,
  }) async {
    final String? jsonString = await readLocalJson(
      fileName: fileName,
    );

    if (jsonString == null) {
      return AppearanceProfilesDocument(
        profiles: fallback,
        activeMode: fallbackActiveMode,
        activeVisual: fallbackActiveVisual,
      );
    }

    return decode(
      source: jsonString,
      fallback: fallback,
      fallbackActiveMode: fallbackActiveMode,
      fallbackActiveVisual: fallbackActiveVisual,
    );
  }

  static Future<void> deleteLocal({
    String? fileName,
  }) {
    return deleteLocalJsonFile(
      fileName: _normalizeFileName(fileName),
    );
  }

  static Future<DateTime?> localLastModified({
    String? fileName,
  }) {
    return localJsonLastModified(
      fileName: _normalizeFileName(fileName),
    );
  }

  // ===========================================================================
  // SAVE + EXPORT
  // ===========================================================================

  /// Sauvegarde localement puis exporte vers la plateforme.
  ///
  /// Si la sauvegarde locale réussit mais que l'utilisateur annule ensuite
  /// l'export, le résultat final est [cancelled].
  ///
  /// Une erreur d'export est retournée comme [error].
  static Future<AppearanceOperationResult<String>> saveAndExport({
    required AppearanceProfiles profiles,
    required AppThemeMode activeMode,
    required GlassVisualStyle activeVisual,
    String? fileName,
    bool pretty = true,
  }) async {
    try {
      final String normalizedFileName =
          _normalizeFileName(fileName);

      final String jsonString = encode(
        profiles: profiles,
        activeMode: activeMode,
        activeVisual: activeVisual,
        pretty: pretty,
      );

      await saveJsonToLocalFile(
        jsonString: jsonString,
        fileName: normalizedFileName,
      );

      return exportJsonToPlatform(
        jsonString: jsonString,
        fileName: normalizedFileName,
      );
    } catch (error, stackTrace) {
      debugPrint('saveAndExport ERROR: $error');

      return AppearanceOperationResult<String>.error(
        message: 'Impossible de sauvegarder la configuration.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  // ===========================================================================
  // VALIDATION
  // ===========================================================================

  static bool isValidJson(String source) {
    if (source.trim().isEmpty) {
      return false;
    }

    try {
      AppearanceProfilesCodec.decode(
        source: source,
        fallback: const AppearanceProfiles(
          aqua: AppearanceSettings(),
          classic: AppearanceSettings(),
          light: AppearanceSettings(),
          dark: AppearanceSettings(),
        ),
      );

      return true;
    } catch (_) {
      return false;
    }
  }

  // ===========================================================================
  // HELPERS
  // ===========================================================================

  static String _normalizeFileName(String? fileName) {
    final String value =
        fileName?.trim().isNotEmpty == true
            ? fileName!.trim()
            : defaultFileName;

    if (value.toLowerCase().endsWith('.json')) {
      return value;
    }

    return '$value.json';
  }
}