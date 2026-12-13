
/// Public API for the Universal Glass menu system.
///
/// Import this file to use popup menus, sidebar menus, menu items,
/// configuration objects, controllers and shared menu widgets.
///
/// Example:
///
/// ```dart
/// import 'package:universal_glass/components/menus/menu.dart';
/// ```
///
/// For application code, prefer the package public entry point:
///
/// ```dart
/// import 'package:universal_glass/glass.dart';
/// ```
library;

// ============================================================================
// CORE
// ============================================================================

export 'core/glass_menu_config.dart';
export 'core/glass_menu_controller.dart';
export 'core/glass_menu_item.dart';
export 'core/glass_menu_resolver.dart';
export 'core/glass_menu_types.dart';

export 'core/glass_menu_option.dart';

// ============================================================================
// POPUP MENUS
// ============================================================================

export 'popup/glass_popup_menu.dart';
export 'popup/glass_popup_menu_button.dart';
export 'popup/glass_popup_menu_panel.dart';
export 'popup/glass_menu.dart';
// ============================================================================
// SIDEBAR MENUS
// ============================================================================

export 'sidebar/glass_sidebar_menu.dart';
export 'sidebar/glass_sidebar_menu_controller.dart';
export 'sidebar/glass_sidebar_menu_panel.dart';

// ============================================================================
// SHARED WIDGETS
// ============================================================================

export 'widgets/glass_menu_item_widget.dart';
export 'widgets/glass_menu_section.dart';

