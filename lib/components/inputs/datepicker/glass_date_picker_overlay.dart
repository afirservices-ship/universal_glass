import 'package:flutter/material.dart';

import 'package:universal_glass/components/surface/glass_surface_container.dart';
import 'package:universal_glass/components/inputs/datepicker/glass_date_calendar.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/utils/glass_input_style.dart';
import 'package:universal_glass/theme/glass_color_palette.dart';
import 'package:universal_glass/utils/glass_input_decoration.dart';
import 'package:universal_glass/utils/glass_overlay_width_resolver.dart';

/// ============================================================================
/// GLASS DATE PICKER OVERLAY
/// ============================================================================
///
/// Overlay calendrier du [GlassDatePickerTextField].
///
/// Architecture :
///
/// GlassDatePickerOverlay
///   └── CompositedTransformFollower
///       └── Align
///           └── SizedBox(width: parent)
///               └── GlassSurfaceContainer
///                   └── GlassDateCalendar
///
/// Le calendrier n'utilise pas [showDatePicker].
///
/// L'overlay est responsable de :
///
/// - son positionnement sous le champ ;
/// - sa largeur ;
/// - sa surface Glass ;
/// - sa bordure ;
/// - la transmission du contexte Glass ;
/// - la transmission du style d'entrée.
///
/// Le rendu du calendrier est entièrement délégué à [GlassDateCalendar].
///
/// La largeur de l'overlay est synchronisée avec celle du champ parent grâce
/// à [GlassOverlayWidthResolver].
class GlassDatePickerOverlay extends StatefulWidget {
  final LayerLink layerLink;
  final double? width;
  final GlassLayoutContext glass;
  final GlassInputStyle style;
  final DateTime? selectedDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final void Function(DateTime date) onSelected;
  final VoidCallback onClose;

  const GlassDatePickerOverlay({
    super.key,
    required this.layerLink,
    required this.width,
    required this.glass,
    required this.style,
    required this.selectedDate,
    required this.firstDate,
    required this.lastDate,
    required this.onSelected,
    required this.onClose,
  });

  @override
  State<GlassDatePickerOverlay> createState() => _GlassDatePickerOverlayState();
}

/// ============================================================================
/// STATE
/// ============================================================================

class _GlassDatePickerOverlayState extends State<GlassDatePickerOverlay> {
  /// Padding horizontal/vertical appliqué par la surface Glass.
  static const double _surfacePadding = 8.0;

  // ==========================================================================
  // DATE
  // ==========================================================================

  DateTime _clampDate(DateTime date) {
    if (date.isBefore(widget.firstDate)) {
      return widget.firstDate;
    }

    if (date.isAfter(widget.lastDate)) {
      return widget.lastDate;
    }

    return date;
  }

  DateTime get _selectedOrToday {
    return _clampDate(widget.selectedDate ?? DateTime.now());
  }

  // ==========================================================================
  // WIDTH
  // ==========================================================================

  double _resolveWidth() {
    return GlassOverlayWidthResolver.resolve(
      layerLink: widget.layerLink,
      width: widget.width,
    );
  }

  double _resolveCalendarWidth(double overlayWidth) {
    final double calendarWidth = overlayWidth - (_surfacePadding * 2);

    return calendarWidth > 0.0 ? calendarWidth : 0.0;
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final double calculatedWidth = _resolveWidth();
    final double calendarWidth = _resolveCalendarWidth(calculatedWidth);

    return CompositedTransformFollower(
      link: widget.layerLink,
      showWhenUnlinked: false,
      targetAnchor: Alignment.bottomLeft,
      followerAnchor: Alignment.topLeft,
      offset: const Offset(0.0, 6.0),
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: calculatedWidth,
          child: _buildSurface(calendarWidth),
        ),
      ),
    );
  }

  // ==========================================================================
  // SURFACE
  // ==========================================================================

  Widget _buildSurface(double calendarWidth) {
    final GlassColorPalette palette = widget.glass.palette;

    final double borderWidth = widget.style.enableBorder
        ? widget.style.borderWidth
        : 0.0;

    final Color borderColor = widget.style.enableBorder
        ? palette.border.withValues(alpha: widget.style.borderOpacity)
        : Colors.transparent;

    return GlassSurfaceContainer(
      role: GlassSurfaceRole.panel,
      shape: GlassShapeType.squareRounded,
      borderRadius: BorderRadius.circular(widget.style.borderRadius),
      padding: const EdgeInsets.all(_surfacePadding),
      liftOnHover: false,
      clipBehavior: Clip.antiAlias,
      decoration: GlassInputDecoration(
        borderColor: borderColor,
        focusBorderColor: widget.glass.focusColor,
        borderWidth: borderWidth,
        focusBorderWidth: borderWidth,
      ),
      child: _buildCalendar(calendarWidth),
    );
  }

  // ==========================================================================
  // CALENDAR
  // ==========================================================================

  Widget _buildCalendar(double calendarWidth) {
    return SizedBox(
      width: calendarWidth,
      child: GlassDateCalendar(
        glass: widget.glass,
        style: widget.style,
        selectedDate: _selectedOrToday,
        firstDate: widget.firstDate,
        lastDate: widget.lastDate,
        onDateSelected: widget.onSelected,
        width: calendarWidth,
      ),
    );
  }
}
