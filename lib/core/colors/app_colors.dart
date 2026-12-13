import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ===== BRAND KDTV =====
  static const Color primary1 = Color(0xFFFFA000); // Jaune KDTV
  static const Color primaryRed = Color(0xFFE30613);
  static const Color primary = primaryRed;
  static const Color secondaryBlue = Color(0xFF4A90E2);
  static const Color darkViolet = Color(0xFF2C1A4D);
  static const Color white = Color(0xFFFFFFFF);
  static const Color blueCreux = Color(0xFF1A2B4C);

  // ===== BACKGROUND FACEBOOK STYLE =====
  static const Color background = Color(0xFF18191A); 
  static const Color surface = Color(0xFF242526); 
  static const Color surfaceVariant = Color(0xFF3A3B3C); 
  static const Color card = Color(0xFF242526); 

  // ===== TEXT =====
  static const Color textPrimary = Color(0xFFE4E6EB); // Blanc cassé FB
  static const Color textSecondary = Color(0xFFB0B3B8); // Gris FB
  static const Color textDisabled = Color(0xFF8A8D91);

  // ===== UI =====
  static const Color border = Color(0xFF3E4042); // <- Fix 6 digits
  static const Color divider = border; //  Ajout de l'alias pour corriger l'erreur de VerifyCodePage
  static const Color black = Colors.black;

  // ===== STATUS =====
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFA000);
  static const Color error = Color(0xFFD32F2F);
  static const Color info = secondaryBlue;


  // ===== UI =====

static const Color focusBlue = Color(0xFF0969DA); //  Ajout pour le focus de connexion standard
static const Color validationVert = Color(0xFF1F883D); //  Ajout pour le focus OTP / Inscription

}
