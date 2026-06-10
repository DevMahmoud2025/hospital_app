import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const String _keyFavorites = 'favorites_services';
  static const String _keyDarkMode = 'dark_mode';
  static const String _keyTextScale = 'text_scale';

  final SharedPreferences _prefs;

  PreferencesService(this._prefs);

  static Future<PreferencesService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return PreferencesService(prefs);
  }

  // Favorites management
  List<String> getFavorites() {
    return _prefs.getStringList(_keyFavorites) ?? [];
  }

  Future<void> toggleFavorite(String serviceId) async {
    final favorites = getFavorites();
    if (favorites.contains(serviceId)) {
      favorites.remove(serviceId);
    } else {
      favorites.add(serviceId);
    }
    await _prefs.setStringList(_keyFavorites, favorites);
  }

  bool isFavorite(String serviceId) {
    return getFavorites().contains(serviceId);
  }

  // Dark mode management
  bool isDarkMode() {
    return _prefs.getBool(_keyDarkMode) ?? false;
  }

  Future<void> setDarkMode(bool enabled) async {
    await _prefs.setBool(_keyDarkMode, enabled);
  }

  // Text scale management (for elderly accessibility)
  double getTextScale() {
    return _prefs.getDouble(_keyTextScale) ?? 1.0;
  }

  Future<void> setTextScale(double scale) async {
    await _prefs.setDouble(_keyTextScale, scale);
  }
}
