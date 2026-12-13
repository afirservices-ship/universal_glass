// src/components/form/glass_form.dart
import 'package:flutter/material.dart';

import 'package:universal_glass/components/actions/glass_action.dart';
import 'package:universal_glass/components/surface/glass_surface_container.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/theme/glass_effects.dart';
import 'package:universal_glass/utils/glass_footer_colors.dart';
import 'package:universal_glass/utils/glass_luminous_separator.dart';

import 'glass_form_footer.dart';
import 'glass_form_header.dart';
import 'internals/glass_form_children_builder.dart';

class GlassForm extends StatelessWidget {
  final GlobalKey<FormState>? formKey;
  final String? title;
  final String? subtitle;
  final IconData? icon;
  final Widget? leading;
  final Widget? header;
  final Widget? pinnedTop;
  final List<Widget> children;

  final List<GlassAction>? footerActions;
  final Widget? customActions;

  final EdgeInsetsGeometry padding;
  final double spacing;
  final AutovalidateMode? autovalidateMode;
  final VoidCallback? onChanged;
  final GlassStyle style;
  final GlassEffects? effects;
  final BorderRadius? borderRadius;
  final double? maxHeight;
  final Color? headerBackgroundColor;
  final Color? footerBackgroundColor;
  final GlassFooterColor? footerColor;
  final double? headerHeight;
  final double? footerHeight;
  final double? footerMinHeight;

  const GlassForm({
    super.key,
    this.formKey,
    this.title,
    this.subtitle,
    this.icon,
    this.leading,
    this.header,
    this.pinnedTop,
    required this.children,
    this.footerActions,
    this.customActions,
    this.padding = const EdgeInsets.all(24),
    this.spacing = 16,
    this.autovalidateMode,
    this.onChanged,
    this.style = GlassStyle.transparentAqua,
    this.effects,
    this.borderRadius,
    this.maxHeight,
    this.headerBackgroundColor,
    this.footerBackgroundColor,
    this.footerColor,
    this.headerHeight,
    this.footerHeight,
    this.footerMinHeight = 56.0,
  });

  @override
  Widget build(BuildContext context) {
    final glass = GlassLayoutScope.of(context);
    final double resolvedRadius = borderRadius?.topLeft.x ?? glass.theme.borderRadius;
    final GlassEffects eff = effects ?? glass.effects.copyWith(borderRadius: resolvedRadius);

    final bool hasHeader = header != null || title != null || icon != null || leading != null;
    final bool hasFooter = footerActions != null || customActions != null;

    final EdgeInsets pad = padding is EdgeInsets ? padding as EdgeInsets : const EdgeInsets.all(24);

    // === LOGIQUE FOOTER ALIGNÉE SUR MODAL ===
    final Color resolvedFooterColor = footerBackgroundColor ?? 
        footerColor?.color ?? 
        GlassFooterColors.dark;

    final form = Form(
      key: formKey,
      autovalidateMode: autovalidateMode,
      onChanged: onChanged,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: GlassFormChildrenBuilder.build(header: null, children: children, actions: null, spacing: spacing),
      ),
    );

    final BorderRadius bottomRadius = BorderRadius.only(
      bottomLeft: Radius.circular(resolvedRadius),
      bottomRight: Radius.circular(resolvedRadius),
    );

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight ?? double.infinity),
      child: GlassSurfaceContainer(
        role: GlassSurfaceRole.card,
        style: style,
        effects: eff,
        padding: EdgeInsets.zero,
        borderRadius: BorderRadius.circular(resolvedRadius),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasHeader)
              Container(
                width: double.infinity,
                height: headerHeight ?? 68,
                decoration: BoxDecoration(
                  color: headerBackgroundColor ?? Colors.black.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(resolvedRadius), topRight: Radius.circular(resolvedRadius)),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                alignment: Alignment.centerLeft,
                child: header ?? GlassFormHeader(title: title, subtitle: subtitle, leading: leading ?? (icon != null ? Icon(icon) : null), glass: glass),
              ),
            if (hasHeader) const GlassLuminousSeparator(height: 1.0, opacity: 0.22, glowOpacity: 0.15, glowBlur: 6, horizontalPadding: 0),
            if (pinnedTop != null) Container(width: double.infinity, color: const Color(0xFF1A1A1A), child: pinnedTop!),
            if (pinnedTop != null) const GlassLuminousSeparator(height: 1.0, opacity: 0.22, glowOpacity: 0.15, glowBlur: 6, horizontalPadding: 0),
            Flexible(child: SingleChildScrollView(padding: pad, physics: const BouncingScrollPhysics(), child: form)),
            if (hasFooter) const GlassLuminousSeparator(height: 1.0, opacity: 0.22, glowOpacity: 0.15, glowBlur: 6, horizontalPadding: 0),
            if (hasFooter)
              ClipRRect(
                borderRadius: bottomRadius,
                child: customActions ??
                    Container(
                      width: double.infinity,
                      constraints: BoxConstraints(minHeight: footerHeight ?? footerMinHeight ?? 56),
                      decoration: BoxDecoration(color: resolvedFooterColor),
                      padding: EdgeInsets.zero,
                      child: GlassFormFooter(
                        actions: footerActions!,
                        borderRadius: bottomRadius,
                        backgroundColor: resolvedFooterColor,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      ),
                    ),
              ),
          ],
        ),
      ),
    );
  }
}