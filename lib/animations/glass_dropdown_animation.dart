import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:universal_glass/enums/glass_enums.dart';

class GlassDropdownAnimation {
  static const Duration duration = Duration(milliseconds: 260);
  static const Duration reverseDuration = Duration(milliseconds: 180);
  static const Curve curve = Curves.easeOutCubic;
  static const Curve reverseCurve = Curves.easeInCubic;

  static Widget transition({
    required Animation<double> animation,
    required bool openUp,
    required Widget child,
    GlassDropdownAnimType animType = GlassDropdownAnimType.fadeScale,
  }) {
    final curved = CurvedAnimation(parent: animation, curve: curve, reverseCurve: reverseCurve);

    switch (animType) {
      case GlassDropdownAnimType.slideFade:
        return _slideFade(curved, openUp, child);
      case GlassDropdownAnimType.elastic:
        return _elastic(curved, openUp, child);
      case GlassDropdownAnimType.flip:
        return _flip(curved, openUp, child);
      case GlassDropdownAnimType.blurZoom:
        return _blurZoom(curved, openUp, child);
      case GlassDropdownAnimType.bounce:
        return _bounce(curved, openUp, child);
      case GlassDropdownAnimType.fadeScale:
        return _fadeScale(curved, openUp, child);
    }
  }
  // ... tes méthodes _fadeScale, _slideFade etc gardent pareil
  static Widget _fadeScale(Animation<double> curved, bool openUp, Widget child) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
          alignment: openUp ? Alignment.bottomCenter : Alignment.topCenter,
          child: SlideTransition(
            position: Tween<Offset>(begin: Offset(0, openUp ? 0.12 : -0.12), end: Offset.zero).animate(curved),
            child: child,
          ),
        ),
      ),
    );
  }
  static Widget _slideFade(Animation<double> curved, bool openUp, Widget child) {
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(begin: Offset(0, openUp ? 0.25 : -0.25), end: Offset.zero).animate(curved),
        child: child,
      ),
    );
  }
  static Widget _elastic(Animation<double> curved, bool openUp, Widget child) {
    final elastic = CurvedAnimation(parent: curved, curve: Curves.elasticOut, reverseCurve: Curves.easeInBack);
    return ScaleTransition(
      scale: Tween<double>(begin: 0.7, end: 1.0).animate(elastic),
      alignment: openUp ? Alignment.bottomCenter : Alignment.topCenter,
      child: FadeTransition(opacity: curved, child: child),
    );
  }
  static Widget _flip(Animation<double> curved, bool openUp, Widget child) {
    return AnimatedBuilder(
      animation: curved,
      builder: (_, _) {
        final angle = (1 - curved.value) * (openUp ? -0.25 : 0.25);
        return Transform(
          alignment: openUp ? Alignment.bottomCenter : Alignment.topCenter,
          transform: Matrix4.identity()..setEntry(3, 2, 0.001)..rotateX(angle),
          child: FadeTransition(opacity: curved, child: child),
        );
      },
    );
  }
  static Widget _blurZoom(Animation<double> curved, bool openUp, Widget child) {
    return AnimatedBuilder(
      animation: curved,
      builder: (_, _) {
        final blur = (1 - curved.value) * 8;
        return ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: FadeTransition(
            opacity: curved,
            child: ScaleTransition(scale: Tween<double>(begin: 1.1, end: 1.0).animate(curved), child: child),
          ),
        );
      },
    );
  }
  static Widget _bounce(Animation<double> curved, bool openUp, Widget child) {
    final bounce = CurvedAnimation(parent: curved, curve: Curves.bounceOut, reverseCurve: Curves.easeIn);
    return ScaleTransition(
      scale: Tween<double>(begin: 0.85, end: 1.0).animate(bounce),
      alignment: openUp ? Alignment.bottomCenter : Alignment.topCenter,
      child: FadeTransition(opacity: curved, child: child),
    );
  }
}