import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/components/actions/glass_action.dart';
import 'package:universal_glass/components/actions/glass_action_color_resolver.dart';
import 'package:universal_glass/components/modalwizard/glass_modal_wizard.dart';
import 'package:universal_glass/components/modalwizard/glass_wizard_controller.dart';
import 'package:universal_glass/components/modalwizard/glass_wizard_footer.dart';
import 'package:universal_glass/components/modalwizard/glass_wizard_step.dart';
import 'package:universal_glass/components/modalwizard/glass_wizard_stepper.dart';
import 'package:universal_glass/components/modalwizard/internals/glass_wizard_header.dart';
import 'package:universal_glass/components/surface/glass_surface_container.dart';
import 'package:universal_glass/core/layout/glass_boundary_scope.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/provider/glass_theme_provider.dart';
import 'package:universal_glass/provider/glass_theme_state.dart';
import 'package:universal_glass/theme/glass_effects.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';
import 'package:universal_glass/utils/glass_footer_colors.dart';
import 'package:universal_glass/utils/glass_luminous_separator.dart';

/// ============================================================================
/// GLASS MODAL WIZARD STATE
/// ============================================================================
///
/// État interne du [GlassModalWizard].
///
/// Cette séparation suit la même architecture que [GlassModal] :
///
/// ```text
/// GlassModalWizard
///       │
///       ▼
/// GlassModalWizardState
/// ```
///
/// Le widget public contient uniquement son API.
/// Toute la logique d'affichage et d'interaction se trouve ici.
class GlassModalWizardState extends ConsumerState<GlassModalWizard> {
  static const double _borderRadius = 24.0;
  static const double _maxWidth = 760.0;

  late final GlassWizardController _controller;

  late final ValueNotifier<String> _subtitleNotifier;

  Offset _dragOffset = Offset.zero;

  @override
  void initState() {
    super.initState();

    _controller = GlassWizardController(
      total: widget.steps.length,
    );

    _subtitleNotifier = ValueNotifier<String>(
      _buildSubtitle(),
    );

    _controller.addListener(_handleControllerChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_handleControllerChanged);
    _controller.dispose();
    _subtitleNotifier.dispose();

    super.dispose();
  }

  // ==========================================================================
  // CONTROLLER
  // ==========================================================================

  void _handleControllerChanged() {
    _subtitleNotifier.value = _buildSubtitle();
  }

  String _buildSubtitle() {
    return 'Form Wizard • Step ${_controller.index} - ${widget.steps.length}';
  }

  // ==========================================================================
  // CLOSE
  // ==========================================================================

  void _close() {
    if (!mounted) {
      return;
    }

    if (widget.onCancel != null) {
      widget.onCancel!();
      return;
    }

    Navigator.of(context).pop();
  }

  // ==========================================================================
  // NEXT
  // ==========================================================================

  Future<void> _handleNext() async {
    if (!mounted) {
      return;
    }

    final GlassWizardStep step = widget.steps[_controller.index];

    final bool stepCanNext = step.canNext?.call() ?? true;

    if (!stepCanNext) {
      return;
    }

    if (widget.onNext != null) {
      final bool allowed = await widget.onNext!(_controller);

      if (!mounted || !allowed) {
        return;
      }
    }

    if (!mounted) {
      return;
    }

    _controller.next();
  }

  // ==========================================================================
  // PREVIOUS
  // ==========================================================================

  Future<void> _handlePrevious() async {
    if (!mounted || _controller.isFirst) {
      return;
    }

    if (widget.onPrevious != null) {
      final bool allowed = await widget.onPrevious!(_controller);

      if (!mounted || !allowed) {
        return;
      }
    }

    if (!mounted) {
      return;
    }

    _controller.previous();
  }

  // ==========================================================================
  // CONFIRM
  // ==========================================================================

