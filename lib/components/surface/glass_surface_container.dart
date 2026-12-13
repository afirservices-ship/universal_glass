
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/components/surface/glass_surface_config.dart';
import 'package:universal_glass/components/surface/glass_surface_renderer.dart';
import 'package:universal_glass/constants/app_constants.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/provider/glass_theme_provider.dart';
import 'package:universal_glass/provider/glass_theme_state.dart';
import 'package:universal_glass/settings/widgets/glass_color_storage.dart';
import 'package:universal_glass/theme/glass_effects.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';
import 'package:universal_glass/utils/glass_input_decoration.dart';

/// Conteneur de surface Universal Glass.
///
/// Responsabilités :
/// - coordonner le thème et le style de la surface ;
/// - charger les dégradés personnalisés ;
/// - gérer les états de survol et d'appui ;
/// - transmettre la configuration au GlassSurfaceRenderer ;
/// - appliquer le relief au conteneur parent.
///
/// Le rendu principal de la surface reste délégué à GlassSurfaceRenderer.
class GlassSurfaceContainer extends ConsumerStatefulWidget {
  final Widget child;

  /// Transform de relief propre à cette surface.
  ///
  /// Si null, le transform défini par le thème est utilisé.
  final GlassControlTransform? transform;

  final GlassInputDecoration decoration;
  final GlassStyle? style;
  final GlassShapeType shape;
  final GlassEffects? effects;
  final GlassSurfaceRole role;

  final bool isFocused;
  final bool hasError;
  final String? errorText;
  final bool enabled;
  final VoidCallback? onTap;

  final double? width;
  final double? height;
  final BoxConstraints? constraints;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;

  final bool liftOnHover;
  final Clip clipBehavior;

  final List<Color>? customColorsAqua;
  final List<Color>? customColorsClassic;
  final List<Color>? customGradient;
  final String? customKey;

  final bool disableBackdropEffects;
  final bool disableShadow;

  final Color? backgroundColor;
  final double backgroundOpacity;

  const GlassSurfaceContainer({
    super.key,
    required this.child,
    this.transform,
    this.decoration = const GlassInputDecoration(),
    this.style,
    this.shape = GlassShapeType.squareRounded,
    this.effects,
    this.role = GlassSurfaceRole.card,
    this.isFocused = false,
    this.hasError = false,
    this.errorText,
    this.enabled = true,
    this.onTap,
    this.width,
    this.height,
    this.constraints,
    this.padding,
    this.borderRadius,
    this.liftOnHover = true,
    this.clipBehavior = Clip.antiAlias,
    this.customColorsAqua,
    this.customColorsClassic,
    this.customGradient,
    this.customKey,
    this.disableBackdropEffects = false,
    this.disableShadow = false,
    this.backgroundColor,
    this.backgroundOpacity = 1.0,
  });

  @override
  ConsumerState<GlassSurfaceContainer> createState() =>
      _GlassSurfaceContainerState();
}

