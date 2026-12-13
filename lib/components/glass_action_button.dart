import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:universal_glass/components/glass_button.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/provider/glass_theme_provider.dart';
import 'package:universal_glass/provider/glass_theme_state.dart';
import 'package:universal_glass/theme/glass_color_palette.dart';
import 'package:universal_glass/theme/glass_effects.dart';

/// ============================================================================
/// GLASS ACTION BUTTON
/// ============================================================================
///
/// Implémentation commune du bouton utilisé par les actions Glass.
///
/// Cette classe centralise le rendu [GlassButton] afin que les actions des
/// formulaires, modals et dialogs utilisent exactement le même comportement.
///
/// --------------------------------------------------------------------------
/// RESPONSABILITÉS
/// --------------------------------------------------------------------------
///
/// Cette classe gère :
///
/// - le rendu du [GlassButton] ;
/// - le style primary / normal ;
/// - le style destructive ;
/// - les couleurs ;
/// - les effets ;
/// - l'état enabled ;
/// - l'icône ;
/// - les dimensions naturelles de l'action ;
/// - les paramètres avancés de [GlassButton].
///
/// La disposition responsive n'est pas gérée ici.
///
/// Elle est assurée par le composant parent :
///
/// - [GlassModal] ;
/// - [GlassFormActions] ;
/// - ou tout autre conteneur d'actions.
///
/// --------------------------------------------------------------------------
/// LARGEUR NATURELLE
/// --------------------------------------------------------------------------
///
/// Lorsque [width] n'est pas fourni, la largeur du bouton est calculée à
/// partir du contenu réel.
///
/// Le calcul tient compte de la logique interne de [GlassButton] :
///
/// - largeur du texte ;
/// - réserve de l'icône ;
/// - espace entre l'icône et le texte ;
/// - padding horizontal.
///
/// [GlassButton] conserve le texte centré géométriquement. Lorsqu'une icône
/// latérale est présente, il réserve donc la zone de l'icône des deux côtés.
///
/// Aucun [IntrinsicWidth] n'est utilisé.
class GlassActionButton extends ConsumerWidget {
  // ==========================================================================
  // CONTENU
  // ==========================================================================

  /// Widget personnalisé remplaçant le contenu dynamique de [GlassButton].
  final Widget? child;

  /// Texte principal du bouton.
  final String label;

  /// Callback principal de l'action.
  final VoidCallback? onPressed;

  /// Icône principale du bouton.
  final Widget? icon;

  /// Icône sous forme de [IconData].
  ///
  /// Si [icon] est un [Icon], celui-ci est automatiquement extrait.
  final IconData? leadingIcon;

  // ==========================================================================
  // STYLE ACTION
  // ==========================================================================

  /// Indique que le bouton représente l'action principale.
  final bool isPrimary;

  /// Indique que le bouton représente une action destructive.
  final bool isDestructive;

  /// Active ou désactive l'action.
  final bool enabled;

  /// Couleur principale explicitement fournie.
  final Color? color;

  /// Style Glass explicitement fourni.
  ///
  /// Lorsque null, [isPrimary] détermine automatiquement le style.
  final GlassStyle? style;

  /// Forme du bouton.
  final GlassShapeType shape;

  /// Rayon de bordure.
  final double borderRadius;

  /// Effets Glass personnalisés.
  ///
  /// Lorsque null, les effets sont générés automatiquement selon
  /// [isPrimary] et [isDestructive].
  final GlassEffects? effects;

  // ==========================================================================
  // DIMENSIONS
  // ==========================================================================

  /// Largeur explicite.
  ///
  /// Lorsque null, la largeur naturelle est calculée automatiquement.
  final double? width;

  /// Hauteur du bouton.
  final double height;

  // ==========================================================================
  // TEXTE
  // ==========================================================================

  /// Taille de police.
  final double? fontSize;

  /// Style complet du texte.
  ///
  /// Prioritaire sur [textColor] et [fontSize].
  final TextStyle? textStyle;

  /// Couleur du texte.
  final Color? textColor;

  // ==========================================================================
  // ICÔNE
  // ==========================================================================

  /// Couleur de l'icône.
  final Color? leadingIconColor;

  /// Ancien système de dimensionnement de l'icône.
  final double leadingIconScale;

  /// Indique si l'icône est active.
  final bool leadingIconIsActive;

  /// Callback spécifique à l'icône.
  final VoidCallback? onLeadingIconTap;

  /// Position de l'icône.
  final GlassButtonIconPosition iconPosition;

  /// Ratio de la hauteur du bouton utilisé pour calculer la bubble.
  final double bubbleRatio;

  /// Ratio de la bubble utilisé pour calculer l'icône.
  final double iconRatio;

