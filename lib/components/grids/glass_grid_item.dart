import 'package:flutter/material.dart';

/// Wrapper interne d'un élément de [GlassGrid].
///
/// Cette classe isole la logique de largeur de cellule du widget principal.
class GlassGridItem extends StatelessWidget {
  const GlassGridItem({
    super.key,
    required this.child,
    required this.width,
    required this.expand,
  });

  final Widget child;

  final double width;

  final bool expand;

  @override
  Widget build(BuildContext context) {
    if (!expand) {
      return SizedBox(
        width: width,
        child: child,
      );
    }

    return SizedBox(
      width: width,
      child: child,
    );
  }
}