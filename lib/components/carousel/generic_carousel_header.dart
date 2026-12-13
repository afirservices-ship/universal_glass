
import 'package:flutter/material.dart';

/// En-tête réutilisable pour les carrousels.
///
/// Fonctionnalités :
/// - titre facultatif ;
/// - widget personnalisé à droite ;
/// - style de titre personnalisable ;
/// - padding configurable ;
/// - gestion des titres trop longs ;
/// - alignement vertical configurable.
class GenericCarouselHeader extends StatelessWidget {
  /// Titre affiché dans l'en-tête.
  final String? title;

  /// Widget personnalisé remplaçant le titre.
  ///
  /// Si [header] est fourni, il prend la priorité sur [title].
  final Widget? header;

  /// Widget affiché à droite du titre.
  ///
  /// Peut contenir des boutons, des filtres ou une action.
  final Widget? trailing;

  /// Espacement intérieur de l'en-tête.
  final EdgeInsetsGeometry padding;

  /// Style appliqué au titre.
  final TextStyle? titleStyle;

  /// Nombre maximal de lignes du titre.
  final int maxLines;

  /// Alignement vertical des éléments.
  final CrossAxisAlignment crossAxisAlignment;

  /// Espacement entre le contenu principal et le widget de droite.
  final double spacing;

  const GenericCarouselHeader({
    super.key,
    this.title,
    this.header,
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 8),
    this.titleStyle,
    this.maxLines = 1,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.spacing = 12,
  })  : assert(maxLines > 0),
        assert(spacing >= 0);

  @override
  Widget build(BuildContext context) {
    final Widget? effectiveHeader = header ?? _buildTitle(context);

    if (effectiveHeader == null && trailing == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: crossAxisAlignment,
        children: <Widget>[
          if (effectiveHeader != null)
            Expanded(
              child: effectiveHeader,
            )
          else
            const Spacer(),
          if (effectiveHeader != null && trailing != null)
            SizedBox(width: spacing),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }

  Widget? _buildTitle(BuildContext context) {
    final String? value = title?.trim();

    if (value == null || value.isEmpty) {
      return null;
    }

    return Text(
      value,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: titleStyle ??
          Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
    );
  }
}

