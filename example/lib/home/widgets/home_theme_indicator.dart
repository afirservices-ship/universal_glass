import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

// ============================================================================
// HOME THEME INDICATOR
// ============================================================================
//
// Petit indicateur affiché dans les actions de la barre d'application.
//
// Fonctionnalités :
// - affiche le style visuel actif ;
// - utilise la palette Universal Glass ;
// - adapte l'icône et le libellé au style actif ;
// - applique GlassControlTransform à la bulle de l'icône ;
// - conserve une apparence compacte et responsive.
//
// ============================================================================

class HomeThemeIndicator extends StatelessWidget {
  final GlassThemeState theme;

  const HomeThemeIndicator({
    super.key,
    required this.theme,
  });

  /// Relief convexe appliqué uniquement à la bulle de l'icône.
  static const GlassControlTransform _iconTransform =
      GlassControlTransform.convex(
    depth: 3,
    bevel: 2,
  );

  @override
  Widget build(BuildContext context) {
    final GlassLayoutContext glass = GlassLayoutScope.of(context);
    final Color accent = glass.palette.accent;

    final bool isAqua = theme.useAquaStyle;

    final IconData icon = isAqua
        ? Icons.opacity_rounded
        : Icons.layers_clear_rounded;

    final String label = isAqua ? 'AQUA' : 'MATTE';

    final Color bubbleBackground = accent.withValues(alpha: 0.12);

    final BoxDecoration bubbleDecoration = _iconTransform.decorate(
      BoxDecoration(
        shape: BoxShape.circle,
        color: bubbleBackground,
      ),
      accent,
      bubbleBackground,
    );

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: accent.withValues(alpha: 0.08),
        border: Border.all(
          color: accent.withValues(alpha: 0.20),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Bulle transformée indépendamment du conteneur principal.
          Container(
            width: 24,
            height: 24,
            decoration: bubbleDecoration,
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 14,
              color: accent,
            ),
          ),

          const SizedBox(width: 6),

          Text(
            label,
            style: TextStyle(
              color: accent,
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}