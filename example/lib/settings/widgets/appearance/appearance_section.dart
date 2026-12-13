import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/glass.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_operation_result.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_profiles.dart';
import 'package:universal_glass_example/settings/widgets/appearance/appearance_profiles_notifier.dart';
import 'package:universal_glass_example/settings/widgets/appearance/widgets/appearance_color_picker.dart';

import 'appearance_controller.dart';
import 'appearance_profiles_codec.dart';
import 'appearance_section_builders.dart';
import 'appearance_settings.dart';

class AppearanceSection extends ConsumerStatefulWidget {
  final VoidCallback? onThemeChanged;

  const AppearanceSection({
    super.key,
    this.onThemeChanged,
  });

  @override
  ConsumerState<AppearanceSection> createState() => _AppearanceSectionState();
}

class _AppearanceSectionState extends ConsumerState<AppearanceSection> {
  late final AppearanceController _controller;

  AppThemeMode _activeMode = AppThemeMode.system;
  AppThemeMode _selectedAppearance = AppThemeMode.system;
  GlassVisualStyle _selectedVisual = GlassVisualStyle.aqua;

  bool _loading = true;
  bool _saving = false;
  String? _error;
  bool _loadFailed = false;

  BuildContext? _glassContext;

  Future<void> _saveQueue = Future<void>.value();
  int _pendingUpdates = 0;

  AppThemeMode get _safeActiveMode =>
      _activeMode == AppThemeMode.system ? AppThemeMode.dark : _activeMode;

  AppThemeMode get _effectiveSelectedMode {
    final AppThemeMode mode = _selectedAppearance == AppThemeMode.system
        ? _safeActiveMode
        : _selectedAppearance;

    return mode == AppThemeMode.system ? AppThemeMode.dark : mode;
  }

  @override
  void initState() {
    super.initState();

    _controller = ref.read(appearanceControllerProvider);

    _load();
  }

  Future<void> _load() async {
    try {
      final AppThemeMode activeMode = _controller.activeMode;
      final GlassVisualStyle visual = _controller.activeVisual;

      if (!mounted) {
        return;
      }

      setState(() {
        _activeMode = activeMode;
        _selectedVisual = visual;
        _selectedAppearance = activeMode;
        _loading = false;
        _loadFailed = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _loading = false;
        _loadFailed = true;
        _error = error.toString();
      });
    }
  }

  Future<void> _update(
    AppearanceSettings Function(AppearanceSettings) change,
  ) async {
    if (!mounted) {
      return;
    }

    _pendingUpdates++;

    if (!_saving) {
      setState(() {
        _saving = true;
        _error = null;
      });
    }

    final AppThemeMode profileMode = _effectiveSelectedMode;
    final GlassVisualStyle visualMode = _selectedVisual;

    _saveQueue = _saveQueue.then((_) async {
      try {
        await ref
            .read(appearanceProfilesProvider.notifier)
            .updateProfileCombined(
              profileMode,
              visualMode,
              change,
            );

        final AppearanceSettings fresh = ref
            .read(appearanceProfilesProvider)
            .forCombined(
              profileMode,
              visualMode,
            );

        debugPrint(
          'SAVED relief=${fresh.transform.relief} '
          '-> pushing to glassTheme',
        );

        await ref
            .read(glassThemeProvider.notifier)
            .setDefaultTransform(fresh.transform);

        if (!mounted) {
          return;
        }

        widget.onThemeChanged?.call();
      } catch (error) {
        debugPrint('UPDATE ERROR $error');

        if (!mounted) {
          return;
        }

        setState(() {
          _error = error.toString();
        });
      } finally {
        _pendingUpdates--;

        if (_pendingUpdates <= 0 && mounted) {
          setState(() {
            _saving = false;
            _pendingUpdates = 0;
          });
        }
      }
    });

    await _saveQueue;
  }

  void _selectAppearance(AppThemeMode mode) {
    if (_saving) {
      return;
    }

    setState(() {
      _selectedAppearance = mode;
      _error = null;
    });
  }

