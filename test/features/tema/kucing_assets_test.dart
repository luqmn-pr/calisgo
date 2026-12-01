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

  group('Kucing Assets & Coordinate Revision Tests', () {
    test('color_kucing.png berukuran ideal (<200KB) dan setiap rongga utama tertutup rapat', () async {
      final file = File('assets/tema/binatang/coloring/color_kucing.png');
      expect(await file.exists(), isTrue);
      final byteLen = await file.length();
      expect(byteLen, lessThan(200 * 1024));

      final image = await _loadImageFromDisk(file.path);
      final helper = await ColoringRegionHelper.fromImage(image);
      expect(helper, isNotNull);

      const canvasSize = Size(400, 400);
      final dstRect = MewarnaiPainter.computeDstRect(canvasSize, image);

      Offset fracPoint(double u, double v) => Offset(
            dstRect.left + dstRect.width * u,
            dstRect.top + dstRect.height * v,
          );

      // Pojok luar kanvas harus tetap dianggap background luar (null)
      expect(helper!.getRegionAt(Offset(dstRect.left + 2, dstRect.top + 2), dstRect), isNull);
      expect(helper.getRegionAt(Offset(dstRect.right - 2, dstRect.top + 2), dstRect), isNull);
      expect(helper.getRegionAt(Offset(dstRect.left + 2, dstRect.bottom - 2), dstRect), isNull);

      final head = helper.getRegionAt(fracPoint(0.478, 0.280), dstRect);
      final leftEar = helper.getRegionAt(fracPoint(0.301, 0.169), dstRect);
      final rightEar = helper.getRegionAt(fracPoint(0.654, 0.169), dstRect);
      final chest = helper.getRegionAt(fracPoint(0.478, 0.570), dstRect);
      final body = helper.getRegionAt(fracPoint(0.478, 0.716), dstRect);
      final leftLeg = helper.getRegionAt(fracPoint(0.309, 0.756), dstRect);
      final rightLeg = helper.getRegionAt(fracPoint(0.646, 0.756), dstRect);
      final tail = helper.getRegionAt(fracPoint(0.781, 0.621), dstRect);
      final frontLeftPaw = helper.getRegionAt(fracPoint(0.418, 0.887), dstRect);
      final frontRightPaw = helper.getRegionAt(fracPoint(0.537, 0.887), dstRect);

      expect(head, isNotNull);
      expect(leftEar, isNotNull);
      expect(rightEar, isNotNull);
      expect(chest, isNotNull);
      expect(body, isNotNull);
      expect(leftLeg, isNotNull);
      expect(rightLeg, isNotNull);
      expect(tail, isNotNull);
      expect(frontLeftPaw, isNotNull);
      expect(frontRightPaw, isNotNull);

      // Pastikan setiap bagian utama memiliki ID rongga yang terpisah
      final distinct = {
        head,
        leftEar,
        rightEar,
        chest,
        body,
        leftLeg,
        rightLeg,
        tail,
        frontLeftPaw,
        frontRightPaw,
      };
      expect(distinct.length, 10);

      // Cek render masking pada wajah tidak bocor ke tepi luar kanvas
      final stroke = ColoringStroke(
        points: [fracPoint(0.478, 0.280), fracPoint(0.495, 0.300)],
        color: Colors.orange,
        strokeWidth: 40,
        regionId: head,
      );
      final painter = MewarnaiPainter(
        plant: BinatangData.listBinatang.firstWhere((e) => e.id == 'binatang_kucing'),
        strokes: [stroke],
        currentStroke: const [],
        activeColor: Colors.orange,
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

      // Sudut luar (2, 2) harus tetap putih murni
      const cornerIdx = (2 * 400 + 2) * 4;
      expect(rgba[cornerIdx], greaterThan(245));
      expect(rgba[cornerIdx + 1], greaterThan(245));
      expect(rgba[cornerIdx + 2], greaterThan(245));

      helper.dispose();
      image.dispose();
      rendered.dispose();
    });

    test('cat_playground.png (4:3) & 8 koordinat perca kucing tersusun rapi tanpa bertumpukan', () async {
      final file = File('assets/tema/binatang/habitats/cat_playground.png');
      expect(await file.exists(), isTrue);
      final image = await _loadImageFromDisk(file.path);
      expect(image.width, 840);
      expect(image.height, 630);
      image.dispose();

      final kucing = BinatangData.listBinatang.firstWhere((e) => e.id == 'binatang_kucing');
      final perches = AnimalHabitatConfig.getPerchPositions(kucing.id);
      expect(perches.length, kucing.totalItemDipohon);
      expect(perches.length, 8);

      for (int i = 0; i < perches.length; i++) {
        expect(perches[i].dx, inInclusiveRange(0.10, 0.90));
        expect(perches[i].dy, inInclusiveRange(0.20, 0.90));
        for (int j = i + 1; j < perches.length; j++) {
          final dist = (perches[i] - perches[j]).distance;
          expect(dist, greaterThan(0.24), reason: 'Posisi kucing $i dan $j terlalu berdekatan');
        }
      }
    });

    for (final viewportSize in const [Size(600, 460), Size(410, 250)]) {
      testWidgets(
        'AnimalPlaygroundArea menempatkan 8 kucing di dalam bingkai pada ukuran ${viewportSize.width.toInt()}x${viewportSize.height.toInt()}',
        (tester) async {
          final kucing = BinatangData.listBinatang.firstWhere((e) => e.id == 'binatang_kucing');

          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: Center(
                  child: SizedBox(
                    width: viewportSize.width,
                    height: viewportSize.height,
                    child: AnimalPlaygroundArea(
                      plant: kucing,
                      animalLocations: List.filled(kucing.totalItemDipohon, 0),
                      onDragStart: () {},
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final areaRect = tester.getRect(find.byType(AnimalPlaygroundArea));
          final kittens = find.byType(Draggable<int>);
          expect(kittens, findsNWidgets(8));

          final rects = <Rect>[];
          for (int i = 0; i < 8; i++) {
            final rect = tester.getRect(kittens.at(i));
            expect(rect.left, greaterThanOrEqualTo(areaRect.left));
            expect(rect.right, lessThanOrEqualTo(areaRect.right));
            expect(rect.top, greaterThanOrEqualTo(areaRect.top));
            expect(rect.bottom, lessThanOrEqualTo(areaRect.bottom));
            rects.add(rect);
          }

          // Pastikan tidak ada pasangan anak kucing yang tumpang tindih
          for (int i = 0; i < rects.length; i++) {
            for (int j = i + 1; j < rects.length; j++) {
              expect(
                rects[i].overlaps(rects[j]),
                isFalse,
                reason: 'Anak kucing $i dan $j bertumpang tindih pada $viewportSize',
              );
            }
          }
        },
      );
    }
  });
}
