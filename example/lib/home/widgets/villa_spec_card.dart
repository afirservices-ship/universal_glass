import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';
import 'package:universal_glass_example/models/villa_spec_model.dart';

/// ============================================================================
/// GLASS LUMINOUS SEPARATOR
/// ============================================================================
class GlassLuminousSeparator extends StatelessWidget {
  final Color? color;
  final double opacity;
  final double height;
  final double glowOpacity;
  final double glowBlur;
  final double glowSpread;
  final bool enableGlow;
  final bool enableGradient;
  final double centerStop;
  final double horizontalPadding;

  const GlassLuminousSeparator({
    super.key,
    this.color,
    this.opacity = 0.72,
    this.height = 1.0,
    this.glowOpacity = 0.28,
    this.glowBlur = 8.0,
    this.glowSpread = 0.0,
    this.enableGlow = true,
    this.enableGradient = true,
    this.centerStop = 0.50,
    this.horizontalPadding = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    final GlassLayoutContext? layout = GlassLayoutScope.maybeOf(context);
    final Color separatorColor = color?? layout?.palette.primaryForStyle(layout.theme.useAquaStyle)?? Theme.of(context).colorScheme.primary;
    final double safeOpacity = opacity.clamp(0.0, 1.0);
    final double safeGlowOpacity = glowOpacity.clamp(0.0, 1.0);
    final double safeCenterStop = centerStop.clamp(0.15, 0.85);
    final double verticalGlowPadding = enableGlow? (glowBlur + glowSpread) : 0.0;
    final double totalBoxHeight = height + verticalGlowPadding;

    return IgnorePointer(
      ignoring: true,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        child: SizedBox(
          height: totalBoxHeight,
          child: Center(
            child: SizedBox(
              height: height,
              width: double.infinity,
              child: RepaintBoundary(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: enableGradient? _buildGradient(separatorColor, safeOpacity, safeCenterStop) : null,
                    color: enableGradient? null : separatorColor.withValues(alpha: safeOpacity),
                    boxShadow: enableGlow? [BoxShadow(color: separatorColor.withValues(alpha: safeGlowOpacity), blurRadius: glowBlur, spreadRadius: glowSpread, blurStyle: BlurStyle.normal)] : null,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Gradient _buildGradient(Color color, double opacity, double centerStop) {
    final double sideStop = (centerStop * 0.36).clamp(0.01, 0.20);
    final double centerStart = (centerStop - 0.15).clamp(sideStop + 0.01, 0.49);
    final double centerEnd = (centerStop + 0.15).clamp(0.51, 1.0 - sideStop - 0.01);
    final double rightSideStop = 1.0 - sideStop;
    return LinearGradient(
      begin: Alignment.centerLeft, end: Alignment.centerRight,
      colors: <Color>[Colors.transparent, color.withValues(alpha: opacity * 0.18), color.withValues(alpha: opacity * 0.62), color.withValues(alpha: opacity), color.withValues(alpha: opacity * 0.62), color.withValues(alpha: opacity * 0.18), Colors.transparent],
      stops: <double>[0.0, sideStop, centerStart, centerStop, centerEnd, rightSideStop, 1.0],
    );
  }
}

class VillaSpecCard extends StatelessWidget {
  final VillaSpecModel data;
  final GlassControlTransform transform;
  final bool showImageSeparator;
  final int minLines;
  final int maxLines;
  final double imageHeight;
  final String? placeholderAsset;

  const VillaSpecCard({
    super.key,
    required this.data,
    this.transform = const GlassControlTransform.busseau(depth: 8, bevel: 4),
    this.showImageSeparator = false,
    this.minLines = 5,
    this.maxLines = 8,
    this.imageHeight = 120,
    this.placeholderAsset,
  });

  @override
  Widget build(BuildContext context) {
    final glass = GlassLayoutScope.of(context);
    return GlassCard(
      title: data.title,
      subtitle: data.subtitle,
      icon: data.icon,
      image: data.headerImage?.startsWith('assets/') == true? data.headerImage : null,
      imageWidget: data.headerImage?.startsWith('http') == true
        ? Image.network(data.headerImage!, fit: BoxFit.cover, errorBuilder: (_, _, _) => _GlassImagePlaceholder(height: 180, placeholderAsset: placeholderAsset))
          : null,
      borderRadius: glass.isSmallMobile? 16 : 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, c) {
              final w = c.maxWidth;
              int cols = 1;
              if (w >= 1100) { cols = 3; } else if (w >= 700) { cols = 2; }
              final effectiveCols = cols > data.types.length? data.types.length : cols;
              if (effectiveCols == 1) {
                return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (var i = 0; i < data.types.length; i++)...[
                    _VillaBlock(type: data.types[i], transform: transform, showImageSeparator: showImageSeparator, minLines: minLines, maxLines: maxLines, imageHeight: imageHeight, placeholderAsset: placeholderAsset),
                    if (i!= data.types.length - 1) SizedBox(height: glass.spacing(14)),
                  ]
                ]);
              }
              return Wrap(spacing: glass.spacing(14), runSpacing: glass.spacing(14), children: data.types.map((t) {
                final width = (w - glass.spacing(14) * (effectiveCols - 1)) / effectiveCols;
                return SizedBox(width: width, child: _VillaBlock(type: t, transform: transform, showImageSeparator: showImageSeparator, minLines: minLines, maxLines: maxLines, imageHeight: imageHeight, placeholderAsset: placeholderAsset));
              }).toList());
            },
          ),
          const _Divider(),
          _Section(icon: Icons.location_on_rounded, title: 'ZONES DISPONIBLES', transform: transform),
          SizedBox(height: GlassLayoutScope.of(context).spacing(10)),
          Wrap(spacing: 8, runSpacing: 8, children: data.zones.map((z) => _ZoneChip(label: z, transform: transform)).toList()),
          const _Divider(),
          _Section(icon: Icons.payments_rounded, title: 'CONDITIONS DE PAIEMENT', transform: transform),
          SizedBox(height: GlassLayoutScope.of(context).spacing(10)),
          Wrap(spacing: 8, runSpacing: 8, children: data.conditions.map((e) => _PayChip(condition: e, transform: transform)).toList()),
        ],
      ),
    );
  }
}

class _VillaBlock extends StatelessWidget {
  final VillaType type;
  final GlassControlTransform transform;
  final bool showImageSeparator;
  final int minLines;
  final int maxLines;
  final double imageHeight;
  final String? placeholderAsset;
  const _VillaBlock({required this.type, required this.transform, this.showImageSeparator = false, required this.minLines, required this.maxLines, required this.imageHeight, this.placeholderAsset});

