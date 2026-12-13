import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:universal_glass/animations/glass_dropdown_animation.dart';
import 'package:universal_glass/components/surface/glass_surface_container.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/utils/glass_input_style.dart';
import 'package:universal_glass/theme/glass_color_palette.dart';
import 'package:universal_glass/utils/glass_input_decoration.dart';
import 'package:universal_glass/utils/glass_overlay_width_resolver.dart';

class GlassDropdownOverlay<T> extends StatefulWidget {
  final LayerLink layerLink;
  final double? width;
  final List<T> items;
  final String Function(T item) itemLabelExtractor;
  final void Function(T item) onSelected;
  final GlassLayoutContext glass;
  final GlassInputStyle style;
  final T? selectedValue;
  final bool enableSearch;
  final int searchMinItems;
  final double? itemFontSize;
  final double itemHeight;
  final int visibleItemCount;
  final GlassDropdownDisplayMode displayMode;
  final bool Function(T item)? itemEnabled;
  final GlassDropdownSortMode sortMode;
  final bool showItemNumbers;
  final bool? forcedOpenUp;
  final GlassDropdownAnimType animationType;

  const GlassDropdownOverlay({
    super.key,
    required this.layerLink,
    required this.width,
    required this.items,
    required this.itemLabelExtractor,
    required this.onSelected,
    required this.glass,
    required this.style,
    this.selectedValue,
    this.enableSearch = true,
    this.searchMinItems = 0,
    this.itemFontSize,
    this.itemHeight = 48.0,
    this.visibleItemCount = 5,
    this.displayMode = GlassDropdownDisplayMode.drop,
    this.itemEnabled,
    this.sortMode = GlassDropdownSortMode.none,
    this.showItemNumbers = false,
    this.forcedOpenUp,
    this.animationType = GlassDropdownAnimType.fadeScale,
  }) : assert(itemHeight >= 36.0, 'itemHeight doit être supérieur ou égal à 36.0'),
        assert(visibleItemCount >= 1, 'visibleItemCount doit être supérieur ou égal à 1'),
        assert(searchMinItems >= 0, 'searchMinItems doit être supérieur ou égal à 0');

  @override
  State<GlassDropdownOverlay<T>> createState() => _GlassDropdownOverlayState<T>();
}

class _GlassDropdownOverlayState<T> extends State<GlassDropdownOverlay<T>> with TickerProviderStateMixin {
  late final AnimationController _animCtrl;

  static const double _defaultItemFontSize = 15.0;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<T> _filteredItems = <T>[];
  bool _openUp = false;

