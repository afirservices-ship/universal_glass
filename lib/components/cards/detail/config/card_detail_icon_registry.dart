
import 'package:flutter/material.dart';

/// ============================================================================
/// CARD DETAIL ICON REGISTRY
/// ============================================================================
///
/// Registre des icônes utilisables dans les configurations de fiches détaillées.
///
/// Une configuration externe peut référencer une icône par sa clé :
///
/// ```json
/// {
///   "iconKey": "payments"
/// }
/// ```
///
/// Le registre transforme cette clé en [IconData].
///
/// Le registre par défaut fournit les icônes intégrées au package.
/// Une application peut également créer son propre registre pour ajouter
/// des icônes métier sans modifier le registre intégré.
///
/// Exemple :
///
/// ```dart
/// final registry = CardDetailIconRegistry.withCustomIcons(
///   customIcons: {
///     'property_manager': Icons.real_estate_agent_rounded,
///     'contract_signed': Icons.verified_rounded,
///   },
/// );
///
/// final icon = registry.resolve('property_manager');
/// ```
///
/// Important : les icônes personnalisées doivent être enregistrées dans
/// le code de l'application. Une configuration JSON seule ne peut pas
/// construire arbitrairement un objet [IconData].
@immutable
class CardDetailIconRegistry {
  CardDetailIconRegistry._({
    required Map<String, IconData> icons,
  }) : _icons = Map<String, IconData>.unmodifiable(
          _normalizeIcons(icons),
        );

  /// Crée un registre utilisant les icônes intégrées et des icônes
  /// personnalisées propres à l'application.
  ///
  /// Les icônes personnalisées peuvent remplacer les icônes intégrées
  /// lorsqu'elles utilisent la même clé.
  factory CardDetailIconRegistry.withCustomIcons({
    Map<String, IconData> customIcons = const <String, IconData>{},
  }) {
    return CardDetailIconRegistry._(
      icons: <String, IconData>{
        ...defaultIcons,
        ...customIcons,
      },
    );
  }

  /// Registre par défaut utilisé par le package.
  static final CardDetailIconRegistry instance =
      CardDetailIconRegistry.withCustomIcons();

  /// Icônes intégrées disponibles par défaut.
  static const Map<String, IconData> defaultIcons = <String, IconData>{
    // ------------------------------------------------------------------------
    // INFORMATIONS GÉNÉRALES
    // ------------------------------------------------------------------------
    'info': Icons.info_outline_rounded,
    'help': Icons.help_outline_rounded,
    'description': Icons.description_outlined,
    'visibility': Icons.visibility_outlined,
    'check': Icons.check_circle_outline_rounded,
    'check_circle': Icons.check_circle_rounded,
    'warning': Icons.warning_amber_rounded,

    // ------------------------------------------------------------------------
    // IMMOBILIER
    // ------------------------------------------------------------------------
    'home': Icons.home_rounded,
    'home_outlined': Icons.home_outlined,
    'home_work': Icons.home_work_outlined,

    'landscape': Icons.landscape_rounded,

    'location': Icons.location_on_rounded,
    'location_on': Icons.location_on_rounded,
    'location_outlined': Icons.location_on_outlined,

    // Chambres
    'bedroom': Icons.bedroom_parent_rounded,
    'bedroom_parent': Icons.bedroom_parent_rounded,
    'bed': Icons.bed_rounded,

    // Salles de bain
    'bathroom': Icons.bathtub_outlined,
    'bathtub': Icons.bathtub_outlined,

    // Pièces et équipements
    'weekend': Icons.weekend_rounded,
    'garage': Icons.garage_outlined,
    'pool': Icons.pool_rounded,
    'square_foot': Icons.square_foot_rounded,
    'apartment': Icons.apartment_rounded,
    'construction': Icons.construction_rounded,
    'key': Icons.key_rounded,

    // ------------------------------------------------------------------------
    // FINANCES
    // ------------------------------------------------------------------------
    'payments': Icons.payments_rounded,
    'price': Icons.price_change_rounded,
    'money': Icons.attach_money_rounded,
    'account_balance': Icons.account_balance_rounded,
    'receipt': Icons.receipt_long_rounded,
    'wallet': Icons.account_balance_wallet_rounded,
    'trending_up': Icons.trending_up_rounded,

    // ------------------------------------------------------------------------
    // PERSONNES ET CONTACTS
    // ------------------------------------------------------------------------
    'person': Icons.person_rounded,
    'people': Icons.people_alt_rounded,
    'phone': Icons.phone_rounded,
    'email': Icons.email_outlined,
    'contact': Icons.contact_phone_rounded,
    'business': Icons.business_rounded,

    // ------------------------------------------------------------------------
    // TEMPS ET DISPONIBILITÉ
    // ------------------------------------------------------------------------
    'calendar': Icons.calendar_month_rounded,
    'schedule': Icons.schedule_rounded,
    'event': Icons.event_rounded,
    'history': Icons.history_rounded,
    'update': Icons.update_rounded,

    // ------------------------------------------------------------------------
    // DOCUMENTS
    // ------------------------------------------------------------------------
    'document': Icons.description_rounded,
    'folder': Icons.folder_rounded,
    'file': Icons.insert_drive_file_rounded,
    'download': Icons.download_rounded,
    'upload': Icons.upload_rounded,

    // ------------------------------------------------------------------------
    // ACTIONS
    // ------------------------------------------------------------------------
    'share': Icons.share_rounded,
    'favorite': Icons.favorite_rounded,
    'favorite_border': Icons.favorite_border_rounded,
    'edit': Icons.edit_rounded,
    'delete': Icons.delete_outline_rounded,
    'settings': Icons.settings_rounded,
    'search': Icons.search_rounded,
    'filter': Icons.filter_list_rounded,
    'more': Icons.more_horiz_rounded,
    'arrow_forward': Icons.arrow_forward_rounded,
    'arrow_back': Icons.arrow_back_rounded,

    // ------------------------------------------------------------------------
    // MÉDIAS ET CULTURE
    // ------------------------------------------------------------------------
    'image': Icons.image_rounded,
    'photo': Icons.photo_camera_rounded,
    'video': Icons.videocam_rounded,
    'movie': Icons.movie_rounded,
    'music': Icons.music_note_rounded,
    'play': Icons.play_circle_outline_rounded,

    // ------------------------------------------------------------------------
    // TRANSPORT ET VOYAGE
    // ------------------------------------------------------------------------
    'car': Icons.directions_car_rounded,
    'flight': Icons.flight_rounded,
    'hotel': Icons.hotel_rounded,
    'map': Icons.map_rounded,
    'explore': Icons.explore_rounded,
  };

