import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/settings/widgets/appearance/appearance_profiles_notifier.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_settings.dart';
import 'package:universal_glass_example/settings/widgets/appearance/glass_style_adapter.dart';

import 'afir_text_box.dart';

/// ============================================================================
/// AFIR TEXT BOX STATE
/// ============================================================================
///
/// État interne de [AfirTextBox].
///
/// Responsabilités :
///
/// - récupérer le mode d'apparence actif ;
/// - récupérer le profil correspondant ;
/// - récupérer les réglages input ;
/// - convertir [AppearanceInputSettings] en [GlassInputStyle] ;
/// - réutiliser le [GlassLayoutScope] parent lorsqu'il existe ;
/// - fournir un scope local lorsque le composant est utilisé seul ;
/// - déléguer entièrement le rendu à [UniversalGlassTextBox].
///
/// [AfirTextBox] est un composant d'affichage/interactions et ne participe
/// pas directement au système de validation centralisé [GlassValidatable].
///
/// Lorsqu'un composant doit participer à la validation d'un formulaire, il
/// doit implémenter explicitement [GlassValidatable] et s'enregistrer auprès
/// de [GlassValidationRegistry].
class AfirTextBoxState extends ConsumerState<AfirTextBox> {
  @override
  Widget build(BuildContext context) {
    // =========================================================================
    // 1. MODE D'APPARENCE ACTIF
    // =========================================================================

    final GlassThemeState glassTheme = ref.watch(glassThemeProvider);

    final AppThemeMode mode = glassTheme.themeMode;

    // =========================================================================
    // 2. PROFIL D'APPARENCE ACTIF
    // =========================================================================

    final AppearanceSettings settings = ref.watch(
      appearanceProfileProvider(mode),
    );

    // =========================================================================
    // 3. RÉGLAGES INPUT
    // =========================================================================

    final AppearanceInputSettings input = settings.input;

    // =========================================================================
    // 4. CONVERSION VERS UNIVERSAL GLASS
    // =========================================================================

    final GlassInputStyle style = input.toGlassStyle();

    // =========================================================================
    // 5. COMPOSANT UNIVERSAL GLASS
    // =========================================================================
    //
    // AfirTextBox reste la couche d'intégration AfirServices.
    //
    // Le rendu et le comportement visuel sont entièrement délégués à
    // UniversalGlassTextBox.
    //
    // Le curseur main est indépendant de onTap :
    // un TextBox actif peut donc présenter un comportement visuellement
    // interactif sans nécessiter un callback artificiel.

    final Widget field = UniversalGlassTextBox(
      text: widget.text,
      hintText: widget.hintText,
      prefixIcon: widget.prefixIcon,
      suffixIcon: widget.suffixIcon,
      onSuffixTap: widget.onSuffixTap,
      iconSize: widget.iconSize,
      fieldHeight: widget.fieldHeight,
      prefixSpacing: widget.prefixSpacing,
      suffixSpacing: widget.suffixSpacing,
      width: widget.width,
      height: widget.height,
      enabled: widget.enabled,
      isFocused: widget.isFocused,
      hasError: widget.hasError,
      errorText: widget.errorText,
      onTap: widget.onTap,
      showClickCursor: widget.enabled,
      style: style,
      maxLines: widget.maxLines,
    );

    // =========================================================================
    // 6. LAYOUT SCOPE
    // =========================================================================
    //
    // Si AfirTextBox est déjà placé dans GlassScaffold / GlassLayoutScope,
    // UniversalGlassTextBox réutilise simplement ce contexte.
    //
    // Sinon, on crée un scope local.
    //
    // IMPORTANT :
    // Le scope est ajouté autour du widget, pas autour du build interne.

    final GlassLayoutContext? existingLayout = GlassLayoutScope.maybeOf(
      context,
    );

    if (existingLayout != null) {
      return field;
    }

    return GlassLayoutScope(child: field);
  }
}