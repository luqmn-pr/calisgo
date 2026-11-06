import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  /// Siswa yang saat ini sedang aktif (null jika Mode Guru / Demonstrasi)
  SiswaModel? get activeSiswa {
    if (activeSiswaId == null) return null;
    return daftarSiswa.firstWhere(
      (s) => s.id == activeSiswaId,
      orElse: () => daftarSiswa.first,
    );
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
  SiswaNotifier() : super(const SiswaState(isLoading: true)) {
    loadData();
  }

  Future<void> loadData() async {
    final list = await SiswaStorage.getDaftarSiswa();
    final activeId = await SiswaStorage.getActiveSiswaId();
    state = state.copyWith(
      daftarSiswa: list,
      activeSiswaId: activeId,
      isLoading: false,
    );
  }

  /// Memilih murid yang sedang maju ke smartboard (null = Mode Guru)
  Future<void> pilihSiswa(String? siswaId) async {
    await SiswaStorage.setActiveSiswaId(siswaId);
    if (siswaId == null) {
      state = state.copyWith(clearActiveSiswa: true);
    } else {
      state = state.copyWith(activeSiswaId: siswaId);
    }
  }

  /// Memberikan bintang ke siswa yang sedang aktif setelah menyelesaikan materi
  Future<void> beriBintang(String itemId, {int bintang = 1}) async {
    final activeId = state.activeSiswaId;
    if (activeId == null) return; // Mode Guru tidak mencatat bintang

    final updated = await SiswaStorage.addBintang(activeId, itemId, jumlahBintang: bintang);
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

    await SiswaStorage.updateSiswa(updated);
    final updatedList = List<SiswaModel>.from(state.daftarSiswa);
    updatedList[index] = updated;
    state = state.copyWith(daftarSiswa: updatedList);
  }

  /// Reset progres bintang satu murid
  Future<void> resetProgresSiswa(String id) async {
    await SiswaStorage.resetProgresSiswa(id);
    await loadData();
  }

  /// Reset semua data siswa
  Future<void> resetSemua() async {
    await SiswaStorage.resetSemuaSiswa();
    await loadData();
  }
}

final siswaProvider = StateNotifierProvider<SiswaNotifier, SiswaState>((ref) {
  return SiswaNotifier();
});
