import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_profiles_notifier.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_settings.dart';
import 'package:universal_glass_example/settings/widgets/appearance/glass_form_style_adapter.dart';
import 'afir_form.dart';

class AfirFormState extends ConsumerState<AfirForm> {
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
    // AfirForm ne maintient aucun état parallèle pour le mode.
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
    // 3. RÉGLAGES FORM
    // ------------------------------------------------------------------------
    //
    // AppearanceFormSettings constitue la source de configuration
    // spécifique aux formulaires.
    //

    final AppearanceFormSettings form = settings.form;

    // ------------------------------------------------------------------------
    // 4. CONVERSION VERS UNIVERSAL GLASS
    // ------------------------------------------------------------------------
    //
    // La conversion est centralisée dans AppearanceFormToGlassStyle.
    //
    // AfirForm ne reconstruit donc pas manuellement GlassEffects,
    // padding, spacing ou borderRadius.
    //
    // Le style contient tout l'aspect visuel du form.
    //

    final GlassLayoutContext? layoutCtx = GlassLayoutScope.maybeOf(context);
    final GlassColorPalette palette = layoutCtx?.palette ??
        GlassLayoutScope.of(context).palette;

    final GlassEffects effects = form.toGlassEffects(palette);
    final GlassStyle style = widget.style ??
        layoutCtx?.effectiveGlassStyle ??
        GlassStyle.transparentAqua;

    final EdgeInsetsGeometry padding = EdgeInsets.symmetric(
      horizontal: form.effectiveHorizontalPadding,
      vertical: form.effectiveVerticalPadding,
    );
    final double spacing = form.effectiveFieldSpacing;
    final BorderRadius borderRadius =
        BorderRadius.circular(form.effectiveBorderRadius);

    // ------------------------------------------------------------------------
    // 5. LAYOUT SCOPE
    // ------------------------------------------------------------------------
    //
    // Si un GlassLayoutScope est déjà fourni par un parent, notamment
    // GlassScaffold, il est simplement réutilisé.
    //
    // Sinon, un scope local sera créé plus bas afin que le composant reste
    // autonome.
    //

    final GlassLayoutContext? existingLayout = layoutCtx;

    // ------------------------------------------------------------------------
    // 6. UNIVERSAL GLASS FORM
    // ------------------------------------------------------------------------
    //
    // Toute la responsabilité du rendu graphique réel reste dans
    // GlassForm.
    //

    final Widget glassForm = GlassForm(
      formKey: widget.formKey,
      title: widget.title,
      subtitle: widget.subtitle,
      icon: widget.icon,
      leading: widget.leading,
      header: widget.header,
      pinnedTop: widget.pinnedTop,
      footerActions: widget.footerActions,
      customActions: widget.customActions,
      padding: padding,
      spacing: spacing,
      autovalidateMode: widget.autovalidateMode,
      onChanged: widget.onChanged,
      style: style,
      effects: effects,
      borderRadius: borderRadius,
      maxHeight: widget.maxHeight,
      headerBackgroundColor: widget.headerBackgroundColor,
      footerBackgroundColor: widget.footerBackgroundColor,
      headerHeight: widget.headerHeight,
      footerHeight: widget.footerHeight,
      children: widget.children,
    );

    // ------------------------------------------------------------------------
    // 7. SCOPE EXISTANT
    // ------------------------------------------------------------------------
    //
    // Un parent fournit déjà le contexte de layout :
    // aucune enveloppe supplémentaire n'est nécessaire.
    //

    if (existingLayout != null) {
      return glassForm;
    }

    // ------------------------------------------------------------------------
    // 8. SCOPE LOCAL
    // ------------------------------------------------------------------------
    //
    // Utilisation autonome hors d'un GlassScaffold ou d'un autre parent
    // fournissant déjà un GlassLayoutScope.
    //

    return GlassLayoutScope(child: glassForm);
  }
}