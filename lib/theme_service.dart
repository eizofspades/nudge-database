import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeService extends ChangeNotifier {
  static final ThemeService _instance = ThemeService._internal();
  factory ThemeService() => _instance;
  ThemeService._internal();

  // Default NU Blue
  Color _primaryColor = const Color(0xFF1565C0);

  Color get primaryColor => _primaryColor;

  // Load the theme from Local Storage first, then Supabase
  Future<void> loadUserTheme() async {
    // 1. Try Local Storage (Fast)
    try {
      final prefs = await SharedPreferences.getInstance();
      final localColor = prefs.getInt('theme_color');
      if (localColor != null) {
        _primaryColor = Color(localColor);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error loading local theme: $e");
    }

    // 2. Try Supabase (Source of truth)
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    try {
      final data = await Supabase.instance.client
          .from('profiles')
          .select('theme_color')
          .eq('id', user.id)
          .maybeSingle();

      if (data != null && data['theme_color'] != null) {
        final colorValue = int.tryParse(data['theme_color'].toString());
        if (colorValue != null) {
          final newColor = Color(colorValue);
          if (newColor != _primaryColor) {
            _primaryColor = newColor;
            notifyListeners();
            // Sync local storage
            final prefs = await SharedPreferences.getInstance();
            await prefs.setInt('theme_color', colorValue);
          }
        }
      }
    } catch (e) {
      debugPrint("Error loading remote theme: $e");
    }
  }

  void changeColor(Color newColor) {
    _primaryColor = newColor;
    notifyListeners();
  }

  Future<void> saveThemeToAccount() async {
    // 1. Save to Local Storage FIRST (Instant)
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('theme_color', _primaryColor.value);
    } catch (e) {
      debugPrint("Error saving local theme: $e");
    }

    // 2. Save to Supabase (Background)
    // We do this second so UI doesn't hang if network is slow
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      try {
        await Supabase.instance.client.from('profiles').update({
          'theme_color': _primaryColor.value.toString(),
        }).eq('id', user.id);
      } catch (e) {
        debugPrint("Error syncing theme to cloud: $e");
        // We don't rethrow here, so the app doesn't crash if offline.
        // It's already saved locally.
      }
    }
  }
}