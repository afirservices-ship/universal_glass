import 'package:flutter/material.dart';

import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/utils/glass_input_style.dart';
import 'package:universal_glass/utils/glass_luminous_separator.dart';

/// ============================================================================
/// GLASS DATE CALENDAR
/// ============================================================================
///
/// Calendrier personnalisé Universal Glass.
///
/// Responsabilités :
///
/// - afficher le mois courant ;
/// - naviguer entre les mois ;
/// - sélectionner rapidement une année ;
/// - afficher les jours de la semaine ;
/// - afficher la grille des jours ;
/// - identifier le jour sélectionné ;
/// - identifier le jour actuel ;
/// - respecter les limites [firstDate] / [lastDate] ;
/// - transmettre la date sélectionnée au parent.
///
/// Le composant ne gère pas l'Overlay principal du DatePicker.
/// Le positionnement global est assuré par [GlassDatePickerOverlay].
class GlassDateCalendar extends StatefulWidget {
  // ==========================================================================
  // CONFIGURATION
  // ==========================================================================

  final GlassLayoutContext glass;
  final GlassInputStyle style;

  final DateTime? selectedDate;

  final DateTime firstDate;
  final DateTime lastDate;

  final void Function(DateTime date) onDateSelected;

  final double width;

  const GlassDateCalendar({
    super.key,
    required this.glass,
    required this.style,
    required this.selectedDate,
    required this.firstDate,
    required this.lastDate,
    required this.onDateSelected,
    required this.width,
  });

  @override
  State<GlassDateCalendar> createState() => _GlassDateCalendarState();
}

/// ============================================================================
/// STATE
/// ============================================================================

class _GlassDateCalendarState extends State<GlassDateCalendar> {
  // ==========================================================================
  // MONTH
  // ==========================================================================

  late DateTime _displayedMonth;

  // ==========================================================================
  // YEAR DROPDOWN
  // ==========================================================================

  bool _showYearDropdown = false;

  /// Contrôleur dédié à la liste des années.
  ///
  /// Il est partagé entre le [Scrollbar] et le [ListView].
  /// Cela évite l'utilisation implicite du PrimaryScrollController dans
  /// l'overlay du DatePicker.
  final ScrollController _yearScrollController = ScrollController();

  // ==========================================================================
  // INIT
  // ==========================================================================

  @override
  void initState() {
    super.initState();

    _displayedMonth = _normalizeMonth(widget.selectedDate ?? DateTime.now());
  }

  // ==========================================================================
  // DISPOSE
  // ==========================================================================

  @override
  void dispose() {
    _yearScrollController.dispose();
    super.dispose();
  }

  // ==========================================================================
  // UPDATE
  // ==========================================================================

