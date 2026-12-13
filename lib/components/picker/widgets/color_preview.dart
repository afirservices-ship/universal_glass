import 'package:flutter/material.dart';

class ColorPreview extends StatelessWidget {
  const ColorPreview({
    super.key,
    required this.color,
    required this.format,
    required this.formattedValue,
  });
  final Color color;
  final String format;
  final String formattedValue;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isSmall = constraints.maxWidth < 340;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.045),
            borderRadius: BorderRadius.circular(12.0),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          padding: EdgeInsets.symmetric(horizontal: 10.0, vertical: isSmall? 10.0 : 8.0),
          child: isSmall
             ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36.0,
                          height: 36.0,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(9.0),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
                            boxShadow: [BoxShadow(color: color.withValues(alpha: 0.30), blurRadius: 10.0)],
                          ),
                        ),
                        const SizedBox(width: 10.0),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(format, style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 2),
                              Text(formattedValue, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w800), overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text('Couleur sélectionnée - sera appliquée à la palette.', style: TextStyle(color: Colors.white38, fontSize: 9.5)),
                  ],
                )
              : Row(
                  children: [
                    Container(
                      width: 40.0,
                      height: 40.0,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(9.0),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
                        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.30), blurRadius: 10.0)],
                      ),
                    ),
                    const SizedBox(width: 11.0),
                    const Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Couleur sélectionnée', style: TextStyle(color: Colors.white70, fontSize: 11.5, fontWeight: FontWeight.w500)),
                          SizedBox(height: 2.0),
                          Text('Cette couleur sera appliquée à la palette.', style: TextStyle(color: Colors.white38, fontSize: 9.5)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9.0, vertical: 6.0),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(7.0),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(formattedValue, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11.0, fontWeight: FontWeight.w700, letterSpacing: 0.4)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}