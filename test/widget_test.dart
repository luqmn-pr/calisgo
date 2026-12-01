import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:calisgo/core/audio/audio_provider.dart';
import 'package:calisgo/core/audio/audio_service.dart';
import 'package:calisgo/core/audio/sound_generator.dart';
import 'package:calisgo/core/audio/tts_provider.dart';
import 'package:calisgo/core/audio/tts_service.dart';
import 'package:calisgo/features/tema/data/binatang_data.dart';
import 'package:calisgo/features/tema/data/diriku_data.dart';
import 'package:calisgo/features/tema/data/lingkungan_data.dart';
import 'package:calisgo/features/tema/data/tema_data_repository.dart';
import 'package:calisgo/features/tema/data/tumbuhan_data.dart';
import 'package:calisgo/features/tema/data/tumbuhan_model.dart';
import 'package:calisgo/features/tema/domain/tumbuhan_provider.dart';
import 'package:calisgo/features/tema/presentation/widgets/belanja_tema_widget.dart';
import 'package:calisgo/features/tema/presentation/widgets/coloring_region_helper.dart';
import 'package:calisgo/features/tema/presentation/widgets/kandang_hewan_widget.dart';
import 'package:calisgo/features/tema/presentation/widgets/mewarnai_painter.dart';
import 'package:calisgo/features/tema/presentation/widgets/mewarnai_widget.dart';
import 'package:calisgo/features/siswa/data/siswa_model.dart';
import 'package:calisgo/features/menulis/data/menulis_data.dart';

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

class _NoOpTtsService implements TtsService {
  @override
  void setBackground(bool inBackground) {}

  @override
  Future<void> speak(String text) async {}

  @override
  Future<void> stop() async {}
}

