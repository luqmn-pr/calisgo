import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/audio/audio_provider.dart';
import '../data/siswa_model.dart';
import '../data/siswa_storage.dart';

class SiswaState {
  final List<SiswaModel> daftarSiswa;
  final String? activeSiswaId;
  final bool isLoading;

  const SiswaState({
    this.daftarSiswa = const [],
    this.activeSiswaId,
    this.isLoading = false,
  });

  /// Siswa yang saat ini sedang aktif (null jika Mode Guru / tidak ditemukan)
  SiswaModel? get activeSiswa {
    if (activeSiswaId == null || daftarSiswa.isEmpty) return null;
    for (final s in daftarSiswa) {
      if (s.id == activeSiswaId) return s;
    }
    return null;
  }

  /// Total akumulasi bintang seluruh kelas TK
  int get totalBintangKelas {
    return daftarSiswa.fold(0, (sum, s) => sum + s.totalBintang);
  }

  SiswaState copyWith({
    List<SiswaModel>? daftarSiswa,
    String? activeSiswaId,
    bool clearActiveSiswa = false,
    bool? isLoading,
  }) {
    return SiswaState(
      daftarSiswa: daftarSiswa ?? this.daftarSiswa,
      activeSiswaId: clearActiveSiswa ? null : (activeSiswaId ?? this.activeSiswaId),
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class SiswaNotifier extends StateNotifier<SiswaState> {
  final SharedPreferences? _prefs;

  SiswaNotifier([this._prefs]) : super(const SiswaState(isLoading: true)) {
    loadData();
  }

  Future<void> loadData() async {
    final list = await SiswaStorage.getDaftarSiswa(prefs: _prefs);
    var activeId = await SiswaStorage.getActiveSiswaId(prefs: _prefs);
    if (activeId != null && !list.any((s) => s.id == activeId)) {
      activeId = null;
      await SiswaStorage.setActiveSiswaId(null, prefs: _prefs);
    }
    if (!mounted) return;
    state = state.copyWith(
      daftarSiswa: list,
      activeSiswaId: activeId,
      clearActiveSiswa: activeId == null,
      isLoading: false,
    );
  }

  /// Menambahkan murid baru (Create)
  Future<SiswaModel?> tambahSiswa({
    required String nama,
    String avatar = '👦',
    int colorValue = 0xFF42A5F5,
  }) async {
    final trimmed = nama.trim();
    if (trimmed.isEmpty) return null;

    final created = await SiswaStorage.addSiswa(
      nama: trimmed,
      avatar: avatar,
      colorValue: colorValue,
      prefs: _prefs,
    );
    if (!mounted) return created;
    state = state.copyWith(
      daftarSiswa: [...state.daftarSiswa, created],
    );
    return created;
  }

  /// Memilih murid yang sedang maju ke smartboard (null = Mode Guru)
  Future<void> pilihSiswa(String? siswaId) async {
    final validId = (siswaId != null && state.daftarSiswa.any((s) => s.id == siswaId))
        ? siswaId
        : null;
    await SiswaStorage.setActiveSiswaId(validId, prefs: _prefs);
    if (!mounted) return;
    if (validId == null) {
      state = state.copyWith(clearActiveSiswa: true);
    } else {
      state = state.copyWith(activeSiswaId: validId);
    }
  }

  /// Memberikan bintang ke siswa yang sedang aktif setelah menyelesaikan materi
  Future<void> beriBintang(String itemId, {int bintang = 1}) async {
    final activeId = state.activeSiswaId;
    if (activeId == null) return; // Mode Guru tidak mencatat bintang

    final updated = await SiswaStorage.addBintang(
      activeId,
      itemId,
      jumlahBintang: bintang,
      prefs: _prefs,
    );
    if (!mounted) return;
    if (updated != null) {
      final updatedList = state.daftarSiswa.map((s) {
        return s.id == activeId ? updated : s;
      }).toList();
      state = state.copyWith(daftarSiswa: updatedList);
    }
  }

  /// Mengubah nama, avatar, atau warna kartu siswa
  Future<void> updateProfilSiswa(
    String id, {
    String? namaBaru,
    String? avatarBaru,
    int? colorBaru,
  }) async {
    final index = state.daftarSiswa.indexWhere((s) => s.id == id);
    if (index == -1) return;

    final target = state.daftarSiswa[index];
    final updated = target.copyWith(
      nama: namaBaru?.trim().isNotEmpty == true ? namaBaru!.trim() : target.nama,
      avatar: avatarBaru ?? target.avatar,
      colorValue: colorBaru ?? target.colorValue,
    );

    await SiswaStorage.updateSiswa(updated, prefs: _prefs);
    if (!mounted) return;
    final updatedList = List<SiswaModel>.from(state.daftarSiswa);
    updatedList[index] = updated;
    state = state.copyWith(daftarSiswa: updatedList);
  }

  /// Menghapus satu data murid (Delete)
  Future<void> hapusSiswa(String id) async {
    await SiswaStorage.deleteSiswa(id, prefs: _prefs);
    if (!mounted) return;
    final updatedList = state.daftarSiswa.where((s) => s.id != id).toList();
    final clearingActive = state.activeSiswaId == id;
    state = state.copyWith(
      daftarSiswa: updatedList,
      clearActiveSiswa: clearingActive,
    );
  }

  /// Reset progres bintang satu murid
  Future<void> resetProgresSiswa(String id) async {
    await SiswaStorage.resetProgresSiswa(id, prefs: _prefs);
    await loadData();
  }

  /// Reset semua data siswa kembali kosong
  Future<void> resetSemua() async {
    await SiswaStorage.resetSemuaSiswa(prefs: _prefs);
    if (!mounted) return;
    state = state.copyWith(
      daftarSiswa: const [],
      clearActiveSiswa: true,
    );
  }
}

final siswaProvider = StateNotifierProvider<SiswaNotifier, SiswaState>((ref) {
  final prefs = ref.watch(optionalSharedPreferencesProvider);
  return SiswaNotifier(prefs);
});