  /// Active la bubble d'icône.
  final bool useIconBubble;

  /// Active le glow de la bubble.
  final bool showGlow;

  /// Couleur du glow.
  final Color? glowColor;

  /// Utilise la teinte Glass pour l'icône lorsqu'aucune couleur n'est fournie.
  final bool useTintedIcon;

  // ==========================================================================
  // SPINNER
  // ==========================================================================

  /// Affiche un spinner.
  final bool showSpinner;

  /// Remplace l'icône par le spinner.
  final bool replaceIcon;

  /// Position du spinner.
  final SpinnerPosition spinnerPosition;

  /// Couleur du spinner.
  final Color? spinnerColor;

  // ==========================================================================
  // SOUS-LABEL
  // ==========================================================================

  /// Texte secondaire affiché sous le bouton.
  final String? subLabel;

  /// Style du sous-label.
  final TextStyle? subLabelStyle;

  /// Espacement entre le bouton et le sous-label.
  final double subLabelSpacing;

  // ==========================================================================
  // MODE ICÔNE
  // ==========================================================================

  /// Affiche uniquement l'icône.
  final bool onlyIcon;

  // ==========================================================================
  // CONSTRUCTEUR
  // ==========================================================================

  const GlassActionButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.child,
    this.leadingIcon,
    this.isPrimary = false,
    this.isDestructive = false,
    this.enabled = true,
    this.color,
    this.style,
    this.shape = GlassShapeType.pillHorizontal,
    this.borderRadius = 35.0,
    this.effects,
    this.width,
    this.height = 46.0,
    this.fontSize = 14.0,
    this.textStyle,
    this.textColor,
    this.leadingIconColor,
    this.leadingIconScale = 42.0,
    this.leadingIconIsActive = false,
    this.onLeadingIconTap,
    this.iconPosition = GlassButtonIconPosition.left,
    this.bubbleRatio = 0.60,
    this.iconRatio = 0.66,
    this.useIconBubble = true,
    this.showGlow = true,
    this.glowColor,
    this.useTintedIcon = true,
    this.showSpinner = false,
    this.replaceIcon = false,
    this.spinnerPosition = SpinnerPosition.left,
    this.spinnerColor,
    this.subLabel,
    this.subLabelStyle,
    this.subLabelSpacing = 6.0,
    this.onlyIcon = false,
  });

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GlassThemeState theme = ref.watch(glassThemeProvider);
    final GlassColorPalette palette = theme.palette;

    final Color foregroundColor = _resolveForegroundColor(palette: palette);

    final GlassStyle resolvedStyle =
        style ??
        (isPrimary ? GlassStyle.transparentAqua : GlassStyle.opaqueMat);

    final IconData? resolvedIcon = leadingIcon ?? _extractIconData(icon);

    final double resolvedWidth =
        width ??
        _resolveNaturalWidth(context: context, leadingIcon: resolvedIcon);

    final Color resolvedTextColor = textColor ?? foregroundColor;

    final Color resolvedIconColor = leadingIconColor ?? foregroundColor;

    final Color resolvedSpinnerColor = spinnerColor ?? foregroundColor;

    return GlassButton(
      // ----------------------------------------------------------------------
      // CONTENU
      // ----------------------------------------------------------------------

      // ignore: sort_child_properties_last
      child: child,
      label: label,
      leadingIcon: resolvedIcon,

      // ----------------------------------------------------------------------
      // ACTION
      // ----------------------------------------------------------------------
      onTap: enabled && onPressed != null ? onPressed! : () {},

      enabled: enabled && onPressed != null,

      // ----------------------------------------------------------------------
      // APPARENCE
      // ----------------------------------------------------------------------
      effects: effects ?? _buildEffects(),
      shape: shape,
      style: resolvedStyle,
      borderRadius: borderRadius,

      // ----------------------------------------------------------------------
      // DIMENSIONS
      // ----------------------------------------------------------------------
      width: resolvedWidth,
      height: height,

      // ----------------------------------------------------------------------
      // TEXTE
      // ----------------------------------------------------------------------
      fontSize: fontSize,
      textStyle: textStyle,
      textColor: resolvedTextColor,

      // ----------------------------------------------------------------------
      // ICÔNE
      // ----------------------------------------------------------------------
      leadingIconColor: resolvedIconColor,
      leadingIconScale: leadingIconScale,
      leadingIconIsActive: leadingIconIsActive,
      onLeadingIconTap: onLeadingIconTap,
      iconPosition: iconPosition,
      bubbleRatio: bubbleRatio,
      iconRatio: iconRatio,
      useIconBubble: useIconBubble,
      showGlow: showGlow,
      glowColor: glowColor,
      useTintedIcon: useTintedIcon,

      // ----------------------------------------------------------------------
      // SPINNER
      // ----------------------------------------------------------------------
      showSpinner: showSpinner,
      replaceIcon: replaceIcon,
      spinnerPosition: spinnerPosition,
      spinnerColor: resolvedSpinnerColor,

      // ----------------------------------------------------------------------
      // SOUS-LABEL
      // ----------------------------------------------------------------------
      subLabel: subLabel,
      subLabelStyle: subLabelStyle,
      subLabelSpacing: subLabelSpacing,

      // ----------------------------------------------------------------------
      // MODE ICÔNE
      // ----------------------------------------------------------------------
      onlyIcon: onlyIcon,
    );
  }

  // ==========================================================================
  // LARGEUR NATURELLE
  // ==========================================================================

  /// Calcule la largeur minimale nécessaire pour afficher correctement
  /// l'action sans dépendre des contraintes horizontales du parent.
  ///
  /// Le calcul reproduit volontairement la logique de [GlassButton].
  double _resolveNaturalWidth({
    required BuildContext context,
    required IconData? leadingIcon,
  }) {
    const double horizontalPadding = 12.0;
    const double iconSpacing = 8.0;

    final double effectiveHeight = height.isFinite && height > 0.0
        ? height
        : 46.0;

    final double effectiveBubbleRatio =
        bubbleRatio.isFinite && bubbleRatio > 0.0 ? bubbleRatio : 0.60;

    final TextStyle effectiveTextStyle =
        textStyle ??
        TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: fontSize ?? 14.0,
          letterSpacing: 0.2,
        );

    final TextPainter painter = TextPainter(
      text: TextSpan(text: label, style: effectiveTextStyle),
      textDirection: Directionality.of(context),
      maxLines: 1,
    )..layout();

    double resolvedWidth = painter.width;

    // ------------------------------------------------------------------------
    // ICÔNE
    // ------------------------------------------------------------------------
    //
    // GlassButton réserve une zone symétrique autour du texte lorsque l'icône
    // est placée à gauche ou à droite.
    //
    // [réserve] [texte centré] [réserve]
    //
    // Il faut donc compter cette réserve deux fois.

    final bool hasLateralIcon =
        leadingIcon != null &&
        (iconPosition == GlassButtonIconPosition.left ||
            iconPosition == GlassButtonIconPosition.right);

    if (hasLateralIcon) {
      final double bubbleSize = effectiveHeight * effectiveBubbleRatio;

      final double sideReservation = bubbleSize + iconSpacing;

      resolvedWidth += sideReservation * 2;
    }

    // ------------------------------------------------------------------------
    // PADDING HORIZONTAL
    // ------------------------------------------------------------------------

    if (shape != GlassShapeType.circle &&
        shape != GlassShapeType.capsuleVertical) {
      resolvedWidth += horizontalPadding * 2;
    }

    // ------------------------------------------------------------------------
    // SÉCURITÉ
    // ------------------------------------------------------------------------

    return resolvedWidth.clamp(1.0, double.infinity).toDouble();
  }

  // ==========================================================================
  // EFFECTS
  // ==========================================================================

  GlassEffects _buildEffects() {
    const List<Color> transparentGradient = <Color>[
      Colors.transparent,
      Colors.transparent,
    ];

    if (isDestructive) {
      return const GlassEffects(
        bgGradient: transparentGradient,
        borderGradient: transparentGradient,
        blur: 10,
        bgBlur: 10,
        borderOpacity: 0.24,
        borderWidth: 0.8,
        shadowOpacity: 0.12,
        shadowBlur: 8,
        shadowOffsetY: 3,
      );
    }

    return GlassEffects(
      bgGradient: transparentGradient,
      borderGradient: transparentGradient,
      blur: 10,
      bgBlur: 10,
      borderOpacity: isPrimary ? 0.24 : 0.16,
      borderWidth: 0.8,
      shadowOpacity: isPrimary ? 0.16 : 0.10,
      shadowBlur: 8,
      shadowOffsetY: 3,
    );
  }

  // ==========================================================================
  // FOREGROUND COLOR
  // ==========================================================================

  Color _resolveForegroundColor({required GlassColorPalette palette}) {
    if (!enabled) {
      return palette.textSecondary.withValues(alpha: 0.45);
    }

    if (color != null) {
      return color!;
    }

    if (isDestructive) {
      return palette.error;
    }

    return palette.textPrimary;
  }

  // ==========================================================================
  // ICON
  // ==========================================================================

  IconData? _extractIconData(Widget? widget) {
    if (widget is Icon) {
      return widget.icon;
    }

    return null;
  }
}
