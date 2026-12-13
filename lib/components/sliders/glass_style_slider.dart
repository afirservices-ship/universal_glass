import 'package:flutter/material.dart';
import 'package:universal_glass/components/sliders/universal_glass_slider.dart';

class GlassStyleSlider extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  final Color textColor;
  final Color accentColor;

  final bool enabled;
  final String suffix;
  final int decimals;
  final double displayMultiplier;
  final int? divisions;

  const GlassStyleSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.textColor,
    required this.accentColor,
    this.enabled = true,
    this.suffix = '',
    this.decimals = 2,
    this.displayMultiplier = 1,
    this.divisions,
  });

  @override
  Widget build(BuildContext context) {
    // ------------------------------------------------------------------------
    // SÉCURISATION DE LA PLAGE
    // ------------------------------------------------------------------------

    final double safeMin = min <= max ? min : max;
    final double safeMax = max >= min ? max : min;

    // ------------------------------------------------------------------------
    // VALEUR SÉCURISÉE
    // ------------------------------------------------------------------------

    final double safeValue = value.clamp(safeMin, safeMax).toDouble();

    // ------------------------------------------------------------------------
    // CONVERSION divisions → step
    // ------------------------------------------------------------------------

    final double? step = divisions != null && divisions! > 0
        ? (safeMax - safeMin) / divisions!
        : null;

    return Opacity(
      opacity: enabled ? 1.0 : 0.38,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textColor.withValues(alpha: 0.88),
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(height: 2),

          UniversalGlassSlider(
            value: safeValue,
            min: safeMin,
            max: safeMax,
            step: step,
            showValueInput: true,
            showTicks: false,
            label: '',
            valueFormatter: _formatValue,
            valueParser: _parseValue,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------------------------
  // FORMATAGE
  // --------------------------------------------------------------------------

  String _formatValue(double currentValue) {
    final double displayedValue = currentValue * displayMultiplier;

    return '${displayedValue.toStringAsFixed(decimals)}$suffix';
  }

  // --------------------------------------------------------------------------
  // PARSING
  // --------------------------------------------------------------------------

  double? _parseValue(String text) {
    String normalized = text.trim();

    if (suffix.isNotEmpty) {
      normalized = normalized.replaceAll(suffix, '');
    }

    normalized = normalized.replaceAll(',', '.').trim();

    final double? displayedValue = double.tryParse(normalized);

    if (displayedValue == null || !displayedValue.isFinite) {
      return null;
    }

    if (displayMultiplier == 0) {
      return null;
    }

    final double internalValue = displayedValue / displayMultiplier;

    if (!internalValue.isFinite) {
      return null;
    }

    return internalValue;
  }
}