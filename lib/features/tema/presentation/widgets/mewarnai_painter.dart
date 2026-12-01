import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../data/tumbuhan_model.dart';
import 'coloring_region_helper.dart';

/// Data model untuk setiap goresan kuas mewarnai anak
class ColoringStroke {
  final List<Offset> points;
  final Color color;
  final double strokeWidth;
  final bool isEraser;
  final int? regionId; // ID rongga tertutup yang mengunci goresan ini

  const ColoringStroke({
    required this.points,
    required this.color,
    required this.strokeWidth,
    this.isEraser = false,
    this.regionId,
  });
}

/// ===========================================================================
/// MewarnaiPainter — CustomPainter untuk Mewarnai Bebas (Digital Coloring Book)
///
/// Arsitektur Layering:
/// 1. Layer Dasar: Kertas Kanvas Putih Bersih
/// 2. Layer Tengah: Goresan Kuas Mewarnai Bebas Anak (Freehand Strokes)
///    - Dilengkapi Smart In-Line Boundary Masking: Kuas otomatis terpotong rapi
///      di dalam rongga tertutup yang disentuh anak (BlendMode.dstIn).
/// 3. Layer Atas: Garis Tepi Hitam / Siluet Kartun (Crisp Cartoon Line Art)
///    Garis tepi digambar di atas goresan sehingga gambar anak selalu terlihat
///    rapi dan indah seperti buku mewarnai sungguhan!
/// ===========================================================================
class MewarnaiPainter extends CustomPainter {
  final TumbuhanModel plant;
  final List<ColoringStroke> strokes;
  final List<Offset> currentStroke;
  final Color activeColor;
  final double activeBrushWidth;
  final bool isEraser;
  final ui.Image? coloringImage;
  final ColoringRegionHelper? regionHelper;
  final int? activeRegionId;

  MewarnaiPainter({
    required this.plant,
    required this.strokes,
    required this.currentStroke,
    required this.activeColor,
    required this.activeBrushWidth,
    required this.isEraser,
    this.coloringImage,
    this.regionHelper,
    this.activeRegionId,
  });

  /// Helper statis untuk menghitung posisi & ukuran persegi panjang gambar di kanvas
  static Rect computeDstRect(Size size, ui.Image? image) {
    if (image == null) return Rect.fromLTWH(0, 0, size.width, size.height);
    final imgW = image.width.toDouble();
    final imgH = image.height.toDouble();
    if (imgW <= 0 || imgH <= 0) return Rect.fromLTWH(0, 0, size.width, size.height);

    const padding = 6.0;
    final targetRect = Rect.fromLTWH(
      padding,
      padding,
      size.width - (padding * 2),
      size.height - (padding * 2),
    );

    final fittedSizes =
        applyBoxFit(BoxFit.contain, Size(imgW, imgH), targetRect.size);
    final raw = Alignment.center.inscribe(
      fittedSizes.destination,
      targetRect,
    );
    return Rect.fromLTRB(
      raw.left.roundToDouble(),
      raw.top.roundToDouble(),
      raw.right.roundToDouble(),
      raw.bottom.roundToDouble(),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    // ─── 1. Kertas Kanvas Putih Bersih ────────────────────────────────────
    final paperPaint = Paint()..color = Colors.white;
    canvas.drawRect(Offset.zero & size, paperPaint);

    // Garis tepi halus kertas
    final borderPaint = Paint()
      ..color = const Color(0xFFECEFF1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(22)),
      borderPaint,
    );

    // ─── 2. Goresan Kuas Mewarnai Bebas Anak (Dengan Smart In-Line Masking) ──
    final dstRect = computeDstRect(size, coloringImage);

    if (regionHelper != null && coloringImage != null) {
      _paintMaskedStrokes(canvas, dstRect);
    } else {
      _paintFreehandStrokes(canvas);
    }

    // ─── 3. Garis Tepi Line Art Kartun Tebal di Atas Warna ─────────────────
    final hasColoringAsset =
        plant.coloringAssetPath != null && plant.coloringAssetPath!.isNotEmpty;

    if (hasColoringAsset) {
      if (coloringImage != null) {
        _paintColoringImage(canvas, size, dstRect);
      }
    } else {
      _paintObjectLineArt(canvas, size);
    }
  }

