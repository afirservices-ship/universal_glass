import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/glass.dart';
import 'package:universal_glass_example/previews/form/afir_dropdown_text.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_profiles_notifier.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_settings.dart';
import 'package:universal_glass_example/settings/widgets/appearance/glass_style_adapter.dart';

/// ============================================================================
/// AFIR DROPDOWN TEXT STATE
/// ============================================================================
///
/// État interne de [AfirDropdownText].
///
/// Cette classe gère :
///
/// - la récupération du profil d'apparence actif ;
/// - la conversion des réglages d'apparence vers [GlassInputStyle] ;
/// - la validation explicite de la valeur sélectionnée ;
/// - la réinitialisation de l'état de validation ;
/// - l'état d'erreur issu de la validation ;
/// - l'enregistrement automatique dans [GlassValidationRegistry] ;
/// - le rendu de [GlassDropdownTextField].
///
/// Le rendu graphique, l'overlay, la recherche, le tri et les interactions
/// du dropdown restent sous la responsabilité de [GlassDropdownTextField].
///
/// [AfirDropdownTextState] implémente [GlassValidatable], ce qui permet au
/// composant de participer automatiquement à la validation centralisée d'un
/// formulaire placé sous [GlassValidationScope].
class AfirDropdownTextState<T> extends ConsumerState<AfirDropdownText<T>>
    implements GlassValidatable {
  // ==========================================================================
  // VALIDATION REGISTRY
  // ==========================================================================

  /// Registre de validation parent actuellement utilisé.
  ///
  /// Lorsque [GlassValidationScope] est disponible, le State s'enregistre
  /// automatiquement dans le registre associé.
  ///
  /// Lorsque le composant est utilisé sans scope de validation, il reste
  /// parfaitement autonome.
  GlassValidationRegistry? _validationRegistry;

  // ==========================================================================
  // VALIDATION
  // ==========================================================================

  /// Indique si une validation explicite a déjà été demandée.
  ///
  /// Cela permet d'afficher l'erreur uniquement après une tentative de
  /// validation du formulaire.
  bool _validationAttempted = false;

  /// Valide la valeur actuellement sélectionnée.
  ///
  /// Un dropdown sans valeur sélectionnée est considéré comme invalide.
  ///
  /// La méthode implémente [GlassValidatable.validate] et peut donc être
  /// appelée automatiquement par [GlassValidationRegistry.validateAll].
  ///
  /// La validation met également à jour [_validationAttempted] afin que
  /// l'état d'erreur soit rendu immédiatement après une tentative de
  /// validation.
  @override
  bool validate() {
    final bool valid = widget.value != null;

    if (mounted) {
      setState(() {
        _validationAttempted = true;
      });
    }

    return valid;
  }

  /// Réinitialise uniquement l'état de validation.
  ///
  /// Cette méthode :
  ///
  /// - masque l'état d'erreur issu de [validate] ;
  /// - ne modifie pas la valeur actuellement sélectionnée ;
  /// - ne déclenche pas de nouvelle validation ;
  /// - ne modifie pas la configuration du dropdown.
  ///
  /// Elle est appelée par [GlassValidationRegistry.resetValidation].
  @override
  void resetValidation() {
    if (!mounted) {
      return;
    }

    setState(() {
      _validationAttempted = false;
    });
  }

  /// Indique si une valeur est actuellement sélectionnée.
  ///
  /// Cette propriété ne déclenche pas de nouvelle validation.
  bool get isValid {
    return widget.value != null;
  }

  /// Indique si le dropdown doit actuellement afficher un état d'erreur.
  ///
  /// [widget.hasError] permet au parent de forcer explicitement l'état
  /// d'erreur.
  ///
  /// Après une tentative de validation, une valeur `null` provoque
  /// automatiquement l'état d'erreur.
  bool get _effectiveHasError {
    if (widget.hasError) {
      return true;
    }

    return _validationAttempted && !isValid;
  }

  // ==========================================================================
  // DEPENDENCIES
  // ==========================================================================

  /// Synchronise le dropdown avec le [GlassValidationScope] parent.
  ///
  /// Si le scope change pendant la durée de vie du State, le composant est
  /// retiré de l'ancien registre puis enregistré dans le nouveau.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final GlassValidationRegistry? registry =
        GlassValidationScope.maybeOf(context);

    if (identical(registry, _validationRegistry)) {
      return;
    }

    _validationRegistry?.unregister(this);

    _validationRegistry = registry;
    _validationRegistry?.register(this);
  }

  // ==========================================================================
  // DISPOSE
  // ==========================================================================

  @override
  void dispose() {
    // Le State doit être retiré du registre avant sa destruction afin
    // d'éviter qu'un formulaire conserve une référence vers un State détruit.

    _validationRegistry?.unregister(this);
    _validationRegistry = null;

    super.dispose();
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    // ------------------------------------------------------------------------
    // 1. MODE D'APPARENCE ACTIF
    // ------------------------------------------------------------------------
    //
    // Universal Glass reste la source de vérité du mode actif.
    //
    // AfirDropdownText ne maintient aucun état parallèle pour le mode.
    //

    final GlassThemeState glassTheme = ref.watch(glassThemeProvider);
    final AppThemeMode mode = glassTheme.themeMode;

    // ------------------------------------------------------------------------
    // 2. PROFIL D'APPARENCE
    // ------------------------------------------------------------------------
    //
    // Le profil correspondant au mode actif est observé réactivement.
    //

    final AppearanceSettings settings = ref.watch(
      appearanceProfileProvider(mode),
    );

    // ------------------------------------------------------------------------
    // 3. RÉGLAGES INPUT
    // ------------------------------------------------------------------------
    //
    // AppearanceInputSettings constitue la source de configuration
    // spécifique aux champs.
    //

    final AppearanceInputSettings input = settings.input;

    // ------------------------------------------------------------------------
    // 4. CONVERSION VERS UNIVERSAL GLASS
    // ------------------------------------------------------------------------
    //
    // La conversion est centralisée dans AppearanceInputToGlassStyle.
    //
    // AfirDropdownText ne reconstruit donc pas manuellement GlassInputStyle.
    //

    final GlassInputStyle style = input.toGlassStyle();

    // ------------------------------------------------------------------------
    // 5. COMPOSANT UNIVERSAL GLASS
    // ------------------------------------------------------------------------
    //
    // Toute la responsabilité du rendu graphique et du comportement du
    // dropdown reste dans Universal Glass.
    //

    return GlassDropdownTextField<T>(
      style: style,
      width: widget.width,
      label: widget.label,
      hintText: widget.hintText,
      items: widget.items,
      value: widget.value,
      itemLabelExtractor: widget.itemLabelExtractor,
      onChanged: widget.onChanged,
      prefixIcon: widget.prefixIcon,
      hasError: _effectiveHasError,
      hasSuccess: widget.hasSuccess,

      // ----------------------------------------------------------------------
      // CONFIGURATION DU DROPDOWN
      // ----------------------------------------------------------------------

      /// Taille du texte des éléments.
      ///
      /// Null = héritage automatique de la taille du champ parent.
      itemFontSize: widget.itemFontSize,

      /// Hauteur de chaque ligne.
      itemHeight: widget.itemHeight,

      /// Nombre d'éléments visibles avant scroll.
      visibleItemCount: widget.visibleItemCount,

      /// Mode d'affichage vertical.
      displayMode: widget.displayMode,

      /// Active ou désactive la recherche.
      enableSearch: widget.enableSearch,

      /// Nombre minimum d'éléments avant affichage de la recherche.
      searchMinItems: widget.searchMinItems,

      /// Mode de tri des éléments.
      ///
      /// [GlassDropdownSortMode.none] conserve l'ordre original.
      /// [GlassDropdownSortMode.ascending] trie de A à Z.
      /// [GlassDropdownSortMode.descending] trie de Z à A.
      sortMode: widget.sortMode,

      /// Ferme automatiquement le dropdown après une sélection.
      closeOnSelect: widget.closeOnSelect,

      /// Autorise l'effacement de la valeur sélectionnée.
      allowClear: widget.allowClear,

      /// Détermine si chaque élément peut être sélectionné.
      ///
      /// Null = tous les éléments sont activés.
      itemEnabled: widget.itemEnabled,

      /// Affiche le numéro de chaque ligne à droite.
      ///
      /// La numérotation suit l'ordre actuellement affiché, après filtrage
      /// et tri éventuel.
      showItemNumbers: widget.showItemNumbers,

      /// Type d'animation de l'overlay.
      animationType: widget.animationType,
    );
  }
}