import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

enum ModalActionType { cancel, primary, secondary, danger }

class ModalFooterAction {
  final String label;
  final IconData icon;
  final ModalActionType type;
  final VoidCallback? onPressed;
  final bool enabled;
  final bool showSpinner;
  final bool closeOnPressed;

  const ModalFooterAction({
    required this.label,
    required this.icon,
    this.type = ModalActionType.secondary,
    this.onPressed,
    this.enabled = true,
    this.showSpinner = false,
    this.closeOnPressed = false,
  });

  // Factories intelligentes
  const ModalFooterAction.cancel({
    this.label = 'Annuler',
    this.icon = Icons.close_rounded,
    this.onPressed,
    this.enabled = true,
    this.closeOnPressed = true,
  }) : type = ModalActionType.cancel,
       showSpinner = false;

  const ModalFooterAction.save({
    this.label = 'Enregistrer',
    this.icon = Icons.check_rounded,
    this.onPressed,
    this.enabled = true,
    this.showSpinner = false,
  }) : type = ModalActionType.primary,
       closeOnPressed = false;

  const ModalFooterAction.delete({
    this.label = 'Supprimer',
    this.icon = Icons.delete_rounded,
    this.onPressed,
    this.enabled = true,
    this.showSpinner = false,
  }) : type = ModalActionType.danger,
       closeOnPressed = false;
}

class ModalActionsFooter extends StatelessWidget {
  final List<ModalFooterAction> actions;
  final Alignment alignment;
  final double spacing;

  const ModalActionsFooter({
    super.key,
    required this.actions,
    this.alignment = Alignment.centerRight,
    this.spacing = 12.0,
  });

  GlassStyle _styleFor(ModalActionType type) {
    switch (type) {
      case ModalActionType.primary:
        return GlassStyle.transparentAqua;
      case ModalActionType.danger:
        return GlassStyle.opaqueMat; // ou GlassStyle.danger si tu l'as
      case ModalActionType.cancel:
      case ModalActionType.secondary:
        return GlassStyle.opaqueMat;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassModalActions(
      spacing: spacing,
      runSpacing: 8.0,
      alignment: alignment,
      itemWidth: GlassGridItemWidth.equal,
      expandItems: false,
      children: actions.map((a) {
        return GlassActionButton(
          label: a.label,
          icon: Icon(a.icon),
          isPrimary: a.type == ModalActionType.primary,
          enabled: a.enabled,
          showSpinner: a.showSpinner,
          onPressed: a.enabled
              ? () {
                  if (a.closeOnPressed) {
                    Navigator.of(context).pop();
                  }
                  a.onPressed?.call();
                }
              : null,
          style: _styleFor(a.type),
          shape: GlassShapeType.pillHorizontal,
          borderRadius: 35.0,
          height: 46.0,
          width: a.type == ModalActionType.primary ? 180 : 160,
          fontSize: 14.0,
          useIconBubble: true,
          useTintedIcon: true,
          showGlow: a.type == ModalActionType.primary,
        );
      }).toList(),
    );
  }
}