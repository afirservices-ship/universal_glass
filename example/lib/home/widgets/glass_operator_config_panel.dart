
import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

import 'package:universal_glass_example/previews/form/afir_button.dart';
import 'package:universal_glass_example/previews/form/afir_text_field.dart';
import 'package:universal_glass_example/utils/gradient_presets.dart';

class GlassOperatorConfigPanel extends StatefulWidget {
  final PhoneCountry country;
  final PhoneInputController controller;
  final GlassColorPalette palette;
  final PhoneOperator? selectedOperator;
  final ValueChanged<PhoneOperator?> onOperatorSelected;
  final TextEditingController prefixTextController;
  final FocusNode prefixFocusNode;
  final GlassInputStyle inputStyle;
  final bool saving;
  final VoidCallback? onChanged;

  final void Function({
    required String title,
    required String message,
    required GlassToastType type,
    required GlassToastPosition position,
    GlassStyle? style,
    Color? backgroundColor,
  })? onToast;

  const GlassOperatorConfigPanel({
    super.key,
    required this.country,
    required this.controller,
    required this.palette,
    required this.selectedOperator,
    required this.onOperatorSelected,
    required this.prefixTextController,
    required this.prefixFocusNode,
    required this.inputStyle,
    this.saving = false,
    this.onChanged,
    this.onToast,
  });

  @override
  State<GlassOperatorConfigPanel> createState() =>
      _GlassOperatorConfigPanelState();
}

class _GlassOperatorConfigPanelState extends State<GlassOperatorConfigPanel> {
  bool _addingPrefix = false;
  final Set<String> _removingPrefixes = <String>{};

  // ===========================================================================
  // GETTERS
  // ===========================================================================

  PhoneCountry get country => widget.country;
  PhoneInputController get controller => widget.controller;
  GlassColorPalette get palette => widget.palette;
  PhoneOperator? get selectedOperator => widget.selectedOperator;
  TextEditingController get prefixTextController =>
      widget.prefixTextController;
  FocusNode get prefixFocusNode => widget.prefixFocusNode;
  bool get saving => widget.saving || _addingPrefix;

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    final currentCountry = controller.allCountries.firstWhere(
      (c) => c.isoCode == country.isoCode,
      orElse: () => country,
    );

    final currentOperator = selectedOperator == null
        ? null
        : currentCountry.operatorsDetailed.firstWhere(
            (op) => op.id == selectedOperator!.id,
            orElse: () => selectedOperator!,
          );