  @override
void initState() {
  super.initState();
  _animCtrl = AnimationController(
      vsync: this,
      duration: GlassDropdownAnimation.duration,
      reverseDuration: GlassDropdownAnimation.reverseDuration,
    )..forward();
  _searchController.addListener(_filterItems);
  _filteredItems = _buildFilteredItems();
  _openUp = widget.forcedOpenUp ?? false;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (widget.forcedOpenUp == null) _decideDirection();
    _scrollToSelected();
  });
}

  @override
  void didUpdateWidget(covariant GlassDropdownOverlay<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items!= widget.items) _filterItems();
    if (oldWidget.sortMode!= widget.sortMode) _filterItems();
    if (oldWidget.selectedValue!= widget.selectedValue) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSelected());
    }
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _searchController..removeListener(_filterItems)..dispose();
    _scrollController.dispose();
    super.dispose();
  }

  bool get _shouldShowSearch {
    if (!widget.enableSearch) return false;
    return widget.items.length >= widget.searchMinItems;
  }

  List<T> _buildFilteredItems() {
    final String query = _searchController.text.trim().toLowerCase();
    final List<T> filtered = query.isEmpty
       ? List<T>.of(widget.items)
        : widget.items.where((T item) => widget.itemLabelExtractor(item).toLowerCase().contains(query)).toList();
    switch (widget.sortMode) {
      case GlassDropdownSortMode.none:
        break;
      case GlassDropdownSortMode.ascending:
        filtered.sort((T a, T b) => widget.itemLabelExtractor(a).toLowerCase().compareTo(widget.itemLabelExtractor(b).toLowerCase()));
        break;
      case GlassDropdownSortMode.descending:
        filtered.sort((T a, T b) => widget.itemLabelExtractor(b).toLowerCase().compareTo(widget.itemLabelExtractor(a).toLowerCase()));
        break;
    }
    return filtered;
  }

  void _filterItems() {
    final List<T> filtered = _buildFilteredItems();
    if (!mounted) return;
    setState(() => _filteredItems = filtered);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _decideDirection();
      _scrollToSelected();
    });
  }

  void _decideDirection() {
  if (widget.forcedOpenUp != null || !mounted) return;
  final render = context.findRenderObject() as RenderBox?;
  if (render == null) return;
  final pos = render.localToGlobal(Offset.zero);
  final screenH = MediaQuery.sizeOf(context).height;
  final estimatedHeight = _resolveListHeight(context) + (_shouldShowSearch? 90 : 0) + 24;
  final spaceBelow = screenH - pos.dy - 20;
  final spaceAbove = pos.dy;
  final shouldOpenUp = spaceBelow < estimatedHeight && spaceAbove > spaceBelow;
  if (shouldOpenUp != _openUp) setState(() => _openUp = shouldOpenUp);
}

  void _scrollToSelected() {
    if (!mounted || widget.selectedValue == null || _filteredItems.isEmpty ||!_scrollController.hasClients) return;
    final int index = _filteredItems.indexOf(widget.selectedValue as T);
    if (index == -1) return;
    final double offset = (index * _itemHeight).clamp(0.0, _scrollController.position.maxScrollExtent).toDouble();
    _scrollController.jumpTo(offset);
  }

  double get _resolvedItemFontSize {
    final double? configuredSize = widget.itemFontSize;
    if (configuredSize!= null && configuredSize.isFinite && configuredSize > 0.0) return configuredSize;
    return _defaultItemFontSize;
  }

  double get _itemHeight =>!widget.itemHeight.isFinite || widget.itemHeight < 36.0? 36.0 : widget.itemHeight;
  double get _dividerHeight => _filteredItems.length <= 1? 0.0 : (_filteredItems.length - 1) * 1.0;
  double get _contentHeight => _filteredItems.isEmpty? 0.0 : (_filteredItems.length * _itemHeight) + _dividerHeight;
  double get _visibleItemsHeight {
    final int visibleCount = math.max(1, widget.visibleItemCount);
    final int visibleSeparators = math.max(0, visibleCount - 1);
    return (visibleCount * _itemHeight) + visibleSeparators;
  }

  bool _isItemEnabled(T item) => widget.itemEnabled?.call(item)?? true;

