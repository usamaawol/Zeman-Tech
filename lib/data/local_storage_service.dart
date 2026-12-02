import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _keySavedBookmarks = 'saved_bookmarks';
  static const String _keySearchHistory = 'search_history';
  static const int maxSearchHistoryLimit = 10;

  final SharedPreferences? _prefs;

  LocalStorageService([this._prefs]);

  static Future<LocalStorageService> getInstance() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return LocalStorageService(prefs);
    } catch (_) {
      return LocalStorageService(null);
    }
  }

  Set<String> loadSavedBookmarks(Set<String> defaultFallback) {
    if (_prefs == null) return defaultFallback;
    try {
      final List<String>? list = _prefs.getStringList(_keySavedBookmarks);
      if (list == null || list.isEmpty) {
        return defaultFallback;
      }
      return list.toSet();
    } catch (_) {
      return defaultFallback;
    }
  }

  Future<bool> saveBookmarks(Set<String> bookmarks) async {
    if (_prefs == null) return false;
    try {
      return await _prefs.setStringList(_keySavedBookmarks, bookmarks.toList());
    } catch (_) {
      return false;
    }
  }

  List<String> loadSearchHistory() {
    if (_prefs == null) return [];
    try {
      return _prefs.getStringList(_keySearchHistory) ?? [];
    } catch (_) {
      return [];
    }
  }

  Future<bool> addSearchQuery(String query) async {
    if (_prefs == null) return false;
    final trimmed = query.trim();
    if (trimmed.isEmpty) return false;

    try {
      List<String> history = loadSearchHistory();
      history.removeWhere(
        (item) => item.toLowerCase() == trimmed.toLowerCase(),
      );
      history.insert(0, trimmed);

      if (history.length > maxSearchHistoryLimit) {
        history = history.sublist(0, maxSearchHistoryLimit);
      }

      return await _prefs.setStringList(_keySearchHistory, history);
    } catch (_) {
      return false;
    }
  }

  Future<bool> clearSearchHistory() async {
    if (_prefs == null) return false;
    try {
      return await _prefs.remove(_keySearchHistory);
    } catch (_) {
      return false;
    }
  }
}
