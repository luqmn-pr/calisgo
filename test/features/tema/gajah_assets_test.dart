import 'dart:io';
import 'dart:ui' as ui;

import 'package:calisgo/core/audio/audio_provider.dart';
import 'package:calisgo/core/audio/audio_service.dart';
import 'package:calisgo/core/audio/sound_generator.dart';
import 'package:calisgo/core/audio/tts_provider.dart';
import 'package:calisgo/core/audio/tts_service.dart';
import 'package:calisgo/features/tema/data/binatang_data.dart';
import 'package:calisgo/features/tema/presentation/widgets/kandang_hewan_parts.dart';
import 'package:calisgo/features/tema/presentation/widgets/kandang_hewan_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

Future<ui.Image> _loadImageFromDisk(String relativePath) async {
  final bytes = await File(relativePath).readAsBytes();
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  return frame.image;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Gajah Habitat & Cage Assets Tests', () {
    test('habitat_gajah.png (4:3) & semua 4 aset kandang jeruji (1024x1024) valid dan seragam ukuran', () async {
      final habitatImg = await _loadImageFromDisk('assets/tema/binatang/habitats/habitat_gajah.png');
      expect(habitatImg.width, 840);
      expect(habitatImg.height, 630);
      habitatImg.dispose();

      for (final cagePath in const [
        'assets/tema/binatang/cages/cage_gajah_blue.png',
        'assets/tema/binatang/cages/cage_gajah_blue_front.png',
        'assets/tema/binatang/cages/cage_gajah_green.png',
        'assets/tema/binatang/cages/cage_gajah_green_front.png',
      ]) {
        final file = File(cagePath);
        expect(await file.exists(), isTrue, reason: '$cagePath harus ada');
        expect(await file.length(), lessThan(220 * 1024), reason: '$cagePath terlalu besar');
        final img = await _loadImageFromDisk(cagePath);
        expect(img.width, 1024, reason: '$cagePath lebar harus tetap 1024');
        expect(img.height, 1024, reason: '$cagePath tinggi harus tetap 1024');
        img.dispose();
      }
    });

    test('6 koordinat perca gajah berada di daratan habitat tanpa tumpang tindih', () {
      final gajah = BinatangData.listBinatang.firstWhere((e) => e.id == 'binatang_gajah');
      final perches = AnimalHabitatConfig.getPerchPositions(gajah.id);
      expect(perches.length, gajah.totalItemDipohon);
      expect(perches.length, 6);

      for (int i = 0; i < perches.length; i++) {
        expect(perches[i].dx, inInclusiveRange(0.15, 0.85));
        expect(perches[i].dy, inInclusiveRange(0.38, 0.85));
        for (int j = i + 1; j < perches.length; j++) {
          final dist = (perches[i] - perches[j]).distance;
          expect(dist, greaterThan(0.24), reason: 'Posisi gajah $i dan $j terlalu berdekatan');
        }
      }
    });

    for (final viewportSize in const [Size(600, 460), Size(410, 250)]) {
      testWidgets(
        'AnimalPlaygroundArea menempatkan 6 gajah rapi di habitat 4:3 pada ukuran ${viewportSize.width.toInt()}x${viewportSize.height.toInt()}',
        (tester) async {
          final gajah = BinatangData.listBinatang.firstWhere((e) => e.id == 'binatang_gajah');

          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: Center(
                  child: SizedBox(
                    width: viewportSize.width,
                    height: viewportSize.height,
                    child: AnimalPlaygroundArea(
                      plant: gajah,
                      animalLocations: List.filled(gajah.totalItemDipohon, 0),
                      onDragStart: () {},
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final areaRect = tester.getRect(find.byType(AnimalPlaygroundArea));
          final elephants = find.byType(Draggable<int>);
          expect(elephants, findsNWidgets(6));

          final rects = <Rect>[];
          for (int i = 0; i < 6; i++) {
            final rect = tester.getRect(elephants.at(i));
            expect(rect.left, greaterThanOrEqualTo(areaRect.left));
            expect(rect.right, lessThanOrEqualTo(areaRect.right));
            expect(rect.top, greaterThanOrEqualTo(areaRect.top));
            expect(rect.bottom, lessThanOrEqualTo(areaRect.bottom));
            rects.add(rect);
          }

          for (int i = 0; i < rects.length; i++) {
            for (int j = i + 1; j < rects.length; j++) {
              expect(
                rects[i].overlaps(rects[j]),
                isFalse,
                reason: 'Anak gajah $i dan $j bertumpang tindih pada $viewportSize',
              );
            }
          }
        },
      );
    }

    testWidgets('KandangHewanWidget memilih kandang jeruji khusus gajah dan mempertahankan kandang kucing', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final gajah = BinatangData.listBinatang.firstWhere((e) => e.id == 'binatang_gajah');
      final kucing = BinatangData.listBinatang.firstWhere((e) => e.id == 'binatang_kucing');

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            audioServiceProvider.overrideWithValue(_NoOpAudioService()),
            ttsServiceProvider.overrideWithValue(_NoOpTtsService()),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: KandangHewanWidget(plant: gajah),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final gajahAssets = tester
          .widgetList<Image>(find.byType(Image))
          .map((w) => w.image)
          .whereType<AssetImage>()
          .map((a) => a.assetName)
          .toSet();
      expect(gajahAssets, contains('assets/tema/binatang/cages/cage_gajah_blue.png'));
      expect(gajahAssets, contains('assets/tema/binatang/cages/cage_gajah_blue_front.png'));
      expect(gajahAssets, contains('assets/tema/binatang/cages/cage_gajah_green.png'));
      expect(gajahAssets, contains('assets/tema/binatang/cages/cage_gajah_green_front.png'));
      expect(gajahAssets, isNot(contains('assets/tema/binatang/cages/cage_blue.png')));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            audioServiceProvider.overrideWithValue(_NoOpAudioService()),
            ttsServiceProvider.overrideWithValue(_NoOpTtsService()),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: KandangHewanWidget(plant: kucing),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final kucingAssets = tester
          .widgetList<Image>(find.byType(Image))
          .map((w) => w.image)
          .whereType<AssetImage>()
          .map((a) => a.assetName)
          .toSet();
      expect(kucingAssets, contains('assets/tema/binatang/cages/cage_blue.png'));
      expect(kucingAssets, contains('assets/tema/binatang/cages/cage_green.png'));
      expect(kucingAssets, isNot(contains('assets/tema/binatang/cages/cage_gajah_blue.png')));
    });
  });
}
