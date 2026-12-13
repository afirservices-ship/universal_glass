import 'package:flutter/material.dart';
import 'package:universal_glass/components/welcome/glass_welcome_models.dart';
import 'package:universal_glass/core/layout/glass_layout_context.dart';

class GlassWelcomeContent extends StatelessWidget {
  const GlassWelcomeContent({
    super.key,
    required this.data,
    required this.glass,
    required this.accent,
    required this.compact,
  });

  final GlassWelcomeContentData data;
  final GlassLayoutContext glass;
  final Color accent;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (data.eyebrow != null) ...[
          _buildEyebrow(),
          SizedBox(height: glass.spacing(9.0)),
        ],
        Text(
          data.title,
          maxLines: compact ? 2 : 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white,
            fontSize: glass.fontSize(compact ? 19.0 : 23.0),
            fontWeight: FontWeight.w700,
            height: 1.15,
            letterSpacing: -0.2,
          ),
        ),
        if (data.description != null) ...[
          SizedBox(height: glass.spacing(9.0)),
          Text(
            data.description!,
            maxLines: compact ? 3 : 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.62),
              fontSize: glass.fontSize(13.0),
              height: 1.45,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildEyebrow() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: glass.size(6.0),
          height: glass.size(6.0),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: accent,
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.45),
                blurRadius: glass.size(8.0),
                spreadRadius: glass.size(1.0),
              ),
            ],
          ),
        ),
        SizedBox(width: glass.spacing(8.0)),
        Flexible(
          child: Text(
            data.eyebrow!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: accent,
              fontSize: glass.fontSize(11.0),
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2, // FIX: valeur fixe, pas glass.fontSize
            ),
          ),
        ),
      ],
    );
  }
}