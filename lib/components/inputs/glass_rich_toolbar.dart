import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_glass/components/tooltip/glass_balloon_wrapper.dart';
import 'package:universal_glass/enums/glass_enums.dart';
import 'package:universal_glass/provider/glass_theme_provider.dart';
import 'package:universal_glass/utils/glass_control_transform.dart';
import 'fieldoutlined/glass_rich_controller.dart';

class GlassRichToolbar extends ConsumerStatefulWidget {
  final GlassRichController controller;
  final VoidCallback onChanged;
  final GlassControlTransform? transform;

  const GlassRichToolbar({super.key, required this.controller, required this.onChanged, this.transform});

  @override
  ConsumerState<GlassRichToolbar> createState() => _GlassRichToolbarState();
}

class _GlassRichToolbarState extends ConsumerState<GlassRichToolbar> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(glassThemeProvider);
    final baseTransform = widget.transform ?? theme.defaultTransform;
    final activeTransform = baseTransform.copyWithPressed(_isPressed);

    final baseDeco = BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white12));
    final deco = activeTransform.decorate(baseDeco, Colors.cyanAccent, Colors.white.withValues(alpha: 0.08));

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyB, control: true): () => _do(GlassRichType.bold),
        const SingleActivator(LogicalKeyboardKey.keyI, control: true): () => _do(GlassRichType.italic),
        const SingleActivator(LogicalKeyboardKey.keyU, control: true): () => _do(GlassRichType.underline),
        const SingleActivator(LogicalKeyboardKey.keyB, control: true, shift: true): () => _do(GlassRichType.strike),
        const SingleActivator(LogicalKeyboardKey.keyL, control: true): () => _insert('• '),
        const SingleActivator(LogicalKeyboardKey.keyK, control: true, shift: true): () => _clearAll(),
      },
      child: Focus(
        canRequestFocus: false, skipTraversal: true,
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) => Listener(
            onPointerDown: (_) => setState(() => _isPressed = true),
            onPointerUp: (_) => setState(() => _isPressed = false),
            onPointerCancel: (_) => setState(() => _isPressed = false),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: deco.copyWith(borderRadius: BorderRadius.circular(12)),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  _ToolbarBtn(icon: Icons.format_bold, onTap: () => _do(GlassRichType.bold), type: GlassRichType.bold, controller: widget.controller, tooltip: 'Gras', tooltipBody: 'Gras (Ctrl+B)'),
                  _ToolbarBtn(icon: Icons.format_italic, onTap: () => _do(GlassRichType.italic), type: GlassRichType.italic, controller: widget.controller, tooltip: 'Italique', tooltipBody: 'Italique (Ctrl+I)'),
                  _ToolbarBtn(icon: Icons.format_underlined, onTap: () => _do(GlassRichType.underline), type: GlassRichType.underline, controller: widget.controller, tooltip: 'Souligné', tooltipBody: 'Souligner (Ctrl+U)'),
                  _ToolbarBtn(icon: Icons.strikethrough_s, onTap: () => _do(GlassRichType.strike), type: GlassRichType.strike, controller: widget.controller, tooltip: 'Barré', tooltipBody: 'Barrer (Ctrl+Shift+B)'),
                  _ToolbarBtn(icon: Icons.format_color_text, onTap: () => _pickColor(context), type: GlassRichType.color, controller: widget.controller, tooltip: 'Couleur', tooltipBody: 'Couleur texte'),
                  _ToolbarBtn(icon: Icons.border_color, onTap: () => _pickHighlight(context), type: GlassRichType.highlight, controller: widget.controller, tooltip: 'Surlignage', tooltipBody: 'Surlignage'),
                  _ToolbarBtn(icon: Icons.format_list_bulleted, onTap: () => _insert('• '), type: null, controller: widget.controller, tooltip: 'Puces', tooltipBody: 'Puces (Ctrl+L)'),
                  const VerticalDivider(color: Colors.white24, width: 12, thickness: 1),
                  _ToolbarBtn(icon: Icons.format_clear, onTap: _clearAll, type: null, controller: widget.controller, tooltip: 'Effacer', tooltipBody: 'Effacer (Ctrl+Shift+K)', isClearBtn: true),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _do(GlassRichType t) { try { widget.controller.apply(t); widget.onChanged(); } catch(_){} }
  void _clearAll() { try { widget.controller.clearSelectionStyles(); widget.onChanged(); } catch(_){} }
  void _insert(String txt) {
    final sel = widget.controller.selection; final full = widget.controller.text;
    int s,e; if(!sel.isValid||sel.start<0){ s=full.length; e=full.length; } else { s=sel.start.clamp(0,full.length); e=sel.end.clamp(0,full.length); if(s>e){ final tmp=s; s=e; e=tmp; } }
    final nt = full.replaceRange(s,e,txt); widget.controller.text = nt; widget.controller.selection = TextSelection.collapsed(offset: (s+txt.length).clamp(0,nt.length)); widget.onChanged();
  }
  Future<void> _pickColor(BuildContext c) async { final col = await _showColors(c); if(col!=null){ widget.controller.currentColor=col; widget.controller.apply(GlassRichType.color,color:col); widget.onChanged(); } }
  Future<void> _pickHighlight(BuildContext c) async { final col = await _showColors(c); if(col!=null){ widget.controller.apply(GlassRichType.highlight,color:col); widget.onChanged(); } }
  Future<Color?> _showColors(BuildContext context) => showDialog<Color>(context: context, builder: (d) => AlertDialog(backgroundColor: const Color(0xFF1E1E1E), content: Wrap(spacing: 10, runSpacing: 10, children: [Colors.white, Colors.redAccent, Colors.blueAccent, Colors.greenAccent, Colors.yellowAccent, Colors.orangeAccent, Colors.purpleAccent].map((co) => GestureDetector(onTap: ()=>Navigator.pop(d,co), child: CircleAvatar(backgroundColor: co, radius: 18))).toList())));
}

