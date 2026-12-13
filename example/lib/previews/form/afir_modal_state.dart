
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/glass.dart';

import 'afir_modal.dart';

/// ============================================================================
/// AFIR MODAL STATE
/// ============================================================================
///
/// État du wrapper Afir autour de [GlassModal].
///
/// Le rendu du modal reste entièrement géré par Universal Glass.
/// Cette classe se charge de préserver le [GlassLayoutScope] existant.
///
/// Si le modal est déjà placé dans un contexte possédant un layout Glass,
/// celui-ci est réutilisé.
/// Sinon, un [GlassLayoutScope] local est créé.
///
class AfirModalState extends ConsumerState<AfirModal> {
  @override
  Widget build(BuildContext context) {
    final GlassLayoutContext? existingLayout =
        GlassLayoutScope.maybeOf(context);

    final Widget modal = GlassModal(
      title: widget.title,
      subtitle: widget.subtitle,
      leading: widget.leading,
      trailingActions: widget.trailingActions,
      actions: widget.actions,
      pinnedTop: widget.pinnedTop,
      style: widget.style,
      effects: widget.effects,
      backgroundColor: widget.backgroundColor,
      backgroundOpacity: widget.backgroundOpacity,
      width: widget.width,
      maxWidth: widget.maxWidth,
      height: widget.height,
      maxHeight: widget.maxHeight,
      padding: widget.padding,
      barrierDismissible: widget.barrierDismissible,
      showCloseButton: widget.showCloseButton,
      barrierColor: widget.barrierColor,
      borderRadius: widget.borderRadius,
      onClose: widget.onClose,
      layout: widget.layout ?? existingLayout,
      draggable: widget.draggable,
      headerOpacity: widget.headerOpacity,
      bodyOpacity: widget.bodyOpacity,
      footerOpacity: widget.footerOpacity,
      headerBackgroundColor: widget.headerBackgroundColor,
      footerBackgroundColor: widget.footerBackgroundColor,
      headerGradientColors: widget.headerGradientColors,
      footerGradientColors: widget.footerGradientColors,
      headerGradient: widget.headerGradient,
      footerGradient: widget.footerGradient,
      headerHeight: widget.headerHeight,
      footerHeight: widget.footerHeight,
      child: widget.child,
    );

    // ------------------------------------------------------------------------
    // Le modal possède déjà un GlassLayoutScope.
    // ------------------------------------------------------------------------

    if (existingLayout != null) {
      return modal;
    }

    // ------------------------------------------------------------------------
    // Aucun layout disponible :
    // création d'un scope local pour que GlassModal et ses composants
    // internes disposent toujours d'un contexte Glass.
    // ------------------------------------------------------------------------

    return GlassLayoutScope(
      child: modal,
    );
  }
}

