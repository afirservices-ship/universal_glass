import 'package:flutter/material.dart';

import 'package:universal_glass/components/surface/glass_surface_container.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/theme/glass_color_palette.dart';
import 'package:universal_glass/utils/glass_input_decoration.dart';
import 'package:universal_glass/utils/glass_overlay_width_resolver.dart';

/// ============================================================================
/// GLASS SUGGESTIONS OVERLAY
/// ============================================================================
///
/// Overlay des suggestions utilisé par GlassSearchAutoComplete.
///
/// Architecture visuelle :
///
/// GlassSuggestionsOverlay
///   └── GlassSurfaceContainer
///       ├── ListView
///       │   └── SuggestionRow
///       │       ├── GlassSurfaceContainer
///       │       │   └── Icon
///       │       └── Text
///       │
///       └── EmptyState
///
/// RESPONSABILITÉS
/// ---------------
///
/// - afficher les suggestions ;
/// - afficher l'état "Aucun résultat" ;
/// - suivre le champ source via [LayerLink] ;
/// - utiliser la surface Universal Glass ;
/// - utiliser la palette Glass active ;
/// - gérer le hover visuel ;
/// - afficher une bubble Glass pour l'icône ;
/// - mettre en évidence la recherche ;
/// - déléguer la sélection au composant parent ;
/// - permettre un itemBuilder personnalisé.
///
/// Aucun état métier n'est conservé dans cet overlay.
///
/// La sélection est transmise via [onSelected].
/// Le composant parent reste responsable de mettre à jour son
/// TextEditingController.
///
/// IMPORTANT
/// ---------
///
/// Les couleurs visuelles viennent du [GlassLayoutContext] fourni par
/// Universal Glass.
///
/// Aucun rendu de texte ou d'icône ne dépend de :
///
/// - Theme.of(context).colorScheme ;
/// - une couleur Material implicite ;
/// - une couleur Aqua/Classic codée en dur ;
/// - une couleur noire ou violette codée en dur.
///
/// Le [GlassSurfaceContainer] reste responsable du rendu de surface.
/// ============================================================================

class GlassSuggestionsOverlay<T> extends StatelessWidget {
  final LayerLink layerLink;

  /// Largeur souhaitée de l'overlay.
  ///
  /// - `null` → utilise la largeur du champ source.
  /// - `double.infinity` → utilise la largeur du champ source.
  /// - valeur finie → utilise cette largeur, limitée à l'espace disponible.
  final double? width;

  final List<T> filteredResults;

  final String Function(T item) stringExtractor;

  final void Function(T item) onSelected;

  final Widget Function(BuildContext context, T item, bool isHovered)?
  itemBuilder;

  /// Contexte Glass actif.
  ///
  /// Il fournit :
  ///
  /// - la palette ;
  /// - la couleur de focus ;
  /// - le thème actif.
  final GlassLayoutContext glass;

  final String currentQuery;

  /// Couleur explicite de l'icône.
  ///
  /// Si `null`, la couleur dynamique Glass est utilisée.
  final Color? iconColor;

  /// Couleur explicite du highlight.
  ///
  /// Si `null`, [GlassLayoutContext.focusColor] est utilisé.
  final Color? highlightColor;

  final BorderRadius borderRadius;

  const GlassSuggestionsOverlay({
    super.key,
    required this.layerLink,
    required this.width,
    required this.filteredResults,
    required this.stringExtractor,
    required this.onSelected,
    required this.itemBuilder,
    required this.glass,
    required this.currentQuery,
    required this.borderRadius,
    this.iconColor,
    this.highlightColor,
  });

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final double calculatedWidth = _resolveWidth();

