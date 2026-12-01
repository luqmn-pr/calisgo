import 'package:flutter/material.dart';
import '../../../menulis/data/menulis_data.dart';
import '../../../menulis/domain/tracing_validator.dart';

/// CustomPainter untuk kanvas tracing huruf Step 2 Tematik (buku tulis bergaris TK).
class LetterTracingPainter extends CustomPainter {
  final LetterStroke? letterStroke;
  final int currentStrokeIndex;
  final List<List<Offset>> completedStrokes;
  final List<Offset> currentStroke;
  final bool isOffTrack;
  final List<Offset> activeCheckpoints;
  final Set<int> clearedCheckpoints;
  final bool isLetterDone;

  LetterTracingPainter({
    required this.letterStroke,
    required this.currentStrokeIndex,
    required this.completedStrokes,
    required this.currentStroke,
    required this.isOffTrack,
    required this.activeCheckpoints,
    required this.clearedCheckpoints,
    required this.isLetterDone,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Latar Kanvas & Garis Bantu Buku Halus TK (Ruled Guidelines)
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFFFDF9),
    );

    final letterBox = TracingValidator.computeLetterBox(size);

    final topLinePaint = Paint()
      ..color = const Color(0xFF81D4FA).withValues(alpha: 0.50)
      ..strokeWidth = 2.0;
    _drawDashedHorizontalLine(
      canvas,
      size.width,
      letterBox.top + letterBox.height * 0.10,
      topLinePaint,
    );

    final midLinePaint = Paint()
      ..color = const Color(0xFFFFB74D).withValues(alpha: 0.50)
      ..strokeWidth = 2.0;
    _drawDashedHorizontalLine(
      canvas,
      size.width,
      letterBox.top + letterBox.height * 0.50,
      midLinePaint,
    );

    final baseLinePaint = Paint()
      ..color = const Color(0xFFFF8A80).withValues(alpha: 0.60)
      ..strokeWidth = 2.5;
    canvas.drawLine(
      Offset(0, letterBox.top + letterBox.height * 0.90),
      Offset(size.width, letterBox.top + letterBox.height * 0.90),
      baseLinePaint,
    );

