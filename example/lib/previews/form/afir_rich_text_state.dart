
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/glass.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_profiles_notifier.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_settings.dart';
import 'package:universal_glass_example/settings/widgets/appearance/glass_style_adapter.dart';

import 'afir_rich_text.dart';

/// ============================================================================
/// AFIR RICH TEXT STATE
/// ============================================================================
///
/// État interne de [AfirRichText].
///
/// Responsabilités :
///
/// - récupérer le profil d'apparence actif ;
/// - convertir les réglages d'apparence vers [GlassInputStyle] ;
/// - réutiliser un [GlassLayoutScope] parent lorsqu'il existe ;
/// - créer un scope local lorsque le champ est utilisé de manière autonome ;
/// - rendre [UniversalGlassRichTextField].
///
/// La hauteur du champ n'est pas gérée par Afir.
///
/// Elle reste entièrement sous la responsabilité de
/// [UniversalGlassRichTextField].
class AfirRichTextState extends ConsumerState<AfirRichText> {
  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    // ------------------------------------------------------------------------
    // 1. MODE D'APPARENCE ACTIF
    // ------------------------------------------------------------------------

    final GlassThemeState glassTheme = ref.watch(glassThemeProvider);
    final AppThemeMode mode = glassTheme.themeMode;

    // ------------------------------------------------------------------------
    // 2. PROFIL D'APPARENCE
    // ------------------------------------------------------------------------

    final AppearanceSettings settings = ref.watch(
      appearanceProfileProvider(mode),
    );

    // ------------------------------------------------------------------------
    // 3. RÉGLAGES INPUT
    // ------------------------------------------------------------------------

    final AppearanceInputSettings input = settings.input;

    // ------------------------------------------------------------------------
    // 4. CONVERSION VERS UNIVERSAL GLASS
    // ------------------------------------------------------------------------

    final GlassInputStyle style = input.toGlassStyle();

    // ------------------------------------------------------------------------
    // 5. LAYOUT SCOPE
    // ------------------------------------------------------------------------
    //
    // Si un parent fournit déjà un GlassLayoutScope, notamment GlassScaffold,
    // il est réutilisé.
    //
    // Sinon, un scope local est créé plus bas.
    //

    final GlassLayoutContext? existingLayout = GlassLayoutScope.maybeOf(
      context,
    );

    // ------------------------------------------------------------------------
    // 6. UNIVERSAL GLASS RICH TEXT
    // ------------------------------------------------------------------------

    final Widget field = UniversalGlassRichTextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      label: widget.label,
      hintText: widget.hintText ?? '',
      style: style,
      width: widget.width ?? double.infinity,
      helperText: widget.helperText,
    );

    // ------------------------------------------------------------------------
    // 7. SCOPE EXISTANT
    // ------------------------------------------------------------------------

    if (existingLayout != null) {
      return field;
    }

    // ------------------------------------------------------------------------
    // 8. SCOPE LOCAL
    // ------------------------------------------------------------------------

    return GlassLayoutScope(
      child: field,
    );
  }
}

