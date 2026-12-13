import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/components/modalwizard/glass_wizard_step.dart';
import 'package:universal_glass/constants/app_constants.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/provider/glass_theme_provider.dart';
import 'package:universal_glass/provider/glass_theme_state.dart';
import 'package:universal_glass/theme/glass_color_palette.dart';
import 'package:universal_glass/theme/glass_effects.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';

class GlassWizardStepper extends ConsumerStatefulWidget {
  final List<GlassWizardStep> steps;
  final int currentIndex;
  final dynamic layout;
  final GlassControlTransform? transform;
  final GlassStyle style;
  final GlassEffects? effects;
  final Color? backgroundColor;
  final double backgroundOpacity;
  final BorderRadius? borderRadius;

  const GlassWizardStepper({
    super.key,
    required this.steps,
    required this.currentIndex,
    required this.layout,
    this.transform,
    this.style = GlassStyle.transparentAqua,
    this.effects,
    this.backgroundColor,
    this.backgroundOpacity = 1.0,
    this.borderRadius,
  });

  @override
  ConsumerState<GlassWizardStepper> createState() => _GlassWizardStepperState();
}

class _GlassWizardStepperState extends ConsumerState<GlassWizardStepper> {
  final ScrollController _scrollCtrl = ScrollController();
  static const Duration _scrollDuration = Duration(milliseconds: 320);
  static const Duration _animationDuration = Duration(milliseconds: 220);
  static const double _desktopStepWidth = 120.0;
  static const double _controlRadius = 20.0;
  bool _isExpanded = false;

  GlassStyle _resolveEffectiveStyle(GlassThemeState theme) {
    if (widget.style == GlassStyle.transparentAqua) return theme.glassStyle;
    return widget.style;
  }

  bool _isAquaStyle(GlassThemeState theme) => theme.useAquaStyle;

  _WizardColors _resolveColors({required GlassThemeState theme, required GlassStyle style}) {
    final GlassColorPalette palette = theme.palette;
    final bool useAquaStyle = _isAquaStyle(theme);
    final Color primary = useAquaStyle? AppConstants.aquaAccent : palette.primaryForMode(theme.themeMode);
    return _WizardColors(palette: palette, primary: primary, textPrimary: palette.textPrimary, textSecondary: palette.textSecondary);
  }

  void _toggleExpanded() => setState(() => _isExpanded =!_isExpanded);

