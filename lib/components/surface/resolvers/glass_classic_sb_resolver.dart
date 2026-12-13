import 'package:flutter/material.dart';

import 'package:universal_glass/utils/glass_classic_sb_decoration.dart';
import '../glass_surface_config.dart';
import '../glass_surface_resolved_tokens.dart';

/// ===========================================================================
/// GLASS CLASSIC SB RESOLVER
/// ===========================================================================
///
/// Résout uniquement la décoration Classic SB.
///
/// Ce style reste volontairement dense et non translucide.
/// Il ne participe pas au vrai Glass (blur, noise faible).
/// ===========================================================================

class GlassClassicSbResolver {
  const GlassClassicSbResolver._();

  // =========================================================================
  // RESOLVE
  // =========================================================================

  static BoxDecoration resolve({
    required GlassSurfaceResolvedTokens tokens,
    required GlassSurfaceConfig config,
    required Border? border,
    required List<BoxShadow> shadows,
  }) {
    // =======================================================================
    // CLASSIC SB DECORATION
    // =======================================================================
    //
    // GlassClassicSbDecoration fournit le fond strié / dense.
    // On y injecte uniquement border et shadow résolus.
    // =======================================================================

    final BoxDecoration base = GlassClassicSbDecoration.resolve(
      useAquaStyle: config.useAquaStyle,
      borderRadius: tokens.radius.topLeft.x,
    );

    return base.copyWith(border: border, boxShadow: shadows);
  }
}
