import 'package:flutter/material.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';

import 'color_dialog_surface.dart';

class AppearanceColorDialog {
  static Future<Color?> show(
    BuildContext context, {
    required Color initialColor,
  }) async {
    final GlassLayoutContext glass = GlassLayoutScope.of(context);
    Color pickerColor = initialColor;

    return showDialog<Color>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.72),
      builder: (BuildContext dialogContext) {
        return GlassLayoutScope(
          layoutOverride: glass,
          child: Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding: EdgeInsets.symmetric(
              horizontal: MediaQuery.of(dialogContext).size.width < 380? 12.0 : 16.0,
              vertical: 20.0,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final double screenWidth = MediaQuery.of(context).size.width;
                final double availableWidth = constraints.maxWidth.isFinite? constraints.maxWidth : screenWidth - 32;
                
                const double desktopWidth = 420.0;
                const double compactThreshold = 420.0;

                final bool compact = availableWidth < compactThreshold;
                final bool verySmall = availableWidth < 360;

                // Sur mobile on prend toute la largeur dispo
                final double dialogWidth = compact
                   ? availableWidth
                    : desktopWidth;

                return SizedBox(
                  width: dialogWidth,
                  child: ColorDialogSurface(
                    initialColor: initialColor,
                    pickerWidth: dialogWidth,
                    compact: compact || verySmall,
                    onColorChanged: (color) => pickerColor = color,
                    onValidate: () => Navigator.of(dialogContext).pop(pickerColor),
                    onCancel: () => Navigator.of(dialogContext).pop(),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}