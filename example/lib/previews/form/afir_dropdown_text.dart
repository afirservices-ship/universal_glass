import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';
import 'afir_dropdown_text_state.dart';

class AfirDropdownText<T> extends ConsumerStatefulWidget {
  final double width;
  final String label;
  final String hintText;
  final List<T> items;
  final T? value;
  final String Function(T item) itemLabelExtractor;
  final void Function(T? value)? onChanged;
  final IconData? prefixIcon;
  final bool hasError;
  final bool hasSuccess;
  final double? itemFontSize;
  final double itemHeight;
  final int visibleItemCount;
  final GlassDropdownDisplayMode displayMode;
  final bool enableSearch;
  final int searchMinItems;
  final GlassDropdownSortMode sortMode;
  final bool closeOnSelect;
  final bool allowClear;
  final bool Function(T item)? itemEnabled;
  final bool showItemNumbers;
  
  // NOUVEAU
  final GlassDropdownAnimType animationType;

  const AfirDropdownText({
    super.key,
    this.width = double.infinity,
    this.label = 'Sélectionner',
    this.hintText = 'Choisissez une option...',
    required this.items,
    this.value,
    required this.itemLabelExtractor,
    this.onChanged,
    this.prefixIcon,
    this.hasError = false,
    this.hasSuccess = false,
    this.itemFontSize,
    this.itemHeight = 48.0,
    this.visibleItemCount = 5,
    this.displayMode = GlassDropdownDisplayMode.drop,
    this.enableSearch = true,
    this.searchMinItems = 0,
    this.sortMode = GlassDropdownSortMode.none,
    this.closeOnSelect = true,
    this.allowClear = false,
    this.itemEnabled,
    this.showItemNumbers = false,
    this.animationType = GlassDropdownAnimType.fadeScale,
  });

  @override
  ConsumerState<AfirDropdownText<T>> createState() =>
      AfirDropdownTextState<T>();
}