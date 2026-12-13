import 'package:flutter/material.dart';

class GlassFormBody extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double opacity;
  const GlassFormBody({super.key, required this.child, this.padding = const EdgeInsets.all(24), this.opacity = 1.0});

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: SingleChildScrollView(
        padding: padding,
        physics: const BouncingScrollPhysics(),
        child: Opacity(opacity: opacity.clamp(0.0, 1.0), child: child),
      ),
    );
  }
}