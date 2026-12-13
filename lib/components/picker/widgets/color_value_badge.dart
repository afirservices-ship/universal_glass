import 'package:flutter/material.dart';

class ColorValueBadge extends StatelessWidget {
  const ColorValueBadge({super.key, required this.color, required this.value, required this.format});
  final Color color;
  final String value;
  final String format;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48.0,
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.045), borderRadius: BorderRadius.circular(11.0), border: Border.all(color: Colors.white.withValues(alpha: 0.09))),
      child: Row(
        children: [
          Container(width: 28.0, height: 28.0, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(7.0), border: Border.all(color: Colors.white.withValues(alpha: 0.35)), boxShadow: [BoxShadow(color: color.withValues(alpha: 0.25), blurRadius: 8.0)])),
          const SizedBox(width: 9.0),
          Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [Text(format, style: const TextStyle(color: Colors.white54, fontSize: 9.5, fontWeight: FontWeight.w600, letterSpacing: 0.5)), const SizedBox(height: 1.0), Text(value, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11.0, fontWeight: FontWeight.w700, letterSpacing: 0.3))])),
        ],
      ),
    );
  }
}