  String _cleanPath(String? raw) { if (raw == null) { return ''; } return raw.replaceAll('asset:', '').replaceAll('url:', '').trim(); }
  bool _isNetwork(String? raw) { if (raw == null) { return false; } final p = raw.toLowerCase(); return p.startsWith('http') || p.startsWith('url:http'); }

  @override
  Widget build(BuildContext context) {
    final glass = GlassLayoutScope.of(context);
    final path = _cleanPath(type.image);
    final isNet = _isNetwork(type.image);
    final baseDecoration = BoxDecoration(color: Colors.white.withValues(alpha: 0.04), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withValues(alpha: 0.06)));
    final decorated = transform.decorate(baseDecoration, glass.palette.accent, Colors.white.withValues(alpha: 0.04));

    return Container(
      padding: EdgeInsets.all(glass.isSmallMobile? 12 : 14),
      decoration: decorated,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: path.isEmpty
            ? _GlassImagePlaceholder(height: imageHeight, placeholderAsset: placeholderAsset)
              : isNet
                ? Image.network(path, width: double.infinity, height: imageHeight, fit: BoxFit.cover, errorBuilder: (_, _, _) => _GlassImagePlaceholder(height: imageHeight, placeholderAsset: placeholderAsset))
                  : Image.asset(path, width: double.infinity, height: imageHeight, fit: BoxFit.cover, errorBuilder: (_, _, _) => _GlassImagePlaceholder(height: imageHeight, placeholderAsset: placeholderAsset)),
        ),
        if (showImageSeparator)...[const SizedBox(height: 10), GlassLuminousSeparator(color: glass.palette.accent, opacity: 0.6, height: 1.0, glowOpacity: 0.25, glowBlur: 6, centerStop: 0.5)],
        const SizedBox(height: 10),
        GlassText(type.label, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.8, color: glass.palette.accent),
        const SizedBox(height: 10),
        LayoutBuilder(builder: (context, c) {
          final isMobile = c.maxWidth < 360;
          if (isMobile) {
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _CheckLine(text: type.category, checked: type.isSocial, icon: type.isSocial? 'material:home' : null, isHeader: true, smallBubble: true, transform: transform),
              const SizedBox(height: 10),
              _InfoRow(label: 'Prix', value: type.prix.display, icon: Icons.payments_rounded, transform: transform),
              _InfoRow(label: 'Terrain', value: type.terrain, icon: Icons.landscape_rounded, transform: transform),
              _InfoRow(label: 'Bâti', value: type.bati, icon: Icons.home_work_rounded, transform: transform),
              const SizedBox(height: 14),
              _HeaderBubble(icon: Icons.list_alt_rounded, title: 'Composition :', transform: transform),
              const SizedBox(height: 6),
              _ScrollableCheckList(items: type.composition, minLines: minLines, maxLines: maxLines, transform: transform),
              const SizedBox(height: 12),
              _HeaderBubble(icon: Icons.construction_rounded, title: 'Finition :', transform: transform),
              const SizedBox(height: 6),
              _ScrollableCheckList(items: type.finition, minLines: minLines, maxLines: maxLines, transform: transform),
            ]);
          }
          return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _CheckLine(text: type.category, checked: type.isSocial, icon: type.isSocial? 'material:home' : null, isHeader: true, smallBubble: true, transform: transform),
              const SizedBox(height: 12),
              _InfoRow(label: 'Prix', value: type.prix.display, icon: Icons.payments_rounded, transform: transform),
              _InfoRow(label: 'Terrain', value: type.terrain, icon: Icons.landscape_rounded, transform: transform),
              _InfoRow(label: 'Bâti', value: type.bati, icon: Icons.home_work_rounded, transform: transform),
            ])),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _HeaderBubble(icon: Icons.list_alt_rounded, title: 'Composition :', transform: transform),
              const SizedBox(height: 8),
              _ScrollableCheckList(items: type.composition, minLines: minLines, maxLines: maxLines, transform: transform),
            ])),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _HeaderBubble(icon: Icons.construction_rounded, title: 'Finition :', transform: transform),
              const SizedBox(height: 8),
              _ScrollableCheckList(items: type.finition, minLines: minLines, maxLines: maxLines, transform: transform),
            ])),
          ]);
        }),
      ]),
    );
  }
}

