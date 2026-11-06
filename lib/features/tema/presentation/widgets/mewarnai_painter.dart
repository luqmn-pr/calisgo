import 'package:flutter/material.dart';
import '../../data/tumbuhan_model.dart';

/// Data model untuk setiap goresan kuas mewarnai anak
class ColoringStroke {
  final List<Offset> points;
  final Color color;
  final double strokeWidth;
  final bool isEraser;

  const ColoringStroke({
    required this.points,
    required this.color,
    required this.strokeWidth,
    this.isEraser = false,
  });
}

/// ===========================================================================
/// MewarnaiPainter — CustomPainter untuk Mewarnai Bebas (Digital Coloring Book)
///
/// Arsitektur Layering:
/// 1. Layer Dasar: Kertas Kanvas Putih Bersih
/// 2. Layer Tengah: Goresan Kuas Mewarnai Bebas Anak (Freehand Strokes)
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

  MewarnaiPainter({
    required this.plant,
    required this.strokes,
    required this.currentStroke,
    required this.activeColor,
    required this.activeBrushWidth,
    required this.isEraser,
  });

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

    // ─── 2. Goresan Kuas Mewarnai Bebas Anak ──────────────────────────────
    final brushPaint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final stroke in strokes) {
      brushPaint.color = stroke.isEraser ? Colors.white : stroke.color;
      brushPaint.strokeWidth = stroke.strokeWidth;

      if (stroke.points.length > 1) {
        final path = Path();
        path.moveTo(stroke.points.first.dx, stroke.points.first.dy);
        for (int i = 1; i < stroke.points.length; i++) {
          path.lineTo(stroke.points[i].dx, stroke.points[i].dy);
        }
        canvas.drawPath(path, brushPaint);
      } else if (stroke.points.length == 1) {
        canvas.drawCircle(
          stroke.points.first,
          stroke.strokeWidth / 2,
          Paint()..color = stroke.isEraser ? Colors.white : stroke.color,
        );
      }
    }

    // Goresan aktif yang sedang ditarik jari anak saat ini
    if (currentStroke.isNotEmpty) {
      brushPaint.color = isEraser ? Colors.white : activeColor;
      brushPaint.strokeWidth = activeBrushWidth;

      if (currentStroke.length > 1) {
        final path = Path();
        path.moveTo(currentStroke.first.dx, currentStroke.first.dy);
        for (int i = 1; i < currentStroke.length; i++) {
          path.lineTo(currentStroke[i].dx, currentStroke[i].dy);
        }
        canvas.drawPath(path, brushPaint);
      } else if (currentStroke.length == 1) {
        canvas.drawCircle(
          currentStroke.first,
          activeBrushWidth / 2,
          Paint()..color = isEraser ? Colors.white : activeColor,
        );
      }
    }

    // ─── 3. Garis Tepi Line Art Kartun Tebal di Atas Warna ─────────────────
    _paintObjectLineArt(canvas, size);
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

  // ─── G. Line Art: Tema Lingkunganku (Rumah / Sekolah) ───────────────────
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

    // Atap Segitiga Rumah
    final atap = Path()
      ..moveTo(w * 0.50, h * 0.16)
      ..lineTo(w * 0.18, h * 0.48)
      ..lineTo(w * 0.82, h * 0.48)
      ..close();
    canvas.drawPath(atap, outline);

    // Dinding Kotak Rumah
    final dinding = Rect.fromLTRB(w * 0.24, h * 0.48, w * 0.76, h * 0.88);
    canvas.drawRect(dinding, outline);

    // Pintu
    final pintu = Rect.fromLTRB(w * 0.43, h * 0.62, w * 0.57, h * 0.88);
    canvas.drawRect(pintu, outline);
    canvas.drawCircle(Offset(w * 0.54, h * 0.75), 3.0, outline);

    // Jendela Kiri & Kanan
    final jKiri = Rect.fromLTRB(w * 0.28, h * 0.56, w * 0.38, h * 0.70);
    final jKanan = Rect.fromLTRB(w * 0.62, h * 0.56, w * 0.72, h * 0.70);
    canvas.drawRect(jKiri, outline);
    canvas.drawRect(jKanan, outline);
    // Palang jendela
    canvas.drawLine(Offset(w * 0.33, h * 0.56), Offset(w * 0.33, h * 0.70), detail);
    canvas.drawLine(Offset(w * 0.28, h * 0.63), Offset(w * 0.38, h * 0.63), detail);
    canvas.drawLine(Offset(w * 0.67, h * 0.56), Offset(w * 0.67, h * 0.70), detail);
    canvas.drawLine(Offset(w * 0.62, h * 0.63), Offset(w * 0.72, h * 0.63), detail);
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
