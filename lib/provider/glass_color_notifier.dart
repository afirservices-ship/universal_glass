import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:universal_glass/settings/widgets/glass_color_storage.dart';
import 'package:universal_glass/theme/glass_color_theme.dart';
import 'package:universal_glass/theme/glass_colors.dart';

class GlassColorNotifier extends ChangeNotifier {
  GlassColorTheme _theme = GlassColors.aqua;
  GlassColorTheme get theme => _theme;

  static const _forbidden = [
    0xFFFF9800,
    0xFFFFAB40,
    0xFFFF6D00,
    0xFFFFA500,
    0xFFFFA726,
    0xFFFFB45C,
    0xFFEF6C00,
  ];
  // ignore: deprecated_member_use
  bool _isOrange(Color c) => _forbidden.contains(c.value);

  Future<void> load() async {
    final String? savedTheme = await _loadThemeName();

    if (savedTheme == 'classic') {
      _theme = GlassColors.classic.copyWith(
        accent: const Color(0xFF3A3A3C),
        accentBright: const Color(0xFF48484A),
        accentDark: const Color(0xFF2C2C2E),
      );
    } else if (savedTheme == 'dark') {
      _theme = GlassColors.dark;
    } else {
      _theme = GlassColors.aqua;
    }

    final Color? accent = await GlassColorStorage.loadColor('accent');
    if (accent != null && !_isOrange(accent)) {
      _theme = _theme.copyWith(accent: accent);
    } else if (accent != null && _isOrange(accent)) {
      // supprime l'ancien orange stocké
      await GlassColorStorage.clear();
    }

    notifyListeners();
  }

  Future<void> setTheme(GlassColorTheme theme, {bool persist = true}) async {
    // si on tente de set le theme classic orange, on le remplace par gris
    if (theme.name.toLowerCase() == 'classic' && _isOrange(theme.accent)) {
      _theme = theme.copyWith(
        accent: const Color(0xFF3A3A3C),
        accentBright: const Color(0xFF48484A),
        accentDark: const Color(0xFF2C2C2E),
      );
    } else {
      _theme = theme;
    }
    notifyListeners();
    if (persist) {
      await _saveThemeName(theme.name);
    }
  }

  Future<void> setAccent(Color color, {bool persist = true}) async {
    if (_isOrange(color)) return; // bloque l'orange
    _theme = _theme.copyWith(accent: color);
    notifyListeners();
    if (persist) {
      await GlassColorStorage.saveColor('accent', color);
    }
  }

  Future<void> setAccentBright(Color color, {bool persist = true}) async {
    if (_isOrange(color)) return;
    _theme = _theme.copyWith(accentBright: color);
    notifyListeners();
    if (persist) {
      await GlassColorStorage.saveColor('accentBright', color);
    }
  }

  Future<void> setAccentDark(Color color, {bool persist = true}) async {
    if (_isOrange(color)) return;
    _theme = _theme.copyWith(accentDark: color);
    notifyListeners();
    if (persist) {
      await GlassColorStorage.saveColor('accentDark', color);
    }
  }

  Future<void> setInputBackground(Color color, {bool persist = true}) async {
    _theme = _theme.copyWith(inputBackground: color);
    notifyListeners();
    if (persist) {
      await GlassColorStorage.saveColor('inputBackground', color);
    }
  }

  Future<void> setCardBackground(Color color, {bool persist = true}) async {
    _theme = _theme.copyWith(cardBackground: color);
    notifyListeners();
    if (persist) {
      await GlassColorStorage.saveColor('cardBackground', color);
    }
  }

  Future<void> reset() async {
    _theme = GlassColors.aqua;
    await GlassColorStorage.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('glass_color_theme');
    notifyListeners();
  }

  Future<void> _saveThemeName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('glass_color_theme', name.toLowerCase());
  }

  Future<String?> _loadThemeName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('glass_color_theme');
  }
}