    final vLinePaint = Paint()
      ..color = const Color(0xFFFFE082).withValues(alpha: 0.35)
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(letterBox.center.dx, 0),
      Offset(letterBox.center.dx, size.height),
      vLinePaint,
    );

    if (letterStroke == null) return;

    // 2. Siluet garis huruf asli (proporsi 1:1 dan kurva halus)
    final guidePaint = Paint()
      ..color = const Color(0xFFCFD8DC)
      ..strokeWidth = 24.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final stroke in letterStroke!.strokes) {
      if (stroke.isNotEmpty) {
        final mapped = stroke
            .map((p) => TracingValidator.mapFromLetterBox(p, size))
            .toList();
        canvas.drawPath(TracingValidator.buildSmoothPath(mapped), guidePaint);
      }
    }

    // 3. Garis yang sudah selesai
    final completedPaint = Paint()
      ..color = const Color(0xFF1E88E5)
      ..strokeWidth = 16.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final stroke in completedStrokes) {
      if (stroke.length > 1) {
        final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
        for (int i = 1; i < stroke.length; i++) {
          path.lineTo(stroke[i].dx, stroke[i].dy);
        }
        canvas.drawPath(path, completedPaint);
        _drawCheckmarkBadge(canvas, stroke.first);
      } else if (stroke.length == 1) {
        canvas.drawCircle(stroke.first, 8.0, completedPaint);
      }
    }

    // 4. Garis yang sedang ditarik anak
    if (currentStroke.isNotEmpty) {
      final userPaint = Paint()
        ..color = isOffTrack ? const Color(0xFFFF5722) : const Color(0xFF1E88E5)
        ..strokeWidth = 15.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      if (currentStroke.length > 1) {
        final path = Path()..moveTo(currentStroke.first.dx, currentStroke.first.dy);
        for (int i = 1; i < currentStroke.length; i++) {
          path.lineTo(currentStroke[i].dx, currentStroke[i].dy);
        }
        canvas.drawPath(path, userPaint);
      } else {
        canvas.drawCircle(currentStroke.first, 8.0, userPaint);
      }
    }

    // 5. Panduan garis aktif & titik checkpoint
    if (!isLetterDone && currentStrokeIndex < letterStroke!.strokes.length) {
      final activeGuidePaint = Paint()
        ..color = const Color(0xFFFFB300)
        ..strokeWidth = 8.0
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      final activeStroke = letterStroke!.strokes[currentStrokeIndex];
      if (activeStroke.isNotEmpty) {
        final mappedActive = activeStroke
            .map((p) => TracingValidator.mapFromLetterBox(p, size))
            .toList();
        canvas.drawPath(
          TracingValidator.buildSmoothPath(mappedActive),
          activeGuidePaint,
        );
      }

      final isClosedLoop = activeCheckpoints.length > 3 &&
          (activeCheckpoints.last - activeCheckpoints.first).distance < 15.0;

      for (int i = 0; i < activeCheckpoints.length; i++) {
        final pt = activeCheckpoints[i];
        if (clearedCheckpoints.contains(i)) continue;
        // Untuk kurva tertutup (O, Q, 0, 8), tunda tampilan titik merah akhir
        // agar titik start hijau bernomor tidak tertimpa di awal.
        if (isClosedLoop &&
            i == activeCheckpoints.length - 1 &&
            clearedCheckpoints.length <= activeCheckpoints.length ~/ 2) {
          continue;
        }

        if (i == 0) {
          canvas.drawCircle(
            pt,
            18.0,
            Paint()..color = const Color(0xFF4CAF50).withValues(alpha: 0.3),
          );
          canvas.drawCircle(pt, 13.0, Paint()..color = const Color(0xFF4CAF50));
          canvas.drawCircle(
            pt,
            13.0,
            Paint()
              ..color = Colors.white
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.5,
          );

          final tp = TextPainter(
            text: TextSpan(
              text: '${currentStrokeIndex + 1}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          tp.paint(canvas, Offset(pt.dx - tp.width / 2, pt.dy - tp.height / 2));
        } else if (i == activeCheckpoints.length - 1) {
          canvas.drawCircle(
            pt,
            17.0,
            Paint()..color = const Color(0xFFFF5722).withValues(alpha: 0.3),
          );
          canvas.drawCircle(pt, 12.0, Paint()..color = const Color(0xFFFF5722));
          canvas.drawCircle(
            pt,
            12.0,
            Paint()
              ..color = Colors.white
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.5,
          );
          canvas.drawCircle(pt, 4.0, Paint()..color = Colors.white);
        } else {
          canvas.drawCircle(pt, 8.0, Paint()..color = const Color(0xFFFFB300));
          canvas.drawCircle(
            pt,
            8.0,
            Paint()
              ..color = Colors.white
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.0,
          );
        }
      }
    }
  }

  void _drawDashedHorizontalLine(
    Canvas canvas,
    double width,
    double y,
    Paint paint,
  ) {
    const dashWidth = 8.0;
    const dashSpace = 6.0;
    double startX = 0;
    while (startX < width) {
      canvas.drawLine(
        Offset(startX, y),
        Offset((startX + dashWidth).clamp(0, width), y),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  void _drawCheckmarkBadge(Canvas canvas, Offset pt) {
    canvas.drawCircle(pt, 12.0, Paint()..color = const Color(0xFF4CAF50));
    canvas.drawCircle(
      pt,
      12.0,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    final checkPath = Path()
      ..moveTo(pt.dx - 4.5, pt.dy)
      ..lineTo(pt.dx - 1.0, pt.dy + 3.5)
      ..lineTo(pt.dx + 5.0, pt.dy - 3.5);
    canvas.drawPath(
      checkPath,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(covariant LetterTracingPainter old) => true;
}