  /// Gambar goresan dengan Smart Boundary Masking per-rongga tertutup
  void _paintMaskedStrokes(Canvas canvas, Rect dstRect) {
    final helper = regionHelper!;
    final strokesByRegion = <int, List<ColoringStroke>>{};
    final unmaskedStrokes = <ColoringStroke>[];

    for (final s in strokes) {
      if (s.regionId != null && s.regionId! > 0) {
        strokesByRegion.putIfAbsent(s.regionId!, () => []).add(s);
      } else {
        unmaskedStrokes.add(s);
      }
    }

    // Gambar goresan yang tidak terikat region (jika ada)
    for (final s in unmaskedStrokes) {
      _drawSingleStroke(canvas, s);
    }

    // Gambar goresan per-region dengan Skia layer masking (BlendMode.dstIn)
    for (final entry in strokesByRegion.entries) {
      final regionId = entry.key;
      final regionStrokes = entry.value;
      final isCurrentActive =
          (activeRegionId == regionId && currentStroke.isNotEmpty);

      final mask = helper.getMask(regionId);
      if (mask != null) {
        canvas.saveLayer(dstRect, Paint());
        canvas.clipRect(dstRect);
        for (final s in regionStrokes) {
          _drawSingleStroke(canvas, s);
        }
        if (isCurrentActive) {
          _drawPoints(
            canvas,
            currentStroke,
            isEraser ? Colors.white : activeColor,
            activeBrushWidth,
          );
        }
        final maskPaint = Paint()
          ..blendMode = BlendMode.dstIn
          ..filterQuality = FilterQuality.medium;
        canvas.drawImageRect(
          mask,
          Rect.fromLTWH(0, 0, mask.width.toDouble(), mask.height.toDouble()),
          dstRect,
          maskPaint,
        );
        canvas.restore();
      } else {
        for (final s in regionStrokes) {
          _drawSingleStroke(canvas, s);
        }
        if (isCurrentActive) {
          _drawPoints(
            canvas,
            currentStroke,
            isEraser ? Colors.white : activeColor,
            activeBrushWidth,
          );
        }
      }
    }

    // Jika goresan saat ini berada di region baru yang belum pernah memiliki goresan sebelumnya
    if (activeRegionId != null &&
        !strokesByRegion.containsKey(activeRegionId) &&
        currentStroke.isNotEmpty) {
      final mask = helper.getMask(activeRegionId!);
      if (mask != null) {
        canvas.saveLayer(dstRect, Paint());
        canvas.clipRect(dstRect);
        _drawPoints(
          canvas,
          currentStroke,
          isEraser ? Colors.white : activeColor,
          activeBrushWidth,
        );
        final maskPaint = Paint()
          ..blendMode = BlendMode.dstIn
          ..filterQuality = FilterQuality.medium;
        canvas.drawImageRect(
          mask,
          Rect.fromLTWH(0, 0, mask.width.toDouble(), mask.height.toDouble()),
          dstRect,
          maskPaint,
        );
        canvas.restore();
      } else {
        _drawPoints(
          canvas,
          currentStroke,
          isEraser ? Colors.white : activeColor,
          activeBrushWidth,
        );
      }
    }
  }

  /// Gambar goresan bebas standar tanpa masking (fallback jika helper belum aktif)
  void _paintFreehandStrokes(Canvas canvas) {
    for (final stroke in strokes) {
      _drawSingleStroke(canvas, stroke);
    }
    if (currentStroke.isNotEmpty) {
      _drawPoints(
        canvas,
        currentStroke,
        isEraser ? Colors.white : activeColor,
        activeBrushWidth,
      );
    }
  }

  void _drawSingleStroke(Canvas canvas, ColoringStroke stroke) {
    _drawPoints(
      canvas,
      stroke.points,
      stroke.isEraser ? Colors.white : stroke.color,
      stroke.strokeWidth,
    );
  }

