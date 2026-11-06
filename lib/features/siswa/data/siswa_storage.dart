import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'siswa_model.dart';

/// Pengelolaan penyimpanan profil dan bintang siswa di SharedPreferences.
class SiswaStorage {
  SiswaStorage._();

  static const String _keyDaftarSiswa = 'calisgo_daftar_siswa_v1';
  static const String _keyActiveSiswa = 'calisgo_active_siswa_id_v1';

  /// Mengambil seluruh daftar siswa (otomatis inisialisasi 10 siswa awal jika belum ada)
  static Future<List<SiswaModel>> getDaftarSiswa() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_keyDaftarSiswa);

    if (jsonStr == null || jsonStr.isEmpty) {
      // Inisialisasi 10 siswa default
      await saveDaftarSiswa(SiswaModel.defaultStudents);
      return List<SiswaModel>.from(SiswaModel.defaultStudents);
    }

    try {
      final List<dynamic> decoded = jsonDecode(jsonStr) as List<dynamic>;
      return decoded
          .map((item) => SiswaModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return List<SiswaModel>.from(SiswaModel.defaultStudents);
    }
  }

  /// Menyimpan seluruh daftar siswa
  static Future<void> saveDaftarSiswa(List<SiswaModel> list) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(list.map((e) => e.toJson()).toList());
    await prefs.setString(_keyDaftarSiswa, jsonStr);
  }

  /// Mengambil ID siswa yang saat ini sedang aktif (null = Mode Guru)
  static Future<String?> getActiveSiswaId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyActiveSiswa);
  }

  /// Mengubah ID siswa yang saat ini sedang aktif (null = Mode Guru)
  static Future<void> setActiveSiswaId(String? id) async {
    final prefs = await SharedPreferences.getInstance();
    if (id == null) {
      await prefs.remove(_keyActiveSiswa);
    } else {
      await prefs.setString(_keyActiveSiswa, id);
    }
  }

  /// Memberikan bintang ke siswa tertentu untuk materi tertentu
  static Future<SiswaModel?> addBintang(
    String siswaId,
    String itemId, {
    int jumlahBintang = 1,
  }) async {
    final list = await getDaftarSiswa();
    final index = list.indexWhere((s) => s.id == siswaId);
    if (index == -1) return null;

    final target = list[index];
    final updatedCompleted = Set<String>.from(target.completedItems)..add(itemId);
    final updatedStarsMap = Map<String, int>.from(target.starsPerItem);
    final currentStarsForItem = updatedStarsMap[itemId] ?? 0;
    updatedStarsMap[itemId] = currentStarsForItem + jumlahBintang;

    final updated = target.copyWith(
      totalBintang: target.totalBintang + jumlahBintang,
      completedItems: updatedCompleted.toList(),
      starsPerItem: updatedStarsMap,
    );

    list[index] = updated;
    await saveDaftarSiswa(list);
    return updated;
  }

  /// Memperbarui profil siswa (nama atau avatar)
  static Future<void> updateSiswa(SiswaModel updated) async {
    final list = await getDaftarSiswa();
    final index = list.indexWhere((s) => s.id == updated.id);
    if (index != -1) {
      list[index] = updated;
      await saveDaftarSiswa(list);
    }
  }

  /// Mengosongkan bintang dan progres satu siswa
  static Future<void> resetProgresSiswa(String siswaId) async {
    final list = await getDaftarSiswa();
    final index = list.indexWhere((s) => s.id == siswaId);
    if (index != -1) {
      list[index] = list[index].copyWith(
        totalBintang: 0,
        completedItems: const [],
        starsPerItem: const {},
      );
      await saveDaftarSiswa(list);
    }
  }

  /// Reset semua data siswa kembali ke kondisi awal
  static Future<void> resetSemuaSiswa() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyDaftarSiswa);
    await prefs.remove(_keyActiveSiswa);
    await saveDaftarSiswa(SiswaModel.defaultStudents);
  }
}