class _GlassSurfaceContainerState
    extends ConsumerState<GlassSurfaceContainer> {
  bool _isHovered = false;
  bool _isPressed = false;

  List<Color>? _loadedGradient;
  bool _loading = false;

  bool _lastUseAqua = true;
  GlassStyle? _lastStyle;
  String? _lastCustomKey;
  List<Color>? _lastCustomGradient;

  /// Identifiant de la dernière requête de chargement.
  ///
  /// Une réponse asynchrone n'est appliquée que si elle correspond
  /// toujours à la requête la plus récente.
  int _gradientRequestId = 0;

  // ===========================================================================
  // INIT
  // ===========================================================================

  @override
  void initState() {
    super.initState();

    final GlassThemeState theme = ref.read(glassThemeProvider);

    _lastUseAqua = theme.useAquaStyle;
    _lastStyle = widget.style ?? theme.glassStyle;
    _lastCustomKey = widget.customKey;
    _lastCustomGradient = widget.customGradient;

    _loadIfNeeded();
  }

  // ===========================================================================
  // UPDATE
  // ===========================================================================

  @override
  void didUpdateWidget(covariant GlassSurfaceContainer oldWidget) {
    super.didUpdateWidget(oldWidget);

    final GlassThemeState theme = ref.read(glassThemeProvider);
    final GlassStyle currentStyle = widget.style ?? theme.glassStyle;

    final bool customGradientChanged = !_areColorsEqual(
      widget.customGradient,
      _lastCustomGradient,
    );

    final bool customKeyChanged = widget.customKey != _lastCustomKey;

    final bool aquaChanged = theme.useAquaStyle != _lastUseAqua;

    final bool styleChanged = currentStyle != _lastStyle;

    if (!customGradientChanged &&
        !customKeyChanged &&
        !aquaChanged &&
        !styleChanged) {
      return;
    }

    _lastUseAqua = theme.useAquaStyle;
    _lastStyle = currentStyle;
    _lastCustomKey = widget.customKey;
    _lastCustomGradient = widget.customGradient;

    _loadIfNeeded();
  }

  // ===========================================================================
  // GRADIENT
  // ===========================================================================

  bool _needsStoredGradient(GlassStyle style) {
    return widget.customKey != null || style == GlassStyle.customGradient;
  }

  Future<void> _loadIfNeeded() async {
    final int requestId = ++_gradientRequestId;

    final GlassThemeState theme = ref.read(glassThemeProvider);
    final GlassStyle effectiveStyle = widget.style ?? theme.glassStyle;

    final bool needsStoredGradient = _needsStoredGradient(effectiveStyle);

    // Aucun dégradé persistant n'est nécessaire.
    if (!needsStoredGradient) {
      if (!mounted || requestId != _gradientRequestId) {
        return;
      }

      setState(() {
        _loadedGradient = widget.customGradient;
        _loading = false;
      });

      return;
    }

    // Un dégradé explicitement fourni est prioritaire.
    if (widget.customGradient != null) {
      if (!mounted || requestId != _gradientRequestId) {
        return;
      }

      setState(() {
        _loadedGradient = widget.customGradient;
        _loading = false;
      });

      return;
    }

    if (mounted) {
      setState(() {
        _loading = true;
      });
    }

    await _loadCustomGradient(
      effectiveStyle: effectiveStyle,
      useAqua: theme.useAquaStyle,
      customKey: widget.customKey,
      requestId: requestId,
    );
  }

  Future<void> _loadCustomGradient({
    required GlassStyle effectiveStyle,
    required bool useAqua,
    required String? customKey,
    required int requestId,
  }) async {
    List<Color>? loaded;

    try {
      if (customKey != null) {
        loaded = await GlassColorStorage.loadUserGradient(
          customKey,
          useAqua: useAqua,
        );
      }

      if (loaded == null &&
          effectiveStyle == GlassStyle.customGradient) {
        loaded = await GlassColorStorage.loadPresetGradient(
          effectiveStyle,
          useAqua: useAqua,
        );
      }
    } catch (error, stackTrace) {
      // Une erreur de stockage ne doit pas empêcher la surface
      // de retrouver son état normal.
      debugPrint(
        'GlassSurfaceContainer: impossible de charger le dégradé. '
        '$error\n$stackTrace',
      );
    }

    if (!mounted || requestId != _gradientRequestId) {
      return;
    }

    setState(() {
      _loadedGradient = loaded;
      _loading = false;
    });
  }

  // ===========================================================================
  // COLOR COMPARISON
  // ===========================================================================

  bool _areColorsEqual(
    List<Color>? first,
    List<Color>? second,
  ) {
    if (identical(first, second)) {
      return true;
    }

    if (first == null || second == null) {
      return false;
    }

    if (first.length != second.length) {
      return false;
    }

    for (int i = 0; i < first.length; i++) {
      if (first[i] != second[i]) {
        return false;
      }
    }

    return true;
  }

  // ===========================================================================
  // PRESSED
  // ===========================================================================

  void _handlePointerDown(PointerDownEvent event) {
    if (!mounted || !widget.enabled) {
      return;
    }

    // Ne déclencher l'état pressé qu'avec le bouton principal.
    if (event.buttons != kPrimaryButton) {
      return;
    }

    if (_isPressed) {
      return;
    }

    setState(() {
      _isPressed = true;
    });
  }

  void _handlePointerUp(PointerUpEvent event) {
    _resetPressed();
  }

  void _handlePointerCancel(PointerCancelEvent event) {
    _resetPressed();
  }

  void _resetPressed() {
    if (!mounted || !_isPressed) {
      return;
    }

    setState(() {
      _isPressed = false;
    });
  }

  // ===========================================================================
  // HOVER
  // ===========================================================================

  void _handleHoverChanged(bool value) {
    if (!mounted || _isHovered == value) {
      return;
    }

    setState(() {
      _isHovered = value;
    });
  }

  // ===========================================================================
  // TRANSFORM
  // ===========================================================================

  GlassControlTransform _resolveActiveTransform(
    GlassThemeState theme,
  ) {
    final GlassControlTransform effectiveTransform =
        widget.transform ?? theme.defaultTransform;

    // Le paramètre isPressed d'un transform explicitement fourni
    // doit être conservé lorsqu'il représente un état permanent.
    //
    // Pour le transform du thème, l'état pressé est piloté par
    // les interactions du conteneur.
    if (widget.transform != null) {
      return effectiveTransform;
    }

    return effectiveTransform.copyWith(
      isPressed: widget.enabled && _isPressed,
    );
  }

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    final GlassThemeState theme = ref.watch(glassThemeProvider);

    final GlassStyle effectiveStyle = widget.style ?? theme.glassStyle;

    final bool needsStoredGradient = _needsStoredGradient(effectiveStyle);

    if (_loading && needsStoredGradient) {
      return const SizedBox.shrink();
    }

    final GlassEffects baseEffects =
        widget.effects ?? GlassEffects.defaults();

    final double effectiveBlur = widget.disableBackdropEffects
        ? 0.0
        : theme.effectiveBlur;

    final double effectiveNoise = widget.disableBackdropEffects
        ? 0.0
        : theme.effectiveNoise;

    const double appBarOpacity = 0.94;

    final double requestedSurfaceOpacity =
        (widget.backgroundOpacity.isNaN
                ? 1.0
                : widget.backgroundOpacity)
            .clamp(0.0, 1.0)
            .toDouble();

    final double effectiveSurfaceOpacity =
        widget.role == GlassSurfaceRole.appBar
            ? requestedSurfaceOpacity
                .clamp(appBarOpacity, 1.0)
                .toDouble()
            : requestedSurfaceOpacity;

    final GlassEffects effectiveEffects = baseEffects.copyWith(
      bgBlur: effectiveBlur,
      bgNoise: effectiveNoise,
      blur: effectiveBlur,
      noise: effectiveNoise,
      surfaceOpacity: effectiveSurfaceOpacity,
      enableBorder: theme.enableBorder,
      borderRadius: theme.borderRadius,
      borderOpacity: theme.borderOpacity,
      borderWidth: theme.borderWidth,
      enableGlow: theme.enableGlow,
      glowOpacity: theme.glowOpacity,
      glowBlur: theme.glowBlur,
      enableShadow: widget.disableShadow ? false : theme.enableShadow,
      shadowOpacity: theme.shadowOpacity,
      shadowBlur: theme.shadowBlur,
      shadowOffsetY: theme.shadowOffsetY,
    );

    final bool effectiveLiftOnHover =
        widget.liftOnHover && theme.enableHover;

    final GlassControlTransform activeTransform =
        _resolveActiveTransform(theme);

    final BorderRadius effectiveRadius = widget.borderRadius ??
        BorderRadius.circular(
          theme.borderRadius
              .clamp(
                AppConstants.minBorderRadius,
                AppConstants.maxBorderRadius,
              )
              .toDouble(),
        );

    final GlassSurfaceConfig config = GlassSurfaceConfig(
      style: effectiveStyle,
      shape: widget.shape,
      effects: effectiveEffects,
      theme: theme,
      role: widget.role,
      isFocused: widget.isFocused,
      hasError: widget.hasError,
      enabled: widget.enabled,
      isHovered: _isHovered,
      liftOnHover: effectiveLiftOnHover,
      borderColor: widget.decoration.borderColor,
      focusBorderColor: widget.decoration.focusBorderColor,
      borderWidth: widget.decoration.borderWidth,
      focusBorderWidth: widget.decoration.focusBorderWidth,
      errorBorderWidth: widget.decoration.errorBorderWidth,
      customColorsAqua: widget.customColorsAqua,
      customColorsClassic: widget.customColorsClassic,
      customGradient: widget.customGradient,
      loadedGradient: _loadedGradient,
      customKey: widget.customKey,
      backgroundColor: widget.backgroundColor,
      transform: activeTransform,
    );

    final Color activeColor =
        widget.decoration.focusBorderColor ??
            (theme.useAquaStyle ? Colors.cyanAccent : Colors.white);

    // Le relief est appliqué au conteneur parent.
    // Le renderer conserve la responsabilité du rendu de la surface.
    final Color? effectiveBackgroundColor =
        widget.backgroundColor?.withValues(
      alpha: effectiveSurfaceOpacity,
    );

    final BoxDecoration baseDecoration = BoxDecoration(
      borderRadius: effectiveRadius,
      color: effectiveBackgroundColor,
    );

    final BoxDecoration transformDecoration = activeTransform.decorate(
      baseDecoration,
      activeColor,
      widget.backgroundColor ?? Colors.transparent,
    );

    return Listener(
      onPointerDown: _handlePointerDown,
      onPointerUp: _handlePointerUp,
      onPointerCancel: _handlePointerCancel,
      child: Container(
        width: widget.width,
        height: widget.height,
        constraints: widget.constraints,
        decoration: transformDecoration.copyWith(
          borderRadius: effectiveRadius,
        ),
        child: GlassSurfaceRenderer(
          padding: widget.padding,
          borderRadius: effectiveRadius,
          clipBehavior: widget.clipBehavior,
          errorText: widget.errorText,
          onTap: widget.enabled ? widget.onTap : null,
          decoration: widget.decoration,
          config: config,
          onHoverChanged: _handleHoverChanged,
          child: widget.child,
        ),
      ),
    );
  }
}