  Future<void> _changeThemeMode(AppThemeMode mode) async {
    if (_saving) {
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await _controller.changeThemeMode(mode);

      if (!mounted) {
        return;
      }

      setState(() {
        _activeMode = mode;
        _selectedAppearance = mode;
        _saving = false;
      });

      widget.onThemeChanged?.call();
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _saving = false;
        _error = error.toString();
      });
    }
  }

  Future<void> _changeVisualStyle(GlassVisualStyle style) async {
    if (_saving) {
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await _controller.changeVisualStyle(style);

      if (!mounted) {
        return;
      }

      setState(() {
        _selectedVisual = style;
        _saving = false;
      });

      widget.onThemeChanged?.call();
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _saving = false;
        _error = error.toString();
      });
    }
  }

  Future<void> _applyPreset(GlassPreset preset) async {
    if (_saving) {
      return;
    }

    final AppThemeMode targetMode;
    final GlassVisualStyle targetVisual;

    switch (preset) {
      case GlassPreset.aquaFrost:
        targetMode = AppThemeMode.light;
        targetVisual = GlassVisualStyle.aqua;
        break;

      case GlassPreset.classicDark:
        targetMode = AppThemeMode.dark;
        targetVisual = GlassVisualStyle.classic;
        break;

      case GlassPreset.classicSb:
        targetMode = AppThemeMode.dark;
        targetVisual = GlassVisualStyle.classic;
        break;

      case GlassPreset.light:
        targetMode = AppThemeMode.light;
        targetVisual = GlassVisualStyle.aqua;
        break;

      case GlassPreset.dark:
        targetMode = AppThemeMode.dark;
        targetVisual = GlassVisualStyle.classic;
        break;
    }

    final AppearanceSettings targetSettings = ref
        .read(appearanceProfilesProvider)
        .forCombined(
          targetMode,
          targetVisual,
        );

    late final AppearanceSettings settings;

    switch (preset) {
      case GlassPreset.aquaFrost:
        settings = targetSettings.copyWith(
          themeMode: AppThemeMode.light.name,
          visualStyle: GlassVisualStyle.aqua.name,
          glassStyle: GlassStyle.transparentAqua.name,
          enableBlur: true,
          blur: 20,
          enableNoise: true,
          noise: .3,
          enableGlow: true,
          glowOpacity: .25,
          glowBlur: 30,
          surfaceOpacity: .85,
        );
        break;

      case GlassPreset.classicDark:
        settings = targetSettings.copyWith(
          themeMode: AppThemeMode.dark.name,
          visualStyle: GlassVisualStyle.classic.name,
          glassStyle: GlassStyle.opaqueMat.name,
          enableBlur: false,
          blur: 0,
          enableNoise: false,
          noise: 0,
          enableBorder: true,
          borderOpacity: .3,
          surfaceOpacity: .95,
        );
        break;

      case GlassPreset.classicSb:
        settings = targetSettings.copyWith(
          themeMode: AppThemeMode.dark.name,
          visualStyle: GlassVisualStyle.classic.name,
          glassStyle: GlassStyle.classicSb.name,
          enableBlur: false,
          blur: 0,
          enableNoise: false,
          noise: 0,
          enableGlow: false,
          glowOpacity: 0,
          glowBlur: 0,
          enableShadow: true,
          shadowBlur: 24,
          shadowOpacity: .25,
          shadowOffsetY: 12,
          surfaceOpacity: 1,
          borderRadius: 26,
          enableBorder: true,
          borderWidth: 1,
          borderOpacity: .3,
          gradientOpacity: 1,
        );
        break;

      case GlassPreset.light:
        settings = targetSettings.copyWith(
          themeMode: AppThemeMode.light.name,
          visualStyle: GlassVisualStyle.aqua.name,
          glassStyle: GlassStyle.solidClassic.name,
          surfaceOpacity: .9,
          enableShadow: true,
          shadowBlur: 12,
          shadowOpacity: .18,
          enableBlur: false,
          blur: 0,
        );
        break;

      case GlassPreset.dark:
        settings = targetSettings.copyWith(
          themeMode: AppThemeMode.dark.name,
          visualStyle: GlassVisualStyle.classic.name,
          glassStyle: GlassStyle.opaqueMat.name,
          surfaceOpacity: .95,
          enableShadow: true,
          enableBlur: true,
          blur: 10,
        );
        break;
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await ref
          .read(appearanceProfilesProvider.notifier)
          .updateProfileCombined(
            targetMode,
            targetVisual,
            (_) => settings,
          );

      if (!mounted) {
        return;
      }

      if (_safeActiveMode == targetMode &&
          _selectedVisual == targetVisual) {
        await _controller.changeThemeMode(targetMode);
        await _controller.changeVisualStyle(targetVisual);
      }

      setState(() {
        _saving = false;
      });

      widget.onThemeChanged?.call();
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _saving = false;
        _error = error.toString();
      });
    }
  }

  Future<void> _changeGlassStyle(GlassStyle style) async {
    await _update(
      (s) => s.copyWith(glassStyle: style.name),
    );
  }

  Future<void> _changeColor(
    int index,
    Color color,
    bool aqua,
  ) async {
    final AppearanceSettings settings = _settings;

    final List<int> colors = List<int>.from(
      aqua ? settings.aquaColors : settings.classicColors,
    );

    if (index < 0 || index >= colors.length) {
      return;
    }

    colors[index] = color.value;

    await _update(
      (c) => aqua
          ? c.copyWith(aquaColors: colors)
          : c.copyWith(classicColors: colors),
    );
  }

  Future<void> _pickColor(
    BuildContext context,
    int index,
    bool aqua,
  ) async {
    final AppearanceSettings settings = _settings;

    final List<Color> colors = aqua
        ? _toColors(settings.aquaColors)
        : _toColors(settings.classicColors);

    if (index < 0 || index >= colors.length) {
      return;
    }

    final Color? color = await AppearanceColorPicker.show(
      context,
      initialColor: colors[index],
    );

    if (color == null || !mounted) {
      return;
    }

    await _changeColor(index, color, aqua);
  }

  Future<void> _importAppearance() async {
    if (_saving) {
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final AppearanceOperationResult<AppearanceProfilesDocument> result =
          await ref
              .read(appearanceProfilesProvider.notifier)
              .importProfiles();

      if (!mounted) {
        return;
      }

      if (result.isCancelled) {
        setState(() {
          _saving = false;
        });
        return;
      }

      if (result.isError) {
        setState(() {
          _saving = false;
          _error = null;
        });

        _showToast(
          title: 'Importation',
          message: result.message ?? 'Importation impossible.',
          type: GlassToastType.error,
        );

        return;
      }

      final AppearanceProfilesDocument? imported = result.data;

      if (imported == null) {
        setState(() {
          _saving = false;
          _error = null;
        });

        _showToast(
          title: 'Importation',
          message: 'La configuration importée est introuvable.',
          type: GlassToastType.error,
        );

        return;
      }

      setState(() {
        _activeMode = imported.activeMode;
        _selectedVisual = imported.activeVisual;
        _selectedAppearance = imported.activeMode;
        _saving = false;
        _error = null;
      });

      widget.onThemeChanged?.call();

      _showToast(
        title: 'Importation réussie',
        message: result.message ?? 'Configuration importée avec succès.',
        type: GlassToastType.success,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _saving = false;
        _error = null;
      });

      _showToast(
        title: 'Erreur d’importation',
        message: error.toString(),
        type: GlassToastType.error,
      );
    }
  }

  Future<void> _exportAppearance() async {
    if (_saving) {
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final AppearanceOperationResult<String> result =
          await ref
              .read(appearanceProfilesProvider.notifier)
              .exportProfiles();

      if (!mounted) {
        return;
      }

      if (result.isCancelled) {
        setState(() {
          _saving = false;
        });
        return;
      }

      if (result.isError) {
        setState(() {
          _saving = false;
          _error = null;
        });

        _showToast(
          title: 'Exportation',
          message: result.message ?? 'Exportation impossible.',
          type: GlassToastType.error,
        );

        return;
      }

      setState(() {
        _saving = false;
        _error = null;
      });

      _showToast(
        title: 'Exportation réussie',
        message: result.message ?? 'Configuration exportée avec succès.',
        type: GlassToastType.success,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _saving = false;
        _error = null;
      });

      _showToast(
        title: 'Erreur d’exportation',
        message: error.toString(),
        type: GlassToastType.error,
      );
    }
  }

  void _showToast({
    required String title,
    required String message,
    required GlassToastType type,
  }) {
    final BuildContext? context = _glassContext;

    if (context == null || !context.mounted) {
      debugPrint(
        'AppearanceSection: impossible d’afficher le Toast, '
        'aucun contexte Glass disponible.',
      );
      return;
    }

    UniversalGlassToast.show(
      context,
      title: title,
      message: message,
      type: type,
      position: GlassToastPosition.topCenter,
      duration: const Duration(seconds: 3),
      backgroundOpacity: .92,
      showIcon: true,
    );
  }

  Future<void> _reset() async {
    if (_saving) {
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await ref
          .read(appearanceProfilesProvider.notifier)
          .resetProfiles();

      final AppThemeMode activeMode = _controller.activeMode;
      final GlassVisualStyle activeVisual = _controller.activeVisual;

      if (!mounted) {
        return;
      }

      setState(() {
        _activeMode = activeMode;
        _selectedVisual = activeVisual;
        _selectedAppearance = activeMode;
        _saving = false;
        _error = null;
      });

      widget.onThemeChanged?.call();
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _saving = false;
        _error = error.toString();
      });
    }
  }

  AppearanceSettings get _settings {
    final AppearanceProfiles profiles =
        ref.read(appearanceProfilesProvider);

    return profiles.forCombined(
      _effectiveSelectedMode,
      _selectedVisual,
    );
  }

  List<Color> _toColors(List<int> values) {
    return values.map(Color.new).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_loadFailed) {
      return AppearanceSectionBuilders.buildError(
        error: _error,
        onRetry: _load,
      );
    }

    final AppearanceSettings settings = ref.watch(
      appearanceProfileCombinedProvider((
        _effectiveSelectedMode,
        _selectedVisual,
      )),
    );

    final AppearanceSectionBuilders builders = AppearanceSectionBuilders(
      saving: _saving,
      error: _error,
      activeMode: _safeActiveMode,
      selectedAppearance: _effectiveSelectedMode,
      selectedVisual: _selectedVisual,
      onPreset: _applyPreset,
      onThemeMode: _changeThemeMode,
      onVisualStyle: _changeVisualStyle,
      onSelectAppearance: _selectAppearance,
      onPickColor: _pickColor,
      onUpdate: _update,
      onGlassStyle: _changeGlassStyle,
      onReset: _reset,
      onImport: _importAppearance,
      onExport: _exportAppearance,
    );

    return Builder(
      builder: (BuildContext glassContext) {
        _glassContext = glassContext;

        return builders.build(
          glassContext,
          settings,
        );
      },
    );
  }
}