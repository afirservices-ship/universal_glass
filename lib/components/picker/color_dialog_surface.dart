import 'package:flutter/material.dart';
import 'package:universal_glass/components/picker/widgets/color_preview.dart';
import 'package:universal_glass/components/surface/glass_surface_container.dart';
import 'package:universal_glass/enums/glass_enums.dart';

import 'color_dialog_header.dart';
import 'color_format_section.dart';
import 'color_picker_section.dart';
import 'color_actions.dart';

class ColorDialogSurface extends StatefulWidget {
  const ColorDialogSurface({
    super.key,
    required this.initialColor,
    required this.pickerWidth,
    required this.compact,
    required this.onColorChanged,
    required this.onValidate,
    required this.onCancel,
  });

  final Color initialColor;
  final double pickerWidth;
  final bool compact;
  final ValueChanged<Color> onColorChanged;
  final VoidCallback onValidate;
  final VoidCallback onCancel;

  @override
  State<ColorDialogSurface> createState() => _ColorDialogSurfaceState();
}

class _ColorDialogSurfaceState extends State<ColorDialogSurface> {
  late Color _pickerColor;
  String _selectedFormat = 'HEX';

  @override
  void initState() {
    super.initState();
    _pickerColor = widget.initialColor;
  }

  String _formatHex(Color c) => '#${(c.r * 255).round().toRadixString(16).padLeft(2, '0')}${(c.g * 255).round().toRadixString(16).padLeft(2, '0')}${(c.b * 255).round().toRadixString(16).padLeft(2, '0')}'.toUpperCase();
  String _formatArgb(Color c) => '#${(c.a * 255).round().toRadixString(16).padLeft(2, '0')}${(c.r * 255).round().toRadixString(16).padLeft(2, '0')}${(c.g * 255).round().toRadixString(16).padLeft(2, '0')}${(c.b * 255).round().toRadixString(16).padLeft(2, '0')}'.toUpperCase();
  String _formatRgb(Color c) => 'RGB(${(c.r * 255).round()}, ${(c.g * 255).round()}, ${(c.b * 255).round()})';

  String _formattedColor() {
    switch (_selectedFormat) {
      case 'ARGB':
        return _formatArgb(_pickerColor);
      case 'RGB':
        return _formatRgb(_pickerColor);
      default:
        return _formatHex(_pickerColor);
    }
  }

  void _handleColorChanged(Color color) {
    setState(() => _pickerColor = color);
    widget.onColorChanged(color);
  }

  @override
  Widget build(BuildContext context) {
    return GlassSurfaceContainer(
      style: GlassStyle.opaqueMat,
      role: GlassSurfaceRole.dialog,
      backgroundOpacity: 1.0,
      disableBackdropEffects: false,
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18.0),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.88,
            maxWidth: widget.compact ? MediaQuery.of(context).size.width - 24 : widget.pickerWidth,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ColorDialogHeader(color: _pickerColor, onClose: widget.onCancel),
              Divider(height: 1.0, thickness: 1.0, color: Colors.white.withValues(alpha: 0.08)),
              // Partie scrollable -> évite l'overflow sur petit écran
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ColorFormatSection(
                        selectedFormat: _selectedFormat,
                        pickerColor: _pickerColor,
                        formattedValue: _formattedColor(),
                        onFormatChanged: (v) => setState(() => _selectedFormat = v),
                      ),
                      ColorPickerSection(
                        pickerColor: _pickerColor,
                        pickerWidth: widget.pickerWidth,
                        onColorChanged: _handleColorChanged,
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20.0, 4.0, 20.0, 16.0),
                        child: ColorPreview(
                          color: _pickerColor,
                          format: _selectedFormat,
                          formattedValue: _formattedColor(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Divider(height: 1.0, thickness: 1.0, color: Colors.white.withValues(alpha: 0.08)),
              ColorDialogActions(
                pickerColor: _pickerColor,
                onCancel: widget.onCancel,
                onValidate: widget.onValidate,
              ),
            ],
          ),
        ),
      ),
    );
  }
}