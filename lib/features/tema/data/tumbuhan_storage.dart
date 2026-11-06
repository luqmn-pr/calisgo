import 'package:shared_preferences/shared_preferences.dart';

/// Mengelola penyimpanan permanen status kelulusan (completed badge)
/// untuk setiap jenis tumbuhan di SharedPreferences.
class TumbuhanStorage {
  static const String _keyCompletedList = 'calisgo_completed_tumbuhan';

  /// Mendapatkan daftar ID tumbuhan yang sudah berhasil dituntaskan
  static Future<Set<String>> getCompletedTumbuhan() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_keyCompletedList) ?? [];
    return list.toSet();
  }

  /// Menandai satu tumbuhan sebagai selesai secara permanen
  static Future<void> markCompleted(String tumbuhanId) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_keyCompletedList) ?? [];
    if (!list.contains(tumbuhanId)) {
      list.add(tumbuhanId);
      await prefs.setStringList(_keyCompletedList, list);
    }
  }

  /// Mengecek apakah tumbuhan tertentu sudah selesai
  static Future<bool> isCompleted(String tumbuhanId) async {
    final completed = await getCompletedTumbuhan();
    return completed.contains(tumbuhanId);
  }

  /// Reset semua progress (opsional untuk guru / testing)
  static Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyCompletedList);
  }
}