/// PLACEHOLDER - jamais null
class _GlassImagePlaceholder extends StatelessWidget {
  final double height;
  final String? placeholderAsset;
  const _GlassImagePlaceholder({required this.height, this.placeholderAsset});

  @override
  Widget build(BuildContext context) {
    final glass = GlassLayoutScope.maybeOf(context);
    final accent = glass?.palette.accent?? Theme.of(context).colorScheme.primary;
    if (placeholderAsset!= null && placeholderAsset!.isNotEmpty) {
      return Image.asset(placeholderAsset!, width: double.infinity, height: height, fit: BoxFit.cover, errorBuilder: (_, _, _) => _FallbackPlaceholder(height: height, accent: accent));
    }
    return _FallbackPlaceholder(height: height, accent: accent);
  }
}

class _FallbackPlaceholder extends StatelessWidget {
  final double height;
  final Color accent;
  const _FallbackPlaceholder({required this.height, required this.accent});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.04), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white.withValues(alpha: 0.06))),
      alignment: Alignment.center,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.image_not_supported_rounded, size: 28, color: Colors.white.withValues(alpha: 0.25)),
        const SizedBox(height: 6),
        Text('Image non disponible', style: TextStyle(color: Colors.white.withValues(alpha: 0.35), fontSize: 10, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

class _ScrollableCheckList extends StatefulWidget {
  final List<SpecItem> items;
  final int minLines;
  final int maxLines;
  final GlassControlTransform transform;
  const _ScrollableCheckList({required this.items, required this.minLines, required this.maxLines, required this.transform});
  @override
  State<_ScrollableCheckList> createState() => _ScrollableCheckListState();
}

class _ScrollableCheckListState extends State<_ScrollableCheckList> {
  late final ScrollController _controller;
  @override
  void initState() { super.initState(); _controller = ScrollController(); }
  @override
  void dispose() { _controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    const double rowHeight = 34;
    final double minHeight = widget.minLines * rowHeight;
    final double maxHeight = widget.maxLines * rowHeight;
    final bool needScroll = widget.items.length > widget.maxLines;
    final list = Column(mainAxisSize: MainAxisSize.min, children: widget.items.map((e) => Padding(padding: const EdgeInsets.only(bottom: 8), child: _CheckLine(text: e.label, checked: e.checked, icon: e.icon, smallBubble: true, transform: widget.transform))).toList());
    if (!needScroll) { return ConstrainedBox(constraints: BoxConstraints(minHeight: minHeight, maxHeight: maxHeight), child: list); }
    return ConstrainedBox(constraints: BoxConstraints(minHeight: minHeight, maxHeight: maxHeight), child: RawScrollbar(controller: _controller, thumbVisibility: true, thickness: 2, radius: const Radius.circular(2), child: SingleChildScrollView(controller: _controller, physics: const BouncingScrollPhysics(), child: list)));
  }
}

class _HeaderBubble extends StatelessWidget {
  final IconData icon; final String title; final GlassControlTransform transform;
  const _HeaderBubble({required this.icon, required this.title, required this.transform});
  @override
  Widget build(BuildContext context) {
    final glass = GlassLayoutScope.of(context); final accent = glass.palette.accent;
    final base = BoxDecoration(color: accent.withValues(alpha: 0.15), shape: BoxShape.circle);
    return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [Container(width: 26, height: 26, decoration: transform.decorate(base, accent, accent.withValues(alpha: 0.15)), alignment: Alignment.center, child: Icon(icon, size: 12, color: accent)), const SizedBox(width: 8), GlassSubText(title, fontSize: 10, alpha: 0.7)]);
  }
}

class _InfoRow extends StatelessWidget {
  final String label; final String value; final IconData icon; final GlassControlTransform transform;
  const _InfoRow({required this.label, required this.value, required this.icon, required this.transform});
  @override
  Widget build(BuildContext context) {
    final glass = GlassLayoutScope.of(context); final accent = glass.palette.accent;
    final base = BoxDecoration(color: accent.withValues(alpha: 0.15), shape: BoxShape.circle);
    return Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [Container(width: 26, height: 26, decoration: transform.decorate(base, accent, accent.withValues(alpha: 0.15)), alignment: Alignment.center, child: Icon(icon, size: 12, color: accent)), const SizedBox(width: 6), Expanded(child: RichText(text: TextSpan(children: [TextSpan(text: '$label : ', style: TextStyle(color: Colors.white.withValues(alpha: 0.45), fontSize: 11, fontWeight: FontWeight.w600)), TextSpan(text: value, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700))])))]));
  }
}

