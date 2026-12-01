import 'dart:io';
import 'dart:ui' as ui;

import 'package:calisgo/features/tema/data/binatang_data.dart';
import 'package:calisgo/features/tema/presentation/widgets/kandang_hewan_parts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  group('Kelinci Habitat Coordinate Tests', () {
    test('habitat_kelinci.png rasio sesuai getHabitatAspectRatio dan 8 koordinat berada di area daratan', () async {
      final bytes = await File('assets/tema/binatang/habitats/habitat_kelinci.png').readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final img = (await codec.getNextFrame()).image;
      expect(img.width, 1043);
      expect(img.height, 832);
      img.dispose();

      final kelinci = BinatangData.listBinatang.firstWhere((e) => e.id == 'binatang_kelinci');
      expect(
        AnimalHabitatConfig.getHabitatAspectRatio(kelinci.id),
        closeTo(1043.0 / 832.0, 0.0001),
      );

      final perches = AnimalHabitatConfig.getPerchPositions(kelinci.id);
      expect(perches.length, kelinci.totalItemDipohon);
      expect(perches.length, 8);

      for (final p in perches) {
        expect(p.dx, inInclusiveRange(0.14, 0.85));
        expect(p.dy, inInclusiveRange(0.33, 0.83));
      }
    });

    for (final viewportSize in const [Size(600, 460), Size(410, 250)]) {
      testWidgets(
        'AnimalPlaygroundArea menempatkan 8 kelinci di dalam habitat tanpa tumpang tindih pada ukuran ${viewportSize.width.toInt()}x${viewportSize.height.toInt()}',
        (tester) async {
          final kelinci = BinatangData.listBinatang.firstWhere((e) => e.id == 'binatang_kelinci');

          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: Center(
                  child: SizedBox(
                    width: viewportSize.width,
                    height: viewportSize.height,
                    child: AnimalPlaygroundArea(
                      plant: kelinci,
                      animalLocations: List.filled(kelinci.totalItemDipohon, 0),
                      onDragStart: () {},
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final areaRect = tester.getRect(find.byType(AnimalPlaygroundArea));
          final bunnies = find.byType(Draggable<int>);
          expect(bunnies, findsNWidgets(8));

          final rects = <Rect>[];
          for (int i = 0; i < 8; i++) {
            final rect = tester.getRect(bunnies.at(i));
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
                reason: 'Kelinci $i dan $j bertumpang tindih pada $viewportSize',
              );
            }
          }
        },
      );
    }
  });
}
