import 'package:flutter/material.dart';

import '../core/glass_menu_config.dart';
import '../core/glass_menu_item.dart';
import 'glass_menu_item_widget.dart';

/// A labeled group of menu rows.
class GlassMenuSection extends StatelessWidget {
  const GlassMenuSection({
    super.key,
    this.title,
    required this.items,
    this.config = const GlassMenuConfig(),
    this.onItemSelected,
    this.showDivider = false,
  });

  final String? title;
  final List<GlassMenuItem> items;
  final GlassMenuConfig config;
  final ValueChanged<GlassMenuItem>? onItemSelected;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final visibleItems = items.where((item) => item.visible).toList();
    if (visibleItems.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null && title!.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
            child: Text(
              title!,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
        for (var i = 0; i < visibleItems.length; i++) ...[
          if (i > 0 && config.itemSpacing > 0)
            SizedBox(height: config.itemSpacing),
          GlassMenuItemWidget(
            item: visibleItems[i],
            config: config,
            onSelected: visibleItems[i].isEnabled
                ? () => onItemSelected?.call(visibleItems[i])
                : null,
          ),
        ],
        if (showDivider) ...[
          const SizedBox(height: 8),
          const Divider(height: 1),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