  @override
  void didUpdateWidget(covariant GlassDateCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.selectedDate != oldWidget.selectedDate &&
        widget.selectedDate != null) {
      final DateTime newMonth = _normalizeMonth(widget.selectedDate!);

      if (newMonth != _displayedMonth) {
        setState(() {
          _displayedMonth = newMonth;
        });
      }
    }
  }

  // ==========================================================================
  // NORMALIZE MONTH
  // ==========================================================================

  DateTime _normalizeMonth(DateTime date) {
    return DateTime(date.year, date.month);
  }

  // ==========================================================================
  // PREVIOUS MONTH
  // ==========================================================================

  void _previousMonth() {
    final DateTime previous = DateTime(
      _displayedMonth.year,
      _displayedMonth.month - 1,
    );

    if (_isMonthBeforeFirst(previous)) {
      return;
    }

    setState(() {
      _displayedMonth = previous;
      _showYearDropdown = false;
    });
  }

  // ==========================================================================
  // NEXT MONTH
  // ==========================================================================

  void _nextMonth() {
    final DateTime next = DateTime(
      _displayedMonth.year,
      _displayedMonth.month + 1,
    );

    if (_isMonthAfterLast(next)) {
      return;
    }

    setState(() {
      _displayedMonth = next;
      _showYearDropdown = false;
    });
  }

  // ==========================================================================
  // MONTH LIMITS
  // ==========================================================================

  bool _isMonthBeforeFirst(DateTime month) {
    final DateTime firstMonth = DateTime(
      widget.firstDate.year,
      widget.firstDate.month,
    );

    return month.isBefore(firstMonth);
  }

  bool _isMonthAfterLast(DateTime month) {
    final DateTime lastMonth = DateTime(
      widget.lastDate.year,
      widget.lastDate.month,
    );

    return month.isAfter(lastMonth);
  }

  // ==========================================================================
  // YEAR LIMITS
  // ==========================================================================

  int get _firstYear => widget.firstDate.year;

  int get _lastYear => widget.lastDate.year;

  // ==========================================================================
  // SELECT YEAR
  // ==========================================================================

  void _selectYear(int year) {
    final int clampedYear = year.clamp(_firstYear, _lastYear);

    final int maxDay = _daysInMonth(clampedYear, _displayedMonth.month);

    final int day = _displayedMonth.day.clamp(1, maxDay);

    setState(() {
      _displayedMonth = DateTime(clampedYear, _displayedMonth.month, day);

      _showYearDropdown = false;
    });
  }

  // ==========================================================================
  // TOGGLE YEAR DROPDOWN
  // ==========================================================================

  void _toggleYearDropdown() {
    setState(() {
      _showYearDropdown = !_showYearDropdown;
    });
  }

  // ==========================================================================
  // MONTH NAME
  // ==========================================================================

  String _monthName(int month) {
    const List<String> months = [
      'Janvier',
      'Février',
      'Mars',
      'Avril',
      'Mai',
      'Juin',
      'Juillet',
      'Août',
      'Septembre',
      'Octobre',
      'Novembre',
      'Décembre',
    ];

    return months[month - 1];
  }

  // ==========================================================================
  // WEEKDAY NAME
  // ==========================================================================

  String _weekdayName(int weekday) {
    const List<String> weekdays = ['Lu', 'Ma', 'Me', 'Je', 'Ve', 'Sa', 'Di'];

    return weekdays[weekday - 1];
  }

  // ==========================================================================
  // DAYS IN MONTH
  // ==========================================================================

  int _daysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  // ==========================================================================
  // FIRST WEEKDAY
  // ==========================================================================

  int _firstWeekdayOffset() {
    return DateTime(_displayedMonth.year, _displayedMonth.month, 1).weekday - 1;
  }

  // ==========================================================================
  // DATE NORMALIZATION
  // ==========================================================================

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  // ==========================================================================
  // DATE COMPARISON
  // ==========================================================================

  bool _isSameDay(DateTime? a, DateTime? b) {
    if (a == null || b == null) {
      return false;
    }

    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  // ==========================================================================
  // ENABLED DATE
  // ==========================================================================

  bool _isDateEnabled(DateTime date) {
    final DateTime normalized = _dateOnly(date);

    final DateTime first = _dateOnly(widget.firstDate);
    final DateTime last = _dateOnly(widget.lastDate);

    return !normalized.isBefore(first) && !normalized.isAfter(last);
  }

  // ==========================================================================
  // SELECT DATE
  // ==========================================================================

  void _selectDate(DateTime date) {
    if (!_isDateEnabled(date)) {
      return;
    }

    widget.onDateSelected(date);
  }

  // ==========================================================================
  // CELL SIZE
  // ==========================================================================

  double get _cellSize {
    final double safeWidth = widget.width.isFinite && widget.width > 0.0
        ? widget.width
        : 280.0;

    const double horizontalPadding = 16.0;

    final double availableWidth = safeWidth - horizontalPadding;

    return (availableWidth / 7.0).clamp(32.0, 52.0);
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final double cellSize = _cellSize;

    final Color primaryColor = widget.glass.focusColor;
    final Color textPrimary = widget.glass.palette.textPrimary;
    final Color textSecondary = widget.glass.palette.textSecondary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ====================================================================
        // HEADER
        // ====================================================================
        _buildHeader(
          primaryColor: primaryColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),

        const SizedBox(height: 8.0),

        // ====================================================================
        // LUMINOUS SEPARATOR
        // ====================================================================
        SizedBox(
          width: double.infinity,
          child: const GlassLuminousSeparator(height: 2),
          /*
          child: const GlassLuminousSeparator(
            opacity: 0.95,
            height: 1.0,
            glowOpacity: 0.50,
            glowBlur: 12.0,
            horizontalPadding: 4.0,
          ),*/
        ),

        const SizedBox(height: 8.0),

        // ====================================================================
        // YEAR DROPDOWN
        // ====================================================================
        if (_showYearDropdown)
          _buildYearDropdown(
            primaryColor: primaryColor,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
          ),

        // ====================================================================
        // WEEKDAYS
        // ====================================================================
        _buildWeekdays(cellSize: cellSize, color: textSecondary),

        const SizedBox(height: 4.0),

        // ====================================================================
        // DAYS
        // ====================================================================
        _buildDaysGrid(
          cellSize: cellSize,
          primaryColor: primaryColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
        ),
      ],
    );
  }

  // ==========================================================================
  // HEADER
  // ==========================================================================

  Widget _buildHeader({
    required Color primaryColor,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final bool canPrevious = !_isMonthBeforeFirst(
      DateTime(_displayedMonth.year, _displayedMonth.month - 1),
    );

    final bool canNext = !_isMonthAfterLast(
      DateTime(_displayedMonth.year, _displayedMonth.month + 1),
    );

    return Row(
      children: [
        _buildNavigationButton(
          icon: Icons.chevron_left_rounded,
          enabled: canPrevious,
          color: primaryColor,
          backgroundColor: primaryColor.withValues(alpha: 0.08),
          onTap: _previousMonth,
        ),
        Expanded(
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(14.0),
              overlayColor: WidgetStatePropertyAll(
                primaryColor.withValues(alpha: 0.08),
              ),
              onTap: _toggleYearDropdown,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8.0,
                  vertical: 4.0,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            _monthName(_displayedMonth.month),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: textPrimary,
                              fontSize: 16.0,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.1,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4.0),
                        Icon(
                          _showYearDropdown
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          size: 18.0,
                          color: primaryColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2.0),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_month_rounded,
                          size: 13.0,
                          color: primaryColor,
                        ),
                        const SizedBox(width: 4.0),
                        Text(
                          '${_displayedMonth.year}',
                          style: TextStyle(
                            color: primaryColor,
                            fontSize: 12.0,
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        _buildNavigationButton(
          icon: Icons.chevron_right_rounded,
          enabled: canNext,
          color: primaryColor,
          backgroundColor: primaryColor.withValues(alpha: 0.08),
          onTap: _nextMonth,
        ),
      ],
    );
  }

  // ==========================================================================
  // NAVIGATION BUTTON
  // ==========================================================================

  Widget _buildNavigationButton({
    required IconData icon,
    required bool enabled,
    required Color color,
    required Color backgroundColor,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 40.0,
      height: 40.0,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 120),
        opacity: enabled ? 1.0 : 0.38,
        child: Material(
          type: MaterialType.transparency,
          child: Ink(
            decoration: ShapeDecoration(
              color: backgroundColor,
              shape: const CircleBorder(),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              overlayColor: WidgetStatePropertyAll(
                color.withValues(alpha: 0.14),
              ),
              onTap: enabled ? onTap : null,
              child: Center(child: Icon(icon, size: 23.0, color: color)),
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // YEAR DROPDOWN
  // ==========================================================================

  Widget _buildYearDropdown({
    required Color primaryColor,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxHeight: 190.0),
      margin: const EdgeInsets.only(bottom: 8.0),
      padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 6.0),
      decoration: BoxDecoration(
        color: widget.glass.palette.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(
          color: primaryColor.withValues(alpha: 0.30),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: 0.16),
            blurRadius: 16.0,
            spreadRadius: 0.0,
          ),
        ],
      ),
      child: Scrollbar(
        controller: _yearScrollController,
        thumbVisibility: true,
        child: ListView.builder(
          controller: _yearScrollController,
          shrinkWrap: true,
          itemCount: _lastYear - _firstYear + 1,
          itemBuilder: (BuildContext context, int index) {
            final int year = _firstYear + index;
            final bool selected = year == _displayedMonth.year;

            return _buildYearItem(
              year: year,
              selected: selected,
              primaryColor: primaryColor,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
            );
          },
        ),
      ),
    );
  }

  // ==========================================================================
  // YEAR ITEM
  // ==========================================================================

  Widget _buildYearItem({
    required int year,
    required bool selected,
    required Color primaryColor,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final Color itemTextColor = selected ? primaryColor : textPrimary;

    return SizedBox(
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 1.0),
        child: Material(
          type: MaterialType.transparency,
          color: Colors.transparent,
          child: Ink(
            width: double.infinity,
            decoration: BoxDecoration(
              color: selected
                  ? primaryColor.withValues(alpha: 0.16)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(10.0),
              overlayColor: WidgetStatePropertyAll(
                primaryColor.withValues(alpha: 0.10),
              ),
              onTap: () => _selectYear(year),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10.0,
                  vertical: 8.0,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 28.0,
                      height: 28.0,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected
                            ? primaryColor.withValues(alpha: 0.20)
                            : primaryColor.withValues(alpha: 0.07),
                      ),
                      child: Icon(
                        selected
                            ? Icons.check_rounded
                            : Icons.calendar_today_rounded,
                        size: 15.0,
                        color: selected ? primaryColor : textSecondary,
                      ),
                    ),

                    const SizedBox(width: 10.0),

                    Expanded(
                      child: Text(
                        '$year',
                        style: TextStyle(
                          color: itemTextColor,
                          fontSize: 13.0,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          decoration: TextDecoration.none,
                          decorationColor: Colors.transparent,
                        ),
                      ),
                    ),

                    if (year == DateTime.now().year)
                      Container(
                        width: 7.0,
                        height: 7.0,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: primaryColor,
                          boxShadow: [
                            BoxShadow(
                              color: primaryColor.withValues(alpha: 0.50),
                              blurRadius: 7.0,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // WEEKDAYS
  // ==========================================================================

  Widget _buildWeekdays({required double cellSize, required Color color}) {
    return Row(
      children: List.generate(7, (index) {
        final int weekday = index + 1;

        return SizedBox(
          width: cellSize,
          height: 28.0,
          child: Center(
            child: Text(
              _weekdayName(weekday),
              style: TextStyle(
                color: color,
                fontSize: 11.0,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
                decoration: TextDecoration.none,
              ),
            ),
          ),
        );
      }),
    );
  }

  // ==========================================================================
  // DAYS GRID
  // ==========================================================================

  Widget _buildDaysGrid({
    required double cellSize,
    required Color primaryColor,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final int firstOffset = _firstWeekdayOffset();

    final int daysInMonth = _daysInMonth(
      _displayedMonth.year,
      _displayedMonth.month,
    );

    final int totalCells = firstOffset + daysInMonth;
    final int rowCount = (totalCells / 7).ceil();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(rowCount, (rowIndex) {
        return Row(
          children: List.generate(7, (columnIndex) {
            final int cellIndex = rowIndex * 7 + columnIndex;
            final int day = cellIndex - firstOffset + 1;

            if (day < 1 || day > daysInMonth) {
              return SizedBox(width: cellSize, height: cellSize);
            }

            final DateTime date = DateTime(
              _displayedMonth.year,
              _displayedMonth.month,
              day,
            );

            return _buildDayCell(
              date: date,
              size: cellSize,
              primaryColor: primaryColor,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
            );
          }),
        );
      }),
    );
  }

  // ==========================================================================
  // DAY CELL
  // ==========================================================================

  Widget _buildDayCell({
    required DateTime date,
    required double size,
    required Color primaryColor,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final bool enabled = _isDateEnabled(date);

    final bool selected = _isSameDay(date, widget.selectedDate);

    final bool today = _isSameDay(date, DateTime.now());

    return SizedBox(
      width: size,
      height: size,
      child: _GlassDateDayCell(
        date: date,
        enabled: enabled,
        selected: selected,
        today: today,
        primaryColor: primaryColor,
        textPrimary: textPrimary,
        textSecondary: textSecondary,
        onTap: () => _selectDate(date),
      ),
    );
  }
}

/// ============================================================================
/// GLASS DATE DAY CELL
/// ============================================================================

class _GlassDateDayCell extends StatefulWidget {
  final DateTime date;

  final bool enabled;
  final bool selected;
  final bool today;

  final Color primaryColor;
  final Color textPrimary;
  final Color textSecondary;

  final VoidCallback onTap;

  const _GlassDateDayCell({
    required this.date,
    required this.enabled,
    required this.selected,
    required this.today,
    required this.primaryColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.onTap,
  });

  @override
  State<_GlassDateDayCell> createState() => _GlassDateDayCellState();
}

/// ============================================================================
/// DAY CELL STATE
/// ============================================================================

class _GlassDateDayCellState extends State<_GlassDateDayCell> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    // =========================================================================
    // COLORS
    // =========================================================================

    final Color selectedBackground = widget.primaryColor;

    final Color selectedText = widget.textPrimary;

    final Color todayBackground = widget.primaryColor.withValues(alpha: 0.10);

    final Color hoverBackground = widget.primaryColor.withValues(alpha: 0.18);

    final Color normalBackground = widget.primaryColor.withValues(alpha: 0.035);

    final Color disabledText = widget.textSecondary.withValues(alpha: 0.28);

    // =========================================================================
    // TEXT COLOR
    // =========================================================================

    final Color textColor;

    if (!widget.enabled) {
      textColor = disabledText;
    } else if (widget.selected) {
      textColor = selectedText;
    } else if (widget.today) {
      textColor = widget.primaryColor;
    } else {
      textColor = widget.textPrimary;
    }

    // =========================================================================
    // BACKGROUND
    // =========================================================================

    final Color backgroundColor;

    if (widget.selected) {
      backgroundColor = selectedBackground;
    } else if (_hovered) {
      backgroundColor = hoverBackground;
    } else if (widget.today) {
      backgroundColor = todayBackground;
    } else {
      backgroundColor = normalBackground;
    }

    // =========================================================================
    // BORDER
    // =========================================================================

    final Border? border;

    if (widget.selected) {
      border = Border.all(color: widget.primaryColor, width: 1.0);
    } else if (widget.today) {
      border = Border.all(
        color: widget.primaryColor.withValues(alpha: 0.95),
        width: 1.6,
      );
    } else {
      border = null;
    }

    // =========================================================================
    // SHADOW
    // =========================================================================

    final List<BoxShadow>? shadow;

    if (widget.selected) {
      shadow = [
        BoxShadow(
          color: widget.primaryColor.withValues(alpha: 0.42),
          blurRadius: 10.0,
          spreadRadius: 0.0,
        ),
      ];
    } else if (widget.today) {
      shadow = [
        BoxShadow(
          color: widget.primaryColor.withValues(alpha: 0.34),
          blurRadius: 12.0,
          spreadRadius: 0.0,
        ),
      ];
    } else {
      shadow = null;
    }

    // =========================================================================
    // TODAY RING
    // =========================================================================
    //
    // Lorsque aujourd'hui est sélectionné, on conserve la bulle sélectionnée
    // mais on ajoute un anneau interne afin que "aujourd'hui" reste identifiable.

    final Widget todayRing = Positioned.fill(
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: widget.primaryColor.withValues(
                alpha: widget.selected ? 0.72 : 0.42,
              ),
              width: widget.selected ? 1.2 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.primaryColor.withValues(
                  alpha: widget.selected ? 0.28 : 0.22,
                ),
                blurRadius: 8.0,
                spreadRadius: 0.0,
              ),
            ],
          ),
        ),
      ),
    );

    // =========================================================================
    // TODAY DOT
    // =========================================================================

    final Widget todayDot = Positioned(
      bottom: widget.selected ? 6.0 : 5.0,
      child: Container(
        width: widget.selected ? 4.0 : 5.0,
        height: widget.selected ? 4.0 : 5.0,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.selected ? widget.textPrimary : widget.primaryColor,
          boxShadow: [
            BoxShadow(
              color:
                  (widget.selected ? widget.textPrimary : widget.primaryColor)
                      .withValues(alpha: 0.65),
              blurRadius: 6.0,
              spreadRadius: 0.0,
            ),
          ],
        ),
      ),
    );

    // =========================================================================
    // BUILD
    // =========================================================================

    return MouseRegion(
      cursor: widget.enabled
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) {
        if (!widget.enabled) {
          return;
        }

        setState(() {
          _hovered = true;
        });
      },
      onExit: (_) {
        if (!_hovered) {
          return;
        }

        setState(() {
          _hovered = false;
        });
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.enabled ? widget.onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          margin: const EdgeInsets.all(3.0),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: backgroundColor,
            border: border,
            boxShadow: shadow,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // ----------------------------------------------------------------
              // TODAY RING
              // ----------------------------------------------------------------
              //
              // Toujours présent lorsque la date représente aujourd'hui,
              // même si cette date est également sélectionnée.
              if (widget.today) todayRing,

              // ----------------------------------------------------------------
              // DAY NUMBER
              // ----------------------------------------------------------------
              Center(
                child: Text(
                  '${widget.date.day}',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 13.0,
                    fontWeight: widget.selected || widget.today
                        ? FontWeight.w700
                        : FontWeight.w500,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),

              // ----------------------------------------------------------------
              // TODAY INDICATOR
              // ----------------------------------------------------------------
              if (widget.today) todayDot,
            ],
          ),
        ),
      ),
    );
  }
}
