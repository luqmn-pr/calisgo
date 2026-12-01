import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:calisgo/core/audio/audio_provider.dart';
import 'package:calisgo/core/audio/audio_service.dart';
import 'package:calisgo/core/audio/sound_generator.dart';
import 'package:calisgo/features/siswa/data/siswa_model.dart';
import 'package:calisgo/features/siswa/domain/siswa_provider.dart';
import 'package:calisgo/features/siswa/presentation/profil_siswa_screen.dart';
import 'package:calisgo/features/siswa/presentation/widgets/dialog_pilih_siswa.dart';

class _NoOpAudioService implements AudioService {
  @override
  Future<void> playSound(SoundType type) async {}

  @override
  Future<void> startBgm() async {}

  @override
  Future<void> stopBgm() async {}

  @override
  Future<void> pauseForBackground() async {}

  @override
  Future<void> handleAppForeground() async {}

  @override
  void markForegroundActive() {}

  @override
  Future<void> stopAll() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Siswa CRUD Tests (Awal Kosong + CRUD Penuh)', () {
    test('SiswaNotifier mulai kosong dan mendukung tambah, edit, pilih, reset, dan hapus', () async {
      final prefs = await SharedPreferences.getInstance();
      final notifier = SiswaNotifier(prefs);
      await notifier.loadData();

      expect(notifier.state.daftarSiswa, isEmpty);
      expect(notifier.state.activeSiswa, isNull);

      // Tolak nama kosong / spasi
      expect(await notifier.tambahSiswa(nama: '   '), isNull);
      expect(notifier.state.daftarSiswa, isEmpty);

      // Create
      final m1 = await notifier.tambahSiswa(
        nama: 'Rara Kirana',
        avatar: '🦄',
        colorValue: SiswaModel.availableColors[1],
      );
      final m2 = await notifier.tambahSiswa(
        nama: 'Danu Pratama',
        avatar: '🦁',
        colorValue: SiswaModel.availableColors[2],
      );
      expect(m1, isNotNull);
      expect(m2, isNotNull);
      expect(notifier.state.daftarSiswa.length, 2);

      // Select + Award star
      await notifier.pilihSiswa(m1!.id);
      expect(notifier.state.activeSiswa?.nama, 'Rara Kirana');
      await notifier.beriBintang('mangga', bintang: 2);
      expect(notifier.state.activeSiswa?.totalBintang, 2);
      expect(notifier.state.totalBintangKelas, 2);

      // Update nama, avatar, dan warna kartu
      await notifier.updateProfilSiswa(
        m1.id,
        namaBaru: 'Rara Lestari',
        avatarBaru: '🦋',
        colorBaru: SiswaModel.availableColors[4],
      );
      expect(notifier.state.activeSiswa?.nama, 'Rara Lestari');
      expect(notifier.state.activeSiswa?.avatar, '🦋');
      expect(notifier.state.activeSiswa?.colorValue, SiswaModel.availableColors[4]);

      // Reset progress 1 murid
      await notifier.resetProgresSiswa(m1.id);
      expect(notifier.state.activeSiswa?.totalBintang, 0);

      // Delete active murid membersihkan activeSiswa secara aman
      await notifier.hapusSiswa(m1.id);
      expect(notifier.state.daftarSiswa.length, 1);
      expect(notifier.state.activeSiswaId, isNull);
      expect(notifier.state.activeSiswa, isNull);

      // Reset semua mengembalikan kosong
      await notifier.resetSemua();
      expect(notifier.state.daftarSiswa, isEmpty);
    });

    testWidgets('ProfilSiswaScreen menampilkan kosong awal lalu Tambah, Edit, dan Hapus murid tanpa overflow',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            optionalSharedPreferencesProvider.overrideWithValue(prefs),
            audioServiceProvider.overrideWithValue(_NoOpAudioService()),
          ],
          child: const MaterialApp(home: ProfilSiswaScreen()),
        ),
      );
      await tester.pumpAndSettle();

      // Awalan kosongan
      expect(find.text('Daftar Murid (0)'), findsOneWidget);
      expect(find.text('Data Murid Masih Kosong'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Create lewat tombol Tambah Murid Pertama
      await tester.tap(find.text('Tambah Murid Pertama'));
      await tester.pumpAndSettle();
      expect(find.text('Tambah Murid Baru'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Zaki Ahmad');
      await tester.tap(find.text('🦁'));
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Tambah'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Daftar Murid (1)'), findsOneWidget);
      expect(find.text('Zaki Ahmad'), findsWidgets);
      expect(tester.takeException(), isNull);

      // Update nama & avatar lewat Edit Profil
      await tester.tap(find.text('Edit Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Profil Murid'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Zaki Maulana');
      await tester.tap(find.text('🚀'));
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      expect(find.text('Zaki Maulana'), findsWidgets);
      expect(tester.takeException(), isNull);

      // Delete murid kembali ke status kosong
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();
      expect(find.text('Hapus Data Murid?'), findsOneWidget);

      await tester.tap(find.text('Ya, Hapus'));
      await tester.pumpAndSettle();

      expect(find.text('Daftar Murid (0)'), findsOneWidget);
      expect(find.text('Data Murid Masih Kosong'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('DialogPilihSiswa aman saat kosong dan bisa langsung tambah murid',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            optionalSharedPreferencesProvider.overrideWithValue(prefs),
            audioServiceProvider.overrideWithValue(_NoOpAudioService()),
          ],
          child: const MaterialApp(
            home: Scaffold(body: DialogPilihSiswa()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Belum ada data murid terdaftar'), findsOneWidget);
      expect(find.text('Tambah Murid Baru'), findsOneWidget);

      await tester.tap(find.text('Tambah Murid Baru'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Kira Nabila');
      await tester.tap(find.text('Tambah'));
      await tester.pumpAndSettle();

      expect(find.text('Kira Nabila'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });
}