  void _drawPoints(
    Canvas canvas,
    List<Offset> points,
    Color color,
    double strokeWidth,
  ) {
    if (points.isEmpty) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    if (points.length > 1) {
      final path = Path();
      path.moveTo(points.first.dx, points.first.dy);
      for (int i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      canvas.drawPath(path, paint);
    } else if (points.length == 1) {
      canvas.drawCircle(
        points.first,
        strokeWidth / 2,
        Paint()..color = color,
      );
    }
  }

  void _paintColoringImage(Canvas canvas, Size size, [Rect? precomputedDstRect]) {
    final image = coloringImage;
    if (image == null) return;
    final imgW = image.width.toDouble();
    final imgH = image.height.toDouble();
    if (imgW <= 0 || imgH <= 0) return;

    final dstRect = precomputedDstRect ?? computeDstRect(size, image);
    final srcRect = Rect.fromLTWH(0, 0, imgW, imgH);
    final paint = Paint()
      ..filterQuality = FilterQuality.high
      ..isAntiAlias = true;

    canvas.drawImageRect(image, srcRect, dstRect, paint);
  }

  void _paintObjectLineArt(Canvas canvas, Size size) {
    switch (plant.category) {
      case TumbuhanCategory.pohon:
        _paintPohonLineArt(canvas, size);
        break;
      case TumbuhanCategory.bunga:
        _paintBungaLineArt(canvas, size);
        break;
      case TumbuhanCategory.buah:
        _paintBuahLineArt(canvas, size);
        break;
      case TumbuhanCategory.sayur:
        _paintSayurLineArt(canvas, size);
        break;
      case TumbuhanCategory.tubuh:
      case TumbuhanCategory.pakaian:
        _paintTubuhLineArt(canvas, size);
        break;
      case TumbuhanCategory.rumah:
      case TumbuhanCategory.sekolah:
        _paintLingkunganLineArt(canvas, size);
        break;
      case TumbuhanCategory.darat:
      case TumbuhanCategory.air:
      case TumbuhanCategory.udara:
        _paintBinatangLineArt(canvas, size);
        break;
    }
  }

  // ─── A. Line Art: Pohon Rimbun & Buah-buahan ────────────────────────────
  void _paintPohonLineArt(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final outline = Paint()
      ..color = const Color(0xFF263238)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final detailOutline = Paint()
      ..color = const Color(0xFF455A64)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    // 1. Batang Pohon
    final batang = Path()
      ..moveTo(w * 0.43, h * 0.94)
      ..lineTo(w * 0.44, h * 0.54)
      ..lineTo(w * 0.35, h * 0.44)
      ..lineTo(w * 0.38, h * 0.41)
      ..lineTo(w * 0.48, h * 0.49)
      ..lineTo(w * 0.52, h * 0.49)
      ..lineTo(w * 0.62, h * 0.41)
      ..lineTo(w * 0.65, h * 0.44)
      ..lineTo(w * 0.56, h * 0.54)
      ..lineTo(w * 0.57, h * 0.94)
      ..close();
    canvas.drawPath(batang, outline);

    // Serat kayu batang
    canvas.drawLine(Offset(w * 0.48, h * 0.60), Offset(w * 0.48, h * 0.85), detailOutline);
    canvas.drawLine(Offset(w * 0.52, h * 0.65), Offset(w * 0.52, h * 0.90), detailOutline);

    // 2. Dedaunan Rimbun (Awan Kanopi)
    final daun = Path()
      ..moveTo(w * 0.30, h * 0.52)
      ..cubicTo(w * 0.14, h * 0.48, w * 0.12, h * 0.28, w * 0.26, h * 0.20)
      ..cubicTo(w * 0.20, h * 0.08, w * 0.38, h * 0.04, w * 0.50, h * 0.10)
      ..cubicTo(w * 0.62, h * 0.04, w * 0.80, h * 0.08, w * 0.74, h * 0.20)
      ..cubicTo(w * 0.88, h * 0.28, w * 0.86, h * 0.48, w * 0.70, h * 0.52)
      ..cubicTo(w * 0.65, h * 0.60, w * 0.35, h * 0.60, w * 0.30, h * 0.52)
      ..close();
    canvas.drawPath(daun, outline);

    // 3. Buah-buahan
    final buahPos = [
      Offset(w * 0.32, h * 0.32),
      Offset(w * 0.45, h * 0.22),
      Offset(w * 0.58, h * 0.26),
      Offset(w * 0.68, h * 0.35),
      Offset(w * 0.42, h * 0.38),
      Offset(w * 0.54, h * 0.42),
    ];
    for (final pos in buahPos) {
      canvas.drawCircle(pos, w * 0.045, outline);
      // Tangkai buah
      canvas.drawLine(
        Offset(pos.dx, pos.dy - w * 0.045),
        Offset(pos.dx, pos.dy - w * 0.065),
        detailOutline,
      );
      // Daun kecil di tangkai
      canvas.drawOval(
        Rect.fromCenter(center: Offset(pos.dx + 4, pos.dy - w * 0.06), width: 8, height: 5),
        detailOutline,
      );
    }
  }

  // ─── B. Line Art: Bunga Cantik ──────────────────────────────────────────
  void _paintBungaLineArt(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final outline = Paint()
      ..color = const Color(0xFF263238)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final detail = Paint()
      ..color = const Color(0xFF455A64)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    // Tangkai
    final tangkai = Path()
      ..moveTo(w * 0.48, h * 0.90)
      ..lineTo(w * 0.48, h * 0.48)
      ..lineTo(w * 0.52, h * 0.48)
      ..lineTo(w * 0.52, h * 0.90)
      ..close();
    canvas.drawPath(tangkai, outline);

    // Daun kiri
    final daunKiri = Path()
      ..moveTo(w * 0.48, h * 0.65)
      ..quadraticBezierTo(w * 0.28, h * 0.58, w * 0.26, h * 0.68)
      ..quadraticBezierTo(w * 0.36, h * 0.74, w * 0.48, h * 0.70)
      ..close();
    canvas.drawPath(daunKiri, outline);
    canvas.drawLine(Offset(w * 0.48, h * 0.67), Offset(w * 0.28, h * 0.66), detail);

    // Daun kanan
    final daunKanan = Path()
      ..moveTo(w * 0.52, h * 0.58)
      ..quadraticBezierTo(w * 0.72, h * 0.52, w * 0.74, h * 0.62)
      ..quadraticBezierTo(w * 0.64, h * 0.68, w * 0.52, h * 0.64)
      ..close();
    canvas.drawPath(daunKanan, outline);
    canvas.drawLine(Offset(w * 0.52, h * 0.61), Offset(w * 0.72, h * 0.59), detail);

    // 5 Kelopak Bunga
    final center = Offset(w * 0.50, h * 0.35);
    final r = w * 0.12;
    for (int i = 0; i < 5; i++) {
      final offset = Offset(
        center.dx + w * 0.09 * (i == 1 || i == 2 ? 1 : i == 3 || i == 4 ? -1 : 0),
        center.dy + h * 0.09 * (i == 2 || i == 3 ? 1 : -0.5),
      );
      canvas.drawCircle(offset, r, outline);
    }

    // Pusat Bunga
    canvas.drawCircle(center, w * 0.07, outline);
  }

  // ─── C. Line Art: Buah-buahan (Apel / Jeruk / Mangga) ────────────────────
  void _paintBuahLineArt(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final outline = Paint()
      ..color = const Color(0xFF263238)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Tubuh Buah Besar
    final buahPath = Path()
      ..moveTo(w * 0.5, h * 0.25)
      ..cubicTo(w * 0.25, h * 0.20, w * 0.18, h * 0.55, w * 0.32, h * 0.80)
      ..cubicTo(w * 0.40, h * 0.90, w * 0.48, h * 0.88, w * 0.50, h * 0.85)
      ..cubicTo(w * 0.52, h * 0.88, w * 0.60, h * 0.90, w * 0.68, h * 0.80)
      ..cubicTo(w * 0.82, h * 0.55, w * 0.75, h * 0.20, w * 0.5, h * 0.25)
      ..close();
    canvas.drawPath(buahPath, outline);

    // Tangkai atas
    final tangkai = Path()
      ..moveTo(w * 0.50, h * 0.25)
      ..quadraticBezierTo(w * 0.53, h * 0.15, w * 0.58, h * 0.12)
      ..lineTo(w * 0.60, h * 0.14)
      ..quadraticBezierTo(w * 0.54, h * 0.18, w * 0.51, h * 0.25)
      ..close();
    canvas.drawPath(tangkai, outline);

    // Daun segar di tangkai
    final daun = Path()
      ..moveTo(w * 0.55, h * 0.16)
      ..quadraticBezierTo(w * 0.72, h * 0.12, w * 0.74, h * 0.22)
      ..quadraticBezierTo(w * 0.62, h * 0.26, w * 0.55, h * 0.16)
      ..close();
    canvas.drawPath(daun, outline);
  }

  // ─── D. Line Art: Sayuran (Wortel / Tomat) ──────────────────────────────
  void _paintSayurLineArt(Canvas canvas, Size size) {
    _paintBuahLineArt(canvas, size);
  }

  // ─── E. Line Art: Tema Diriku (Mata, Tangan, Kaki, Telinga, Baju) ───────
  void _paintTubuhLineArt(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final outline = Paint()
      ..color = const Color(0xFF263238)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final detail = Paint()
      ..color = const Color(0xFF37474F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    if (plant.id.contains('mata')) {
      // 👁️ Gambar Mata Kartun Ekspresif
      final eyePath = Path()
        ..moveTo(w * 0.18, h * 0.50)
        ..cubicTo(w * 0.32, h * 0.24, w * 0.68, h * 0.24, w * 0.82, h * 0.50)
        ..cubicTo(w * 0.68, h * 0.76, w * 0.32, h * 0.76, w * 0.18, h * 0.50)
        ..close();
      canvas.drawPath(eyePath, outline);

      // Kornea / Lingkaran Iris
      canvas.drawCircle(Offset(w * 0.50, h * 0.50), w * 0.15, outline);
      // Pupil hitam
      canvas.drawCircle(Offset(w * 0.50, h * 0.50), w * 0.08, outline);
      // Kilau cahaya (sparkle)
      canvas.drawCircle(Offset(w * 0.46, h * 0.46), w * 0.03, outline);

      // Bulu mata atas lucu
      canvas.drawLine(Offset(w * 0.35, h * 0.30), Offset(w * 0.30, h * 0.20), detail);
      canvas.drawLine(Offset(w * 0.50, h * 0.26), Offset(w * 0.50, h * 0.15), detail);
      canvas.drawLine(Offset(w * 0.65, h * 0.30), Offset(w * 0.70, h * 0.20), detail);
    } else if (plant.id.contains('tangan')) {
      // ✋ Gambar Tangan Kartun 5 Jari
      final hand = Path()
        ..moveTo(w * 0.35, h * 0.90)
        ..lineTo(w * 0.35, h * 0.60)
        ..quadraticBezierTo(w * 0.22, h * 0.56, w * 0.20, h * 0.45) // Jempol
        ..quadraticBezierTo(w * 0.25, h * 0.40, w * 0.35, h * 0.48)
        ..lineTo(w * 0.35, h * 0.22) // Telunjuk
        ..quadraticBezierTo(w * 0.40, h * 0.18, w * 0.45, h * 0.22)
        ..lineTo(w * 0.45, h * 0.15) // Jari Tengah
        ..quadraticBezierTo(w * 0.50, h * 0.12, w * 0.55, h * 0.15)
        ..lineTo(w * 0.55, h * 0.22) // Jari Manis
        ..quadraticBezierTo(w * 0.60, h * 0.18, w * 0.65, h * 0.22)
        ..lineTo(w * 0.65, h * 0.35) // Kelingking
        ..quadraticBezierTo(w * 0.70, h * 0.32, w * 0.75, h * 0.38)
        ..lineTo(w * 0.75, h * 0.60)
        ..lineTo(w * 0.65, h * 0.90)
        ..close();
      canvas.drawPath(hand, outline);
    } else {
      // Karakteristik anggota tubuh lainnya (Emblem Kartun Besar)
      _paintEmblemLineArt(canvas, size);
    }
  }

  // ─── F. Line Art: Tema Binatang ─────────────────────────────────────────
  void _paintBinatangLineArt(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final outline = Paint()
      ..color = const Color(0xFF263238)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final detail = Paint()
      ..color = const Color(0xFF37474F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    // Kepala Kucing / Satwa Lucu
    final center = Offset(w * 0.5, h * 0.48);
    final r = w * 0.22;
    canvas.drawCircle(center, r, outline);

    // Telinga Kiri
    final telingaKiri = Path()
      ..moveTo(w * 0.34, h * 0.34)
      ..lineTo(w * 0.28, h * 0.15)
      ..lineTo(w * 0.44, h * 0.25)
      ..close();
    canvas.drawPath(telingaKiri, outline);

    // Telinga Kanan
    final telingaKanan = Path()
      ..moveTo(w * 0.66, h * 0.34)
      ..lineTo(w * 0.72, h * 0.15)
      ..lineTo(w * 0.56, h * 0.25)
      ..close();
    canvas.drawPath(telingaKanan, outline);

    // Mata Kucing
    canvas.drawCircle(Offset(w * 0.42, h * 0.45), w * 0.035, outline);
    canvas.drawCircle(Offset(w * 0.58, h * 0.45), w * 0.035, outline);

    // Hidung & Mulut
    final hidung = Path()
      ..moveTo(w * 0.48, h * 0.52)
      ..lineTo(w * 0.52, h * 0.52)
      ..lineTo(w * 0.50, h * 0.55)
      ..close();
    canvas.drawPath(hidung, outline);

    final mulut = Path()
      ..moveTo(w * 0.50, h * 0.55)
      ..quadraticBezierTo(w * 0.45, h * 0.60, w * 0.42, h * 0.57)
      ..moveTo(w * 0.50, h * 0.55)
      ..quadraticBezierTo(w * 0.55, h * 0.60, w * 0.58, h * 0.57);
    canvas.drawPath(mulut, detail);

    // Kumis Lucu
    canvas.drawLine(Offset(w * 0.36, h * 0.53), Offset(w * 0.22, h * 0.50), detail);
    canvas.drawLine(Offset(w * 0.36, h * 0.57), Offset(w * 0.22, h * 0.60), detail);
    canvas.drawLine(Offset(w * 0.64, h * 0.53), Offset(w * 0.78, h * 0.50), detail);
    canvas.drawLine(Offset(w * 0.64, h * 0.57), Offset(w * 0.78, h * 0.60), detail);
  }

  // ─── G. Line Art: Tema Lingkunganku (Benda Kelas) ──────────────────────
  void _paintLingkunganLineArt(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final outline = Paint()
      ..color = const Color(0xFF263238)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final detail = Paint()
      ..color = const Color(0xFF37474F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    if (plant.id.contains('meja')) {
      // Meja Belajar Fallback
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.15, h * 0.35, w * 0.85, h * 0.48), const Radius.circular(16)),
        outline,
      );
      // Kaki Meja
      canvas.drawLine(Offset(w * 0.22, h * 0.48), Offset(w * 0.20, h * 0.85), outline);
      canvas.drawLine(Offset(w * 0.28, h * 0.48), Offset(w * 0.26, h * 0.85), outline);
      canvas.drawLine(Offset(w * 0.72, h * 0.48), Offset(w * 0.74, h * 0.85), outline);
      canvas.drawLine(Offset(w * 0.78, h * 0.48), Offset(w * 0.80, h * 0.85), outline);
      // Palang penguat
      canvas.drawLine(Offset(w * 0.24, h * 0.72), Offset(w * 0.76, h * 0.72), detail);
    } else if (plant.id.contains('kursi')) {
      // Kursi Belajar Fallback
      // Sandaran
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.32, h * 0.18, w * 0.68, h * 0.42), const Radius.circular(16)),
        outline,
      );
      // Tiang sandaran
      canvas.drawLine(Offset(w * 0.35, h * 0.42), Offset(w * 0.35, h * 0.55), outline);
      canvas.drawLine(Offset(w * 0.65, h * 0.42), Offset(w * 0.65, h * 0.55), outline);
      // Dudukan
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.25, h * 0.55, w * 0.75, h * 0.65), const Radius.circular(14)),
        outline,
      );
      // Kaki Kursi
      canvas.drawLine(Offset(w * 0.30, h * 0.65), Offset(w * 0.28, h * 0.88), outline);
      canvas.drawLine(Offset(w * 0.70, h * 0.65), Offset(w * 0.72, h * 0.88), outline);
      canvas.drawLine(Offset(w * 0.30, h * 0.78), Offset(w * 0.70, h * 0.78), detail);
    } else if (plant.id.contains('tas')) {
      // Tas Ransel Fallback
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.26, h * 0.25, w * 0.74, h * 0.85), const Radius.circular(50)),
        outline,
      );
      // Kantong depan
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.34, h * 0.52, w * 0.66, h * 0.80), const Radius.circular(24)),
        outline,
      );
      // Pegangan atas
      final handle = Path()
        ..moveTo(w * 0.42, h * 0.25)
        ..quadraticBezierTo(w * 0.50, h * 0.15, w * 0.58, h * 0.25);
      canvas.drawPath(handle, outline);
    } else if (plant.id.contains('buku')) {
      // Buku Terbuka Fallback
      final leftPage = Path()
        ..moveTo(w * 0.50, h * 0.78)
        ..quadraticBezierTo(w * 0.30, h * 0.74, w * 0.16, h * 0.78)
        ..lineTo(w * 0.16, h * 0.32)
        ..quadraticBezierTo(w * 0.30, h * 0.28, w * 0.50, h * 0.32)
        ..close();
      final rightPage = Path()
        ..moveTo(w * 0.50, h * 0.78)
        ..quadraticBezierTo(w * 0.70, h * 0.74, w * 0.84, h * 0.78)
        ..lineTo(w * 0.84, h * 0.32)
        ..quadraticBezierTo(w * 0.70, h * 0.28, w * 0.50, h * 0.32)
        ..close();
      canvas.drawPath(leftPage, outline);
      canvas.drawPath(rightPage, outline);
    } else if (plant.id.contains('pensil')) {
      // Pensil Fallback
      canvas.drawRect(Rect.fromLTRB(w * 0.42, h * 0.30, w * 0.58, h * 0.72), outline);
      // Penghapus atas
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.42, h * 0.20, w * 0.58, h * 0.30), const Radius.circular(10)),
        outline,
      );
      // Ujung kerucut
      final tip = Path()
        ..moveTo(w * 0.42, h * 0.72)
        ..lineTo(w * 0.50, h * 0.88)
        ..lineTo(w * 0.58, h * 0.72)
        ..close();
      canvas.drawPath(tip, outline);
    } else {
      // Papan Tulis Fallback
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.18, h * 0.22, w * 0.82, h * 0.68), const Radius.circular(20)),
        outline,
      );
      // Garis dalam papan
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.22, h * 0.26, w * 0.78, h * 0.64), const Radius.circular(12)),
        detail,
      );
      // Kaki easel
      canvas.drawLine(Offset(w * 0.28, h * 0.68), Offset(w * 0.22, h * 0.90), outline);
      canvas.drawLine(Offset(w * 0.72, h * 0.68), Offset(w * 0.78, h * 0.90), outline);
      canvas.drawLine(Offset(w * 0.25, h * 0.80), Offset(w * 0.75, h * 0.80), detail);
    }
  }

  // ─── H. Fallback Emblem Kartun ──────────────────────────────────────────
  void _paintEmblemLineArt(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final outline = Paint()
      ..color = const Color(0xFF263238)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;

    final cardRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.5),
        width: w * 0.62,
        height: h * 0.72,
      ),
      const Radius.circular(28),
    );
    canvas.drawRRect(cardRect, outline);

    // Lingkaran tengah
    canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.22, outline);
  }

  @override
  bool shouldRepaint(covariant MewarnaiPainter oldDelegate) => true;
}
