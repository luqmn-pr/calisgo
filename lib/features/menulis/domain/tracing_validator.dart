import 'dart:math' as math;
import 'dart:ui';

/// Utilitas validasi geometri dan pedagogi tracing huruf/angka yang dipakai
/// bersama oleh modul Menulis Mandiri, Menulis Tematik, dan Kompetisi.
class TracingValidator {
  TracingValidator._();

  static const double defaultProximityThreshold = 0.12;
  static const double defaultMinAccuracy = 0.50;

  /// Menghitung area bujur sangkar 1:1 di tengah kanvas agar bentuk huruf dan
  /// angka tidak melar secara horizontal di layar landscape lebar.
  static Rect computeLetterBox(Size canvasSize) {
    final side = math.min(canvasSize.width, canvasSize.height);
    final left = (canvasSize.width - side) / 2;
    final top = (canvasSize.height - side) / 2;
    return Rect.fromLTWH(left, top, side, side);
  }

  /// Mengonversi koordinat ternormalisasi [0..1] ke piksel di dalam [computeLetterBox].
  static Offset mapFromLetterBox(Offset normalized, Size canvasSize) {
    final box = computeLetterBox(canvasSize);
    return Offset(
      box.left + normalized.dx * box.width,
      box.top + normalized.dy * box.height,
    );
  }

  /// Mengonversi posisi sentuhan piksel kanvas ke koordinat [0..1] relatif [computeLetterBox].
  static Offset unmapToLetterBox(Offset local, Size canvasSize) {
    final box = computeLetterBox(canvasSize);
    if (box.width <= 0 || box.height <= 0) return Offset.zero;
    return Offset(
      ((local.dx - box.left) / box.width).clamp(-0.15, 1.15),
      ((local.dy - box.top) / box.height).clamp(-0.15, 1.15),
    );
  }

  /// Membangun [Path] halus berbasis Catmull-Rom kubik sambil menjaga sudut tajam
  /// (misal siku pada G, 2, 5, D, P, R) agar huruf tetap tegas dan tidak bersegi.
  static Path buildSmoothPath(List<Offset> points) {
    final path = Path();
    if (points.isEmpty) return path;
    path.moveTo(points.first.dx, points.first.dy);
    if (points.length == 2) {
      path.lineTo(points[1].dx, points[1].dy);
      return path;
    }
    if (points.length < 2) return path;

    final isClosedLoop =
        points.length >= 4 && (points.last - points.first).distance < 2.0;

    final sharp = List<bool>.filled(points.length, false);
    sharp[0] = !isClosedLoop;
    sharp[points.length - 1] = !isClosedLoop;

    for (int i = 1; i < points.length - 1; i++) {
      final v1 = points[i] - points[i - 1];
      final v2 = points[i + 1] - points[i];
      final l1 = v1.distance;
      final l2 = v2.distance;
      if (l1 > 1e-4 && l2 > 1e-4) {
        final cosTheta = (v1.dx * v2.dx + v1.dy * v2.dy) / (l1 * l2);
        if (cosTheta < 0.45) {
          sharp[i] = true;
        }
      }
    }

    if (isClosedLoop) {
      for (int i = 0; i < points.length - 1; i++) {
        final p0 = i == 0 ? points[points.length - 2] : points[i - 1];
        final p1 = points[i];
        final p2 = points[i + 1];
        final p3 = (i + 1 == points.length - 1) ? points[1] : points[i + 2];
        final cp1 = p1 + (p2 - p0) / 6.0;
        final cp2 = p2 - (p3 - p1) / 6.0;
        path.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, p2.dx, p2.dy);
      }
      return path;
    }

