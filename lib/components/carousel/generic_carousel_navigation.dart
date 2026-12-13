import 'package:flutter/material.dart';

import 'package:universal_glass/utils/glass_control_transform.dart';

/// ============================================================================
/// GENERIC CAROUSEL NAVIGATION
/// ============================================================================
///
/// Centralise le contrôleur, l'état de navigation et la transformation
/// visuelle utilisée par les composants du carrousel.
///
/// Responsabilités :
/// - créer et gérer le PageController ;
/// - mémoriser l'index de la page courante ;
/// - notifier les changements de page et de transformation ;
/// - maintenir l'index dans les limites de la liste ;
/// - synchroniser l'index mémorisé avec la position réelle du PageView ;
/// - fournir des méthodes de navigation sûres ;
/// - exposer la transformation visuelle du carrousel.
///
/// Cette classe ne contient aucune logique de rendu.
///
/// Exemple :
///
/// `dart
/// final navigation = GenericCarouselNavigation(
///   viewportFraction: 0.9,
///   initialPage: 0,
///   transform: const GlassControlTransform.convex(
///     depth: 3,
///     bevel: 2,
///   ),
/// );
/// `
/// ============================================================================
class GenericCarouselNavigation extends ChangeNotifier {
// ===========================================================================
// CONTRÔLEUR
// ===========================================================================

/// Contrôleur utilisé par le PageView.
late final PageController pageController;

// ===========================================================================
// ÉTAT DE NAVIGATION
// ===========================================================================

int _currentPage;

/// Index de la page actuellement sélectionnée.
int get currentPage => _currentPage;

/// Indique si le PageController est attaché à un PageView.
bool get hasClients => pageController.hasClients;

/// Position actuelle du PageView, si disponible.
double? get page {
if (!pageController.hasClients) {
return null;
}


final double? currentPosition = pageController.page;

if (currentPosition == null || !currentPosition.isFinite) {
  return null;
}

return currentPosition;

}

// ===========================================================================
// TRANSFORMATION VISUELLE
// ===========================================================================

GlassControlTransform? _transform;

/// Transformation visuelle associée au carrousel.
///
/// Cette valeur peut être transmise aux indicateurs ou à d'autres
/// composants visuels.
///
/// Si elle est nulle, le composant consommateur peut utiliser
/// sa transformation par défaut ou celle du thème Universal Glass.
GlassControlTransform? get transform => _transform;

/// Met à jour la transformation visuelle.
///
/// Les écouteurs sont notifiés uniquement lorsque les propriétés
/// de la transformation changent réellement.
void updateTransform(GlassControlTransform? value) {
if (_sameTransform(_transform, value)) {
return;
}


_transform = value;
notifyListeners();


}

/// Compare deux transformations à partir de leurs propriétés.
///
/// `GlassControlTransform` ne définissant pas de comparaison de valeur,
/// cette méthode évite les notifications inutiles lorsque deux instances
/// distinctes possèdent les mêmes propriétés.
bool _sameTransform(
GlassControlTransform? first,
GlassControlTransform? second,
) {
if (identical(first, second)) {
return true;
}


if (first == null || second == null) {
  return false;
}

return first.relief == second.relief &&
    first.depth == second.depth &&
    first.bevel == second.bevel &&
    first.isPressed == second.isPressed;


}

// ===========================================================================
// CONSTRUCTEUR
// ===========================================================================

/// Crée un contrôleur de navigation.
///
/// [viewportFraction] détermine la largeur de chaque page :
///
/// - `1.0` : chaque page occupe toute la largeur disponible ;
/// - `0.95` : chaque page occupe 95 % de cette largeur ;
/// - `0.88` : chaque page occupe 88 % de cette largeur.
///
/// [initialPage] définit l'index initial.
///
/// [transform] définit la transformation visuelle facultative.
GenericCarouselNavigation({
double viewportFraction = 1.0,
int initialPage = 0,
GlassControlTransform? transform,
})  : assert(
viewportFraction > 0 && viewportFraction <= 1,
'viewportFraction doit être compris dans ]0, 1].',
),
assert(
initialPage >= 0,
'initialPage ne peut pas être négatif.',
),
_currentPage = initialPage,
_transform = transform {
pageController = PageController(
initialPage: initialPage,
viewportFraction: viewportFraction,
keepPage: false,
);
}

// ===========================================================================
// MISE À JOUR DE L'INDEX
// ===========================================================================

/// Met à jour la page courante.
///
/// Les écouteurs sont notifiés uniquement lorsque l'index change.
///
/// Les index négatifs sont ignorés.
void updateCurrentPage(int index) {
if (index < 0 || index == _currentPage) {
return;
}


_currentPage = index;
notifyListeners();


}

/// Met à jour la page courante en la maintenant dans les limites
/// de [itemCount].
///
/// Si la liste est vide, l'index revient à zéro.
void updateCurrentPageWithinBounds(
int index,
int itemCount,
) {
if (itemCount <= 0) {
if (_currentPage != 0) {
_currentPage = 0;
notifyListeners();
}


  return;
}

final int safeIndex = index.clamp(0, itemCount - 1).toInt();

updateCurrentPage(safeIndex);


}

/// Maintient la page courante dans les limites de la liste.
///
/// Si la liste est vide, la page courante revient à zéro.
/// Si l'index dépasse le nombre d'éléments, il est ajusté au dernier
/// index disponible.
///
/// Lorsque le PageController est attaché, sa position est ajustée
/// immédiatement si l'index mémorisé doit être corrigé.
void clampCurrentPage(int itemCount) {
if (itemCount <= 0) {
if (_currentPage != 0) {
_currentPage = 0;
notifyListeners();
}


  return;
}

final int safePage = _currentPage.clamp(0, itemCount - 1).toInt();

if (safePage == _currentPage) {
  return;
}

_currentPage = safePage;
notifyListeners();

if (pageController.hasClients) {
  pageController.jumpToPage(safePage);
}


}

// ===========================================================================
// SYNCHRONISATION AVEC LE PAGEVIEW
// ===========================================================================

/// Synchronise l'index mémorisé avec la position réelle du PageView.
///
/// Si le contrôleur n'est pas encore attaché ou si sa position
/// n'est pas valide, aucune opération n'est effectuée.
void synchronizeCurrentPage() {
final double? currentPosition = page;


if (currentPosition == null) {
  return;
}

updateCurrentPage(currentPosition.round());


}

// ===========================================================================
// NAVIGATION
// ===========================================================================

/// Anime le PageView jusqu'à [index].
///
/// L'index est limité aux éléments disponibles.
///
/// Retourne `false` si la liste est vide ou si le contrôleur
/// n'est pas attaché au moment de l'appel.
///
/// Retourne `true` lorsque l'animation se termine normalement et
/// que le contrôleur reste attaché au PageView.
Future<bool> animateToPage({
required int index,
required int itemCount,
Duration duration = const Duration(milliseconds: 300),
Curve curve = Curves.easeOutCubic,
}) async {
if (itemCount <= 0 || !pageController.hasClients) {
return false;
}


final int targetIndex = index.clamp(0, itemCount - 1).toInt();

try {
  await pageController.animateToPage(
    targetIndex,
    duration: duration,
    curve: curve,
  );
} catch (_) {
  return false;
}

if (!pageController.hasClients) {
  return false;
}

updateCurrentPage(targetIndex);

return true;

}

/// Déplace immédiatement le PageView vers [index].
///
/// L'index est limité aux éléments disponibles.
///
/// Retourne `false` si la liste est vide ou si le contrôleur
/// n'est pas attaché au PageView.
bool jumpToPage({
required int index,
required int itemCount,
}) {
if (itemCount <= 0 || !pageController.hasClients) {
return false;
}


final int targetIndex = index.clamp(0, itemCount - 1).toInt();

pageController.jumpToPage(targetIndex);
updateCurrentPage(targetIndex);

return true;

}

// ===========================================================================
// LIBÉRATION DES RESSOURCES
// ===========================================================================

@override
void dispose() {
pageController.dispose();
super.dispose();
}
}
