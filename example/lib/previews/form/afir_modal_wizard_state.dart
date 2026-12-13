
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/glass.dart';

import 'afir_modal_wizard.dart';

/// ============================================================================
/// AFIR MODAL WIZARD STATE
/// ============================================================================
///
/// État du wrapper Afir autour de [GlassModalWizard].
///
/// Le rendu du wizard reste entièrement géré par Universal Glass.
/// Cette classe se charge uniquement de préserver le [GlassLayoutScope]
/// existant.
///
/// Si le wizard est déjà placé dans un contexte possédant un layout Glass,
/// celui-ci est réutilisé.
///
/// Sinon, un [GlassLayoutScope] local est créé.
class AfirModalWizardState extends ConsumerState<AfirModalWizard> {
  @override
  Widget build(BuildContext context) {
    final GlassLayoutContext? existingLayout =
        GlassLayoutScope.maybeOf(context);

    final Widget wizard = GlassModalWizard(
      steps: widget.steps,
      title: widget.title,
      leading: widget.leading,
      headerHeight: widget.headerHeight,
      footerHeight: widget.footerHeight,
      draggable: widget.draggable,
      transform: widget.transform,
    );

    // ------------------------------------------------------------------------
    // Le wizard possède déjà un GlassLayoutScope.
    // ------------------------------------------------------------------------

    if (existingLayout != null) {
      return wizard;
    }

    // ------------------------------------------------------------------------
    // Aucun layout disponible :
    // création d'un scope local pour que GlassModalWizard et ses composants
    // internes disposent toujours d'un contexte Glass.
    // ------------------------------------------------------------------------

    return GlassLayoutScope(
      child: wizard,
    );
  }
}