@override
  Widget build(BuildContext context) {
    final bool up = widget.forcedOpenUp ?? _openUp;
    return GlassDropdownAnimation.transition(
      animation: _animCtrl,
      openUp: up,
       animType: widget.animationType,
      child: SizedBox(width: _resolveWidth(), child: _buildSurface(context)),
    );
  }


  double _resolveWidth() => GlassOverlayWidthResolver.resolve(layerLink: widget.layerLink, width: widget.width);

  double _resolveAvailableListHeight(BuildContext context) {
    final double screenHeight = MediaQuery.sizeOf(context).height;
    final double availableHeight = math.max(120.0, screenHeight - MediaQuery.paddingOf(context).vertical - 80.0);
    return math.max(_itemHeight, availableHeight);
  }

  double _resolveListHeight(BuildContext context) {
    final double availableHeight = _resolveAvailableListHeight(context);
    switch (widget.displayMode) {
      case GlassDropdownDisplayMode.drop:
        return math.min(_contentHeight, math.min(_visibleItemsHeight, availableHeight));
      case GlassDropdownDisplayMode.list:
        return math.min(_contentHeight, availableHeight);
    }
  }

  Widget _buildSurface(BuildContext context) {
    final GlassColorPalette palette = widget.glass.palette;
    return GlassSurfaceContainer(
      role: GlassSurfaceRole.panel,
      shape: GlassShapeType.squareRounded,
      borderRadius: BorderRadius.circular(widget.style.borderRadius),
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      liftOnHover: false,
      clipBehavior: Clip.antiAlias,
      decoration: GlassInputDecoration(
        borderColor: widget.style.enableBorder? palette.border.withValues(alpha: widget.style.borderOpacity) : Colors.transparent,
        focusBorderColor: widget.glass.focusColor,
        borderWidth: widget.style.enableBorder? widget.style.borderWidth : 0.0,
        focusBorderWidth: widget.style.enableBorder? widget.style.borderWidth : 0.0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_shouldShowSearch)...[
            _GlassDropdownSearchField(controller: _searchController, glass: widget.glass, style: widget.style, fontSize: _resolvedItemFontSize),
            _GlassDropdownResultCount(visibleCount: _filteredItems.length, totalCount: widget.items.length, glass: widget.glass, fontSize: _resolvedItemFontSize),
          ],
          if (_filteredItems.isNotEmpty) _buildResults(context) else const _GlassDropdownEmptyStateSpacer(),
          if (_filteredItems.isEmpty) _GlassDropdownEmptyState(glass: widget.glass, fontSize: _resolvedItemFontSize),
        ],
      ),
    );
  }

  Widget _buildResults(BuildContext context) {
    final double listHeight = _resolveListHeight(context);
    return SizedBox(
      height: listHeight,
      child: ListView.separated(
        controller: _scrollController,
        padding: EdgeInsets.zero,
        physics: const BouncingScrollPhysics(),
        itemCount: _filteredItems.length,
        separatorBuilder: (BuildContext context, int index) => _GlassDropdownDivider(glass: widget.glass),
        itemBuilder: (BuildContext context, int index) {
          final T item = _filteredItems[index];
          final String label = widget.itemLabelExtractor(item);
          final bool isSelected = widget.selectedValue == item;
          final bool isEnabled = _isItemEnabled(item);
          return _GlassDropdownItem<T>(
            label: label,
            index: index,
            showItemNumber: widget.showItemNumbers,
            isSelected: isSelected,
            isEnabled: isEnabled,
            glass: widget.glass,
            height: _itemHeight,
            fontSize: _resolvedItemFontSize,
            onTap: isEnabled? () => widget.onSelected(item) : null,
          );
        },
      ),
    );
  }
}

class _GlassDropdownEmptyStateSpacer extends StatelessWidget {
  const _GlassDropdownEmptyStateSpacer();
  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class _GlassDropdownSearchField extends StatelessWidget {
  final TextEditingController controller;
  final GlassLayoutContext glass;
  final GlassInputStyle style;
  final double fontSize;
  const _GlassDropdownSearchField({required this.controller, required this.glass, required this.style, required this.fontSize});
  
  @override
  Widget build(BuildContext context) {
    final GlassColorPalette palette = glass.palette;
    final double radius = (style.borderRadius - 4.0).clamp(6.0, 14.0);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 6.0),
      child: SizedBox(
        height: 48.0,
        child: GlassSurfaceContainer(
          role: GlassSurfaceRole.field,
          shape: GlassShapeType.squareRounded,
          borderRadius: BorderRadius.circular(radius),
          padding: EdgeInsets.zero,
          liftOnHover: false,
          decoration: GlassInputDecoration(
            borderColor: palette.border.withValues(alpha: style.borderOpacity * 0.70),
            focusBorderColor: glass.focusColor,
            borderWidth: style.borderWidth,
            focusBorderWidth: style.borderWidth,
          ),
          child: TextField(
            controller: controller,
            autofocus: false,
            textInputAction: TextInputAction.search,
            style: TextStyle(color: palette.textPrimary, fontSize: fontSize),
            cursorColor: glass.focusColor,
            decoration: InputDecoration(
              hintText: 'Rechercher...',
              hintStyle: TextStyle(color: palette.textSecondary.withValues(alpha: 0.65), fontSize: fontSize),
              prefixIcon: _GlassSearchIconBubble(glass: glass),
              suffixIcon: ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (BuildContext context, TextEditingValue value, Widget? child) {
                  if (value.text.isEmpty) return const SizedBox.shrink();
                  return IconButton(tooltip: 'Effacer', icon: Icon(Icons.clear_rounded, size: 17.0, color: palette.textSecondary), onPressed: controller.clear);
                },
              ),
              filled: true,
              fillColor: palette.surface.withValues(alpha: 0.18),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(radius), borderSide: BorderSide.none),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(radius), borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(radius), borderSide: BorderSide.none),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassDropdownResultCount extends StatelessWidget {
  final int visibleCount;
  final int totalCount;
  final GlassLayoutContext glass;
  final double fontSize;
  const _GlassDropdownResultCount({required this.visibleCount, required this.totalCount, required this.glass, required this.fontSize});
  @override
  Widget build(BuildContext context) {
    final GlassColorPalette palette = glass.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12.0, 0.0, 12.0, 6.0),
      child: Align(
        alignment: Alignment.centerRight,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9.0, vertical: 4.0),
          decoration: BoxDecoration(
            color: glass.focusColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10.0),
            border: Border.all(color: palette.border.withValues(alpha: 0.20), width: 0.7),
          ),
          child: Text('$visibleCount / $totalCount', style: TextStyle(color: palette.textSecondary, fontSize: math.max(11.0, fontSize - 3.0), fontWeight: FontWeight.w500, height: 1.0)),
        ),
      ),
    );
  }
}

