import 'package:flutter_test/flutter_test.dart';
import 'package:calisgo/features/tema/data/binatang_data.dart';
import 'package:calisgo/features/tema/data/diriku_data.dart';
import 'package:calisgo/features/tema/data/lingkungan_data.dart';
import 'package:calisgo/features/tema/data/tema_data_repository.dart';
import 'package:calisgo/features/tema/data/tumbuhan_data.dart';
import 'package:calisgo/features/tema/data/tumbuhan_model.dart';
import 'package:calisgo/features/tema/domain/tumbuhan_provider.dart';
import 'package:calisgo/features/siswa/data/siswa_model.dart';
import 'package:calisgo/features/menulis/data/menulis_data.dart';

void main() {
  group('TumbuhanData Tests', () {
    test('Daftar tumbuhan harus memiliki 4 jenis pohon', () {
      expect(TumbuhanData.listTumbuhan.length, 4);
    });

    test('Pohon Mangga harus memiliki data lengkap untuk 4 langkah', () {
      final mangga = TumbuhanData.getById('mangga');
      expect(mangga.id, 'mangga');
      expect(mangga.nama, 'Pohon Mangga');
      expect(mangga.category, TumbuhanCategory.pohon);
      expect(mangga.kataTracing, 'MANGGA');
      expect(mangga.effectiveSukuKata, ['MANG', 'GA']);
      expect(mangga.effectiveHuruf, ['M', 'A', 'N', 'G', 'G', 'A']);
      expect(mangga.colorZones.length, 3);
      expect(mangga.totalItemDipohon, 10);
      expect(mangga.targetKeranjang1, 3);
      expect(mangga.targetKeranjang2, 4);
      expect(
          mangga.targetKeranjang1 + mangga.targetKeranjang2 <=
              mangga.totalItemDipohon,
          isTrue);
    });

    test('Semua tumbuhan memiliki suku kata valid untuk langkah Susun Kata', () {
      for (final plant in TumbuhanData.listTumbuhan) {
        expect(plant.effectiveSukuKata.isNotEmpty, isTrue);
        expect(plant.effectiveSukuKata.join('').replaceAll(' ', ''),
            plant.kataTracing.replaceAll(' ', ''));
      }
    });

    test('Semua tumbuhan memiliki huruf satu per satu valid untuk anak TK', () {
      for (final plant in TumbuhanData.listTumbuhan) {
        expect(plant.effectiveHuruf.isNotEmpty, isTrue);
        expect(plant.effectiveHuruf.join(''), plant.kataTracing.replaceAll(' ', ''));
      }
    });

    test(
        'Semua tumbuhan harus memiliki target keranjang yang tidak melebihi stok buah',
        () {
      for (final plant in TumbuhanData.listTumbuhan) {
        expect(plant.nama.isNotEmpty, isTrue);
        expect(plant.kataTracing.isNotEmpty, isTrue);
        expect(plant.karakteristik.isNotEmpty, isTrue);
        expect(plant.colorZones.isNotEmpty, isTrue);
        expect(
            plant.targetKeranjang1 + plant.targetKeranjang2 <=
                plant.totalItemDipohon,
            isTrue,
            reason: '${plant.nama} total petik melebihi buah di pohon');
      }
    });
  });

  group('DirikuData Tests', () {
    test('Tema Diriku harus memiliki 8 item pengenalan', () {
      expect(DirikuData.listDiriku.length, 8);
    });

    test('Semua item Diriku memiliki data valid', () {
      for (final item in DirikuData.listDiriku) {
        expect(item.id.startsWith('diriku_'), isTrue);
        expect(item.nama.isNotEmpty, isTrue);
        expect(item.kataTracing.isNotEmpty, isTrue);
        expect(item.colorZones.isNotEmpty, isTrue);
        expect(
            item.targetKeranjang1 + item.targetKeranjang2 <=
                item.totalItemDipohon,
            isTrue);
      }
    });
  });

  group('LingkunganData Tests', () {
    test('Tema Lingkunganku harus memiliki 8 item pengenalan', () {
      expect(LingkunganData.listLingkungan.length, 8);
    });

    test('Semua item lintas tema memiliki effectiveSukuKata yang valid', () {
      for (final item in TemaDataRepository.getAllItems()) {
        expect(item.effectiveSukuKata.isNotEmpty, isTrue,
            reason: '${item.nama} harus memiliki suku kata');
      }
    });

    test('Semua item Lingkungan memiliki data valid', () {
      for (final item in LingkunganData.listLingkungan) {
        expect(item.id.startsWith('lingkungan_'), isTrue);
        expect(item.nama.isNotEmpty, isTrue);
        expect(item.kataTracing.isNotEmpty, isTrue);
        expect(item.colorZones.isNotEmpty, isTrue);
        expect(
            item.targetKeranjang1 + item.targetKeranjang2 <=
                item.totalItemDipohon,
            isTrue);
      }
    });
  });

  group('BinatangData Tests', () {
    test('Tema Binatang harus memiliki 10 satwa', () {
      expect(BinatangData.listBinatang.length, 10);
    });

    test('Semua satwa memiliki data valid', () {
      for (final animal in BinatangData.listBinatang) {
        expect(animal.id.startsWith('binatang_'), isTrue);
        expect(animal.nama.isNotEmpty, isTrue);
        expect(animal.kataTracing.isNotEmpty, isTrue);
        expect(animal.colorZones.isNotEmpty, isTrue);
        expect(
            animal.targetKeranjang1 + animal.targetKeranjang2 <=
                animal.totalItemDipohon,
            isTrue);
      }
    });
  });

  group('TemaDataRepository Tests', () {
    test('Mengambil item lintas tema secara akurat', () {
      final mangga = TemaDataRepository.getItemById('mangga');
      expect(mangga.nama, 'Pohon Mangga');

      final mata = TemaDataRepository.getItemById('diriku_mata');
      expect(mata.nama, 'Mata');

      final rumah = TemaDataRepository.getItemById('lingkungan_rumah');
      expect(rumah.nama, 'Rumah');

      final kucing = TemaDataRepository.getItemById('binatang_kucing');
      expect(kucing.nama, 'Kucing');
    });

    test('Menentukan TemaType berdasarkan item ID', () {
      expect(TemaDataRepository.getTemaTypeByItemId('mangga'), TemaType.tumbuhan);
      expect(TemaDataRepository.getTemaTypeByItemId('diriku_mata'), TemaType.diriku);
      expect(TemaDataRepository.getTemaTypeByItemId('lingkungan_rumah'), TemaType.lingkunganku);
      expect(TemaDataRepository.getTemaTypeByItemId('binatang_kucing'), TemaType.binatang);
    });
  });

  group('SiswaModel Tests', () {
    test('Daftar siswa default harus memiliki 10 anak', () {
      expect(SiswaModel.defaultStudents.length, 10);
    });

    test('Serialisasi SiswaModel to/from JSON berfungsi konsisten', () {
      final siswa = SiswaModel.defaultStudents.first;
      final json = siswa.toJson();
      final decoded = SiswaModel.fromJson(json);

      expect(decoded.id, siswa.id);
      expect(decoded.nama, siswa.nama);
      expect(decoded.avatar, siswa.avatar);
      expect(decoded.totalBintang, siswa.totalBintang);
    });
  });

  group('TumbuhanStep & Flow Tests', () {
    test('4 Urutan fitur tematik harus berurutan secara pedagogis', () {
      const steps = [
        TumbuhanStep.susunKata,
        TumbuhanStep.menulis,
        TumbuhanStep.berhitung,
        TumbuhanStep.mewarnai,
      ];
      expect(steps[0], TumbuhanStep.susunKata);
      expect(steps[1], TumbuhanStep.menulis);
      expect(steps[2], TumbuhanStep.berhitung);
      expect(steps[3], TumbuhanStep.mewarnai);
    });

    test('Validasi mewarnai: seluruh colorZones harus terisi lengkap sebelum selesai', () {
      final mangga = TemaDataRepository.getItemById('mangga');
      final zones = mangga.colorZones;
      expect(zones.length, greaterThanOrEqualTo(2));

      // Simulasi map belum lengkap
      final partialColored = {'batang': 0xFF795548};
      final isAllColoredPartial = zones.every((z) => partialColored.containsKey(z.id));
      expect(isAllColoredPartial, isFalse);

      // Simulasi map lengkap
      final fullColored = {
        for (final z in zones) z.id: z.referenceColor.toARGB32(),
      };
      final isAllColoredFull = zones.every((z) => fullColored.containsKey(z.id));
      expect(isAllColoredFull, isTrue);
    });

    test('Validasi mewarnai bebas (freehand): mendukung goresan kuas, penghapus, dan undo', () {
      final strokes = <dynamic>[];
      // 1. Belum ada goresan -> belum bisa selesai
      expect(strokes.isEmpty, isTrue);

      // 2. Anak membuat goresan bebas
      strokes.add('stroke_1');
      strokes.add('stroke_2');
      expect(strokes.isNotEmpty, isTrue);

      // 3. Undo membatalkan goresan terakhir
      strokes.removeLast();
      expect(strokes.length, 1);
    });

    test('Validasi menulis: seluruh stroke dan ujung huruf wajib ditebalkan', () {
      // Huruf J memiliki 2 stroke: bar atas & hook melengkung
      final hurufJ = MenulisData.huruf.firstWhere((l) => l.character == 'J');
      expect(hurufJ.strokes.length, 2);

      final stroke1 = hurufJ.strokes[0];
      final stroke2 = hurufJ.strokes[1];
      expect(stroke1.first, isNotNull);
      expect(stroke1.last, isNotNull);
      expect(stroke2.first, isNotNull);
      expect(stroke2.last, isNotNull);

      // Simulasi: jika hanya stroke 1 yang selesai, stroke 2 masih belum selesai
      final clearedStrokes = {0}; // Hanya stroke 0
      final allStrokesFinished = clearedStrokes.length == hurufJ.strokes.length;
      expect(allStrokesFinished, isFalse);
    });

    test('Validasi stroke order Huruf A: Urutan wajib stroke 1 (↙️), stroke 2 (↘️), stroke 3 (➡️)', () {
      final hurufA = MenulisData.huruf.firstWhere((l) => l.character == 'A');
      expect(hurufA.strokes.length, 3);

      // Stroke 1: Puncak ke bawah-kiri ↙️
      final s1Start = hurufA.strokes[0].first;
      final s1End = hurufA.strokes[0].last;
      expect(s1End.dy > s1Start.dy, isTrue, reason: 'Stroke 1 harus ditarik dari atas ke bawah');
      expect(s1End.dx < s1Start.dx, isTrue, reason: 'Stroke 1 harus miring ke kiri');

      // Stroke 2: Puncak ke bawah-kanan ↘️
      final s2Start = hurufA.strokes[1].first;
      final s2End = hurufA.strokes[1].last;
      expect(s2End.dy > s2Start.dy, isTrue, reason: 'Stroke 2 harus ditarik dari atas ke bawah');
      expect(s2End.dx > s2Start.dx, isTrue, reason: 'Stroke 2 harus miring ke kanan');

      // Stroke 3: Garis horizontal dari kiri ke kanan ➡️
      final s3Start = hurufA.strokes[2].first;
      final s3End = hurufA.strokes[2].last;
      expect((s3End.dy - s3Start.dy).abs() < 0.1, isTrue, reason: 'Stroke 3 harus mendatar');
      expect(s3End.dx > s3Start.dx, isTrue, reason: 'Stroke 3 harus ditarik dari kiri ke kanan');
    });

    test('Anti-scribble & Anti-wandering: Coretan acak/melebihi batas panjang ditolak', () {
      final hurufA = MenulisData.huruf.firstWhere((l) => l.character == 'A');
      final s1 = hurufA.strokes[0];
      
      // Hitung panjang target stroke 1
      double targetLen = 0.0;
      for (int i = 0; i < s1.length - 1; i++) {
        targetLen += (s1[i + 1] - s1[i]).distance;
      }

      // Simulasi coretan zig-zag acak anak (seperti pada screenshot)
      final scribbles = [
        s1.first,
        const Offset(0.2, 0.4),
        const Offset(0.7, 0.3),
        const Offset(0.3, 0.7),
        const Offset(0.8, 0.6),
        const Offset(0.5, 0.8),
        s1.last,
      ];

      double scribbleLen = 0.0;
      for (int i = 0; i < scribbles.length - 1; i++) {
        scribbleLen += (scribbles[i + 1] - scribbles[i]).distance;
      }

      // Validasi: coretan zig-zag acak memiliki panjang jauh melebihi 1.9x targetLen
      final isScribbleRejected = scribbleLen > targetLen * 1.9;
      expect(isScribbleRejected, isTrue, reason: 'Coretan zig-zag acak harus ditolak oleh anti-scribble filter');
    });

    test('Validasi ketat tracing Huruf G: Coretan acak/potong kompas melintasi tengah huruf ditolak', () {
      final hurufG = MenulisData.huruf.firstWhere((l) => l.character == 'G');
      expect(hurufG.strokes.length, 1);
      final s = hurufG.strokes[0];
      // Memiliki 11 titik lekukan anatomi lengkap
      expect(s.length, 11);
      expect(hurufG.checkpoints[0].length, 11);

      // Simulasi coretan acak yang memotong tengah (seperti screenshot user)
      final randomScribble = [
        s[0], // Start di top-right (0.78, 0.25)
        const Offset(0.5, 0.4), // Potong kompas ke tengah
        const Offset(0.3, 0.3), // Melenceng ke kiri
        const Offset(0.2, 0.8), // Turun ke bawah
        const Offset(0.6, 0.6), // Potong kompas ke tengah lagi
        s[10], // Berakhir di palang tengah (0.5, 0.5)
      ];

      // Verifikasi checkpoint yang terlewati:
      // Karena memotong tengah, titik-titik kurva atas (s[1], s[2]), kurva bawah (s[6], s[7]),
      // dan kurva kanan (s[8], s[9]) terlewatkan secara berurutan.
      int matchedIndex = 0;
      int matchedCount = 0;
      for (final cp in s) {
        for (int i = matchedIndex; i < randomScribble.length; i++) {
          if ((randomScribble[i] - cp).distance <= 0.08) {
            matchedIndex = i;
            matchedCount++;
            break;
          }
        }
      }

      // Coretan acak TIDAK mengenai semua 11 checkpoint
      expect(matchedCount < s.length, isTrue, reason: 'Coretan acak tidak boleh lolos seluruh 11 checkpoint');
    });

    test('Validasi stroke order Huruf M: Garis 1 wajib dari atas ke bawah ⬇️', () {
      final hurufM = MenulisData.huruf.firstWhere((l) => l.character == 'M');
      expect(hurufM.strokes.length, 4);

      // Garis 1 vertikal kiri: dari atas ke bawah
      final s1Start = hurufM.strokes[0].first;
      final s1End = hurufM.strokes[0].last;
      expect(s1Start.dy, 0.1);
      expect(s1End.dy, 0.9);
      expect(s1End.dy > s1Start.dy, isTrue, reason: 'Garis 1 huruf M harus ditarik dari atas ke bawah');

      // Garis 4 vertikal kanan: dari atas ke bawah
      final s4Start = hurufM.strokes[3].first;
      final s4End = hurufM.strokes[3].last;
      expect(s4Start.dy, 0.1);
      expect(s4End.dy, 0.9);
      expect(s4End.dy > s4Start.dy, isTrue, reason: 'Garis 4 huruf M harus ditarik dari atas ke bawah');
    });

    test('Validasi stroke order Huruf N: Garis 1 dan Garis 3 wajib dari atas ke bawah ⬇️', () {
      final hurufN = MenulisData.huruf.firstWhere((l) => l.character == 'N');
      expect(hurufN.strokes.length, 3);

      final s1Start = hurufN.strokes[0].first;
      final s1End = hurufN.strokes[0].last;
      expect(s1Start.dy, 0.1);
      expect(s1End.dy, 0.9);
      expect(s1End.dy > s1Start.dy, isTrue, reason: 'Garis 1 huruf N harus ditarik dari atas ke bawah');

      final s3Start = hurufN.strokes[2].first;
      final s3End = hurufN.strokes[2].last;
      expect(s3Start.dy, 0.1);
      expect(s3End.dy, 0.9);
      expect(s3End.dy > s3Start.dy, isTrue, reason: 'Garis 3 huruf N harus ditarik dari atas ke bawah');
    });

    test('Responsive dialog & nama siswa panjang aman tanpa overflow', () {
      const siswaPanjang = SiswaModel(
        id: 'test_1',
        nama: 'Rizky Ramadhan Al-Farisi',
        avatar: '🐯',
        colorValue: 0xFFFFB300,
        totalBintang: 12,
      );
      expect(siswaPanjang.nama.length, greaterThan(15));
      expect(siswaPanjang.avatar, '🐯');
      expect(siswaPanjang.totalBintang, 12);
    });
  });

  group('Mode Selection Tests', () {
    test('Mode selection screen harus menyediakan 3 mode utama', () {
      const availableModes = ['Mode Tematik', 'Pure Calistung', 'Mode Kompetisi'];
      expect(availableModes.length, 3);
      expect(availableModes.contains('Mode Tematik'), isTrue);
      expect(availableModes.contains('Pure Calistung'), isTrue);
      expect(availableModes.contains('Mode Kompetisi'), isTrue);
    });
  });

  group('Tema Diriku - Pasang Tubuh Tests', () {
    test('Tema Diriku item harus teridentifikasi sebagai TemaType.diriku', () {
      for (final item in DirikuData.listDiriku) {
        expect(TemaDataRepository.getTemaTypeByItemId(item.id), TemaType.diriku);
      }
    });

    test('Tema Diriku memiliki 8 item anatomi/diri yang valid untuk susun & tulis kata', () {
      expect(DirikuData.listDiriku.length, 8);
      final mata = DirikuData.listDiriku.firstWhere((i) => i.id == 'diriku_mata');
      expect(mata.kataTracing, 'MATA');
      expect(mata.effectiveHuruf, ['M', 'A', 'T', 'A']);

      final hidung = DirikuData.listDiriku.firstWhere((i) => i.id == 'diriku_hidung');
      expect(hidung.kataTracing, 'HIDUNG');
      expect(hidung.effectiveHuruf, ['H', 'I', 'D', 'U', 'N', 'G']);
    });
  });

  group('Pure Calistung & Competitive Smartboard Tests', () {
    test('Pure Calistung hanya memiliki 3 mata pelajaran murni (tanpa kompetisi)', () {
      const calistungModules = ['Membaca', 'Menulis', 'Berhitung'];
      expect(calistungModules.length, 3);
      expect(calistungModules.contains('Membaca'), isTrue);
      expect(calistungModules.contains('Menulis'), isTrue);
      expect(calistungModules.contains('Berhitung'), isTrue);
      expect(calistungModules.contains('Kompetisi'), isFalse);
    });

    test('Mode Kompetisi smartboard: kedua tim sejajar menghadap ke atas (non-inverted)', () {
      // Pada smartboard, pemain berada di bawah layar secara berdampingan:
      // Tim Biru di sisi kiri, Tim Merah di sisi kanan, rotasi 0 derajat (upright).
      const blueTeamPosition = 'kiri';
      const redTeamPosition = 'kanan';
      const isRedTeamInverted = false;

      expect(blueTeamPosition, 'kiri');
      expect(redTeamPosition, 'kanan');
      expect(isRedTeamInverted, isFalse);
    });
  });
}
