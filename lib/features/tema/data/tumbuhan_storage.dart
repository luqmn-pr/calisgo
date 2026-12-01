import 'package:shared_preferences/shared_preferences.dart';

/// Mengelola penyimpanan permanen status kelulusan (completed badge)
/// untuk setiap jenis tumbuhan di SharedPreferences.
class TumbuhanStorage {
  static const String _keyCompletedList = 'calisgo_completed_tumbuhan';
  static const String _prefixCompletedSteps = 'calisgo_steps_';

  /// Mendapatkan daftar ID tumbuhan yang sudah berhasil dituntaskan
  static Future<Set<String>> getCompletedTumbuhan({
    SharedPreferences? prefs,
  }) async {
    final resolvedPrefs = prefs ?? await SharedPreferences.getInstance();
    final list = resolvedPrefs.getStringList(_keyCompletedList) ?? [];
    return list.toSet();
  }

  /// Menandai satu tumbuhan sebagai selesai secara permanen
  static Future<void> markCompleted(
    String tumbuhanId, {
    SharedPreferences? prefs,
  }) async {
    final resolvedPrefs = prefs ?? await SharedPreferences.getInstance();
    final list = resolvedPrefs.getStringList(_keyCompletedList) ?? [];
    if (!list.contains(tumbuhanId)) {
      list.add(tumbuhanId);
      await resolvedPrefs.setStringList(_keyCompletedList, list);
    }
  }

  /// Mengecek apakah tumbuhan tertentu sudah selesai
  static Future<bool> isCompleted(
    String tumbuhanId, {
    SharedPreferences? prefs,
  }) async {
    final completed = await getCompletedTumbuhan(prefs: prefs);
    return completed.contains(tumbuhanId);
  }

  /// Mendapatkan langkah-langkah yang sudah diselesaikan untuk item tertentu
  static Future<Set<String>> getCompletedSteps(
    String tumbuhanId, {
    SharedPreferences? prefs,
  }) async {
    final resolvedPrefs = prefs ?? await SharedPreferences.getInstance();
    final list =
        resolvedPrefs.getStringList('$_prefixCompletedSteps$tumbuhanId') ?? [];
    return list.toSet();
  }

  /// Menandai satu langkah selesai untuk item tertentu
  static Future<void> markStepCompleted(
    String tumbuhanId,
    String stepName, {
    SharedPreferences? prefs,
  }) async {
    final resolvedPrefs = prefs ?? await SharedPreferences.getInstance();
    final key = '$_prefixCompletedSteps$tumbuhanId';
    final list = resolvedPrefs.getStringList(key) ?? [];
    if (!list.contains(stepName)) {
      list.add(stepName);
      await resolvedPrefs.setStringList(key, list);
    }
  }

  /// Menghapus progress langkah untuk item tertentu (misal saat main lagi dari awal)
  static Future<void> clearSteps(
    String tumbuhanId, {
    SharedPreferences? prefs,
  }) async {
    final resolvedPrefs = prefs ?? await SharedPreferences.getInstance();
    await resolvedPrefs.remove('$_prefixCompletedSteps$tumbuhanId');
  }

  /// Reset semua progress (opsional untuk guru / testing)
  static Future<void> resetAll({SharedPreferences? prefs}) async {
    final resolvedPrefs = prefs ?? await SharedPreferences.getInstance();
    await resolvedPrefs.remove(_keyCompletedList);
  }
}
