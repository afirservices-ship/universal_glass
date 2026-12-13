import 'package:flutter/material.dart';

import 'package:universal_glass/components/controls/glass_segmented_control.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/theme/glass_display_settings.dart';

/// ============================================================================
/// GLASS DENSITY SEGMENTED CONTROL
/// ============================================================================
///
/// Sélecteur spécialisé pour [GlassDensity].
///
/// C'est simplement un raccourci autour de [GlassSegmentedControl].
class GlassDensitySegmentedControl extends StatelessWidget {
  const GlassDensitySegmentedControl({
    super.key,
    required this.value,
    required this.onChanged,
    this.style,
    this.height = 42.0,
    this.expand = true,
  });

  final GlassDensity value;
  final ValueChanged<GlassDensity> onChanged;
  final GlassStyle? style;
  final double height;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return GlassSegmentedControl<GlassDensity>(
      value: value,
      onChanged: onChanged,
      style: style,
      height: height,
      expand: expand,
      segments: const [
        GlassSegment<GlassDensity>(
          value: GlassDensity.compact,
          icon: Icons.compress,
          label: 'Compacte',
        ),
        GlassSegment<GlassDensity>(
          value: GlassDensity.comfortable,
          icon: Icons.view_agenda_outlined,
          label: 'Confortable',
        ),
        GlassSegment<GlassDensity>(
          value: GlassDensity.spacious,
          icon: Icons.expand,
          label: 'Spacieuse',
        ),
      ],
    );
  }
}