class _GlassSearchIconBubble extends StatelessWidget {
  final GlassLayoutContext glass;
  const _GlassSearchIconBubble({required this.glass});
  @override
  Widget build(BuildContext context) {
    final GlassColorPalette palette = glass.palette;
    return Padding(
      padding: const EdgeInsets.all(7.0),
      child: SizedBox(
        width: 30.0,
        height: 30.0,
        child: GlassSurfaceContainer(
          role: GlassSurfaceRole.field,
          shape: GlassShapeType.pillHorizontal,
          borderRadius: BorderRadius.circular(15.0),
          padding: EdgeInsets.zero,
          liftOnHover: false,
          decoration: GlassInputDecoration(borderColor: palette.border.withValues(alpha: 0.28), focusBorderColor: glass.focusColor, borderWidth: 0.8, focusBorderWidth: 0.8),
          child: Center(child: Icon(Icons.search_rounded, size: 17.0, color: palette.textSecondary)),
        ),
      ),
    );
  }
}

class _GlassDropdownEmptyState extends StatelessWidget {
  final GlassLayoutContext glass;
  final double fontSize;
  const _GlassDropdownEmptyState({required this.glass, required this.fontSize});
  @override
  Widget build(BuildContext context) {
    final GlassColorPalette palette = glass.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 14.0),
      child: Row(
        children: [
          SizedBox(
            width: 36.0,
            height: 36.0,
            child: GlassSurfaceContainer(
              role: GlassSurfaceRole.field,
              shape: GlassShapeType.squareRounded,
              borderRadius: BorderRadius.circular(18.0),
              padding: EdgeInsets.zero,
              liftOnHover: false,
              decoration: GlassInputDecoration(borderColor: palette.border.withValues(alpha: 0.28), focusBorderColor: glass.focusColor, borderWidth: 0.8, focusBorderWidth: 0.8),
              child: Center(child: Icon(Icons.search_off_rounded, size: 18.0, color: palette.textSecondary)),
            ),
          ),
          const SizedBox(width: 12.0),
          Expanded(child: Text('Aucun résultat', maxLines: 1, overflow: TextOverflow.ellipsis, style: DefaultTextStyle.of(context).style.copyWith(color: palette.textSecondary, fontSize: fontSize, height: 1.0, fontWeight: FontWeight.w400))),
        ],
      ),
    );
  }
}

class _GlassDropdownDivider extends StatelessWidget {
  final GlassLayoutContext glass;
  const _GlassDropdownDivider({required this.glass});
  @override
  Widget build(BuildContext context) => Divider(height: 1.0, thickness: 1.0, color: glass.palette.border.withValues(alpha: 0.16));
}

class _GlassDropdownItem<T> extends StatefulWidget {
  final String label;
  final int index;
  final bool showItemNumber;
  final bool isSelected;
  final bool isEnabled;
  final GlassLayoutContext glass;
  final double height;
  final double fontSize;
  final VoidCallback? onTap;
  const _GlassDropdownItem({required this.label, required this.index, required this.isSelected, required this.isEnabled, required this.glass, required this.height, required this.fontSize, required this.onTap, this.showItemNumber = false});
  @override
  State<_GlassDropdownItem<T>> createState() => _GlassDropdownItemState<T>();
}