class _CheckLine extends StatelessWidget {
  final String text;
  final bool checked;
  final String? icon;
  final bool smallBubble;
  final bool isHeader;
  final GlassControlTransform transform;

  const _CheckLine({
    required this.text,
    required this.checked,
    this.icon,
    this.smallBubble = false,
    this.isHeader = false,
    required this.transform,
  });

  @override
  Widget build(BuildContext context) {
    final glass = GlassLayoutScope.of(context);
    final Color accent = glass.palette.accent;

    // La couleur de la bulle dépend de l'état de validation.
    final Color bubbleColor = checked
        ? accent
        : Colors.white.withValues(alpha: 0.4);

    final BoxDecoration base = BoxDecoration(
      color: bubbleColor.withValues(alpha: 0.15),
      shape: BoxShape.circle,
    );

    // Les titres des catégories restent toujours blancs et gras.
    // Pour les lignes de composition et de finition, on conserve
    // la distinction visuelle entre les éléments cochés et non cochés.
    final Color textColor = isHeader
        ? Colors.white
        : Colors.white.withValues(alpha: checked ? 0.9 : 0.65);

    final FontWeight textWeight = isHeader
        ? FontWeight.w800
        : FontWeight.w400;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: transform.decorate(
            base,
            bubbleColor,
            bubbleColor.withValues(alpha: 0.15),
          ),
          alignment: Alignment.center,
          child: IconResolver.resolve(
            icon,
            size: 12,
            color: bubbleColor,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: textColor,
              fontSize: 11,
              fontWeight: textWeight,
            ),
          ),
        ),
      ],
    );
  }
}



