
import 'package:universal_glass_example/features/favorites/models/favorite_detail.dart';

/// ============================================================================
/// FAVORITE ITEM
/// ============================================================================
///
/// Représente un élément enregistré dans les favoris de l'application.
///
/// Le modèle est indépendant du type de contenu et de son interface graphique.
/// Il peut représenter une villa, un terrain, un client, une réservation ou
/// tout autre élément métier identifiable.
///
/// Les informations complémentaires sont stockées dans [details].
///
/// La date [createdAt] permet de trier les favoris chronologiquement.
///
/// La persistance est assurée par FavoriteRepository.
class FavoriteItem {
  const FavoriteItem({
    required this.id,
    required this.title,
    required this.type,
    this.subtitle,
    this.imageUrl,
    this.routeName,
    this.details = const <FavoriteDetail>[],
    this.createdAt,
  });

  /// Identifiant unique de l'élément métier.
  ///
  /// Cet identifiant permet de retrouver un favori et d'éviter les doublons.
  final String id;

  /// Titre affiché dans la liste des favoris.
  final String title;

  /// Type métier de l'élément.
  ///
  /// Exemples : villa, terrain, client, reservation.
  final String type;

  /// Informations complémentaires affichées sous le titre.
  final String? subtitle;

  /// URL ou chemin de l'image principale, si disponible.
  final String? imageUrl;

  /// Nom de route permettant éventuellement d'ouvrir l'élément.
  final String? routeName;

  /// Informations complémentaires propres à l'élément.
  ///
  /// Exemple : prix, localisation, surface, statut ou référence.
  final List<FavoriteDetail> details;

  /// Date de création du favori.
  ///
  /// Cette propriété est facultative pour préserver la compatibilité avec les
  /// favoris déjà enregistrés avant l'ajout de cette fonctionnalité.
  ///
  /// Une valeur nulle signifie que la date historique est inconnue.
  final DateTime? createdAt;

  /// Convertit le modèle en objet sérialisable en JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'type': type,
      'subtitle': subtitle,
      'imageUrl': imageUrl,
      'routeName': routeName,
      'details': details.map((detail) => detail.toJson()).toList(),
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  /// Reconstruit un favori depuis un objet JSON.
  ///
  /// Les anciens favoris qui ne possèdent pas de champ `details` sont
  /// reconstruits avec une liste vide.
  ///
  /// Les anciens favoris qui ne possèdent pas de champ `createdAt` restent
  /// compatibles : leur date sera définie à null.
  ///
  /// Une FormatException est levée lorsque les champs obligatoires sont
  /// absents ou invalides.
  factory FavoriteItem.fromJson(Map<String, dynamic> json) {
    final dynamic rawId = json['id'];
    final dynamic rawTitle = json['title'];
    final dynamic rawType = json['type'];
    final dynamic rawDetails = json['details'];
    final dynamic rawCreatedAt = json['createdAt'];

    if (rawId is! String ||
        rawId.trim().isEmpty ||
        rawTitle is! String ||
        rawTitle.trim().isEmpty ||
        rawType is! String ||
        rawType.trim().isEmpty) {
      throw const FormatException(
        'Les champs id, title et type sont obligatoires.',
      );
    }

    final List<FavoriteDetail> parsedDetails = <FavoriteDetail>[];

    if (rawDetails != null) {
      if (rawDetails is! List) {
        throw const FormatException(
          'Le champ details doit être une liste.',
        );
      }

      for (final dynamic entry in rawDetails) {
        if (entry is! Map) {
          throw const FormatException(
            'Chaque détail doit être un objet JSON.',
          );
        }

        parsedDetails.add(
          FavoriteDetail.fromJson(
            Map<String, dynamic>.from(entry),
          ),
        );
      }
    }

    DateTime? parsedCreatedAt;

    if (rawCreatedAt != null) {
      if (rawCreatedAt is! String) {
        throw const FormatException(
          'Le champ createdAt doit être une date au format texte.',
        );
      }

      parsedCreatedAt = DateTime.tryParse(rawCreatedAt);

      if (parsedCreatedAt == null) {
        throw const FormatException(
          'Le champ createdAt contient une date invalide.',
        );
      }
    }

    return FavoriteItem(
      id: rawId,
      title: rawTitle,
      type: rawType,
      subtitle: json['subtitle'] as String?,
      imageUrl: json['imageUrl'] as String?,
      routeName: json['routeName'] as String?,
      details: parsedDetails,
      createdAt: parsedCreatedAt,
    );
  }

  /// Crée une copie du favori en remplaçant les propriétés nécessaires.
  ///
  /// Par défaut, la date de création existante est conservée.
  FavoriteItem copyWith({
    String? id,
    String? title,
    String? type,
    String? subtitle,
    String? imageUrl,
    String? routeName,
    List<FavoriteDetail>? details,
    DateTime? createdAt,
  }) {
    return FavoriteItem(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      subtitle: subtitle ?? this.subtitle,
      imageUrl: imageUrl ?? this.imageUrl,
      routeName: routeName ?? this.routeName,
      details: details ?? this.details,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is FavoriteItem && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

