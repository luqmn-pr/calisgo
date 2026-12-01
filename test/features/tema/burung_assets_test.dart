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

  group('Burung Habitat & Sangkar Burung Tests', () {
    test('habitat_burung (4:3) dan 4 aset sangkar burung (1024x1024) valid', () async {
      final hab = await _loadImageFromDisk('assets/tema/binatang/habitats/habitat_burung.png');
      expect(hab.width, 840);
      expect(hab.height, 630);
      hab.dispose();

      for (final p in const [
        'assets/tema/binatang/cages/birdcage_blue.png',
        'assets/tema/binatang/cages/birdcage_blue_front.png',
        'assets/tema/binatang/cages/birdcage_green.png',
        'assets/tema/binatang/cages/birdcage_green_front.png',
      ]) {
        final f = File(p);
        expect(await f.exists(), isTrue);
        expect(await f.length(), lessThan(200 * 1024));
        final img = await _loadImageFromDisk(p);
        expect(img.width, 1024);
        expect(img.height, 1024);
        img.dispose();
      }
    });

    test('8 posisi burung berada di atas pohon atau hamparan rumput/tunggul tanpa keluar habitat', () {
      final burung = BinatangData.listBinatang.firstWhere((e) => e.id == 'binatang_burung');
      expect(
        AnimalHabitatConfig.getHabitatAspectRatio(burung.id),
        closeTo(840.0 / 630.0, 0.0001),
      );
      final perches = AnimalHabitatConfig.getPerchPositions(burung.id);
      expect(perches.length, burung.totalItemDipohon);
      expect(perches.length, 8);

      for (final p in perches) {
        expect(p.dx, inInclusiveRange(0.20, 0.76));
        expect(p.dy, inInclusiveRange(0.20, 0.88));
      }
    });

    for (final viewportSize in const [Size(600, 460), Size(410, 250)]) {
      testWidgets(
        'AnimalPlaygroundArea menempatkan 8 burung di dalam habitat tanpa tumpang tindih pada ${viewportSize.width.toInt()}x${viewportSize.height.toInt()}',
        (tester) async {
          final burung = BinatangData.listBinatang.firstWhere((e) => e.id == 'binatang_burung');

          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: Center(
                  child: SizedBox(
                    width: viewportSize.width,
                    height: viewportSize.height,
                    child: AnimalPlaygroundArea(
                      plant: burung,
                      animalLocations: List.filled(burung.totalItemDipohon, 0),
                      onDragStart: () {},
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final areaRect = tester.getRect(find.byType(AnimalPlaygroundArea));
          final birds = find.byType(Draggable<int>);
          expect(birds, findsNWidgets(8));

          final rects = <Rect>[];
          for (int i = 0; i < 8; i++) {
            final rect = tester.getRect(birds.at(i));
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
                reason: 'Burung $i dan $j bertumpang tindih pada $viewportSize',
              );
            }
          }
        },
      );
    }

    testWidgets('KandangHewanWidget menggunakan aset sangkar burung biru & hijau untuk Burung', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final burung = BinatangData.listBinatang.firstWhere((e) => e.id == 'binatang_burung');

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            audioServiceProvider.overrideWithValue(_NoOpAudioService()),
            ttsServiceProvider.overrideWithValue(_NoOpTtsService()),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: KandangHewanWidget(plant: burung),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final assets = tester
          .widgetList<Image>(find.byType(Image))
          .map((w) => w.image)
          .whereType<AssetImage>()
          .map((a) => a.assetName)
          .toSet();
      expect(assets, contains('assets/tema/binatang/cages/birdcage_blue.png'));
      expect(assets, contains('assets/tema/binatang/cages/birdcage_blue_front.png'));
      expect(assets, contains('assets/tema/binatang/cages/birdcage_green.png'));
      expect(assets, contains('assets/tema/binatang/cages/birdcage_green_front.png'));
      expect(assets, isNot(contains('assets/tema/binatang/cages/cage_blue.png')));
    });
  });
}
