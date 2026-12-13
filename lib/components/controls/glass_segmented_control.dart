import 'package:flutter/material.dart';
import 'package:universal_glass/components/surface/glass_surface_container.dart';

import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/theme/glass_color_palette.dart';

/// ============================================================================
/// GLASS SEGMENT
/// ============================================================================
///
/// Décrit un segment d'un [GlassSegmentedControl].
///
/// [value] est la valeur associée au segment.
///
/// [label] est facultatif.
/// [icon] est facultatif.
///
/// Un segment peut donc être :
///
/// - texte uniquement ;
/// - icône uniquement ;
/// - icône + texte.
///
/// Exemple :
///
/// ```dart
/// GlassSegment<String>(
///   value: 'compact',
///   icon: Icons.compress,
///   label: 'Compacte',
/// )
/// ```
class GlassSegment<T> {
  const GlassSegment({
    required this.value,
    this.label,
    this.icon,
    this.enabled = true,
  });

  final T value;
  final String? label;
  final IconData? icon;
  final bool enabled;
}

/// ============================================================================
/// GLASS SEGMENTED CONTROL
/// ============================================================================
///
/// Contrôle segmenté générique Universal Glass.
///
/// Contrairement à [SegmentedButton], ce composant ne dépend pas de Material
/// pour son rendu. Il utilise les primitives Glass afin de conserver la même
/// identité visuelle que les autres composants Universal Glass.
///
/// Le contrôle est à sélection unique.
///
/// Exemple :
///
/// ```dart
/// GlassSegmentedControl<GlassDensity>(
///   value: density,
///   segments: const [
///     GlassSegment<GlassDensity>(
///       value: GlassDensity.compact,
///       icon: Icons.compress,
///       label: 'Compacte',
///     ),
///     GlassSegment<GlassDensity>(
///       value: GlassDensity.comfortable,
///       icon: Icons.view_agenda_outlined,
///       label: 'Confortable',
///     ),
///     GlassSegment<GlassDensity>(
///       value: GlassDensity.spacious,
///       icon: Icons.expand,
///       label: 'Spacieuse',
///     ),
///   ],
///   onChanged: (GlassDensity value) {
///     density = value;
///   },
/// )
/// ```
class GlassSegmentedControl<T> extends StatelessWidget {
  const GlassSegmentedControl({
    super.key,
    required this.value,
    required this.segments,
    required this.onChanged,
    this.style,
    this.height = 42.0,
    this.borderRadius = 12.0,
    this.segmentSpacing = 4.0,
    this.padding = const EdgeInsets.all(4.0),
    this.iconSize = 18.0,
    this.labelStyle,
    this.selectedTextStyle,
    this.selectedColor,
    this.unselectedColor,
    this.disabledColor,
    this.selectedBackgroundColor,
    this.unselectedBackgroundColor,
    this.borderColor,
    this.backgroundColor,
    this.backgroundOpacity,
    this.expand = true,
    this.showSelectedIndicator = true,
  });

  /// Valeur actuellement sélectionnée.
  final T value;

  /// Segments disponibles.
  final List<GlassSegment<T>> segments;

  /// Callback appelée lorsqu'un segment est sélectionné.
  final ValueChanged<T> onChanged;

  /// Style Glass utilisé pour la surface globale.
  final GlassStyle? style;

  /// Hauteur du contrôle.
  final double height;

  /// Rayon utilisé par le contrôle et par chaque segment.
  final double borderRadius;

  /// Espacement entre les segments.
  final double segmentSpacing;

  /// Padding interne du contrôle.
  final EdgeInsets padding;

  /// Taille des icônes.
  final double iconSize;

  /// Style du texte non sélectionné.
  final TextStyle? labelStyle;

  /// Style du texte sélectionné.
  final TextStyle? selectedTextStyle;

  /// Couleur du contenu sélectionné.
  final Color? selectedColor;

  /// Couleur du contenu non sélectionné.
  final Color? unselectedColor;

  /// Couleur du contenu désactivé.
  final Color? disabledColor;

  /// Fond du segment sélectionné.
  final Color? selectedBackgroundColor;

  /// Fond des segments non sélectionnés.
  final Color? unselectedBackgroundColor;

  /// Couleur de la bordure des segments.
  final Color? borderColor;

  /// Fond personnalisé de la surface globale.
  final Color? backgroundColor;

  /// Opacité du fond de la surface globale.
  final double? backgroundOpacity;

  /// Chaque segment occupe une largeur égale.
  final bool expand;

  /// Affiche ou non le fond du segment sélectionné.
  final bool showSelectedIndicator;