// BOUTON DYNAMIQUE COMME TA SURFACE
class _ToolbarBtn extends ConsumerStatefulWidget {
  final IconData icon; final VoidCallback onTap; final GlassRichType? type; final GlassRichController controller;
  final String tooltip; final String? tooltipBody; final bool isClearBtn;
  const _ToolbarBtn({required this.icon, required this.onTap, required this.type, required this.controller, required this.tooltip, this.tooltipBody, this.isClearBtn=false});

  @override
  ConsumerState<_ToolbarBtn> createState() => _ToolbarBtnState();
}

class _ToolbarBtnState extends ConsumerState<_ToolbarBtn> {
  bool _hover=false; bool _pressed=false;

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(glassThemeProvider);
    final isActive = widget.type!=null && widget.controller.activeTypingStyles.contains(widget.type);
    
    // utilise le defaultTransform global, comme ta surface
    final GlassControlTransform base = theme.defaultTransform;
    final GlassControlTransform active = base.copyWithPressed(_pressed).copyWith(
      relief: isActive ? GlassRelief.pressed : base.relief,
    );

    final baseDeco = BoxDecoration(
      color: isActive? Colors.blueAccent.withValues(alpha: 0.3) : Colors.white10,
      borderRadius: BorderRadius.circular(8),
      border: isActive? Border.all(color: Colors.blueAccent, width: 1) : null,
    );

    final deco = active.decorate(baseDeco, isActive? Colors.blueAccent : Colors.cyanAccent, Colors.white10);

    final btn = MouseRegion(
      onEnter: (_) => setState(()=>_hover=true),
      onExit: (_) => setState(()=>_hover=false),
      child: Listener(
        onPointerDown: (_) => setState(()=>_pressed=true),
        onPointerUp: (_) => setState(()=>_pressed=false),
        onPointerCancel: (_) => setState(()=>_pressed=false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.all(8),
          decoration: deco.copyWith(borderRadius: BorderRadius.circular(8)),
          transform: Matrix4.identity()..scale(_hover && !_pressed ? 1.05 : 1.0),
          child: Icon(widget.icon, size: 18, color: widget.isClearBtn? Colors.redAccent : (isActive? Colors.white : Colors.white70)),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: GlassBalloonWrapper(
        title: widget.tooltip, body: widget.tooltipBody??widget.tooltip,
        iconType: widget.isClearBtn? GlassTooltipIcon.warn : GlassTooltipIcon.info,
        position: GlassTooltipPosition.top, width: 220, arrowOffset: 14, arrowWidth: 10, arrowHeight: 8,
        borderRadius: 8, backgroundColor: const Color(0xFFFFFFE1), borderColor: Colors.black87, borderWidth: 1,
        titleColor: Colors.black, bodyColor: Colors.black87,
        hoverDelay: const Duration(milliseconds: 300), visibleDuration: const Duration(seconds: 4),
        child: InkWell(onTap: widget.onTap, borderRadius: BorderRadius.circular(8), child: btn),
      ),
    );
  }
}