  @override
  void didUpdateWidget(covariant GlassWizardStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex == widget.currentIndex) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||!_scrollCtrl.hasClients) return;
      final double targetOffset = widget.currentIndex * 96.0 - 48.0;
      final double maxScroll = _scrollCtrl.position.maxScrollExtent;
      final double offset = targetOffset.clamp(0.0, maxScroll).toDouble();
      _scrollCtrl.animateTo(offset, duration: _scrollDuration, curve: Curves.easeOutCubic);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.steps.isEmpty) return const SizedBox.shrink();

    final GlassThemeState theme = ref.watch(glassThemeProvider);
    final GlassLayoutContext glass = GlassLayoutScope.of(context);
    final GlassStyle effectiveStyle = _resolveEffectiveStyle(theme);
    final _WizardColors colors = _resolveColors(theme: theme, style: effectiveStyle);
    final GlassColorPalette palette = colors.palette;
    final GlassControlTransform effectiveTransform = (widget.transform?? theme.defaultTransform).copyWithPressed(false);
    final bool isMobile = glass.isMobile || MediaQuery.sizeOf(context).width < 600;
    final bool isAquaStyle = _isAquaStyle(theme);

    final Color activeColor = colors.primary;
    final Color completedColor = colors.primary;
    final Color primaryContentColor = colors.textPrimary;
    final Color secondaryContentColor = colors.textSecondary;
    final Color idleIconColor = colors.textSecondary;
    final Color idleColor = colors.textSecondary.withValues(alpha: isAquaStyle? 0.30 : 0.45);

    final Color? bg = widget.backgroundColor?.withValues(alpha: widget.backgroundOpacity.clamp(0.0, 1.0).toDouble());
    final double stepSize = isMobile? 36.0 : 44.0;

    Widget buildStep(int index) {
      final bool isActive = index == widget.currentIndex;
      final bool isDone = index < widget.currentIndex;
      final GlassWizardStep step = widget.steps[index];

      late final Color circleBg;
      late final Color borderColor;

      if (isDone) {
        circleBg = completedColor;
        borderColor = completedColor.withValues(alpha: 0.75);
      } else if (isActive) {
        circleBg = activeColor;
        borderColor = activeColor.withValues(alpha: 0.85);
      } else {
        circleBg = palette.surface.withValues(alpha: isAquaStyle? 0.35 : 0.65);
        borderColor = palette.border.withValues(alpha: isAquaStyle? 0.45 : 0.65);
      }

      // FIX: icône contrastée, pas primary sur primary
      final Color iconColor = (isActive || isDone)? Colors.white : idleIconColor;

      final BoxDecoration baseDecoration = BoxDecoration(
        color: circleBg,
        borderRadius: BorderRadius.circular(stepSize / 2),
        border: Border.all(color: borderColor, width: isActive? 1.25 : 1.0),
      );

      final BoxDecoration decorated = effectiveTransform.decorate(baseDecoration, circleBg, circleBg).copyWith(
            borderRadius: BorderRadius.circular(stepSize / 2),
          );

      // FIX ELEVATION : on garde couleur unie + bordure fine, seulement shadow du transform
      // Sinon à depth 60 / bevel 40, border = 14px et bouffe l'icône
      final BoxDecoration finalCircleDeco = BoxDecoration(
        color: circleBg,
        borderRadius: BorderRadius.circular(stepSize / 2),
        border: baseDecoration.border,
        boxShadow: decorated.boxShadow,
      );

      return SizedBox(
        width: isMobile? 88.0 : _desktopStepWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: _animationDuration,
              curve: Curves.easeOut,
              width: stepSize,
              height: stepSize,
              alignment: Alignment.center,
              decoration: finalCircleDeco,
              child: Icon(step.icon, color: iconColor, size: isMobile? 18.0 : 22.0),
            ),
            if (_isExpanded)...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isDone)
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Icon(Icons.check_circle, size: isMobile? 11 : 13, color: completedColor),
                    ),
                  Flexible(
                    child: Text(
                      step.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: isMobile? 10.0 : 12.5,
                        fontWeight: FontWeight.w600,
                        color: isActive? activeColor : isDone? primaryContentColor : secondaryContentColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                step.subtitle,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: isMobile? 9.0 : 10.0, height: 1.2, color: secondaryContentColor.withValues(alpha: 0.80)),
              ),
            ],
          ],
        ),
      );
    }

    Widget buildLine(int leftIndex) {
      final bool isDoneLine = leftIndex < widget.currentIndex - 1;
      final bool isActiveLine = leftIndex == widget.currentIndex - 1;
      final Color lineColor = isDoneLine? completedColor : isActiveLine? activeColor : idleColor;
      return SizedBox(
        height: stepSize,
        child: Center(
          child: Container(
            height: isMobile? 3.0 : 4.0,
            margin: EdgeInsets.symmetric(horizontal: isMobile? 4.0 : 8.0),
            decoration: BoxDecoration(color: lineColor, borderRadius: BorderRadius.circular(isMobile? 10.0 : 4.0)),
          ),
        ),
      );
    }

    Widget buildExpandButton() {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _toggleExpanded,
          borderRadius: BorderRadius.circular(_controlRadius),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedRotation(turns: _isExpanded? 0.5 : 0.0, duration: _animationDuration, curve: Curves.easeOutCubic, child: Icon(Icons.expand_more, size: 18.0, color: activeColor)),
                const SizedBox(width: 4),
                AnimatedSwitcher(
                  duration: _animationDuration,
                  child: Text(_isExpanded? 'Réduire' : 'Détails', key: ValueKey<bool>(_isExpanded), style: TextStyle(fontSize: 11.0, fontWeight: FontWeight.w600, color: activeColor)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final BorderRadius effectiveRadius = widget.borderRadius?? BorderRadius.zero;
    final BoxDecoration baseContainerDecoration = BoxDecoration(
      color: bg,
      borderRadius: effectiveRadius,
      border: widget.backgroundColor == null? null : Border.all(color: palette.border.withValues(alpha: isAquaStyle? 0.28 : 0.55)),
    );
    final BoxDecoration finalDecoration = bg == null? baseContainerDecoration : effectiveTransform.decorate(baseContainerDecoration, bg, bg).copyWith(borderRadius: effectiveRadius);

    Widget buildStepperContent({required bool mobile}) {
      final Widget stepsRow = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(widget.steps.length * 2 - 1, (index) {
          if (index.isOdd) {
            final Widget line = buildLine(index ~/ 2);
            if (mobile) return line;
            return Expanded(child: line);
          }
          return buildStep(index ~/ 2);
        }),
      );
      if (mobile) {
        return SingleChildScrollView(controller: _scrollCtrl, scrollDirection: Axis.horizontal, physics: const BouncingScrollPhysics(), child: stepsRow);
      }
      return stepsRow;
    }

    if (isMobile) {
      return Container(
        width: double.infinity,
        decoration: finalDecoration,
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
        child: AnimatedSize(
          duration: _animationDuration,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: Column(mainAxisSize: MainAxisSize.min, children: [buildStepperContent(mobile: true), const SizedBox(height: 2), buildExpandButton()]),
        ),
      );
    }

    return Container(
      width: double.infinity,
      decoration: finalDecoration,
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
      child: AnimatedSize(
        duration: _animationDuration,
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: Column(mainAxisSize: MainAxisSize.min, children: [buildStepperContent(mobile: false), const SizedBox(height: 2), buildExpandButton()]),
      ),
    );
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }
}

class _WizardColors {
  final GlassColorPalette palette;
  final Color primary;
  final Color textPrimary;
  final Color textSecondary;
  const _WizardColors({required this.palette, required this.primary, required this.textPrimary, required this.textSecondary});
}