/*
class _CheckLine extends StatelessWidget {
  final String text; final bool checked; final String? icon; final bool smallBubble; final bool isHeader; final GlassControlTransform transform;
  const _CheckLine({required this.text, required this.checked, this.icon, this.smallBubble = false, this.isHeader = false, required this.transform});
  @override
  Widget build(BuildContext context) {
    final glass = GlassLayoutScope.of(context); final Color accent = glass.palette.accent; final Color bubbleColor = checked? accent : Colors.white.withValues(alpha: 0.4);
    final base = BoxDecoration(color: bubbleColor.withValues(alpha: 0.15), shape: BoxShape.circle);
    return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [Container(width: 26, height: 26, decoration: transform.decorate(base, bubbleColor, bubbleColor.withValues(alpha: 0.15)), alignment: Alignment.center, child: IconResolver.resolve(icon, size: 12, color: bubbleColor)), const SizedBox(width: 6), Expanded(child: Text(text, style: TextStyle(color: Colors.white.withValues(alpha: checked? 0.9 : 0.65), fontSize: 11, fontWeight: isHeader? FontWeight.w800 : FontWeight.w400)))]);
  }
}
*/
class _Divider extends StatelessWidget { const _Divider(); @override Widget build(BuildContext context) { final glass = GlassLayoutScope.of(context); return Padding(padding: EdgeInsets.symmetric(vertical: glass.spacing(14)), child: Divider(color: Colors.white.withValues(alpha: 0.08), height: 1)); } }

class _Section extends StatelessWidget {
  final IconData icon; final String title; final GlassControlTransform transform;
  const _Section({required this.icon, required this.title, required this.transform});
  @override
  Widget build(BuildContext context) { final glass = GlassLayoutScope.of(context); final accent = glass.palette.accent; final base = BoxDecoration(color: accent.withValues(alpha: 0.15), shape: BoxShape.circle); return Row(children: [Container(width: 32, height: 32, decoration: transform.decorate(base, accent, accent.withValues(alpha: 0.15)), alignment: Alignment.center, child: Icon(icon, size: 16, color: accent)), const SizedBox(width: 8), GlassText(title, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.0, color: accent)]); }
}

class _ZoneChip extends StatelessWidget {
  final String label; final GlassControlTransform transform; const _ZoneChip({required this.label, required this.transform});
  @override Widget build(BuildContext context) { final glass = GlassLayoutScope.of(context); final base = BoxDecoration(color: Colors.white.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withValues(alpha: 0.08))); return Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: transform.decorate(base, glass.palette.accent, Colors.white), child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.check_box_outline_blank_rounded, size: 12, color: Colors.white.withValues(alpha: 0.4)), const SizedBox(width: 5), Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 10, fontWeight: FontWeight.w600))])); }
}

class _PayChip extends StatelessWidget {
  final PayCondition condition; final GlassControlTransform transform; const _PayChip({required this.condition, required this.transform});
  @override Widget build(BuildContext context) { const accent = Color(0xFF4DD0E1); final base = BoxDecoration(color: accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)); return Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7), decoration: transform.decorate(base, accent, accent), child: Row(mainAxisSize: MainAxisSize.min, children: [Container(width: 24, height: 24, decoration: BoxDecoration(color: accent.withValues(alpha: 0.15), shape: BoxShape.circle), alignment: Alignment.center, child: IconResolver.resolve(condition.icon, size: 12, color: accent)), const SizedBox(width: 6), Text(condition.label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600))])); }
}