import 'package:flutter/material.dart';

import 'glass_app_bar_menu_action.dart';

/// Affiche les actions de l'AppBar sous forme de menu compact.
class GlassAppBarActions extends StatelessWidget {
  const GlassAppBarActions({
    super.key,
    required this.actions,
    this.icon = Icons.more_vert_rounded,
    this.tooltip = 'Plus d’options',
  });

  final List<GlassAppBarMenuAction> actions;
  final IconData icon;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) {
      return const SizedBox.shrink();
    }

    return PopupMenuButton<GlassAppBarMenuAction>(
      tooltip: tooltip,
      icon: Icon(icon),
      onSelected: (GlassAppBarMenuAction action) {
        action.onPressed();
      },
      itemBuilder: (BuildContext context) {
        return actions.map((GlassAppBarMenuAction action) {
          return PopupMenuItem<GlassAppBarMenuAction>(
            value: action,
            enabled: action.enabled,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(action.icon, size: 20),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    action.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        }).toList();
      },
    );
  }
}
//core/app_bar/glass_app_bar_actions.dart
//core/app_bar/glass_app_bar_menu_action.dart