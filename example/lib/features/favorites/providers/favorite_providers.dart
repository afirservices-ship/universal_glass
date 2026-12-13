import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/favorite_controller.dart';
import '../models/favorite_item.dart';

// ============================================================================
// FAVORITE PROVIDERS
// ============================================================================

/// État centralisé des favoris.
///
/// Tous les widgets qui observent ce provider reçoivent les mises à jour
/// produites par FavoriteController.
final NotifierProvider<FavoriteController, List<FavoriteItem>>
    favoriteProvider =
    NotifierProvider<FavoriteController, List<FavoriteItem>>(
  FavoriteController.new,
);