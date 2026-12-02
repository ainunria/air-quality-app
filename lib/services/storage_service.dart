import 'package:shared_preferences/shared_preferences.dart';

/// Penyimpanan lokal dengan SharedPreferences (key-value):
///  - kota terakhir yang dicari
///  - riwayat pencarian (maks. [maxHistory] item)
class StorageService {
  static const String _lastCityKey = 'last_city';
  static const String _historyKey = 'search_history';
  static const int maxHistory = 8;

  Future<String?> getLastCity() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastCityKey);
  }

  Future<void> saveLastCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastCityKey, city);
  }

  Future<List<String>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_historyKey) ?? <String>[];
  }

  /// Tambahkan [city] ke urutan paling atas, tanpa duplikat.
  Future<List<String>> addHistory(String city) async {
    final prefs = await SharedPreferences.getInstance();
    final history = List<String>.from(prefs.getStringList(_historyKey) ?? []);

    history.removeWhere((item) => item.toLowerCase() == city.toLowerCase());
    history.insert(0, city);
    if (history.length > maxHistory) {
      history.removeRange(maxHistory, history.length);
    }

    await prefs.setStringList(_historyKey, history);
    return history;
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
  }
}