    int segStart = 0;
    while (segStart < points.length - 1) {
      int segEnd = segStart + 1;
      while (segEnd < points.length - 1 && !sharp[segEnd]) {
        segEnd++;
      }

      if (segEnd - segStart == 1) {
        path.lineTo(points[segEnd].dx, points[segEnd].dy);
      } else {
        for (int i = segStart; i < segEnd; i++) {
          final p0 = points[i > segStart ? i - 1 : i];
          final p1 = points[i];
          final p2 = points[i + 1];
          final p3 = points[i + 1 < segEnd ? i + 2 : i + 1];
          final cp1 = p1 + (p2 - p0) / 6.0;
          final cp2 = p2 - (p3 - p1) / 6.0;
          path.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, p2.dx, p2.dy);
        }
      }
      segStart = segEnd;
    }
    return path;
  }

  /// Menghitung jarak terdekat dari titik [p] ke segmen garis [v]-[w].
  static double distanceToSegment(Offset p, Offset v, Offset w) {
    final dx = v.dx - w.dx;
    final dy = v.dy - w.dy;
    final l2 = dx * dx + dy * dy;
    if (l2 == 0) return (p - v).distance;
    final t = (((p.dx - v.dx) * (w.dx - v.dx) + (p.dy - v.dy) * (w.dy - v.dy)) / l2)
        .clamp(0.0, 1.0);
    final projection = Offset(
      v.dx + t * (w.dx - v.dx),
      v.dy + t * (w.dy - v.dy),
    );
    return (p - projection).distance;
  }

  /// Jarak terdekat dari titik [p] ke sebuah polyline [stroke].
  static double distanceToStroke(Offset p, List<Offset> stroke) {
    if (stroke.isEmpty) return double.infinity;
    if (stroke.length == 1) return (p - stroke.first).distance;
    double minD = double.infinity;
    for (int i = 0; i < stroke.length - 1; i++) {
      final d = distanceToSegment(p, stroke[i], stroke[i + 1]);
      if (d < minD) minD = d;
    }
    return minD;
  }

  /// Total panjang polyline [points].
  static double pathLength(List<Offset> points) {
    if (points.length < 2) return 0.0;
    double len = 0.0;
    for (int i = 0; i < points.length - 1; i++) {
      len += (points[i + 1] - points[i]).distance;
    }
    return len;
  }

  /// Ekstraksi checkpoint stroke (Start -> lekukan -> End).
  /// Untuk garis lurus 2-titik, menyisipkan 2 titik tengah (33% dan 66%).
  static List<Offset> getCheckpointsForStroke(List<Offset> stroke) {
    if (stroke.isEmpty) return const [];
    if (stroke.length <= 2) {
      final p0 = stroke.first;
      final p1 = stroke.last;
      return [
        p0,
        Offset(p0.dx + (p1.dx - p0.dx) * 0.33, p0.dy + (p1.dy - p0.dy) * 0.33),
        Offset(p0.dx + (p1.dx - p0.dx) * 0.66, p0.dy + (p1.dy - p0.dy) * 0.66),
        p1,
      ];
    }
    return List<Offset>.from(stroke);
  }

  /// Menghitung petunjuk arah alami berdasarkan titik awal dan titik akhir garis.
  static String getStrokeDirectionHint(List<Offset> stroke) {
    if (stroke.length < 2) return 'Tarik garis dari titik hijau ke titik merah';

    final start = stroke.first;
    final end = stroke.last;
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;

    if (stroke.length > 5) {
      if ((start - end).distance < 0.15) {
        return 'Buat lingkaran memutar';
      }
      if (stroke.any((p) => p.dy > start.dy + 0.35 && p.dy > end.dy + 0.35)) {
        return 'Buat lengkungan ke bawah lalu naik';
      }
      if (start.dy < end.dy && stroke.any((p) => p.dx > start.dx + 0.18)) {
        return 'Buat lengkungan ke kanan';
      }
      if (stroke.any((p) => p.dx < start.dx - 0.18)) {
        return 'Buat lengkungan ke kiri';
      }
    }

    if (dy.abs() < 0.15 && dx > 0.15) {
      return 'Tarik garis mendatar ke kanan';
    } else if (dy.abs() < 0.15 && dx < -0.15) {
      return 'Tarik garis mendatar ke kiri';
    } else if (dy > 0.15 && dx.abs() < 0.15) {
      return 'Tarik garis lurus dari atas ke bawah';
    } else if (dy < -0.15 && dx.abs() < 0.15) {
      return 'Tarik garis lurus dari bawah ke atas';
    } else if (dy > 0.15 && dx < -0.12) {
      return 'Tarik dari atas ke bawah kiri';
    } else if (dy > 0.15 && dx > 0.12) {
      return 'Tarik dari atas ke bawah kanan';
    } else if (dy < -0.15 && dx < -0.12) {
      return 'Tarik garis miring ke atas kiri';
    } else if (dy < -0.15 && dx > 0.12) {
      return 'Tarik garis miring ke atas kanan';
    }
    return 'Tarik garis dari titik hijau ke titik merah';
  }

  /// Validasi real-time apakah titik jari masih berada dalam koridor segmen aktif.
  static bool isWithinActiveCorridor({
    required Offset point,
    required List<Offset> pixelCheckpoints,
    required int clearedCount,
    required double maxCorridorWidth,
  }) {
    if (pixelCheckpoints.isEmpty) return false;
    final lastClearedIdx = clearedCount <= 0 ? 0 : clearedCount - 1;
    final nextTargetIdx = clearedCount;
    final startSeg = lastClearedIdx > 0 ? lastClearedIdx - 1 : 0;
    final endSeg = nextTargetIdx < pixelCheckpoints.length
        ? nextTargetIdx
        : pixelCheckpoints.length - 1;

    double distToActiveCorridor = double.infinity;
    for (int i = startSeg; i < endSeg; i++) {
      final d = distanceToSegment(
        point,
        pixelCheckpoints[i],
        pixelCheckpoints[i + 1],
      );
      if (d < distToActiveCorridor) distToActiveCorridor = d;
    }

    if (nextTargetIdx >= pixelCheckpoints.length) {
      final d = (point - pixelCheckpoints.last).distance;
      if (d < distToActiveCorridor) distToActiveCorridor = d;
    }

    return distToActiveCorridor <= maxCorridorWidth;
  }

  /// Validasi akhir stroke tematik (anti-shortcut, checkpoint berurutan, anti-scribble).
  static bool validateCompletedStroke({
    required List<Offset> userStroke,
    required List<Offset> pixelStroke,
    required List<Offset> pixelCheckpoints,
    required Set<int> clearedCheckpoints,
    required bool isOffTrack,
    required Size canvasSize,
  }) {
    if (userStroke.isEmpty || pixelCheckpoints.isEmpty) return false;
    if (isOffTrack) return false;
    if (clearedCheckpoints.length != pixelCheckpoints.length) return false;

    final endTolerance = (canvasSize.width * 0.10).clamp(32.0, 48.0);
    if ((userStroke.last - pixelCheckpoints.last).distance > endTolerance) {
      return false;
    }

    final targetLen = pathLength(pixelStroke);
    final userLen = pathLength(userStroke);
    if (targetLen > 0 &&
        (userLen < targetLen * 0.65 || userLen > targetLen * 1.60)) {
      return false;
    }

    final maxAllowedWandering = (canvasSize.width * 0.10).clamp(38.0, 52.0);
    for (final pt in userStroke) {
      if (distanceToStroke(pt, pixelStroke) > maxAllowedWandering) {
        return false;
      }
    }

    return true;
  }

  /// Validasi akurasi stroke ter-normalisasi (0..1) untuk modul Menulis Mandiri.
  static double computeAccuracy(
    List<Offset> userPath,
    List<Offset> targetCheckpoints,
    List<Offset> fullTargetStroke, {
    double proximityThreshold = defaultProximityThreshold,
  }) {
    if (userPath.isEmpty || targetCheckpoints.isEmpty) return 0.0;

    int userIndex = 0;

    // 1. Wajib mengenai seluruh checkpoint secara berurutan.
    for (final targetPt in targetCheckpoints) {
      bool matched = false;
      for (int i = userIndex; i < userPath.length; i++) {
        if ((targetPt - userPath[i]).distance <= proximityThreshold) {
          matched = true;
          userIndex = i;
          break;
        }
      }
      if (!matched) return 0.0;
    }

    // 2. Anti-hook: wajib berhenti dekat titik akhir stroke.
    if ((userPath.last - fullTargetStroke.last).distance >
        proximityThreshold * 1.5) {
      return 0.0;
    }

    // 3. Anti-wandering: setiap titik tidak boleh jauh dari segmen target.
    for (final userPt in userPath) {
      final minD = distanceToStroke(userPt, fullTargetStroke);
      if (minD > proximityThreshold * 1.2) {
        return 0.0;
      }
    }

    // 4. Anti-scribble: panjang total maksimal 1.8x panjang target.
    final targetLen = pathLength(fullTargetStroke);
    final userLen = pathLength(userPath);
    if (targetLen > 0 && userLen > targetLen * 1.8) {
      return 0.0;
    }

    return 1.0;
  }

  /// Validasi cepat key-points (mode Kompetisi).
  static bool containsAllKeyPoints(
    List<Offset> path,
    List<Offset> keyPoints, {
    double radius = 0.15,
  }) {
    if (path.length < 3) return false;
    final r2 = radius * radius;
    for (final kp in keyPoints) {
      bool hit = false;
      for (final pt in path) {
        final dx = pt.dx - kp.dx;
        final dy = pt.dy - kp.dy;
        if (math.sqrt(dx * dx + dy * dy) < radius || (dx * dx + dy * dy) < r2) {
          hit = true;
          break;
        }
      }
      if (!hit) return false;
    }
    return true;
  }
}