  Future<void> _handleConfirm() async {
    if (!mounted) {
      return;
    }

    if (widget.onConfirm != null) {
      await widget.onConfirm!(_controller);
      return;
    }

    Navigator.of(context).pop(true);
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    if (widget.steps.isEmpty) {
      return const SizedBox.shrink();
    }

    final GlassLayoutContext glass = GlassLayoutScope.of(context);

    final GlassThemeState theme = ref.watch(glassThemeProvider);

    final GlassStyle effectiveStyle = glass.effectiveGlassStyle;

    final GlassEffects effects = glass.effects.copyWith(
      blur: 18.0,
      surfaceOpacity: 0.96,
      borderRadius: _borderRadius,
    );

    final GlassControlTransform effectiveTransform =
        widget.transform ?? theme.defaultTransform;

    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        child: Center(
          child: _buildDraggable(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: _maxWidth,
                maxHeight: MediaQuery.sizeOf(context).height * 0.88,
              ),
             
             child: Builder(
  builder: (BuildContext wizardBoundaryContext) {
    return GlassBoundaryScope(
      boundaryContext: wizardBoundaryContext,
      child: GlassSurfaceContainer(
        role: GlassSurfaceRole.modal,
        style: effectiveStyle,
        effects: effects,
        backgroundOpacity: 1.0,
        padding: EdgeInsets.zero,
        borderRadius: BorderRadius.circular(_borderRadius),
        clipBehavior: Clip.none,
        child: _buildLayout(
          glass: glass,
          style: effectiveStyle,
          transform: effectiveTransform,
        ),
      ),
    );
  },
),
             
             
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // DRAG
  // ==========================================================================

  Widget _buildDraggable({required Widget child}) {
    if (!widget.draggable) {
      return child;
    }

    return Transform.translate(
      offset: _dragOffset,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _dragOffset += details.delta;
          });
        },
        onDoubleTap: () {
          setState(() {
            _dragOffset = Offset.zero;
          });
        },
        child: child,
      ),
    );
  }

  // ==========================================================================
  // LAYOUT
  // ==========================================================================

  Widget _buildLayout({
    required GlassLayoutContext glass,
    required GlassStyle style,
    required GlassControlTransform transform,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ValueListenableBuilder<String>(
          valueListenable: _subtitleNotifier,
          builder: (
            BuildContext context,
            String subtitle,
            Widget? child,
          ) {
            return GlassWizardHeader(
              height: glass.isMobile ? null : widget.headerHeight,
              title: widget.title,
              subtitle: subtitle,
              leading: widget.leading,
              showCloseButton: true,
              onClose: _close,
              glass: glass,
              isDraggable: widget.draggable,
              onDragUpdate: widget.draggable
                  ? (delta) {
                      setState(() {
                        _dragOffset += delta;
                      });
                    }
                  : null,
            );
          },
        ),
        const GlassLuminousSeparator(
          height: 1.0,
          opacity: 0.22,
          glowOpacity: 0.15,
          glowBlur: 6,
          horizontalPadding: 0,
        ),
        _buildStepper(
          glass: glass,
          style: style,
          transform: transform,
        ),
        const GlassLuminousSeparator(
          height: 1.0,
          opacity: 0.22,
          glowOpacity: 0.15,
          glowBlur: 6,
          horizontalPadding: 0,
        ),
        Flexible(
          child: _buildBody(),
        ),
        const GlassLuminousSeparator(
          height: 1.0,
          opacity: 0.22,
          glowOpacity: 0.15,
          glowBlur: 6,
          horizontalPadding: 0,
        ),
        _buildFooter(),
      ],
    );
  }

  // ==========================================================================
  // STEPPER
  // ==========================================================================

  Widget _buildStepper({
    required GlassLayoutContext glass,
    required GlassStyle style,
    required GlassControlTransform transform,
  }) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (
        BuildContext context,
        Widget? child,
      ) {
        return GlassWizardStepper(
          steps: widget.steps,
          currentIndex: _controller.index,
          layout: glass,
          style: style,
          effects: glass.effects,
          transform: transform,
          backgroundColor: null,
          backgroundOpacity: 1.0,
          borderRadius: null,
        );
      },
    );
  }

  // ==========================================================================
  // BODY
  // ==========================================================================

  Widget _buildBody() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (
        BuildContext context,
        Widget? child,
      ) {
        final GlassWizardStep step = widget.steps[_controller.index];

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: step.builder(
            context,
            _controller,
          ),
        );
      },
    );
  }

  // ==========================================================================
  // FOOTER
  // ==========================================================================

  Widget _buildFooter() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (
        BuildContext context,
        Widget? child,
      ) {
        final GlassWizardStep step = widget.steps[_controller.index];

        final bool canNext = step.canNext?.call() ?? true;

        final List<GlassAction> defaultActions = [
          if (!_controller.isFirst)
            GlassAction.modal(
              label: 'Previous',
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: _handlePrevious,
            )
          else
            GlassAction.modal(
              label: 'Cancel',
              colorRole: GlassActionColor.danger,
              icon: const Icon(Icons.close_rounded),
              onPressed: _close,
            ),
          if (!_controller.isLast)
            GlassAction.modal(
              label: 'Next',
              icon: const Icon(Icons.arrow_forward_rounded),
              isPrimary: true,
              enabled: canNext,
              onPressed: _handleNext,
            )
          else
            GlassAction.modal(
              label: 'Confirm',
              colorRole: GlassActionColor.success,
              icon: const Icon(Icons.check_rounded),
              isPrimary: true,
              onPressed: _handleConfirm,
            ),
        ];

        final Widget footer = widget.customFooter ??
            GlassWizardFooter(
              actions: widget.footerActions ?? defaultActions,
              color: GlassWizardFooterColor.values[2],
              backgroundOpacity: widget.footerOpacity,
              padding: widget.footerPadding,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(_borderRadius),
                bottomRight: Radius.circular(_borderRadius),
              ),
              alignment: widget.footerAlignment,
              backgroundColor: widget.footerBackgroundColor,
              gradient: widget.footerGradient,
            );

        return SizedBox(
          height: widget.footerHeight,
          child: footer,
        );
      },
    );
  }
}