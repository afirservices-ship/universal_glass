import 'package:flutter/material.dart';

/// ============================================================================
/// MODÈLE DU CATALOGUE DES VILLAS
/// ============================================================================
///
/// Représente le catalogue chargé depuis assets/json/villas.json.
///
/// Le modèle prend en charge :
/// - les informations générales du catalogue ;
/// - les différents types de villas ;
/// - les compositions et finitions ;
/// - les fourchettes de prix ;
/// - les zones disponibles ;
/// - les conditions de paiement ;
/// - une ou plusieurs images par type de villa.
///
/// COMPATIBILITÉ DES IMAGES
///
/// Ancien format :
///   "image": "asset:assets/villas/f4_standard.png"
///
/// Nouveau format :
///   "images": [
///     "asset:assets/villas/f4_standard.png",
///     "asset:assets/villas/f4_standard_salon.png"
///   ]
///
/// La propriété image reste disponible pour les anciens composants.
/// La propriété images constitue la source principale de la galerie.
/// ============================================================================

class VillaSpecModel {
final String title;
final String subtitle;
final IconData icon;
final String? headerImage;
final List<VillaType> types;
final List<String> zones;
final List<PayCondition> conditions;

const VillaSpecModel({
required this.title,
required this.subtitle,
required this.icon,
this.headerImage,
required this.types,
required this.zones,
required this.conditions,
});

factory VillaSpecModel.fromJson(Map<String, dynamic> json) {
return VillaSpecModel(
title: _readString(json['title'], fallback: 'Catalogue des villas'),
subtitle: _readString(json['subtitle']),
icon: IconResolver.material(_readString(json['icon'], fallback: 'home')),
headerImage: _readNullableString(json['headerImage']),
types: _readList(json['types'])
.whereType<Map>()
.map(
(item) => VillaType.fromJson(
Map<String, dynamic>.from(item),
),
)
.toList(growable: false),
zones: _readList(json['zones'])
.map((item) => item.toString())
.toList(growable: false),
conditions: _readList(json['conditions'])
.whereType<Map>()
.map(
(item) => PayCondition.fromJson(
Map<String, dynamic>.from(item),
),
)
.toList(growable: false),
);
}

static String _readString(
dynamic value, {
String fallback = '',
}) {
if (value == null) return fallback;


final String result = value.toString().trim();
return result.isEmpty ? fallback : result;


}

static String? _readNullableString(dynamic value) {
if (value == null) return null;


final String result = value.toString().trim();
return result.isEmpty ? null : result;


}

static List<dynamic> _readList(dynamic value) {
return value is List ? value : const <dynamic>[];
}
}

/// ============================================================================
/// TYPE DE VILLA
/// ============================================================================

