import 'package:flutter/material.dart';
import 'package:universal_glass/enums/glass_enums.dart';

import 'glass_luminous_separator.dart';

/// ============================================================================
/// GLASS SECTION LAYOUT PRESET
/// ============================================================================
///
/// Presets historiques de répartition verticale.
///
/// IMPORTANT :
///
/// Les presets restent dans l'API publique pour conserver la compatibilité.
/// Ils ne servent toutefois plus à imposer une hauteur artificielle au
/// composant.
///
/// Le layout privilégie désormais :
///
///   HEADER  → hauteur naturelle
///   BODY    → hauteur naturelle / scroll si nécessaire
///   FOOTER  → hauteur naturelle
///
/// ============================================================================
class GlassSectionLayout extends StatelessWidget {
  // ==========================================================================
  // CONTENU
  // ==========================================================================

  /// Contenu du header.
  final Widget? header;

  /// Contenu principal.
  final Widget body;

  /// Contenu du footer.
  final Widget? footer;

  // ==========================================================================
  // RÉPARTITION
  // ==========================================================================

  /// Preset historique de répartition verticale.
  ///
  /// Conservé pour compatibilité avec l'API existante.
  final GlassSectionLayoutPreset preset;

  /// Poids historique du header.
  ///
  /// Conservé pour compatibilité.
  final double? headerFlex;

  /// Poids historique du body.
  ///
  /// Conservé pour compatibilité.
  final double? bodyFlex;

  /// Poids historique du footer.
  ///
  /// Conservé pour compatibilité.
  final double? footerFlex;

  // ==========================================================================
  // SEPARATEURS
  // ==========================================================================

  /// Affiche le séparateur entre header et body.
  final bool showHeaderSeparator;

  /// Affiche le séparateur entre body et footer.
  final bool showFooterSeparator;

  /// Widget personnalisé pour le séparateur.
  ///
  /// Si null, [GlassLuminousSeparator] est utilisé.
  final Widget? separator;

  /// Espace avant chaque séparateur.
  final double separatorTopSpacing;

  /// Espace après chaque séparateur.
  final double separatorBottomSpacing;

  // ==========================================================================
  // BODY
  // ==========================================================================

  /// Si true, le body peut devenir scrollable lorsque le layout est borné.
  ///
  /// En contexte non borné, le parent reste responsable du scroll.
  final bool scrollBody;

  /// Contrôle du défilement du body.
  final ScrollController? bodyScrollController;

  /// Padding appliqué au body.
  final EdgeInsetsGeometry bodyPadding;

  // ==========================================================================
  // ALIGNEMENT
  // ==========================================================================

  /// Alignement horizontal des trois sections.
  final CrossAxisAlignment crossAxisAlignment;

  // ==========================================================================
  // CONSTRUCTEUR
  // ==========================================================================

  const GlassSectionLayout({
    super.key,
    this.header,
    required this.body,
    this.footer,
    this.preset = GlassSectionLayoutPreset.twentySixtyTwenty,
    this.headerFlex,
    this.bodyFlex,
    this.footerFlex,
    this.showHeaderSeparator = true,
    this.showFooterSeparator = true,
    this.separator,
    this.separatorTopSpacing = 12.0,
    this.separatorBottomSpacing = 12.0,
    this.scrollBody = true,
    this.bodyScrollController,
    this.bodyPadding = EdgeInsets.zero,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
  });

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool hasBoundedHeight =
            constraints.hasBoundedHeight && constraints.maxHeight.isFinite;

        if (hasBoundedHeight) {
          return _buildBoundedLayout(context, maxHeight: constraints.maxHeight);
        }