class _GlassDropdownItemState<T> extends State<_GlassDropdownItem<T>> {
  bool _isHovered = false;

@override
Widget build(BuildContext context) {
  final GlassColorPalette palette = widget.glass.palette;
  final Color activeColor = widget.glass.focusColor;

  final Color textColor = !widget.isEnabled
     ? palette.textSecondary.withValues(alpha: 0.45)
      : widget.isSelected || _isHovered
       ? activeColor
        : palette.textPrimary;

  final Color backgroundColor = !widget.isEnabled
     ? Colors.transparent
      : widget.isSelected
       ? activeColor.withValues(alpha: 0.10)
        : _isHovered
         ? activeColor.withValues(alpha: 0.08)
          : Colors.transparent;

  final FontWeight fontWeight = !widget.isEnabled
     ? FontWeight.w400
      : widget.isSelected
       ? FontWeight.w700
        : _isHovered
         ? FontWeight.w600
          : FontWeight.w400;

  return MouseRegion(
    cursor: widget.isEnabled? SystemMouseCursors.click : SystemMouseCursors.basic,
    onEnter: (_) {
      if (!widget.isEnabled ||!mounted || _isHovered) return;
      setState(() => _isHovered = true);
    },
    onExit: (_) {
      if (!mounted ||!_isHovered) return;
      setState(() => _isHovered = false);
    },
    child: SizedBox(
      height: widget.height,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: widget.onTap,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,
          focusColor: Colors.transparent,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            color: backgroundColor,
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Row(
              children: [
                _GlassDropdownItemIconBubble(
                  glass: widget.glass,
                  isHovered: _isHovered,
                  isSelected: widget.isSelected,
                  isEnabled: widget.isEnabled,
                ),
                const SizedBox(width: 12.0),
                Expanded(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: textColor,
                      fontSize: widget.fontSize,
                      fontWeight: fontWeight,
                    ),
                  ),
                ),
                if (widget.showItemNumber)...[
                  const SizedBox(width: 8.0),
                  Text(
                    '${widget.index + 1}',
                    style: TextStyle(
                      color: widget.isEnabled
                         ? palette.textSecondary.withValues(alpha: 0.70)
                          : palette.textSecondary.withValues(alpha: 0.35),
                      fontSize: math.max(11.0, widget.fontSize - 3.0),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(width: 8.0),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 160),
                  child: widget.isSelected
                     ? Icon(Icons.check_rounded, key: const ValueKey('selected'), size: 19.0, color: activeColor)
                      : const SizedBox(key: ValueKey('empty'), width: 19.0),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
}
class _GlassDropdownItemIconBubble extends StatelessWidget {
  final GlassLayoutContext glass;
  final bool isHovered;
  final bool isSelected;
  final bool isEnabled;
  const _GlassDropdownItemIconBubble({required this.glass, required this.isHovered, required this.isSelected, required this.isEnabled});
  @override
  Widget build(BuildContext context) {
    final GlassColorPalette palette = glass.palette;
    final Color activeColor = glass.focusColor;
    final Color iconColor =!isEnabled? palette.textSecondary.withValues(alpha: 0.40) : isSelected || isHovered? activeColor : palette.textSecondary;
    final Color borderColor =!isEnabled? palette.border.withValues(alpha: 0.16) : isSelected || isHovered? activeColor.withValues(alpha: 0.42) : palette.border.withValues(alpha: 0.28);
    return SizedBox(
      width: 36.0,
      height: 36.0,
      child: GlassSurfaceContainer(
        role: GlassSurfaceRole.field,
        shape: GlassShapeType.squareRounded,
        borderRadius: BorderRadius.circular(18.0),
        padding: EdgeInsets.zero,
        liftOnHover: false,
        decoration: GlassInputDecoration(borderColor: borderColor, focusBorderColor: activeColor, borderWidth: 0.8, focusBorderWidth: 0.8),
        child: Center(child: Icon(isSelected? Icons.radio_button_checked_rounded : Icons.keyboard_arrow_right_rounded, size: 18.0, color: iconColor)),
      ),
    );
  }
}