class VillaType {
final String code;
final String label;
final String category;
final bool isSocial;
final PriceRange prix;
final String terrain;
final String bati;
final List<SpecItem> composition;
final List<SpecItem> finition;

/// Ancienne propriété : première image du type de villa.
///
/// Conservée pour assurer la compatibilité avec les composants existants.
final String? image;

/// Liste complète des images de la villa.
///
/// Peut contenir des chemins d'assets ou des URL.
final List<String> images;

VillaType({
required this.code,
required this.label,
required this.category,
required this.isSocial,
required this.prix,
required this.terrain,
required this.bati,
required this.composition,
required this.finition,
this.image,
List<String> images = const <String>[],
}) : images = _normalizeImages(
images: images,
legacyImage: image,
);

factory VillaType.fromJson(Map<String, dynamic> json) {
final String? legacyImage = _readNullableString(json['image']);


final List<String> declaredImages = _readImages(json['images']);

return VillaType(
  code: _readString(json['code']),
  label: _readString(json['label']),
  category: _readString(json['category'], fallback: 'SOCIAL'),
  isSocial: _readBool(json['isSocial'], fallback: true),
  prix: json['prix'] is Map
      ? PriceRange.fromJson(
          Map<String, dynamic>.from(json['prix'] as Map),
        )
      : PriceRange(min: 0, max: 0),
  terrain: _readString(json['terrain']),
  bati: _readString(json['bati']),
  composition: _readItems(json['composition']),
  finition: _readItems(json['finition']),
  image: legacyImage,
  images: declaredImages,
);


}

/// Retourne la première image utilisable.
///
/// Les composants existants peuvent continuer à utiliser villa.image.
String? get primaryImage {
if (images.isNotEmpty) return images.first;


final String? legacy = image?.trim();
return legacy == null || legacy.isEmpty ? null : legacy;


}

/// Construit une liste d'images sans doublons.
///
/// - Si images contient des éléments, cette liste est prioritaire.
/// - Sinon, l'ancienne propriété image est utilisée.
/// - Les valeurs vides sont ignorées.
/// - Les doublons sont éliminés.
static List<String> _normalizeImages({
required List<String> images,
required String? legacyImage,
}) {
final List<String> source = images.isNotEmpty
? images
: <String>[
?legacyImage,
];


final Set<String> uniqueImages = <String>{};

for (final String value in source) {
  final String cleaned = value.trim();

  if (cleaned.isNotEmpty) {
    uniqueImages.add(cleaned);
  }
}

return List<String>.unmodifiable(uniqueImages);


}

static List<String> _readImages(dynamic value) {
if (value is String) {
final String cleaned = value.trim();


  return cleaned.isEmpty
      ? const <String>[]
      : <String>[cleaned];
}

if (value is! List) {
  return const <String>[];
}

return value
    .where((item) => item != null)
    .map((item) => item.toString().trim())
    .where((item) => item.isNotEmpty)
    .toList(growable: false);


}

static List<SpecItem> _readItems(dynamic value) {
if (value is! List) {
return const <SpecItem>[];
}


return value
    .whereType<Map>()
    .map(
      (item) => SpecItem.fromJson(
        Map<String, dynamic>.from(item),
      ),
    )
    .toList(growable: false);


}

static String _readString(
dynamic value, {
String fallback = '',
}) {
if (value == null) return fallback;


final String result = value.toString().trim();
return result.isEmpty ? fallback : result;


}

static String? _readNullableString(dynamic value) {
if (value == null) return null;


final String result = value.toString().trim();
return result.isEmpty ? null : result;


}

static bool _readBool(
dynamic value, {
required bool fallback,
}) {
if (value is bool) return value;


if (value is num) return value != 0;

if (value is String) {
  switch (value.trim().toLowerCase()) {
    case 'true':
    case '1':
    case 'oui':
      return true;

    case 'false':
    case '0':
    case 'non':
      return false;
  }
}

return fallback;


}
}

/// ============================================================================
/// ÉLÉMENT DE COMPOSITION OU DE FINITION
/// ============================================================================

class SpecItem {
final String label;
final String? icon;
final bool checked;

const SpecItem({
required this.label,
this.icon,
this.checked = false,
});

factory SpecItem.fromJson(Map<String, dynamic> json) {
return SpecItem(
label: json['label']?.toString() ?? '',
icon: json['icon']?.toString(),
checked: _readBool(json['checked'], fallback: false),
);
}

static bool _readBool(
dynamic value, {
required bool fallback,
}) {
if (value is bool) return value;
if (value is num) return value != 0;


if (value is String) {
  switch (value.trim().toLowerCase()) {
    case 'true':
    case '1':
    case 'oui':
      return true;
    case 'false':
    case '0':
    case 'non':
      return false;
  }
}

return fallback;


}
}

/// ============================================================================
/// FOURCHETTE DE PRIX
/// ============================================================================

class PriceRange {
final int min;
final int max;
final String currency;

const PriceRange({
required this.min,
required this.max,
this.currency = 'FCFA',
});

factory PriceRange.fromJson(Map<String, dynamic> json) {
return PriceRange(
min: _readInt(json['min']),
max: _readInt(json['max']),
currency: json['currency']?.toString() ?? 'FCFA',
);
}

String get display {
return '${_formatNumber(min)} à ${_formatNumber(max)} $currency';
}

static int _readInt(dynamic value) {
if (value is int) return value;
if (value is num) return value.round();


return int.tryParse(value?.toString() ?? '') ?? 0;


}

static String _formatNumber(int value) {
final String raw = value.abs().toString();
final StringBuffer formatted = StringBuffer();


for (int i = 0; i < raw.length; i++) {
  if (i > 0 && (raw.length - i) % 3 == 0) {
    formatted.write(' ');
  }

  formatted.write(raw[i]);
}

return value < 0 ? '-$formatted' : formatted.toString();


}
}