    return GlassSurfaceContainer(
      style: GlassStyle.transparentAqua,
      padding: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Opérateurs disponibles :',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: palette.textPrimary,
            ),
          ),

          const SizedBox(height: 10),

          _buildChips(currentCountry),

          const SizedBox(height: 20),

          if (currentOperator != null) ...[
            _buildAddRow(currentOperator, currentCountry),

            const SizedBox(height: 20),

            Text(
              'Préfixes actifs :',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: palette.textPrimary,
              ),
            ),

            const SizedBox(height: 10),

            _buildPrefixesChips(currentOperator, currentCountry),
          ] else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'Aucun opérateur configuré pour ce territoire.',
                style: TextStyle(
                  color: palette.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ===========================================================================
  // OPERATOR CHIPS
  // ===========================================================================

  Widget _buildChips(PhoneCountry currentCountry) {
    return GlassScrollViewWithArrows(
      arrowColor: palette.accent.withValues(alpha: 0.8),
      spacing: 8.0,
      runSpacing: 8.0,
      children: currentCountry.operatorsDetailed.map((op) {
        final bool isSelected = selectedOperator?.id == op.id;

        return Padding(
          key: ValueKey('op_chip_${op.id}'),
          padding: const EdgeInsets.only(right: 8, bottom: 4),
          child: GlassModeChip<PhoneOperator?>(
            label: op.name,
            icon: Icons.cell_tower_rounded,
            mode: op,
            selected: selectedOperator,
            accent: op.color,
            height: 45,
            borderRadius: 14,
            enableBlur: true,
            enableGlow: isSelected,
            glowRadius: 12,
            backgroundColor: palette.surface,
            backgroundOpacity: isSelected ? 0.15 : 0.05,
            borderColor: isSelected ? op.color : Colors.white,
            borderOpacity: isSelected ? 0.5 : 0.12,
            textColor: palette.textPrimary,
            onSelected: saving ? (_) {} : widget.onOperatorSelected,
          ),
        );
      }).toList(),
    );
  }

// ===========================================================================
// ADD PREFIX
// ===========================================================================

Widget _buildAddRow(PhoneOperator currentOp, PhoneCountry currentCountry) {
  final bool enabled = !saving;

  return LayoutBuilder(
    builder: (context, constraints) {
      final bool compact = constraints.maxWidth < 420;

      final Widget input = AfirTextField(
        controller: prefixTextController,
        focusNode: prefixFocusNode,
        label: 'Nouveau préfixe',
        hintText: 'Ex: 05, 77...',
        keyboardType: TextInputType.number,
        prefixIcon: Icons.add,
        onSubmitted: enabled
            ? (_) => _addPrefix(currentOp, currentCountry)
            : null,
      );

      final Widget button = AfirButton(
        label: _addingPrefix ? 'Ajout en cours...' : 'Ajouter',
        leadingIcon: Icons.add_rounded,
        onTap: () => _addPrefix(currentOp, currentCountry),
        enabled: enabled,
        height: 45,
        style: GlassStyle.transparentAqua,
        effects: GlassEffects(
          bgGradient: GradientPresets.deepEmerald,
        ),
        showGlow: false,
        shape: GlassShapeType.squareRounded,
        useIconBubble: false,
        showTooltip: false,
        showSpinner: _addingPrefix,
        replaceIcon: true,
        spinnerPosition: SpinnerPosition.left,
        spinnerColor: Colors.white,
      );

      if (compact) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            input,
            const SizedBox(height: 10),
            button,
          ],
        );
      }

      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: input),
          const SizedBox(width: 12),
          button,
        ],
      );
    },
  );
}




  // ===========================================================================
  // ADD PREFIX ACTION
  // ===========================================================================

  Future<void> _addPrefix(
    PhoneOperator currentOp,
    PhoneCountry currentCountry,
  ) async {
    if (saving) return;

    final prefix = prefixTextController.text.trim();

    if (prefix.isEmpty) {
      widget.onToast?.call(
        title: 'Champ vide',
        message: 'Entrez un préfixe à ajouter',
        type: GlassToastType.warning,
        position: GlassToastPosition.topCenter,
      );
      return;
    }

    if (currentOp.prefixes.contains(prefix)) {
      widget.onToast?.call(
        title: 'Doublon',
        message: 'Le préfixe $prefix existe déjà pour ${currentOp.name}',
        type: GlassToastType.error,
        position: GlassToastPosition.topCenter,
      );
      return;
    }

    setState(() {
      _addingPrefix = true;
    });

    try {
      await controller.addPrefixToOperator(
        countryIso: currentCountry.isoCode,
        operatorId: currentOp.id,
        newPrefix: prefix,
      );

      if (!mounted) return;

      prefixTextController.clear();
      prefixFocusNode.requestFocus();

      widget.onChanged?.call();

      widget.onToast?.call(
        title: 'Ajouté',
        message: 'Préfixe $prefix ajouté à ${currentOp.name}',
        type: GlassToastType.success,
        position: GlassToastPosition.center,
        style: GlassStyle.solidAqua,
        backgroundColor: currentOp.color.withValues(alpha: 0.2),
      );
    } catch (e) {
      if (!mounted) return;

      widget.onToast?.call(
        title: 'Erreur',
        message: "Impossible d'ajouter le préfixe: $e",
        type: GlassToastType.error,
        position: GlassToastPosition.topCenter,
      );
    } finally {
      if (mounted) {
        setState(() {
          _addingPrefix = false;
        });
      }
    }
  }

  // ===========================================================================
  // PREFIX LIST
  // ===========================================================================

  Widget _buildPrefixesChips(
    PhoneOperator op,
    PhoneCountry currentCountry,
  ) {
    final freshOp = currentCountry.operatorsDetailed.firstWhere(
      (o) => o.id == op.id,
      orElse: () => op,
    );

    if (freshOp.prefixes.isEmpty) {
      return Text(
        'Aucun préfixe actif.',
        style: TextStyle(
          color: palette.textDisabled,
          fontSize: 13,
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: freshOp.prefixes.map((prefix) {
        final String removalKey = '${op.id}_$prefix';

        return _PrefixDeleteChip(
          key: ValueKey('prefix_chip_${op.id}_$prefix'),
          prefix: prefix,
          operator: op,
          palette: palette,
          enabled: !saving && !_removingPrefixes.contains(removalKey),
          onDelete: () => _removePrefix(
            op,
            currentCountry,
            prefix,
          ),
        );
      }).toList(),
    );
  }

  // ===========================================================================
  // REMOVE PREFIX
  // ===========================================================================

  Future<void> _removePrefix(
    PhoneOperator op,
    PhoneCountry currentCountry,
    String prefix,
  ) async {
    if (saving) return;

    final String removalKey = '${op.id}_$prefix';

    if (_removingPrefixes.contains(removalKey)) return;

    setState(() {
      _removingPrefixes.add(removalKey);
    });

    try {
      await controller.removePrefixFromOperator(
        countryIso: currentCountry.isoCode,
        operatorId: op.id,
        prefixToRemove: prefix,
      );

      if (!mounted) return;

      widget.onChanged?.call();

      widget.onToast?.call(
        title: 'Supprimé',
        message: 'Préfixe $prefix retiré de ${op.name}',
        type: GlassToastType.success,
        position: GlassToastPosition.center,
      );
    } catch (e) {
      if (!mounted) return;

      widget.onToast?.call(
        title: 'Erreur',
        message: "Impossible de supprimer le préfixe $prefix: $e",
        type: GlassToastType.error,
        position: GlassToastPosition.topCenter,
      );
    } finally {
      if (mounted) {
        setState(() {
          _removingPrefixes.remove(removalKey);
        });
      }
    }
  }
}

// =============================================================================
// PREFIX DELETE CHIP
// =============================================================================

class _PrefixDeleteChip extends StatelessWidget {
  final String prefix;
  final PhoneOperator operator;
  final GlassColorPalette palette;
  final bool enabled;
  final VoidCallback onDelete;

  const _PrefixDeleteChip({
    super.key,
    required this.prefix,
    required this.operator,
    required this.palette,
    required this.enabled,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onDelete : null,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          opacity: enabled ? 1.0 : 0.45,
          child: Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: palette.surface.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: operator.color.withValues(alpha: 0.25),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 14,
                    color: Colors.redAccent,
                  ),
                ),

                const SizedBox(width: 7),

                Text(
                  prefix,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