        return _buildNaturalLayout(context);
      },
    );
  }

  // ==========================================================================
  // MODE BORNÉ
  // ==========================================================================

  /// ==========================================================================
  /// LAYOUT À HAUTEUR MAXIMALE BORNÉE
  /// ==========================================================================
  ///
  /// IMPORTANT :
  ///
  /// `maxHeight` représente uniquement une limite.
  ///
  /// Le composant ne fait PAS :
  ///
  ///   SizedBox(height: maxHeight)
  ///
  /// car cela transformerait la limite en hauteur obligatoire.
  ///
  /// Le layout utilise au contraire :
  ///
  ///   Column(mainAxisSize: MainAxisSize.min)
  ///       ├── header naturel
  ///       ├── separator
  ///       ├── Flexible(loose) body
  ///       ├── separator
  ///       └── footer naturel
  ///
  /// Ainsi :
  ///
  /// - petit contenu  → petit dialog ;
  /// - contenu moyen  → hauteur naturelle ;
  /// - contenu trop grand → body limité + scroll ;
  /// - header/footer  → toujours visibles.
  ///
  Widget _buildBoundedLayout(
    BuildContext context, {
    required double maxHeight,
  }) {
    final bool hasHeader = header != null;
    final bool hasFooter = footer != null;

    final List<Widget> children = <Widget>[];

    // --------------------------------------------------------------------------
    // HEADER
    // --------------------------------------------------------------------------

    if (hasHeader) {
      children.add(header!);
    }

    // --------------------------------------------------------------------------
    // HEADER → BODY
    // --------------------------------------------------------------------------

    if (hasHeader && showHeaderSeparator) {
      children.add(
        _buildSeparator(
          context,
          topSpacing: separatorTopSpacing,
          bottomSpacing: separatorBottomSpacing,
        ),
      );
    }

    // --------------------------------------------------------------------------
    // BODY
    // --------------------------------------------------------------------------
    //
    // Flexible + loose est volontaire.
    //
    // Contrairement à Expanded, Flexible(FlexFit.loose) ne demande pas au
    // body de remplir toute la hauteur disponible.
    //
    // Il peut donc rester petit lorsque son contenu est petit.
    //
    // Si son contenu dépasse la hauteur disponible, _buildBody() reçoit une
    // contrainte finie et son SingleChildScrollView devient scrollable.
    // --------------------------------------------------------------------------

    children.add(Flexible(fit: FlexFit.loose, child: _buildBody()));

    // --------------------------------------------------------------------------
    // BODY → FOOTER
    // --------------------------------------------------------------------------

    if (hasFooter && showFooterSeparator) {
      children.add(
        _buildSeparator(
          context,
          topSpacing: separatorTopSpacing,
          bottomSpacing: separatorBottomSpacing,
        ),
      );
    }

    // --------------------------------------------------------------------------
    // FOOTER
    // --------------------------------------------------------------------------

    if (hasFooter) {
      children.add(footer!);
    }

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: crossAxisAlignment,
        children: children,
      ),
    );
  }

  // ==========================================================================
  // MODE NATUREL
  // ==========================================================================

  /// ==========================================================================
  /// LAYOUT À HAUTEUR NATURELLE
  /// ==========================================================================
  ///
  /// Utilisé lorsque le parent ne fournit aucune hauteur finie.
  ///
  /// Exemple :
  ///
  /// SingleChildScrollView
  ///   └── GlassSectionLayout
  ///
  /// Aucun Expanded ni Flexible n'est utilisé.
  ///
  /// Le parent reste responsable du scroll global.
  ///
  Widget _buildNaturalLayout(BuildContext context) {
    final bool hasHeader = header != null;
    final bool hasFooter = footer != null;

    final List<Widget> children = <Widget>[];

    // --------------------------------------------------------------------------
    // HEADER
    // --------------------------------------------------------------------------

    if (hasHeader) {
      children.add(header!);
    }

    // --------------------------------------------------------------------------
    // HEADER → BODY
    // --------------------------------------------------------------------------

    if (hasHeader && showHeaderSeparator) {
      children.add(
        _buildSeparator(
          context,
          topSpacing: separatorTopSpacing,
          bottomSpacing: separatorBottomSpacing,
        ),
      );
    }

    // --------------------------------------------------------------------------
    // BODY
    // --------------------------------------------------------------------------

    children.add(_buildNaturalBody());

    // --------------------------------------------------------------------------
    // BODY → FOOTER
    // --------------------------------------------------------------------------

    if (hasFooter && showFooterSeparator) {
      children.add(
        _buildSeparator(
          context,
          topSpacing: separatorTopSpacing,
          bottomSpacing: separatorBottomSpacing,
        ),
      );
    }

    // --------------------------------------------------------------------------
    // FOOTER
    // --------------------------------------------------------------------------

    if (hasFooter) {
      children.add(footer!);
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
    );
  }

  // ==========================================================================
  // BODY — MODE BORNÉ
  // ==========================================================================

  /// Construit le body lorsqu'un espace vertical maximal existe.
  ///
  /// Le body devient scrollable uniquement lorsque le parent lui fournit une
  /// hauteur finie.
  Widget _buildBody() {
    if (!scrollBody) {
      return Padding(padding: bodyPadding, child: body);
    }

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool bounded =
            constraints.hasBoundedHeight && constraints.maxHeight.isFinite;

        // ----------------------------------------------------------------------
        // SÉCURITÉ
        // ----------------------------------------------------------------------
        //
        // Si, malgré le contexte borné, le body reçoit une contrainte verticale
        // non bornée, on revient au comportement naturel.
        //
        // Cela évite de recréer le problème RenderBox / viewport avec un parent
        // verticalement non borné.
        // ----------------------------------------------------------------------

        if (!bounded) {
          return Padding(padding: bodyPadding, child: body);
        }

        // ----------------------------------------------------------------------
        // BODY SCROLLABLE
        // ----------------------------------------------------------------------
        //
        // La hauteur maximale vient de Flexible.
        //
        // Le viewport peut donc prendre seulement l'espace nécessaire lorsque
        // le contenu est court et utiliser le scroll lorsque le contenu dépasse.
        // ----------------------------------------------------------------------

        return SingleChildScrollView(
          controller: bodyScrollController,
          child: Padding(padding: bodyPadding, child: body),
        );
      },
    );
  }

  // ==========================================================================
  // BODY — MODE NATUREL
  // ==========================================================================

  /// Construit le body dans un contexte verticalement non borné.
  ///
  /// Aucun scroll interne n'est créé ici.
  ///
  /// Cela évite :
  ///
  /// SingleChildScrollView
  ///   └── GlassSectionLayout
  ///       └── SingleChildScrollView
  ///
  Widget _buildNaturalBody() {
    return Padding(padding: bodyPadding, child: body);
  }

  // ==========================================================================
  // SEPARATOR
  // ==========================================================================

  Widget _buildSeparator(
    BuildContext context, {
    required double topSpacing,
    required double bottomSpacing,
  }) {
    return Padding(
      padding: EdgeInsets.only(top: topSpacing, bottom: bottomSpacing),
      child: separator ?? const GlassLuminousSeparator(),
    );
  }
}
