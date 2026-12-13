// file: src/components/form/internals/glass_form_children_builder.dart
import 'package:flutter/material.dart';
import 'package:universal_glass/utils/glass_luminous_separator.dart';
import 'glass_form_header.dart';

abstract class GlassFormChildrenBuilder {
  /// Construit et assemble les différentes zones du formulaire.
  static List<Widget> build({
    required Widget? header,
    required List<Widget> children,
    required Widget? actions,
    required double spacing,
  }) {
    final List<Widget> result = <Widget>[];

    // --------------------------------------------------------------------------
    // HEADER
    // --------------------------------------------------------------------------
    if (header != null) {
      result.add(GlassFormHeader(header: header));

      if (children.isNotEmpty || actions != null) {
        result.add(SizedBox(height: spacing));
        result.add(const GlassLuminousSeparator());
        result.add(SizedBox(height: spacing));
      }
    }

    // --------------------------------------------------------------------------
    // CONTENT
    // --------------------------------------------------------------------------
    for (int i = 0; i < children.length; i++) {
      if (i > 0) {
        result.add(SizedBox(height: spacing));
      }
      result.add(children[i]);
    }

    // --------------------------------------------------------------------------
    // ACTIONS
    // --------------------------------------------------------------------------
    if (actions != null) {
      result.add(SizedBox(height: spacing));

      if (children.isNotEmpty) {
        result.add(const GlassLuminousSeparator());
        result.add(SizedBox(height: spacing));
      }

      // L'alignement forcé à gauche a été nettoyé ici.
      // Le composant d'action passé (ex: GlassFormActions) conserve le contrôle total.
      result.add(actions);
    }

    return result;
  }
}