  @override
  Widget build(BuildContext context) {
    final GlassLayoutContext glass = GlassLayoutScope.of(context);
    final GlassColorPalette palette = glass.palette;

    if (segments.isEmpty) {
      return const SizedBox.shrink();
    }

    final Color effectiveSelectedColor =
        selectedColor ?? palette.textPrimary;

    final Color effectiveUnselectedColor =
        unselectedColor ?? palette.textSecondary;

    final Color effectiveDisabledColor =
        disabledColor ?? palette.textSecondary.withValues(alpha: 0.35);

    final Color effectiveSelectedBackground =
        selectedBackgroundColor ??
        glass.focusColor.withValues(alpha: 0.18);

    final Color effectiveUnselectedBackground =
        unselectedBackgroundColor ?? Colors.transparent;

    final Color effectiveBorderColor =
        borderColor ?? palette.border.withValues(alpha: 0.35);

    final TextStyle effectiveLabelStyle =
        labelStyle ??
        TextStyle(
          color: effectiveUnselectedColor,
          fontSize: 12.0,
          fontWeight: FontWeight.w500,
        );

    final TextStyle effectiveSelectedLabelStyle =
        selectedTextStyle ??
        effectiveLabelStyle.copyWith(
          color: effectiveSelectedColor,
          fontWeight: FontWeight.w700,
        );

    final Widget content = Padding(
      padding: padding,
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [
          for (int index = 0; index < segments.length; index++) ...[
            if (index > 0) SizedBox(width: segmentSpacing),
            if (expand)
              Expanded(
                child: _GlassSegmentItem<T>(
                  segment: segments[index],
                  selected: segments[index].value == value,
                  height: height,
                  borderRadius: borderRadius,
                  iconSize: iconSize,
                  selectedColor: effectiveSelectedColor,
                  unselectedColor: effectiveUnselectedColor,
                  disabledColor: effectiveDisabledColor,
                  selectedBackgroundColor: effectiveSelectedBackground,
                  unselectedBackgroundColor:
                      effectiveUnselectedBackground,
                  borderColor: effectiveBorderColor,
                  labelStyle: effectiveLabelStyle,
                  selectedLabelStyle: effectiveSelectedLabelStyle,
                  showSelectedIndicator: showSelectedIndicator,
                  onTap: onChanged,
                ),
              )
            else
              _GlassSegmentItem<T>(
                segment: segments[index],
                selected: segments[index].value == value,
                height: height,
                borderRadius: borderRadius,
                iconSize: iconSize,
                selectedColor: effectiveSelectedColor,
                unselectedColor: effectiveUnselectedColor,
                disabledColor: effectiveDisabledColor,
                selectedBackgroundColor: effectiveSelectedBackground,
                unselectedBackgroundColor:
                    effectiveUnselectedBackground,
                borderColor: effectiveBorderColor,
                labelStyle: effectiveLabelStyle,
                selectedLabelStyle: effectiveSelectedLabelStyle,
                showSelectedIndicator: showSelectedIndicator,
                onTap: onChanged,
              ),
          ],
        ],
      ),
    );

    return GlassSurfaceContainer(
  style: style ?? GlassStyle.opaqueMat,
  role: GlassSurfaceRole.field,
  backgroundColor: backgroundColor,
  backgroundOpacity: backgroundOpacity ?? 1.0,
  padding: EdgeInsets.zero,
  borderRadius: BorderRadius.circular(borderRadius),
  child: content,
);
  }
}

/// ============================================================================
/// SEGMENT ITEM
/// ============================================================================

class _GlassSegmentItem<T> extends StatefulWidget {
  const _GlassSegmentItem({
    required this.segment,
    required this.selected,
    required this.height,
    required this.borderRadius,
    required this.iconSize,
    required this.selectedColor,
    required this.unselectedColor,
    required this.disabledColor,
    required this.selectedBackgroundColor,
    required this.unselectedBackgroundColor,
    required this.borderColor,
    required this.labelStyle,
    required this.selectedLabelStyle,
    required this.showSelectedIndicator,
    required this.onTap,
  });

  final GlassSegment<T> segment;
  final bool selected;
  final double height;
  final double borderRadius;
  final double iconSize;

  final Color selectedColor;
  final Color unselectedColor;
  final Color disabledColor;

  final Color selectedBackgroundColor;
  final Color unselectedBackgroundColor;

  final Color borderColor;

  final TextStyle labelStyle;
  final TextStyle selectedLabelStyle;

  final bool showSelectedIndicator;

  final ValueChanged<T> onTap;

  @override
  State<_GlassSegmentItem<T>> createState() => _GlassSegmentItemState<T>();
}

class _GlassSegmentItemState<T> extends State<_GlassSegmentItem<T>> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final bool enabled = widget.segment.enabled;

    final Color foregroundColor = !enabled
        ? widget.disabledColor
        : widget.selected
            ? widget.selectedColor
            : widget.unselectedColor;

    final Color backgroundColor = !enabled
        ? widget.unselectedBackgroundColor
        : widget.selected && widget.showSelectedIndicator
            ? widget.selectedBackgroundColor
            : widget.unselectedBackgroundColor;

    final TextStyle textStyle = widget.selected
        ? widget.selectedLabelStyle.copyWith(
            color: foregroundColor,
          )
        : widget.labelStyle.copyWith(
            color: foregroundColor,
          );

    final BorderRadius radius =
        BorderRadius.circular(widget.borderRadius);

    final Widget child = AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOut,
      height: widget.height,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: radius,
        border: Border.all(
          color: widget.selected
              ? widget.selectedColor.withValues(alpha: 0.35)
              : widget.borderColor,
        ),
      ),
      child: AnimatedScale(
        scale: _hovered && enabled ? 1.01 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.segment.icon != null) ...[
                  Icon(
                    widget.segment.icon,
                    size: widget.iconSize,
                    color: foregroundColor,
                  ),
                  if (widget.segment.label != null)
                    const SizedBox(width: 7.0),
                ],
                if (widget.segment.label != null)
                  Flexible(
                    child: Text(
                      widget.segment.label!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textStyle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    if (!enabled) {
      return Opacity(
        opacity: 0.55,
        child: child,
      );
    }

    return MouseRegion(
      onEnter: (_) {
        if (mounted) {
          setState(() => _hovered = true);
        }
      },
      onExit: (_) {
        if (mounted) {
          setState(() => _hovered = false);
        }
      },
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => widget.onTap(widget.segment.value),
        child: child,
      ),
    );
  }
}