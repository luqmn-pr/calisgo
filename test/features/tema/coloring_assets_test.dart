import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:calisgo/features/tema/data/binatang_data.dart';
import 'package:calisgo/features/tema/data/diriku_data.dart';
import 'package:calisgo/features/tema/data/lingkungan_data.dart';
import 'package:calisgo/features/tema/data/tumbuhan_data.dart';
import 'package:calisgo/features/tema/presentation/widgets/coloring_region_helper.dart';
import 'package:calisgo/features/tema/presentation/widgets/mewarnai_painter.dart';

Future<ui.Image> _loadUiImage(String assetPath) async {
  final data = await rootBundle.load(assetPath);
  final completer = Completer<ui.Image>();
  ui.decodeImageFromList(data.buffer.asUint8List(), completer.complete);
  return completer.future;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Coloring Asset & Boundary Mechanics Tests', () {
    test('color_gajah.png kuping kanan tertutup rapat dan bisa diwarnai', () async {
      final image = await _loadUiImage('assets/tema/binatang/coloring/color_gajah.png');
      final helper = await ColoringRegionHelper.fromImage(image);
      expect(helper, isNotNull);

      final dstRect = Rect.fromLTWH(
        0,
        0,
        image.width.toDouble(),
        image.height.toDouble(),
      );

      // Titik-titik pada kulit luar kuping kanan gajah (sebelumnya bocor ke background)
      for (final norm in const [
        Offset(0.85, 0.25),
        Offset(0.89, 0.35),
        Offset(0.85, 0.48),
      ]) {
        final pt = Offset(norm.dx * dstRect.width, norm.dy * dstRect.height);
        final regionId = helper!.getRegionAt(pt, dstRect);
        expect(regionId, isNotNull, reason: 'Kuping kanan di $norm harus bisa diwarnai');
        expect(helper.getMask(regionId!), isNotNull);
      }

      // Kuping kiri, badan, & bagian dalam kuping kiri tetap valid
      final bodyRegion = helper!.getRegionAt(
        Offset(0.46 * dstRect.width, 0.51 * dstRect.height),
        dstRect,
      );
      expect(bodyRegion, isNotNull);

      // Background luar tetap ditolak
      final bgRegion = helper.getRegionAt(const Offset(10, 10), dstRect);
      expect(bgRegion, isNull);

      helper.dispose();
      image.dispose();
    });

    test('Seluruh 26 aset mewarnai memiliki ukuran <200KB dan mask region yang valid', () async {
      final allItems = [
        ...DirikuData.listDiriku,
        ...LingkunganData.listLingkungan,
        ...BinatangData.listBinatang,
        ...TumbuhanData.listTumbuhan,
      ];
      expect(allItems.length, 26);

      for (final item in allItems) {
        final path = item.coloringAssetPath;
        expect(path, isNotNull);
        expect(File(path!).lengthSync(), lessThan(200 * 1024), reason: '$path > 200KB');

        final image = await _loadUiImage(path);
        final helper = await ColoringRegionHelper.fromImage(image);
        expect(helper, isNotNull, reason: 'Gagal parse $path');
        expect(helper!.validRegions, isNotEmpty, reason: 'Tidak ada region valid pada $path');

        for (final regionId in helper.validRegions) {
          expect(
            helper.getMask(regionId),
            isNotNull,
            reason: 'Mask null untuk region $regionId di $path',
          );
        }

        // Pastikan tepi sudut luar selalu dianggap background
        final dstRect = Rect.fromLTWH(
          0,
          0,
          image.width.toDouble(),
          image.height.toDouble(),
        );
        expect(helper.getRegionAt(const Offset(2, 2), dstRect), isNull);

        helper.dispose();
        image.dispose();
      }
    });

    test('MewarnaiPainter menjaga garis batas bersih pada ukuran kanvas pecahan', () async {
      final recorder = ui.PictureRecorder();
      final srcCanvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 100, 100));
      srcCanvas.drawRect(
        const Rect.fromLTWH(20, 20, 60, 60),
        Paint()
          ..color = Colors.black
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6,
      );
      final srcImage = await recorder.endRecording().toImage(100, 100);
      final helper = await ColoringRegionHelper.fromImage(srcImage);
      expect(helper, isNotNull);

      const canvasSize = Size(317.3, 211.7);
      final dstRect = MewarnaiPainter.computeDstRect(canvasSize, srcImage);
      expect(dstRect.left, dstRect.left.roundToDouble());
      expect(dstRect.top, dstRect.top.roundToDouble());
      expect(dstRect.right, dstRect.right.roundToDouble());
      expect(dstRect.bottom, dstRect.bottom.roundToDouble());

      final centerRegion = helper!.getRegionAt(dstRect.center, dstRect)!;
      final stroke = ColoringStroke(
        points: [
          Offset(0, dstRect.center.dy),
          dstRect.center,
          Offset(canvasSize.width, dstRect.center.dy),
        ],
        color: const Color(0xFF1565C0),
        strokeWidth: 30,
        regionId: centerRegion,
      );

      final painter = MewarnaiPainter(
        plant: BinatangData.listBinatang.firstWhere((e) => e.id == 'binatang_gajah'),
        strokes: [stroke],
        currentStroke: const [],
        activeColor: Colors.blue,
        activeBrushWidth: 30,
        isEraser: false,
        coloringImage: srcImage,
        regionHelper: helper,
      );

      final outRecorder = ui.PictureRecorder();
      final outCanvas = Canvas(outRecorder, Offset.zero & canvasSize);
      painter.paint(outCanvas, canvasSize);
      final rendered = await outRecorder.endRecording().toImage(317, 211);
      final bytes = (await rendered.toByteData(format: ui.ImageByteFormat.rawRgba))!
          .buffer
          .asUint8List();

      // Pixel tepat di pinggir luar dstRect harus tetap putih murni (tidak ada garis artefak)
      final edgeX = (dstRect.left - 1).round().clamp(2, 315);
      final edgeY = dstRect.center.dy.round();
      final idx = (edgeY * 317 + edgeX) * 4;
      expect(bytes[idx], greaterThan(245));
      expect(bytes[idx + 1], greaterThan(245));
      expect(bytes[idx + 2], greaterThan(245));

      helper.dispose();
      srcImage.dispose();
      rendered.dispose();
    });
  });
}
