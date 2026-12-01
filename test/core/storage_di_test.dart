import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:calisgo/core/database/battle_database.dart';
import 'package:calisgo/features/siswa/data/siswa_storage.dart';
import 'package:calisgo/features/tema/data/tumbuhan_storage.dart';

void main() {
  group('Storage & SharedPreferences DI Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('SiswaStorage memulai dari kosongan lalu mendukung CRUD dan bintang lewat prefs inject', () async {
      final prefs = await SharedPreferences.getInstance();
      final initialList = await SiswaStorage.getDaftarSiswa(prefs: prefs);
      expect(initialList, isEmpty);

      final created = await SiswaStorage.addSiswa(
        nama: 'Aisyah Putri',
        avatar: '🦄',
        colorValue: 0xFFEC407A,
        prefs: prefs,
      );
      expect((await SiswaStorage.getDaftarSiswa(prefs: prefs)).length, 1);

      await SiswaStorage.setActiveSiswaId(created.id, prefs: prefs);
      expect(await SiswaStorage.getActiveSiswaId(prefs: prefs), created.id);

      await SiswaStorage.updateSiswa(
        created.copyWith(nama: 'Aisyah Nur', avatar: '🦁'),
        prefs: prefs,
      );
      final updated = await SiswaStorage.addBintang(
        created.id,
        'mangga',
        jumlahBintang: 2,
        prefs: prefs,
      );
      expect(updated?.nama, 'Aisyah Nur');
      expect(updated?.avatar, '🦁');
      expect(updated?.totalBintang, 2);
      expect(updated?.completedItems.contains('mangga'), isTrue);

      await SiswaStorage.deleteSiswa(created.id, prefs: prefs);
      expect(await SiswaStorage.getDaftarSiswa(prefs: prefs), isEmpty);
      expect(await SiswaStorage.getActiveSiswaId(prefs: prefs), isNull);
    });

    test('TumbuhanStorage mencatat progres langkah dan kelulusan', () async {
      final prefs = await SharedPreferences.getInstance();
      await TumbuhanStorage.markStepCompleted('mangga', 'susunKata', prefs: prefs);
      final steps = await TumbuhanStorage.getCompletedSteps('mangga', prefs: prefs);
      expect(steps.contains('susunKata'), isTrue);

      await TumbuhanStorage.markCompleted('mangga', prefs: prefs);
      expect(await TumbuhanStorage.isCompleted('mangga', prefs: prefs), isTrue);
    });

    test('BattleDatabase menyimpan dan membaca riwayat kompetisi', () async {
      final prefs = await SharedPreferences.getInstance();
      await BattleDatabase.saveResult(
        BattleResult(
          date: '2026-11-25T10:00:00.000',
          blueName: 'Tim Biru',
          redName: 'Tim Merah',
          blueScore: 90,
          redScore: 70,
        ),
        prefs: prefs,
      );

      final history = await BattleDatabase.getHistory(prefs: prefs);
      expect(history.length, 1);
      expect(history.first.blueScore, 90);
      expect(history.first.redScore, 70);
    });
  });
}