  /// Map effective du registre.
  ///
  /// Contient les icônes intégrées et les éventuelles icônes personnalisées.
  final Map<String, IconData> _icons;

  // ==========================================================================
  // NORMALISATION
  // ==========================================================================

  /// Normalise une clé pour rendre la résolution insensible à la casse
  /// et aux espaces au début ou à la fin.
  ///
  /// Exemple : ` ' Bedroom_Parent ' ` devient `bedroom_parent`.
  static String normalizeKey(String key) {
    return key.trim().toLowerCase();
  }

  /// Normalise les clés d'une map d'icônes.
  ///
  /// Les clés vides sont ignorées.
  static Map<String, IconData> _normalizeIcons(
    Map<String, IconData> source,
  ) {
    final Map<String, IconData> result = <String, IconData>{};

    for (final MapEntry<String, IconData> entry in source.entries) {
      final String key = normalizeKey(entry.key);

      if (key.isEmpty) {
        continue;
      }

      result[key] = entry.value;
    }

    return result;
  }

  // ==========================================================================
  // RÉSOLUTION D'ICÔNES
  // ==========================================================================

  /// Résout une clé en icône.
  ///
  /// Retourne [null] lorsque la clé est absente ou inconnue.
  ///
  /// Cette méthode utilise le registre courant, y compris ses icônes
  /// personnalisées éventuelles.
  IconData? resolve(String? key) {
    if (key == null || key.trim().isEmpty) {
      return null;
    }

    return _icons[normalizeKey(key)];
  }

  /// Résout une clé en utilisant une icône de remplacement si nécessaire.
  IconData resolveOrDefault(
    String? key, {
    required IconData fallback,
  }) {
    return resolve(key) ?? fallback;
  }

  /// Indique si une clé existe dans ce registre.
  bool contains(String? key) {
    if (key == null || key.trim().isEmpty) {
      return false;
    }

    return _icons.containsKey(normalizeKey(key));
  }

  // ==========================================================================
  // ACCÈS AU REGISTRE
  // ==========================================================================

  /// Retourne les clés disponibles dans ce registre.
  ///
  /// La liste retournée ne peut pas être modifiée.
  List<String> get availableKeys {
    return List<String>.unmodifiable(_icons.keys);
  }

  /// Retourne une vue non modifiable des icônes enregistrées.
  Map<String, IconData> get registeredIcons => _icons;

  // ==========================================================================
  // COMPATIBILITÉ AVEC L'ANCIENNE API STATIQUE
  // ==========================================================================

  /// Alias statique des icônes intégrées.
  ///
  /// Permet de conserver les usages existants tels que :
  ///
  /// ```dart
  /// CardDetailIconRegistry.icons
  /// ```
  ///
  /// Cette map contient uniquement les icônes intégrées.
  static const Map<String, IconData> icons = defaultIcons;

  /// Résolution statique utilisant uniquement les icônes intégrées.
  ///
  /// Pour résoudre une icône personnalisée, utiliser une instance
  /// du registre et appeler [resolve].
  static IconData? resolveDefault(String? key) {
    if (key == null || key.trim().isEmpty) {
      return null;
    }

    return defaultIcons[normalizeKey(key)];
  }

  /// Résolution statique avec une icône de remplacement.
  static IconData resolveDefaultOr(
    String? key, {
    required IconData fallback,
  }) {
    return resolveDefault(key) ?? fallback;
  }

  /// Vérifie si une clé appartient au registre intégré.
  static bool containsDefault(String? key) {
    if (key == null || key.trim().isEmpty) {
      return false;
    }

    return defaultIcons.containsKey(normalizeKey(key));
  }

  /// Retourne les clés du registre intégré.
  static List<String> get defaultKeys {
    return List<String>.unmodifiable(defaultIcons.keys);
  }
}

