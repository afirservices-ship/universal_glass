// src/theme/glass_footer_colors.dart
import 'package:flutter/material.dart';

abstract class GlassFooterColors {
  static const light = Color(0xFFE9EDF2);
  static const offWhite = Color(0xFFBBB7AC);
  static const navy = Color(0xFF14213D);
  static const dark = Color(0xFF20252B);

  static const Map<String, Color> all = {
    'light': light,
    'offWhite': offWhite,
    'navy': navy,
    'dark': dark,
  };
}

enum GlassFormFooterColor { light, offWhite, navy, dark }
enum GlassModalFooterColor { light, offWhite, navy, dark }
enum AfirModalFooterColor { light, offWhite, navy, dark }
enum GlassWizardFooterColor { light, offWhite, navy, dark }
enum GlassFooterColor { light, offWhite, navy, dark }

extension GlassFormFooterColorX on GlassFormFooterColor {
  Color get color {
    switch (this) {
      case GlassFormFooterColor.light: return GlassFooterColors.light;
      case GlassFormFooterColor.offWhite: return GlassFooterColors.offWhite;
      case GlassFormFooterColor.navy: return GlassFooterColors.navy;
      case GlassFormFooterColor.dark: return GlassFooterColors.dark;
    }
  }
}

extension GlassModalFooterColorX on GlassModalFooterColor {
  Color get color {
    switch (this) {
      case GlassModalFooterColor.light: return GlassFooterColors.light;
      case GlassModalFooterColor.offWhite: return GlassFooterColors.offWhite;
      case GlassModalFooterColor.navy: return GlassFooterColors.navy;
      case GlassModalFooterColor.dark: return GlassFooterColors.dark;
    }
  }
}

extension AfirModalFooterColorX on AfirModalFooterColor {
  Color get color {
    switch (this) {
      case AfirModalFooterColor.light: return GlassFooterColors.light;
      case AfirModalFooterColor.offWhite: return GlassFooterColors.offWhite;
      case AfirModalFooterColor.navy: return GlassFooterColors.navy;
      case AfirModalFooterColor.dark: return GlassFooterColors.dark;
    }
  }
}

extension GlassWizardFooterColorX on GlassWizardFooterColor {
  Color get color {
    switch (this) {
      case GlassWizardFooterColor.light: return GlassFooterColors.light;
      case GlassWizardFooterColor.offWhite: return GlassFooterColors.offWhite;
      case GlassWizardFooterColor.navy: return GlassFooterColors.navy;
      case GlassWizardFooterColor.dark: return GlassFooterColors.dark;
    }
  }
}

extension GlassFooterColorX on GlassFooterColor {
  Color get color {
    switch (this) {
      case GlassFooterColor.light: return GlassFooterColors.light;
      case GlassFooterColor.offWhite: return GlassFooterColors.offWhite;
      case GlassFooterColor.navy: return GlassFooterColors.navy;
      case GlassFooterColor.dark: return GlassFooterColors.dark;
    }
  }
}