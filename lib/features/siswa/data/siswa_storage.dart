import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'siswa_model.dart';

/// Pengelolaan penyimpanan profil dan bintang siswa di SharedPreferences.
class SiswaStorage {
  SiswaStorage._();

  static const String _keyDaftarSiswa = 'calisgo_daftar_siswa_v2';
  static const String _keyActiveSiswa = 'calisgo_active_siswa_id_v2';
  static int _idSequence = 0;

  /// Mengambil seluruh daftar siswa (awalannya kosong sampai murid ditambahkan)
  static Future<List<SiswaModel>> getDaftarSiswa({
    SharedPreferences? prefs,
  }) async {
    final resolvedPrefs = prefs ?? await SharedPreferences.getInstance();
    final jsonStr = resolvedPrefs.getString(_keyDaftarSiswa);

    if (jsonStr == null || jsonStr.isEmpty) {
      return <SiswaModel>[];
    }

    try {
      final List<dynamic> decoded = jsonDecode(jsonStr) as List<dynamic>;
      return decoded
          .map((item) => SiswaModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return <SiswaModel>[];
    }
  }

  /// Menambahkan data murid baru (Create)
  static Future<SiswaModel> addSiswa({
    required String nama,
    String avatar = '👦',
    int colorValue = 0xFF42A5F5,
    SharedPreferences? prefs,
  }) async {
    final list = await getDaftarSiswa(prefs: prefs);
    _idSequence++;
    final newSiswa = SiswaModel(
      id: 'siswa_${DateTime.now().microsecondsSinceEpoch}_$_idSequence',
      nama: nama.trim(),
      avatar: avatar,
      colorValue: colorValue,
    );
    list.add(newSiswa);
    await saveDaftarSiswa(list, prefs: prefs);
    return newSiswa;
  }

  /// Menyimpan seluruh daftar siswa
  static Future<void> saveDaftarSiswa(
    List<SiswaModel> list, {
    SharedPreferences? prefs,
  }) async {
    final resolvedPrefs = prefs ?? await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(list.map((e) => e.toJson()).toList());
    await resolvedPrefs.setString(_keyDaftarSiswa, jsonStr);
  }

  /// Mengambil ID siswa yang saat ini sedang aktif (null = Mode Guru)
  static Future<String?> getActiveSiswaId({SharedPreferences? prefs}) async {
    final resolvedPrefs = prefs ?? await SharedPreferences.getInstance();
    return resolvedPrefs.getString(_keyActiveSiswa);
  }

  /// Mengubah ID siswa yang saat ini sedang aktif (null = Mode Guru)
  static Future<void> setActiveSiswaId(
    String? id, {
    SharedPreferences? prefs,
  }) async {
    final resolvedPrefs = prefs ?? await SharedPreferences.getInstance();
    if (id == null) {
      await resolvedPrefs.remove(_keyActiveSiswa);
    } else {
      await resolvedPrefs.setString(_keyActiveSiswa, id);
    }
  }

  /// Memberikan bintang ke siswa tertentu untuk materi tertentu
  static Future<SiswaModel?> addBintang(
    String siswaId,
    String itemId, {
    int jumlahBintang = 1,
    SharedPreferences? prefs,
  }) async {
    final list = await getDaftarSiswa(prefs: prefs);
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
    await saveDaftarSiswa(list, prefs: prefs);
    return updated;
  }

  /// Memperbarui profil siswa (nama atau avatar)
  static Future<void> updateSiswa(
    SiswaModel updated, {
    SharedPreferences? prefs,
  }) async {
    final list = await getDaftarSiswa(prefs: prefs);
    final index = list.indexWhere((s) => s.id == updated.id);
    if (index != -1) {
      list[index] = updated;
      await saveDaftarSiswa(list, prefs: prefs);
    }
  }

  /// Mengosongkan bintang dan progres satu siswa
  static Future<void> resetProgresSiswa(
    String siswaId, {
    SharedPreferences? prefs,
  }) async {
    final list = await getDaftarSiswa(prefs: prefs);
    final index = list.indexWhere((s) => s.id == siswaId);
    if (index != -1) {
      list[index] = list[index].copyWith(
        totalBintang: 0,
        completedItems: const [],
        starsPerItem: const {},
      );
      await saveDaftarSiswa(list, prefs: prefs);
    }
  }

  /// Menghapus satu data murid (Delete) dan membersihkan activeSiswaId jika cocok
  static Future<void> deleteSiswa(
    String siswaId, {
    SharedPreferences? prefs,
  }) async {
    final resolvedPrefs = prefs ?? await SharedPreferences.getInstance();
    final list = await getDaftarSiswa(prefs: resolvedPrefs);
    list.removeWhere((s) => s.id == siswaId);
    await saveDaftarSiswa(list, prefs: resolvedPrefs);

    final activeId = await getActiveSiswaId(prefs: resolvedPrefs);
    if (activeId == siswaId) {
      await setActiveSiswaId(null, prefs: resolvedPrefs);
    }
  }

  /// Reset semua data siswa kembali ke kondisi awal (kosong)
  static Future<void> resetSemuaSiswa({SharedPreferences? prefs}) async {
    final resolvedPrefs = prefs ?? await SharedPreferences.getInstance();
    await resolvedPrefs.remove(_keyDaftarSiswa);
    await resolvedPrefs.remove(_keyActiveSiswa);
  }
}
