import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:calisgo/features/menulis/domain/tracing_validator.dart';

void main() {
  group('TracingValidator Tests', () {
    test('distanceToSegment menghitung jarak terdekat secara presisi', () {
      expect(
        TracingValidator.distanceToSegment(
          const Offset(5, 5),
          const Offset(0, 0),
          const Offset(10, 0),
        ),
        closeTo(5.0, 0.001),
      );
      expect(
        TracingValidator.distanceToSegment(
          const Offset(15, 0),
          const Offset(0, 0),
          const Offset(10, 0),
        ),
        closeTo(5.0, 0.001),
      );
    });

    test('getCheckpointsForStroke menyisipkan titik tengah untuk garis 2 titik', () {
      final cps = TracingValidator.getCheckpointsForStroke(
        const [Offset(0.0, 0.0), Offset(0.9, 0.9)],
      );
      expect(cps.length, 4);
      expect(cps.first, const Offset(0.0, 0.0));
      expect(cps.last, const Offset(0.9, 0.9));
    });

    test('getStrokeDirectionHint memberikan petunjuk arah yang sesuai', () {
      expect(
        TracingValidator.getStrokeDirectionHint(
          const [Offset(0.2, 0.1), Offset(0.2, 0.9)],
        ),
        contains('atas ke bawah'),
      );
      expect(
        TracingValidator.getStrokeDirectionHint(
          const [Offset(0.2, 0.5), Offset(0.8, 0.5)],
        ),
        contains('mendatar ke kanan'),
      );
    });

    test('computeAccuracy menolak coretan tidak lengkap atau melenceng', () {
      const target = [Offset(0.2, 0.2), Offset(0.8, 0.2)];
      final checkpoints = TracingValidator.getCheckpointsForStroke(target);

      // Valid straight stroke
      const goodPath = [
        Offset(0.2, 0.2),
        Offset(0.4, 0.2),
        Offset(0.6, 0.2),
        Offset(0.8, 0.2),
      ];
      expect(
        TracingValidator.computeAccuracy(goodPath, checkpoints, target),
        1.0,
      );

      // Wandering off-track
      const badPath = [
        Offset(0.2, 0.2),
        Offset(0.5, 0.9),
        Offset(0.8, 0.2),
      ];
      expect(
        TracingValidator.computeAccuracy(badPath, checkpoints, target),
        0.0,
      );
    });

    test('validateCompletedStroke menolak coretan yang keluar jalur atau kependekan', () {
      const canvasSize = Size(400, 400);
      const normStroke = [Offset(0.2, 0.2), Offset(0.2, 0.8)];
      final cps = TracingValidator.getCheckpointsForStroke(normStroke)
          .map((o) => Offset(o.dx * canvasSize.width, o.dy * canvasSize.height))
          .toList();
      final pixelStroke = normStroke
          .map((o) => Offset(o.dx * canvasSize.width, o.dy * canvasSize.height))
          .toList();

      final validUser = [
        cps[0],
        cps[1],
        cps[2],
        cps[3],
      ];

      expect(
        TracingValidator.validateCompletedStroke(
          userStroke: validUser,
          pixelStroke: pixelStroke,
          pixelCheckpoints: cps,
          clearedCheckpoints: {0, 1, 2, 3},
          isOffTrack: false,
          canvasSize: canvasSize,
        ),
        isTrue,
      );

      // Off-track harus ditolak
      expect(
        TracingValidator.validateCompletedStroke(
          userStroke: validUser,
          pixelStroke: pixelStroke,
          pixelCheckpoints: cps,
          clearedCheckpoints: {0, 1, 2, 3},
          isOffTrack: true,
          canvasSize: canvasSize,
        ),
        isFalse,
      );
    });

    test('containsAllKeyPoints memvalidasi keyPoints mode kompetisi', () {
      const kps = [Offset(0.2, 0.2), Offset(0.5, 0.5), Offset(0.8, 0.8)];
      expect(
        TracingValidator.containsAllKeyPoints(
          const [Offset(0.21, 0.2), Offset(0.5, 0.51), Offset(0.79, 0.8)],
          kps,
        ),
        isTrue,
      );
      expect(
        TracingValidator.containsAllKeyPoints(
          const [Offset(0.2, 0.2), Offset(0.25, 0.25), Offset(0.3, 0.3)],
          kps,
        ),
        isFalse,
      );
    });

    test('computeLetterBox memusatkan kanvas persegi 1:1 dan round-trip akurat', () {
      final box = TracingValidator.computeLetterBox(const Size(650, 260));
      expect(box.width, closeTo(260, 0.01));
      expect(box.height, closeTo(260, 0.01));
      expect(box.left, closeTo(195, 0.01));
      expect(box.top, closeTo(0, 0.01));

      const norm = Offset(0.75, 0.25);
      final px = TracingValidator.mapFromLetterBox(norm, const Size(650, 260));
      final back = TracingValidator.unmapToLetterBox(px, const Size(650, 260));
      expect(back.dx, closeTo(norm.dx, 1e-4));
      expect(back.dy, closeTo(norm.dy, 1e-4));
    });

    test('buildSmoothPath menangani jalur lengkung, sudut tajam, dan loop tertutup', () {
      final gPath = TracingValidator.buildSmoothPath(const [
        Offset(176, 25),
        Offset(149, 10),
        Offset(122, 38),
        Offset(135, 84),
        Offset(176, 76),
        Offset(178, 52),
        Offset(152, 52),
      ]);
      expect(gPath.getBounds().width, greaterThan(50));

      final oPath = TracingValidator.buildSmoothPath(const [
        Offset(50, 10),
        Offset(76, 50),
        Offset(50, 90),
        Offset(24, 50),
        Offset(50, 10),
      ]);
      expect(oPath.getBounds().height, greaterThan(70));
    });
  });
}