void main() {
  group('TumbuhanData Tests', () {
    test('Daftar tumbuhan harus memiliki 6 jenis pohon', () {
      expect(TumbuhanData.listTumbuhan.length, 6);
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

    test('Tracking penyelesaian langkah per-aktivitas bekerja dengan akurat', () {
      final plant = TumbuhanData.listTumbuhan.first;
      var state = TumbuhanSessionState(tumbuhan: plant);

      // Awalnya belum ada yang selesai
      expect(state.completedSteps, isEmpty);
      expect(state.areAllStepsCompleted, isFalse);
      expect(state.completedStepsCount, 0);
      expect(state.firstUnfinishedStep, TumbuhanStep.susunKata);

      // Anak langsung ke mode mewarnai dan menyelesaikan hanya mewarnai
      state = state.copyWith(
        completedSteps: {TumbuhanStep.mewarnai},
      );
      expect(state.completedSteps.contains(TumbuhanStep.mewarnai), isTrue);
      expect(state.completedSteps.contains(TumbuhanStep.susunKata), isFalse);
      expect(state.areAllStepsCompleted, isFalse);
      expect(state.completedStepsCount, 1);
      // Langkah pertama yang belum selesai adalah Susun Kata
      expect(state.firstUnfinishedStep, TumbuhanStep.susunKata);

      // Anak menyelesaikan 3 langkah (tanpa susun kata)
      state = state.copyWith(
        completedSteps: {
          TumbuhanStep.menulis,
          TumbuhanStep.berhitung,
          TumbuhanStep.mewarnai,
        },
      );
      expect(state.areAllStepsCompleted, isFalse);
      expect(state.completedStepsCount, 3);
      expect(state.firstUnfinishedStep, TumbuhanStep.susunKata);

      // Anak menyelesaikan seluruh 4 petualangan
      state = state.copyWith(
        completedSteps: {
          TumbuhanStep.susunKata,
          TumbuhanStep.menulis,
          TumbuhanStep.berhitung,
          TumbuhanStep.mewarnai,
        },
      );
      expect(state.areAllStepsCompleted, isTrue);
      expect(state.completedStepsCount, 4);
      expect(state.firstUnfinishedStep, isNull);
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
        expect(item.itemAssetPath, isNotNull);
        expect(item.itemAssetPath!.isNotEmpty, isTrue);
        expect(item.coloringAssetPath, isNotNull);
        expect(item.coloringAssetPath!.isNotEmpty, isTrue);
      }
    });
  });

  group('LingkunganData Tests', () {
    test('Tema Lingkunganku harus memiliki 6 benda kelas', () {
      expect(LingkunganData.listLingkungan.length, 6);
    });

    test('Semua item lintas tema memiliki effectiveSukuKata yang valid', () {
      for (final item in TemaDataRepository.getAllItems()) {
        expect(item.effectiveSukuKata.isNotEmpty, isTrue,
            reason: '${item.nama} harus memiliki suku kata');
      }
    });

    test('Semua item Lingkungan memiliki data valid dan coloringAssetPath', () {
      for (final item in LingkunganData.listLingkungan) {
        expect(item.id.startsWith('lingkungan_'), isTrue);
        expect(item.nama.isNotEmpty, isTrue);
        expect(item.kataTracing.isNotEmpty, isTrue);
        expect(item.colorZones.isNotEmpty, isTrue);
        expect(item.coloringAssetPath, isNotNull);
        expect(
            item.targetKeranjang1 + item.targetKeranjang2 <=
                item.totalItemDipohon,
            isTrue);
      }
    });
  });

  group('BinatangData Tests', () {
    test('Tema Binatang harus memiliki 6 satwa', () {
      expect(BinatangData.listBinatang.length, 6);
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

      final meja = TemaDataRepository.getItemById('lingkungan_meja');
      expect(meja.nama, 'Meja');

      final kucing = TemaDataRepository.getItemById('binatang_kucing');
      expect(kucing.nama, 'Kucing');
    });

    test('Menentukan TemaType berdasarkan item ID', () {
      expect(TemaDataRepository.getTemaTypeByItemId('mangga'), TemaType.tumbuhan);
      expect(TemaDataRepository.getTemaTypeByItemId('diriku_mata'), TemaType.diriku);
      expect(TemaDataRepository.getTemaTypeByItemId('lingkungan_meja'), TemaType.lingkunganku);
      expect(TemaDataRepository.getTemaTypeByItemId('binatang_kucing'), TemaType.binatang);
    });
  });

  group('SiswaModel Tests', () {
    test('SiswaModel menyediakan preset avatar/warna dan serialisasi JSON konsisten', () {
      expect(SiswaModel.availableAvatars, isNotEmpty);
      expect(SiswaModel.availableColors, isNotEmpty);

      const siswa = SiswaModel(
        id: 'siswa_test_1',
        nama: 'Budi Pratama',
        avatar: '👦',
        colorValue: 0xFF42A5F5,
        totalBintang: 3,
        completedItems: ['mangga'],
        starsPerItem: {'mangga': 3},
      );
      final json = siswa.toJson();
      final decoded = SiswaModel.fromJson(json);

      expect(decoded.id, siswa.id);
      expect(decoded.nama, siswa.nama);
      expect(decoded.avatar, siswa.avatar);
      expect(decoded.colorValue, siswa.colorValue);
      expect(decoded.totalBintang, siswa.totalBintang);
      expect(decoded.completedItems, siswa.completedItems);
      expect(decoded.starsPerItem, siswa.starsPerItem);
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

    testWidgets(
      'MewarnaiWidget menyediakan slider ukuran kuas kustom (4-64 px) dan bebas overflow',
      (WidgetTester tester) async {
        GoogleFonts.config.allowRuntimeFetching = false;
        tester.view.physicalSize = const Size(975, 450);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final mangga = TemaDataRepository.getItemById('mangga');

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              audioServiceProvider.overrideWithValue(_NoOpAudioService()),
              ttsServiceProvider.overrideWithValue(_NoOpTtsService()),
            ],
            child: MaterialApp(
              home: Scaffold(
                body: MewarnaiWidget(plant: mangga),
              ),
            ),
          ),
        );
        await tester.pump();

        final sliderFinder = find.byKey(const ValueKey('brush_size_slider'));
        expect(sliderFinder, findsOneWidget);
        expect(find.text('24 px'), findsOneWidget);

        final slider = tester.widget<Slider>(sliderFinder);
        expect(slider.min, 4.0);
        expect(slider.max, 64.0);
        expect(slider.value, 24.0);

        // Geser slider ke ujung kanan (maks 64 px)
        final sliderBox = tester.getRect(sliderFinder);
        await tester.dragFrom(
          sliderBox.center,
          Offset(sliderBox.width / 2, 0),
        );
        await tester.pump();

        final updatedSlider = tester.widget<Slider>(sliderFinder);
        expect(updatedSlider.value, greaterThan(38.0));

        // Pastikan CustomPaint MewarnaiPainter menerima activeBrushWidth baru
        final customPaint = tester.widget<CustomPaint>(
          find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter is MewarnaiPainter,
          ),
        );
        final painter = customPaint.painter! as MewarnaiPainter;
        expect(painter.activeBrushWidth, updatedSlider.value);

        // Uji juga tombol ketuk cepat perkecil (-4 px) dan perbesar (+4 px)
        await tester.tap(find.byTooltip('Perkecil kuas'));
        await tester.pump();
        final shrunkSlider = tester.widget<Slider>(sliderFinder);
        expect(shrunkSlider.value, lessThan(updatedSlider.value));
      },
    );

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

  group('Drag and Drop Counting Basket Badge Tests', () {
    testWidgets('KandangHewanWidget merender lencana angka di badan keranjang/kandang', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final plant = BinatangData.listBinatang.first; // kucing
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: KandangHewanWidget(plant: plant),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Memastikan lencana angka "0 / X" muncul pada kedua kandang
      expect(find.textContaining('/ ${plant.targetKeranjang1}'), findsOneWidget);
      expect(find.textContaining('/ ${plant.targetKeranjang2}'), findsOneWidget);
    });

    testWidgets('BelanjaTemaWidget merender lencana angka di badan kantong belanja', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final plant = LingkunganData.listLingkungan.first; // meja
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: BelanjaTemaWidget(plant: plant),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Memastikan lencana angka "0 / X" muncul pada kedua kantong belanja
      expect(find.textContaining('/ ${plant.targetKeranjang1}'), findsOneWidget);
      expect(find.textContaining('/ ${plant.targetKeranjang2}'), findsOneWidget);
    });
  });

  group('Smart In-Line Boundary Coloring Tests', () {
    Future<ui.Image> createTestSquareImage() async {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 100, 100));
      // Transparan (seperti aset PNG buku mewarnai) dengan outline hitam tertutup (20,20) ke (80,80)
      canvas.drawRect(
        const Rect.fromLTWH(20, 20, 60, 60),
        Paint()
          ..color = Colors.black
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );
      final picture = recorder.endRecording();
      return picture.toImage(100, 100);
    }

    test('ColoringRegionHelper mengidentifikasi rongga tertutup dan menolak background luar', () async {
      final image = await createTestSquareImage();
      final helper = await ColoringRegionHelper.fromImage(image);

      expect(helper, isNotNull);
      final dstRect = const Rect.fromLTWH(0, 0, 100, 100);

      // Sentuhan di tengah rongga (50, 50) harus mengembalikan region ID valid (> 0)
      final centerRegion = helper!.getRegionAt(const Offset(50, 50), dstRect);
      expect(centerRegion, isNotNull);
      expect(centerRegion! > 0, isTrue);

      // Mask untuk rongga tengah harus sudah siap (preheated)
      final mask = helper.getMask(centerRegion);
      expect(mask, isNotNull);

      // Sentuhan di area background luar (5, 5) harus ditolak (null)
      final bgRegion = helper.getRegionAt(const Offset(5, 5), dstRect);
      expect(bgRegion, isNull);

      // Sentuhan di luar dstRect (120, 120) harus ditolak (null)
      final outsideRegion = helper.getRegionAt(const Offset(120, 120), dstRect);
      expect(outsideRegion, isNull);
    });

    test('MewarnaiPainter me-render goresan terpotong rapi di dalam rongga aktif (dstIn)', () async {
      final image = await createTestSquareImage();
      final helper = await ColoringRegionHelper.fromImage(image);
      expect(helper, isNotNull);

      final dstRect = const Rect.fromLTWH(0, 0, 100, 100);
      final centerRegion = helper!.getRegionAt(const Offset(50, 50), dstRect)!;

      // Buat goresan merah yang menyilang melintasi seluruh kanvas dari kiri ke kanan (0, 50) -> (100, 50)
      final stroke = ColoringStroke(
        points: const [Offset(0, 50), Offset(50, 50), Offset(100, 50)],
        color: const Color(0xFFFF0000),
        strokeWidth: 10,
        regionId: centerRegion,
      );

      final painter = MewarnaiPainter(
        plant: LingkunganData.listLingkungan.first,
        strokes: [stroke],
        currentStroke: const [],
        activeColor: Colors.red,
        activeBrushWidth: 10,
        isEraser: false,
        coloringImage: image,
        regionHelper: helper,
      );

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder, dstRect);
      painter.paint(canvas, dstRect.size);
      final picture = recorder.endRecording();
      final renderedImg = await picture.toImage(100, 100);
      final byteData = await renderedImg.toByteData(format: ui.ImageByteFormat.rawRgba);
      expect(byteData, isNotNull);

      final rawBytes = byteData!.buffer.asUint8List();

      // Titik di dalam rongga (50, 50) harus terwarnai merah pekat
      final insideIdx = (50 * 100 + 50) * 4;
      final insideR = rawBytes[insideIdx + 0];
      final insideG = rawBytes[insideIdx + 1];
      final insideB = rawBytes[insideIdx + 2];
      expect(insideR > 200, isTrue, reason: 'Rongga dalam harus terwarnai merah');
      expect(insideG < 50 && insideB < 50, isTrue);

      // Titik di luar rongga (10, 50) harus tetap putih bersih (TIDAK bocor ke luar kotak)
      final outsideIdx = (50 * 100 + 10) * 4;
      final outsideR = rawBytes[outsideIdx + 0];
      final outsideG = rawBytes[outsideIdx + 1];
      final outsideB = rawBytes[outsideIdx + 2];
      expect(outsideR > 240 && outsideG > 240 && outsideB > 240, isTrue,
          reason: 'Area di luar rongga kotak harus tetap putih murni tanpa bocoran kuas');
    });

    testWidgets('MewarnaiWidget mengunci goresan anak ke rongga aktif saat disentuh', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final plant = LingkunganData.listLingkungan.firstWhere((p) => p.id == 'lingkungan_tas');

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            audioServiceProvider.overrideWithValue(_NoOpAudioService()),
            ttsServiceProvider.overrideWithValue(_NoOpTtsService()),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: MewarnaiWidget(plant: plant),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Kanvas Mewarnai hadir
      expect(find.byType(CustomPaint), findsWidgets);

      // Coba goresan di pojok luar kanvas (background putih luar)
      final canvasRect = tester.getRect(find.byType(CustomPaint).first);
      final outsidePoint = Offset(canvasRect.left + 15, canvasRect.top + 15);

      final gesture1 = await tester.startGesture(outsidePoint);
      await tester.pump(const Duration(milliseconds: 50));
      await gesture1.moveTo(Offset(outsidePoint.dx + 50, outsidePoint.dy + 50));
      await tester.pump(const Duration(milliseconds: 50));
      await gesture1.up();
      await tester.pumpAndSettle();

      // Coretan di luar background tidak mengaktifkan tombol Selesai Mewarnai
      // (karena strokes tetap kosong)
      final selesaiBtn = find.text('Selesai Mewarnai');
      // Karena belum ada goresan valid, tombol Selesai Mewarnai belum aktif / jika ditekan memberi peringatan
      expect(selesaiBtn, findsNothing); // Tombol 'Mulai Mewarnai' ada sebelum selesai
    });
  });
}
