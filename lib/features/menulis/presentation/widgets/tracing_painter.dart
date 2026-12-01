import 'package:flutter/material.dart';
import '../../domain/menulis_provider.dart';
import '../../domain/tracing_validator.dart';
import '../../../../core/theme/app_theme.dart';

/// CustomPainter untuk tracing canvas
/// Menggunakan gaya penulisan seperti di halaman "Bertarung" (Competitive).
class TracingPainter extends CustomPainter {
  final MenulisState state;
  final Size size;

  TracingPainter({required this.state, required this.size});

  @override
  void paint(Canvas canvas, Size canvasSize) {
    _drawBackgroundCharacter(canvas, canvasSize);
    _drawGhostPaths(canvas, canvasSize);
    _drawCompletedStrokes(canvas, canvasSize);
    _drawCurrentPath(canvas, canvasSize);
    _drawCheckpoints(canvas, canvasSize);
  }

  // ─── 1. Karakter Latar (Transparan) ─────────────────────────
  void _drawBackgroundCharacter(Canvas canvas, Size size) {
    final box = TracingValidator.computeLetterBox(size);
    final tp = TextPainter(
      text: TextSpan(
        text: state.currentLetter.character,
        style: TextStyle(
          fontSize: box.height * 0.82,
          color: AppColors.menulisColor.withValues(alpha: 0.06),
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(
        box.center.dx - tp.width / 2,
        box.center.dy - tp.height / 2,
      ),
    );
  }

  // ─── 2. Ghost paths (Garis putus-putus panduan) ─────────────
  void _drawGhostPaths(Canvas canvas, Size size) {
    final letter = state.currentLetter;

    for (int si = 0; si < letter.strokes.length; si++) {
      final isCurrentOrFuture = si >= state.currentStrokeIndex;
      if (!isCurrentOrFuture) continue;

      final stroke = letter.strokes[si];

      final paint = Paint()
        ..color = AppColors.menulisColor.withValues(alpha: 0.3)
        ..strokeWidth = 10.0 // Dibuat lebih tebal
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      final points = stroke.map((o) => _scale(o, size)).toList();
      final path = TracingValidator.buildSmoothPath(points);

      _drawDashedPath(canvas, path, paint);
    }
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    const dashLength = 8.0;
    const gapLength = 6.0;

    final metrics = path.computeMetrics();
    for (final metric in metrics) {
      double distance = 0;
      bool draw = true;
      while (distance < metric.length) {
        final len = draw ? dashLength : gapLength;
        if (draw) {
          final extracted = metric.extractPath(
            distance,
            (distance + len).clamp(0, metric.length),
          );
          canvas.drawPath(extracted, paint);
        }
        distance += len;
        draw = !draw;
      }
    }
  }

  // ─── 3. Titik Kunci (Checkpoints dengan Nomor) ──────────────
  void _drawCheckpoints(Canvas canvas, Size size) {
    final letter = state.currentLetter;
    if (state.currentStrokeIndex >= letter.strokes.length) return;

    final checkpoints = letter.checkpoints[state.currentStrokeIndex];
    if (checkpoints.isEmpty) return;

    final box = TracingValidator.computeLetterBox(size);
    final r = (box.width * 0.052).clamp(11.0, 18.0);
    final hitRadius = box.width * TracingValidator.defaultProximityThreshold;

    final scaledPath = state.currentPath.map((pt) => _scale(pt, size)).toList();
    final isHitList = List<bool>.generate(checkpoints.length, (j) {
      if (state.phase == TracingPhase.complete) return true;
      final kp = _scale(checkpoints[j], size);
      return scaledPath.any((pt) => (pt - kp).distance < hitRadius);
    });

    int nextTargetIndex = checkpoints.length;
    for (int j = 0; j < checkpoints.length; j++) {
      if (!isHitList[j]) {
        nextTargetIndex = j;
        break;
      }
    }

    for (int i = 0; i < checkpoints.length; i++) {
      final pos = _scale(checkpoints[i], size);
      final isHit = isHitList[i];

      // Sembunyikan checkpoint lanjutan yang menumpuk tepat di atas checkpoint
      // lebih awal yang belum dilewati (loop tertutup 0/O/Q/9 maupun persilangan 8)
      // agar titik aktif pertama (1, dst.) tidak tertutup angka lain.
      bool overlapsEarlierUnhit = false;
      for (int j = 0; j <= i - 2; j++) {
        final earlierBlocked = j >= nextTargetIndex || (j == 0 && nextTargetIndex < 2);
        if (earlierBlocked && (checkpoints[i] - checkpoints[j]).distance < 0.06) {
          overlapsEarlierUnhit = true;
          break;
        }
      }
      if (overlapsEarlierUnhit) {
        continue;
      }

      // Shadow
      canvas.drawCircle(
        pos + const Offset(2, 3),
        r,
        Paint()..color = Colors.black.withValues(alpha: 0.15),
      );

      // Fill
      canvas.drawCircle(
        pos,
        r,
        Paint()
          ..color = isHit
              ? Colors.green
              : (i == nextTargetIndex
                  ? AppColors.menulisColor
                  : Colors.white.withValues(alpha: 0.9))
          ..style = PaintingStyle.fill,
      );

      // Border
      canvas.drawCircle(
        pos,
        r,
        Paint()
          ..color = isHit ? Colors.green : AppColors.menulisColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );

      // Nomor
      final numPainter = TextPainter(
        text: TextSpan(
          text: '${i + 1}',
          style: TextStyle(
            fontSize: r * 1.1,
            fontWeight: FontWeight.w900,
            color: isHit ? Colors.white : (i == nextTargetIndex ? Colors.white : AppColors.menulisColor),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      numPainter.paint(
        canvas,
        pos - Offset(numPainter.width / 2, numPainter.height / 2),
      );

      // Pulse ring untuk titik berikutnya
      if (i == nextTargetIndex && state.phase == TracingPhase.tracing) {
        canvas.drawCircle(
          pos,
          r + 5,
          Paint()
            ..color = AppColors.menulisColor.withValues(alpha: 0.22)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
    }
  }

  // ─── 4. Completed strokes ──────────────────────────────
  void _drawCompletedStrokes(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.correct.withValues(alpha: 0.85)
      ..strokeWidth = 18.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final stroke in state.completedStrokes) {
      if (stroke.isEmpty) continue;
      final points = stroke.map((o) => _scale(o, size)).toList();
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (int i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  // ─── 5. Current user path ──────────────────────────────
  void _drawCurrentPath(Canvas canvas, Size size) {
    if (state.currentPath.isEmpty) return;

    final phase = state.phase;
    final Color pathColor;
    if (phase == TracingPhase.error) {
      pathColor = AppColors.incorrect;
    } else if (phase == TracingPhase.complete) {
      pathColor = AppColors.correct;
    } else {
      pathColor = AppColors.menulisColor;
    }

    final paint = Paint()
      ..color = pathColor.withValues(alpha: 0.85)
      ..strokeWidth = 18.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final points =
        state.currentPath.map((o) => _scale(o, size)).toList();
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(path, paint);
  }

  Offset _scale(Offset normalized, Size size) {
    return TracingValidator.mapFromLetterBox(normalized, size);
  }

  @override
  bool shouldRepaint(TracingPainter oldDelegate) => true;
}
