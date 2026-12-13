// file: src/components/internals/glass_base_action.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/components/glass_button.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/provider/glass_theme_provider.dart';
import 'package:universal_glass/provider/glass_theme_state.dart';
import 'glass_action_style_helper.dart';

class GlassBaseAction extends ConsumerWidget {
  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final bool isPrimary;
  final bool isDestructive;
  final bool enabled;
  final Color? color;
  final AlignmentGeometry alignment;

  const GlassBaseAction({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    required this.isPrimary,
    required this.isDestructive,
    required this.enabled,
    this.color,
    required this.alignment,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GlassThemeState theme = ref.watch(glassThemeProvider);
    final Color foregroundColor = GlassActionStyleHelper.resolveForegroundColor(
      enabled: enabled,
      customColor: color,
      isDestructive: isDestructive,
      palette: theme.palette,
    );

    IconData? leadingIcon;
    if (icon is Icon) leadingIcon = (icon as Icon).icon;

    return Align(
      alignment: alignment,
      child: GlassButton(
        effects: GlassActionStyleHelper.buildEffects(
          isPrimary: isPrimary,
          isDestructive: isDestructive,
        ),
        shape: GlassShapeType.pillHorizontal,
        style: isPrimary ? GlassStyle.transparentAqua : GlassStyle.opaqueMat,
        onTap: enabled && onPressed != null ? onPressed! : () {},
        height: 46,
        label: label,
        leadingIcon: leadingIcon,
        iconPosition: GlassButtonIconPosition.left,
        leadingIconColor: foregroundColor,
        textColor: foregroundColor,
        spinnerColor: foregroundColor,
        leadingIconScale: 42,
        fontSize: 14,
        enabled: enabled && onPressed != null,
      ),
    );
  }
}
