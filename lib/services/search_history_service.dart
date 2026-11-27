import 'package:shared_preferences/shared_preferences.dart';

class SearchHistoryService {
  static const String _keyHistory = 'giftpose_search_history';
  static const String _keyTooltipSeen = 'giftpose_search_tooltip_seen';

  static final SearchHistoryService instance = SearchHistoryService._internal();
  SearchHistoryService._internal();

  /// Retrieve search history list
  Future<List<String>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keyHistory) ?? ['Luxury', 'Book', 'Jewelry'];
  }

  /// Add a query to the history
  Future<List<String>> addQuery(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return getHistory();

    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_keyHistory) ?? ['Luxury', 'Book', 'Jewelry'];

    list.removeWhere((item) => item.toLowerCase() == trimmed.toLowerCase());
    list.insert(0, trimmed);

    // Keep up to 20 recent items
    if (list.length > 20) {
      list.removeRange(20, list.length);
    }

    await prefs.setStringList(_keyHistory, list);
    return list;
  }

  /// Remove a specific query from history
  Future<List<String>> removeQuery(String query) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_keyHistory) ?? ['Luxury', 'Book', 'Jewelry'];

    list.removeWhere((item) => item.toLowerCase() == query.trim().toLowerCase());
    await prefs.setStringList(_keyHistory, list);
    return list;
  }

  /// Clear all search history
  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyHistory, []);
  }

  /// Check if the user has seen the long-press to delete tooltip
  Future<bool> hasSeenLongPressTooltip() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyTooltipSeen) ?? false;
  }

  /// Mark the long-press tooltip as seen
  Future<void> setSeenLongPressTooltip() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyTooltipSeen, true);
  }
}
