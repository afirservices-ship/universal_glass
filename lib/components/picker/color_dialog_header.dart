import 'package:flutter/material.dart';

class ColorDialogHeader extends StatelessWidget {
  final Color color;
  final VoidCallback onClose;
  const ColorDialogHeader({super.key, required this.color, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20.0, 18.0, 14.0, 16.0),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(11.0),
              border: Border.all(color: color.withValues(alpha: 0.60)),
              boxShadow: [BoxShadow(color: color.withValues(alpha: 0.20), blurRadius: 12.0)],
            ),
            child: Icon(Icons.color_lens_rounded, size: 21.0, color: color),
          ),
          const SizedBox(width: 12.0),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Choisir une couleur', style: TextStyle(color: Colors.white, fontSize: 17.0, fontWeight: FontWeight.w700)),
                SizedBox(height: 3.0),
                Text('Personnalisez la couleur de cette palette.', style: TextStyle(color: Colors.white54, fontSize: 11.5, height: 1.3)),
              ],
            ),
          ),
          IconButton(tooltip: 'Fermer', onPressed: onClose, icon: const Icon(Icons.close_rounded, size: 20.0), color: Colors.white60),
        ],
      ),
    );
  }
}