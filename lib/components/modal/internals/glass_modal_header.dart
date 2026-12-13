
import 'package:flutter/material.dart';

import 'package:universal_glass/core/layout/glass_layout_context.dart';
import 'package:universal_glass/core/layout/glass_layout_scope.dart';

class GlassModalHeader extends StatelessWidget {
  final double? height;
  final String? title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget>? trailingActions;
  final bool showCloseButton;
  final VoidCallback onClose;
  final GlassLayoutContext glass;
  final double opacity;
  final bool isDraggable;
  final ValueChanged<Offset>? onDragUpdate;

  final Color? backgroundColor;
  final Gradient? gradient;
  final BorderRadius? borderRadius;

  const GlassModalHeader({
    super.key,
    this.height,
    this.title,
    this.subtitle,
    this.leading,
    this.trailingActions,
    required this.showCloseButton,
    required this.onClose,
    required this.glass,
    this.opacity = 1.0,
    this.isDraggable = false,
    this.onDragUpdate,
    this.backgroundColor,
    this.gradient,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final bool isMobile = GlassLayoutScope.of(context).isMobile;
    final bool hasText = title != null || subtitle != null;

    // =========================================================================
    // DIMENSIONS
    // =========================================================================

    final double bubbleSize = isMobile ? 32.0 : 48.0;
    final double bubbleIconSize = isMobile ? 18.0 : 26.0;
    final double titleSize = isMobile ? 13.5 : 20.0;
    final double subtitleSize = isMobile ? 10.5 : 13.0;
    //final double horizontalPadding = isMobile ? 12.0 : 20.0;

    // =========================================================================
    // LEADING
    // =========================================================================

    final Widget leftBubble = leading != null
        ? Container(
            width: bubbleSize,
            height: bubbleSize,
            decoration: BoxDecoration(
              color: glass.palette.primary.withValues(
                alpha: 0.15,
              ),
              gradient: LinearGradient(
                colors: [
                  glass.palette.primary.withValues(
                    alpha: 0.25,
                  ),
                  glass.palette.primary.withValues(
                    alpha: 0.08,
                  ),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              border: Border.all(
                color: glass.palette.primary.withValues(
                  alpha: 0.20,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: glass.palette.primary.withValues(
                    alpha: 0.20,
                  ),
                  blurRadius: 12,
                ),
              ],
            ),
            alignment: Alignment.center,
            child: IconTheme(
              data: IconThemeData(
                color: glass.palette.primary,
                size: bubbleIconSize,
              ),
              child: leading!,
            ),
          )
        : const SizedBox.shrink();

    // =========================================================================
    // TITRE / SOUS-TITRE
    // =========================================================================

    final Widget centerTitle = hasText
        ? Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title != null)
                  Text(
                    title!,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: glass.palette.textPrimary,
                      fontSize: titleSize,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                      letterSpacing: -0.2,
                    ),
                  ),
                if (title != null && subtitle != null)
                  SizedBox(
                    height: isMobile ? 2.0 : 4.0,
                  ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    textAlign: TextAlign.center,
                    maxLines: isMobile ? 1 : 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: glass.palette.textSecondary,
                      fontSize: subtitleSize,
                      height: 1.3,
                    ),
                  ),
              ],
            ),
          )
        : const Spacer();

    // =========================================================================
    // ACTIONS DROITE
    // =========================================================================

    final List<Widget> rightActions = [
      ...?trailingActions,
      if (showCloseButton)
        IconButton(
          tooltip: 'Fermer',
          onPressed: onClose,
          visualDensity: VisualDensity.compact,
          style: IconButton.styleFrom(
            backgroundColor: glass.palette.textSecondary.withValues(
              alpha: 0.08,
            ),
            shape: const CircleBorder(),
            minimumSize: Size(
              isMobile ? 32.0 : 36.0,
              isMobile ? 32.0 : 36.0,
            ),
          ),
          icon: Icon(
            Icons.close_rounded,
            size: isMobile ? 16.0 : 18.0,
            color: glass.palette.textSecondary,
          ),
        ),
    ];

    // =========================================================================
    // HEADER ROW
    // =========================================================================

    final Widget headerRow = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (leading != null)
          leftBubble
        else
          SizedBox(
            width: isMobile ? 0.0 : 8.0,
          ),
        if (leading != null)
          SizedBox(
            width: isMobile ? 10.0 : 14.0,
          ),
        centerTitle,
        SizedBox(
          width: isMobile ? 8.0 : 12.0,
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: rightActions,
        ),
      ],
    );

    // =========================================================================
    // CONTENU DU HEADER
    // =========================================================================
    //
    // Le GestureDetector englobe maintenant toute la zone du header :
    //
    //   ┌─────────────────────────────────────────────┐
    //   │       drag handle                           │
    //   │   [icon]       TITLE       [actions]        │
    //   └─────────────────────────────────────────────┘
    //
    // Le déplacement réel reste géré par le parent via onDragUpdate.
    //
    // =========================================================================

    Widget content = Column(
      mainAxisSize: height != null
          ? MainAxisSize.max
          : MainAxisSize.min,
      mainAxisAlignment: height != null
          ? MainAxisAlignment.center
          : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isDraggable && !isMobile)
          Center(
            child: Container(
              width: 36.0,
              height: 4.0,
              margin: EdgeInsets.only(
                bottom: glass.spacing(12.0),
              ),
              decoration: BoxDecoration(
                color: glass.palette.textSecondary.withValues(
                  alpha: 0.35,
                ),
                borderRadius: BorderRadius.circular(100.0),
              ),
            ),
          ),
        headerRow,
      ],
    );

    // =========================================================================
    // DRAG
    // =========================================================================

    if (isDraggable) {
      content = MouseRegion(
        cursor: SystemMouseCursors.move,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanUpdate: onDragUpdate != null
              ? (details) {
                  onDragUpdate!(details.delta);
                }
              : null,
          child: content,
        ),
      );
    }

    // =========================================================================
    // RENDU
    // =========================================================================

    return Opacity(
      opacity: opacity.clamp(0.0, 1.0).toDouble(),
      child: Container(
        width: double.infinity,
        height: height,
        decoration: BoxDecoration(
          color: backgroundColor,
          gradient: gradient,
          borderRadius: borderRadius,
        ),
        alignment: height != null
            ? Alignment.center
            : null,
        child: content,
      ),
    );
  }
}