/// ============================================================================
/// CONDITION DE PAIEMENT
/// ============================================================================

class PayCondition {
final String label;
final String? icon;
final bool checked;

const PayCondition({
required this.label,
this.icon,
this.checked = true,
});

factory PayCondition.fromJson(Map<String, dynamic> json) {
return PayCondition(
label: json['label']?.toString() ?? '',
icon: json['icon']?.toString(),
checked: _readBool(json['checked'], fallback: true),
);
}

static bool _readBool(
dynamic value, {
required bool fallback,
}) {
if (value is bool) return value;
if (value is num) return value != 0;


if (value is String) {
  switch (value.trim().toLowerCase()) {
    case 'true':
    case '1':
    case 'oui':
      return true;
    case 'false':
    case '0':
    case 'non':
      return false;
  }
}

return fallback;


}
}

/// ============================================================================
/// RÉSOLUTION DES ICÔNES DU CATALOGUE
/// ============================================================================
///
/// Formats acceptés :
/// - home
/// - material:home
/// - asset:assets/icons/home.png
/// - url:https://exemple.com/home.png
///
/// `resolve` retourne un widget pour les icônes et images.
/// `material` retourne une IconData pour les composants qui en ont besoin.
/// ============================================================================

class IconResolver {
static Widget resolve(
String? raw, {
double size = 14,
Color? color,
}) {
final String value = raw?.trim() ?? '';


if (value.isEmpty) {
  return Icon(Icons.help_outline_rounded, size: size, color: color);
}

if (value.startsWith('asset:')) {
  final String path = value.substring('asset:'.length).trim();

  if (path.isEmpty) {
    return Icon(Icons.broken_image_outlined, size: size, color: color);
  }

  return Image.asset(
    path,
    width: size,
    height: size,
    fit: BoxFit.contain,
    errorBuilder: (_, _, _) {
      return Icon(
        Icons.broken_image_outlined,
        size: size,
        color: color,
      );
    },
  );
}

if (value.startsWith('url:')) {
  final String url = value.substring('url:'.length).trim();

  if (url.isEmpty) {
    return Icon(Icons.broken_image_outlined, size: size, color: color);
  }

  return Image.network(
    url,
    width: size,
    height: size,
    fit: BoxFit.contain,
    errorBuilder: (_, _, _) {
      return Icon(
        Icons.broken_image_outlined,
        size: size,
        color: color,
      );
    },
  );
}

return Icon(
  material(value),
  size: size,
  color: color,
);


}

static IconData material(String raw) {
String name = raw.trim().toLowerCase();


if (name.startsWith('material:')) {
  name = name.substring('material:'.length);
}

switch (name) {
  case 'bed':
  case 'bedroom':
  case 'bedroom_parent':
  case 'chambre':
    return Icons.bedroom_parent;

  case 'sofa':
  case 'salon':
  case 'weekend':
    return Icons.weekend;

  case 'toilet':
  case 'toilets':
  case 'bathroom':
  case 'toilette':
  case 'bathtub':
    return Icons.bathtub;

  case 'kitchen':
  case 'cuisine':
    return Icons.kitchen;

  case 'floor':
  case 'format_paint':
  case 'finition':
    return Icons.format_paint;

  case 'fence':
  case 'cloture':
    return Icons.fence;

  case 'home':
  case 'villa':
    return Icons.home;

  case 'location':
  case 'location_on':
  case 'zone':
    return Icons.location_on;

  case 'pay':
  case 'payments':
  case 'payment':
    return Icons.payments;

  case 'grid_on':
  case 'composition':
    return Icons.grid_on;

  case 'roofing':
    return Icons.roofing;

  case 'window':
  case 'fenetre':
    return Icons.window;

  case 'chair':
    return Icons.chair;

  case 'plumbing':
    return Icons.plumbing;

  case 'landscape':
  case 'terrain':
    return Icons.landscape;

  case 'check':
  case 'check_circle':
    return Icons.check_circle;

  case 'info':
    return Icons.info_outline;

  case 'description':
  case 'document':
    return Icons.description;

  case 'construction':
    return Icons.construction;

  case 'refresh':
    return Icons.refresh_rounded;

  case 'star':
    return Icons.star;

  case 'phone':
    return Icons.phone;

  case 'email':
    return Icons.email_outlined;

  default:
    return Icons.help_outline_rounded;
}


}
}