    return CompositedTransformFollower(
      link: layerLink,
      showWhenUnlinked: false,
      targetAnchor: Alignment.bottomLeft,
      followerAnchor: Alignment.topLeft,
      offset: const Offset(0.0, 6.0),
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: calculatedWidth, child: _buildSurface(context)),
      ),
    );
  }

  // ==========================================================================
  // SURFACE
  // ==========================================================================

  Widget _buildSurface(BuildContext context) {
    final bool hasQuery = currentQuery.trim().isNotEmpty;

    return GlassSurfaceContainer(
      role: GlassSurfaceRole.panel,
      shape: GlassShapeType.squareRounded,
      borderRadius: borderRadius,
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      liftOnHover: false,
      clipBehavior: Clip.antiAlias,
      decoration: const GlassInputDecoration(),
      child: filteredResults.isEmpty && hasQuery
          ? _buildEmptyState(context)
          : _buildResultsList(context),
    );
  }

  // ==========================================================================
  // RESULTS
  // ==========================================================================

  Widget _buildResultsList(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: filteredResults.length,
      separatorBuilder: (BuildContext context, int index) {
        return _SuggestionDivider(glass: glass);
      },
      itemBuilder: (BuildContext context, int index) {
        final T item = filteredResults[index];

        return _SuggestionRow<T>(
          item: item,
          label: stringExtractor(item),
          currentQuery: currentQuery,
          glass: glass,
          itemBuilder: itemBuilder,
          iconColor: iconColor,
          highlightColor: highlightColor,
          onSelected: onSelected,
        );
      },
    );
  }

  // ==========================================================================
  // EMPTY STATE
  // ==========================================================================

  Widget _buildEmptyState(BuildContext context) {
    final GlassColorPalette palette = glass.palette;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
      child: Row(
        children: [
          // ====================================================================
          // ICON BUBBLE
          // ====================================================================
          SizedBox(
            width: 36.0,
            height: 36.0,
            child: GlassSurfaceContainer(
              role: GlassSurfaceRole.field,
              shape: GlassShapeType.pillHorizontal,
              borderRadius: BorderRadius.circular(1.0),
              padding: EdgeInsets.zero,
              liftOnHover: false,
              decoration: GlassInputDecoration(
                borderColor: palette.border.withValues(alpha: 0.28),
                focusBorderColor: glass.focusColor,
                borderWidth: 0.8,
                focusBorderWidth: 0.8,
              ),
              child: Center(
                child: Icon(
                  Icons.search_off_rounded,
                  size: 18.0,
                  color: palette.textSecondary,
                ),
              ),
            ),
          ),

          const SizedBox(width: 12.0),

          // ====================================================================
          // TEXT
          // ====================================================================
          Expanded(
            child: Text(
              'Aucun résultat',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DefaultTextStyle.of(context).style.copyWith(
                color: palette.textSecondary,
                fontSize: 14.0,
                height: 1.0,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // WIDTH
  // ==========================================================================
  // ==========================================================================
  // WIDTH
  // ==========================================================================

  double _resolveWidth() {
    return GlassOverlayWidthResolver.resolve(
      layerLink: layerLink,
      width: width,
    );
  }

  /*
  double _resolveWidth(BuildContext context) 
  {
    final double screenWidth = MediaQuery.sizeOf(context).width;

    final double? leaderWidth = layerLink.leaderSize?.width;

    final bool useLeaderWidth = width == null || width!.isInfinite;

    double resolvedWidth;

    if (useLeaderWidth) {
      resolvedWidth = leaderWidth ?? 300.0;
    } else {
      resolvedWidth = width!;
    }

    if (!resolvedWidth.isFinite || resolvedWidth <= 0.0) {
      resolvedWidth = leaderWidth ?? 300.0;
    }

    const double horizontalMargin = 16.0;

    final double maxWidth = screenWidth > horizontalMargin * 2
        ? screenWidth - horizontalMargin * 2
        : screenWidth;

    return resolvedWidth.clamp(1.0, maxWidth);
  }*/
}

// ============================================================================
// SUGGESTION DIVIDER
// ============================================================================

class _SuggestionDivider extends StatelessWidget {
  final GlassLayoutContext glass;

  const _SuggestionDivider({required this.glass});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1.0,
      thickness: 1.0,
      color: glass.palette.border.withValues(alpha: 0.16),
    );
  }
}

// ============================================================================
// SUGGESTION ROW
// ============================================================================
//
// Chaque suggestion possède :
//
// ┌───────────────────────────────────────────┐
// │  [  icon bubble  ]   Texte de suggestion │
// └───────────────────────────────────────────┘
//
// Le fond global est fourni par GlassSurfaceContainer.
// Le hover utilise la couleur active Glass.
// ============================================================================

class _SuggestionRow<T> extends StatefulWidget {
  final T item;

  final String label;

  final String currentQuery;

  final GlassLayoutContext glass;

  final Widget Function(BuildContext context, T item, bool isHovered)?
  itemBuilder;

  final Color? iconColor;

  final Color? highlightColor;

  final void Function(T item) onSelected;

  const _SuggestionRow({
    required this.item,
    required this.label,
    required this.currentQuery,
    required this.glass,
    required this.itemBuilder,
    required this.iconColor,
    required this.highlightColor,
    required this.onSelected,
  });

  @override
  State<_SuggestionRow<T>> createState() => _SuggestionRowState<T>();
}

class _SuggestionRowState<T> extends State<_SuggestionRow<T>> {
  bool _isHovered = false;

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        if (!_isHovered) {
          setState(() {
            _isHovered = true;
          });
        }
      },
      onExit: (_) {
        if (_isHovered) {
          setState(() {
            _isHovered = false;
          });
        }
      },
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () {
            widget.onSelected(widget.item);
          },

          // ------------------------------------------------------------------
          // IMPORTANT
          // ------------------------------------------------------------------
          //
          // InkWell utilise normalement les couleurs du Theme Material.
          // Cela peut introduire une couleur violette indépendante du système
          // Universal Glass.
          //
          // Toutes les indications visuelles sont donc gérées par notre
          // AnimatedContainer + GlassLayoutContext.
          // ------------------------------------------------------------------
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,
          focusColor: Colors.transparent,

          borderRadius: BorderRadius.circular(10.0),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: _hoverBackgroundColor,
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: _buildContent(context),
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // CONTENT
  // ==========================================================================

  Widget _buildContent(BuildContext context) {
    final Widget Function(BuildContext, T, bool)? customBuilder =
        widget.itemBuilder;

    if (customBuilder != null) {
      return customBuilder(context, widget.item, _isHovered);
    }

    return _buildDefaultContent(context);
  }

  // ==========================================================================
  // DEFAULT CONTENT
  // ==========================================================================

  Widget _buildDefaultContent(BuildContext context) {
    final GlassColorPalette palette = widget.glass.palette;

    // --------------------------------------------------------------------------
    // COULEUR ACTIVE
    // --------------------------------------------------------------------------

    final Color activeColor = widget.highlightColor ?? widget.glass.focusColor;

    // --------------------------------------------------------------------------
    // TEXTE
    // --------------------------------------------------------------------------

    final Color textColor = palette.textPrimary;

    final TextStyle baseTextStyle = DefaultTextStyle.of(
      context,
    ).style.copyWith(color: textColor);

    // --------------------------------------------------------------------------
    // ICÔNE
    // --------------------------------------------------------------------------

    final Color effectiveIconColor =
        widget.iconColor ?? (_isHovered ? activeColor : palette.textSecondary);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      child: Row(
        children: [
          // ====================================================================
          // ICON BUBBLE
          // ====================================================================
          _SuggestionIconBubble(
            glass: widget.glass,
            iconColor: effectiveIconColor,
            isHovered: _isHovered,
          ),

          const SizedBox(width: 12.0),

          // ====================================================================
          // TEXT
          // ====================================================================
          Expanded(
            child: RichText(
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              text: _getHighlightedTextSpan(
                baseTextStyle: baseTextStyle,
                text: widget.label,
                query: widget.currentQuery,
                activeColor: activeColor,
                normalColor: textColor,
                isHovered: _isHovered,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // HOVER
  // ==========================================================================

  Color get _hoverBackgroundColor {
    if (!_isHovered) {
      return Colors.transparent;
    }

    final Color activeColor = widget.highlightColor ?? widget.glass.focusColor;

    return activeColor.withValues(alpha: 0.10);
  }

  // ==========================================================================
  // HIGHLIGHT
  // ==========================================================================

  TextSpan _getHighlightedTextSpan({
    required TextStyle baseTextStyle,
    required String text,
    required String query,
    required Color activeColor,
    required Color normalColor,
    required bool isHovered,
  }) {
    final String cleanQuery = query.trim();

    final FontWeight normalWeight = isHovered
        ? FontWeight.w600
        : FontWeight.w400;

    final TextStyle normalStyle = baseTextStyle.copyWith(
      color: normalColor,
      fontWeight: normalWeight,
    );

    final TextStyle activeStyle = baseTextStyle.copyWith(
      color: activeColor,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
      decorationColor: activeColor.withValues(alpha: 0.50),
    );

    // ==========================================================================
    // AUCUNE RECHERCHE
    // ==========================================================================

    if (cleanQuery.isEmpty) {
      return TextSpan(text: text, style: normalStyle);
    }

    // ==========================================================================
    // RECHERCHE
    // ==========================================================================

    final List<TextSpan> spans = <TextSpan>[];

    final RegExp regex = RegExp(
      RegExp.escape(cleanQuery),
      caseSensitive: false,
    );

    int start = 0;

    for (final RegExpMatch match in regex.allMatches(text)) {
      // ------------------------------------------------------------------------
      // Texte avant la correspondance.
      // ------------------------------------------------------------------------

      if (match.start > start) {
        spans.add(
          TextSpan(
            text: text.substring(start, match.start),
            style: normalStyle,
          ),
        );
      }

      // ------------------------------------------------------------------------
      // Correspondance.
      // ------------------------------------------------------------------------

      spans.add(
        TextSpan(
          text: text.substring(match.start, match.end),
          style: activeStyle,
        ),
      );

      start = match.end;
    }

    // ==========================================================================
    // TEXTE RESTANT
    // ==========================================================================

    if (start < text.length) {
      spans.add(TextSpan(text: text.substring(start), style: normalStyle));
    }

    return TextSpan(children: spans);
  }
}

// ============================================================================
// SUGGESTION ICON BUBBLE
// ============================================================================
//
// La bubble utilise elle aussi GlassSurfaceContainer.
//
// Cela évite d'avoir une simple BoxDecoration indépendante du moteur Glass.
//
// Architecture :
//
// GlassSurfaceContainer
//   └── Icon
// ============================================================================

class _SuggestionIconBubble extends StatelessWidget {
  final GlassLayoutContext glass;

  final Color iconColor;

  final bool isHovered;

  const _SuggestionIconBubble({
    required this.glass,
    required this.iconColor,
    required this.isHovered,
  });

  @override
  Widget build(BuildContext context) {
    final GlassColorPalette palette = glass.palette;

    final Color activeColor = glass.focusColor;

    final Color borderColor = isHovered
        ? activeColor.withValues(alpha: 0.42)
        : palette.border.withValues(alpha: 0.28);

    return SizedBox(
      width: 36.0,
      height: 36.0,
      child: GlassSurfaceContainer(
        role: GlassSurfaceRole.field,
        shape: GlassShapeType.squareRounded,
        borderRadius: BorderRadius.circular(18.0),
        padding: EdgeInsets.zero,
        liftOnHover: false,
        decoration: GlassInputDecoration(
          borderColor: borderColor,
          focusBorderColor: activeColor,
          borderWidth: 0.8,
          focusBorderWidth: 0.8,
        ),
        child: Center(
          child: Icon(Icons.history_rounded, size: 18.0, color: iconColor),
        ),
      ),
    );
  }
}
