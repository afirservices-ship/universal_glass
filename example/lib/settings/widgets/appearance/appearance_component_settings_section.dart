
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';
import 'package:universal_glass_example/previews/form/afir_slider.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_profiles_notifier.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_settings.dart';

part 'panels/form_panel.dart';
part 'panels/input_panel.dart';
part 'panels/button_panel.dart';
part 'panels/modal_dialog_panel.dart';
part 'panels/toast_panel.dart';
part 'panels/tooltip_panel.dart';

part 'appearance_component_settings_widgets.dart';

class AppearanceComponentSettingsSection extends ConsumerStatefulWidget {
  const AppearanceComponentSettingsSection({
    super.key,
    required this.mode,
  });

  final AppThemeMode mode;

  @override
  ConsumerState<AppearanceComponentSettingsSection> createState() =>
      _AppearanceComponentSettingsSectionState();
}

class _AppearanceComponentSettingsSectionState
    extends ConsumerState<AppearanceComponentSettingsSection>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  static const List<_ComponentTab> _tabs = <_ComponentTab>[
    _ComponentTab(
      type: ComponentType.form,
      label: 'Form',
      icon: Icons.article_outlined,
    ),
    _ComponentTab(
      type: ComponentType.input,
      label: 'Input',
      icon: Icons.text_fields_rounded,
    ),
    _ComponentTab(
      type: ComponentType.button,
      label: 'Button',
      icon: Icons.smart_button_outlined,
    ),
    _ComponentTab(
      type: ComponentType.modalDialog,
      label: 'Modal / Dialog',
      icon: Icons.open_in_new_rounded,
    ),
    _ComponentTab(
      type: ComponentType.toast,
      label: 'Toast',
      icon: Icons.notifications_none_rounded,
    ),
    _ComponentTab(
      type: ComponentType.tooltip,
      label: 'Tooltip',
      icon: Icons.info_outline_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: _tabs.length,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _resetCurrent() async {
    final ComponentType currentType = _tabs[_tabController.index].type;
    final String currentLabel = _tabs[_tabController.index].label;

    switch (currentType) {
      case ComponentType.form:
        await ref
            .read(appearanceProfilesProvider.notifier)
            .updateProfile(
              widget.mode,
              (v) => v.copyWith(
                form: const AppearanceFormSettings(),
              ),
            );
        break;

      case ComponentType.input:
        await ref
            .read(appearanceProfilesProvider.notifier)
            .updateProfile(
              widget.mode,
              (v) => v.copyWith(
                input: const AppearanceInputSettings(),
              ),
            );
        break;

      case ComponentType.button:
        await ref
            .read(appearanceProfilesProvider.notifier)
            .updateProfile(
              widget.mode,
              (v) => v.copyWith(
                button: const AppearanceButtonSettings(),
              ),
            );
        break;

      case ComponentType.modalDialog:
        await ref
            .read(appearanceProfilesProvider.notifier)
            .updateProfile(
              widget.mode,
              (v) => v.copyWith(
                component: const AppearanceComponentSettings(),
              ),
            );
        break;

      case ComponentType.toast:
        await ref
            .read(appearanceProfilesProvider.notifier)
            .updateProfile(
              widget.mode,
              (v) => v.copyWith(
                toast: const AppearanceToastSettings(),
              ),
            );
        break;

      case ComponentType.tooltip:
        await ref
            .read(appearanceProfilesProvider.notifier)
            .updateProfile(
              widget.mode,
              (v) => v.copyWith(
                tooltip: const AppearanceTooltipSettings(),
              ),
            );
        break;
    }

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$currentLabel réinitialisé'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppThemeMode realMode = widget.mode == AppThemeMode.system
        ? AppThemeMode.dark
        : widget.mode;

    final AppearanceSettings settings = ref.watch(
      appearanceProfileProvider(realMode),
    );

    final GlassColorPalette palette = GlassColorPalette.fromMode(realMode);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          palette: palette,
          title: 'Component settings',
          subtitle: 'Paramétrage détaillé des composants Glass',
          trailing: ResetButton(
            onPressed: _resetCurrent,
            palette: palette,
            mode: realMode,
          ),
        ),
        const SizedBox(height: 16),
        ComponentTabBar(
          controller: _tabController,
          tabs: _tabs,
          palette: palette,
          mode: realMode,
        ),
        const SizedBox(height: 20),
        AnimatedBuilder(
          animation: _tabController,
          builder: (_, _) {
            switch (_tabs[_tabController.index].type) {
              case ComponentType.form:
                return _FormPanel(
                  mode: realMode,
                  settings: settings.form,
                  palette: palette,
                );

              case ComponentType.input:
                return _InputPanel(
                  mode: realMode,
                  settings: settings.input,
                  palette: palette,
                );

              case ComponentType.button:
                return _ButtonPanel(
                  mode: realMode,
                  settings: settings.button,
                  palette: palette,
                );

              case ComponentType.modalDialog:
                return _ModalDialogPanel(
                  mode: realMode,
                  settings: settings.component,
                  palette: palette,
                );

              case ComponentType.toast:
                return _ToastPanel(
                  mode: realMode,
                  settings: settings.toast,
                  palette: palette,
                );

              case ComponentType.tooltip:
                return _TooltipPanel(
                  mode: realMode,
                  settings: settings.tooltip,
                  palette: palette,
                );
            }
          },
        ),
      ],
    );
  }
}

class _ComponentTab {
  const _ComponentTab({
    required this.type,
    required this.label,
    required this.icon,
  });

  final ComponentType type;
  final String label;
  final IconData icon;
}

