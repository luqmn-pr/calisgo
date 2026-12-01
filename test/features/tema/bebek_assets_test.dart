import 'dart:io';
import 'dart:ui' as ui;

import 'package:calisgo/features/tema/data/binatang_data.dart';
import 'package:calisgo/features/tema/presentation/widgets/coloring_region_helper.dart';
import 'package:calisgo/features/tema/presentation/widgets/kandang_hewan_parts.dart';
import 'package:calisgo/features/tema/presentation/widgets/mewarnai_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

Future<ui.Image> _loadImageFromDisk(String relativePath) async {
  final bytes = await File(relativePath).readAsBytes();
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  return frame.image;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  group('Bebek Big Pond Habitat Tests', () {
    test('habitat_bebek.png berukuran 840x630 (4:3) dan 8 koordinat bebek di dalam area kolam/tepian', () async {
      final bytes = await File('assets/tema/binatang/habitats/habitat_bebek.png').readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final img = (await codec.getNextFrame()).image;
      expect(img.width, 840);
      expect(img.height, 630);
      img.dispose();

      final bebek = BinatangData.listBinatang.firstWhere((e) => e.id == 'binatang_bebek');
      expect(
        AnimalHabitatConfig.getHabitatAspectRatio(bebek.id),
        closeTo(840.0 / 630.0, 0.0001),
      );

      final perches = AnimalHabitatConfig.getPerchPositions(bebek.id);
      expect(perches.length, bebek.totalItemDipohon);
      expect(perches.length, 8);

      for (final p in perches) {
        expect(p.dx, inInclusiveRange(0.20, 0.80));
        expect(p.dy, inInclusiveRange(0.40, 0.89));
      }
    });

    for (final viewportSize in const [Size(600, 460), Size(410, 250)]) {
      testWidgets(
        'AnimalPlaygroundArea menempatkan 8 bebek di dalam kolam & tepian tanpa tumpang tindih pada ${viewportSize.width.toInt()}x${viewportSize.height.toInt()}',
        (tester) async {
          final bebek = BinatangData.listBinatang.firstWhere((e) => e.id == 'binatang_bebek');

          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: Center(
                  child: SizedBox(
                    width: viewportSize.width,
                    height: viewportSize.height,
                    child: AnimalPlaygroundArea(
                      plant: bebek,
                      animalLocations: List.filled(bebek.totalItemDipohon, 0),
                      onDragStart: () {},
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final areaRect = tester.getRect(find.byType(AnimalPlaygroundArea));
          final ducks = find.byType(Draggable<int>);
          expect(ducks, findsNWidgets(8));

          final rects = <Rect>[];
          for (int i = 0; i < 8; i++) {
            final rect = tester.getRect(ducks.at(i));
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
                reason: 'Bebek $i dan $j bertumpang tindih pada $viewportSize',
              );
            }
          }
        },
      );
    }
  });

  group('Bebek Coloring Canvas Tests', () {
    test('color_bebek.png berukuran <200KB dan rongga kepala/badan/sayap/paruh/kaki tertutup rapat', () async {
      final file = File('assets/tema/binatang/coloring/color_bebek.png');
      expect(await file.exists(), isTrue);
      final byteLen = await file.length();
      expect(byteLen, lessThan(200 * 1024));

      final image = await _loadImageFromDisk(file.path);
      expect(image.width, 800);
      expect(image.height, 800);

      final helper = await ColoringRegionHelper.fromImage(image);
      expect(helper, isNotNull);

      const canvasSize = Size(400, 400);
      final dstRect = MewarnaiPainter.computeDstRect(canvasSize, image);

      Offset fracPoint(double u, double v) => Offset(
            dstRect.left + dstRect.width * u,
            dstRect.top + dstRect.height * v,
          );

      // Pojok luar kanvas harus tetap background luar (null)
      expect(helper!.getRegionAt(Offset(dstRect.left + 2, dstRect.top + 2), dstRect), isNull);
      expect(helper.getRegionAt(Offset(dstRect.right - 2, dstRect.top + 2), dstRect), isNull);
      expect(helper.getRegionAt(Offset(dstRect.left + 2, dstRect.bottom - 2), dstRect), isNull);

      final head = helper.getRegionAt(fracPoint(0.540, 0.200), dstRect);
      final belly = helper.getRegionAt(fracPoint(0.474, 0.699), dstRect);
      final rightWing = helper.getRegionAt(fracPoint(0.731, 0.669), dstRect);
      final upperBill = helper.getRegionAt(fracPoint(0.371, 0.389), dstRect);
      final lowerBill = helper.getRegionAt(fracPoint(0.470, 0.440), dstRect);
      final tongue = helper.getRegionAt(fracPoint(0.374, 0.457), dstRect);
      final leftFoot = helper.getRegionAt(fracPoint(0.192, 0.839), dstRect);
      final rightFoot = helper.getRegionAt(fracPoint(0.555, 0.855), dstRect);

      expect(head, isNotNull);
      expect(belly, isNotNull);
      expect(rightWing, isNotNull);
      expect(upperBill, isNotNull);
      expect(lowerBill, isNotNull);
      expect(tongue, isNotNull);
      expect(leftFoot, isNotNull);
      expect(rightFoot, isNotNull);

      // Pastikan setiap bagian utama memiliki ID rongga yang terpisah
      final distinct = {
        head,
        belly,
        rightWing,
        upperBill,
        lowerBill,
        tongue,
        leftFoot,
        rightFoot,
      };
      expect(distinct.length, 8);

      // Cek render masking pada badan bebek tidak bocor ke sudut luar kanvas
      final bebek = BinatangData.listBinatang.firstWhere((e) => e.id == 'binatang_bebek');
      expect(bebek.coloringAssetPath, file.path);

      final stroke = ColoringStroke(
        points: [fracPoint(0.474, 0.699), fracPoint(0.500, 0.720)],
        color: Colors.amber,
        strokeWidth: 40,
        regionId: belly,
      );
      final painter = MewarnaiPainter(
        plant: bebek,
        strokes: [stroke],
        currentStroke: const [],
        activeColor: Colors.amber,
        activeBrushWidth: 40,
        isEraser: false,
        coloringImage: image,
        regionHelper: helper,
      );

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder, Offset.zero & canvasSize);
      painter.paint(canvas, canvasSize);
      final rendered = await recorder.endRecording().toImage(400, 400);
      final rgba = (await rendered.toByteData(format: ui.ImageByteFormat.rawRgba))!
          .buffer
          .asUint8List();

      const cornerIdx = (2 * 400 + 2) * 4;
      expect(rgba[cornerIdx], greaterThan(245));
      expect(rgba[cornerIdx + 1], greaterThan(245));
      expect(rgba[cornerIdx + 2], greaterThan(245));

      rendered.dispose();
      helper.dispose();
      image.dispose();
    });
  });
}
