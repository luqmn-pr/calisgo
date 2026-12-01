import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// ===========================================================================
/// ColoringRegionHelper — Segmentasi Otomatis Rongga Tertutup Line Art Kartun
///
/// Fitur Smart In-Line Boundary Masking:
/// 1. Menganalisis piksel gambar mewarnai (line art kartun) menggunakan BFS.
/// 2. Mengidentifikasi setiap rongga tertutup yang dibatasi garis hitam pekat
///    sebagai region independen (contoh: bintang di tas, saku tas, badan tas).
/// 3. Mendeteksi area luar gambar (background) agar goresan di luar objek diabaikan.
/// 4. Menyediakan mask gambar (ui.Image) per-region untuk Skia `BlendMode.dstIn`.
/// 5. Menoleransi sentuhan jari anak di dekat garis hitam (snap ke region terdekat).
/// ===========================================================================
class ColoringRegionHelper {
  final int gridWidth;
  final int gridHeight;
  final Int32List labels;
  final Set<int> backgroundLabels;
  final Set<int> validRegions;
  final int totalRegions;

  // Cache mask gambar per-region untuk rendering super cepat 60 FPS
  final Map<int, ui.Image> _maskCache = {};

  ColoringRegionHelper._({
    required this.gridWidth,
    required this.gridHeight,
    required this.labels,
    required this.backgroundLabels,
    required this.validRegions,
    required this.totalRegions,
  });

  /// Buat instance [ColoringRegionHelper] secara asinkron dari [ui.Image] line art
  static Future<ColoringRegionHelper?> fromImage(ui.Image image) async {
    try {
      final imgW = image.width;
      final imgH = image.height;
      if (imgW <= 0 || imgH <= 0) return null;

      // Downsample ke resolusi ideal (maksimum 400px) agar BFS instan (~5-8 ms)
      const targetMaxDim = 400;
      final double scale;
      if (imgW >= imgH) {
        scale = math.min(1.0, targetMaxDim / imgW);
      } else {
        scale = math.min(1.0, targetMaxDim / imgH);
      }

      final gridW = (imgW * scale).round().clamp(50, targetMaxDim);
      final gridH = (imgH * scale).round().clamp(50, targetMaxDim);

      // Ambil raw bytes dari ui.Image asli
      final byteData =
          await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (byteData == null) return null;
      final rawBytes = byteData.buffer.asUint8List();

      // Buat grid biner (0 = rongga terbuka/walkable, 1 = garis hitam batas/obstacle)
      // Menggunakan min-pooling block sampling agar garis tipis kartun tidak pernah
      // terputus/bocor akibat downsampling.
      final grid = Uint8List(gridW * gridH);
      final xStep = imgW / gridW;
      final yStep = imgH / gridH;

      for (int gy = 0; gy < gridH; gy++) {
        final startY = (gy * yStep).floor().clamp(0, imgH - 1);
        final endY = ((gy + 1) * yStep).ceil().clamp(startY + 1, imgH);

        for (int gx = 0; gx < gridW; gx++) {
          final startX = (gx * xStep).floor().clamp(0, imgW - 1);
          final endX = ((gx + 1) * xStep).ceil().clamp(startX + 1, imgW);

          bool isLine = false;
          for (int py = startY; py < endY; py++) {
            final rowOffset = py * imgW;
            for (int px = startX; px < endX; px++) {
              final srcIdx = (rowOffset + px) * 4;
              final r = rawBytes[srcIdx + 0];
              final g = rawBytes[srcIdx + 1];
              final b = rawBytes[srcIdx + 2];
              final a = rawBytes[srcIdx + 3];

              // Deteksi garis tepi hitam/gelap:
              // Garis kartun memiliki alpha > 60 dan luminansi rendah (gelap)
              if (a > 60 && (0.299 * r + 0.587 * g + 0.114 * b) < 180) {
                isLine = true;
                break;
              }
            }
            if (isLine) break;
          }
          grid[gy * gridW + gx] = isLine ? 1 : 0;
        }
      }

      // 2. Connected-Component Labeling menggunakan BFS 4-arah
      final labels = Int32List(gridW * gridH);
      final queue = Int32List(gridW * gridH);
      int currentLabel = 1;

      for (int y = 0; y < gridH; y++) {
        for (int x = 0; x < gridW; x++) {
          final idx = y * gridW + x;
          if (grid[idx] == 1 || labels[idx] != 0) continue;

          int head = 0;
          int tail = 0;
          queue[tail++] = idx;
          labels[idx] = currentLabel;

          while (head < tail) {
            final cur = queue[head++];
            final cx = cur % gridW;
            final cy = cur ~/ gridW;

            if (cx > 0) {
              final n = cur - 1;
              if (grid[n] == 0 && labels[n] == 0) {
                labels[n] = currentLabel;
                queue[tail++] = n;
              }
            }
            if (cx < gridW - 1) {
              final n = cur + 1;
              if (grid[n] == 0 && labels[n] == 0) {
                labels[n] = currentLabel;
                queue[tail++] = n;
              }
            }
            if (cy > 0) {
              final n = cur - gridW;
              if (grid[n] == 0 && labels[n] == 0) {
                labels[n] = currentLabel;
                queue[tail++] = n;
              }
            }
            if (cy < gridH - 1) {
              final n = cur + gridW;
              if (grid[n] == 0 && labels[n] == 0) {
                labels[n] = currentLabel;
                queue[tail++] = n;
              }
            }
          }
          currentLabel++;
        }
      }

      // 3. Identifikasi Region Background (yang bersentuhan dengan tepi luar gambar)
      final backgroundLabels = <int>{};
      // Tepi atas dan bawah
      for (int x = 0; x < gridW; x++) {
        final topLbl = labels[x];
        if (topLbl > 0) backgroundLabels.add(topLbl);
        final btmLbl = labels[(gridH - 1) * gridW + x];
        if (btmLbl > 0) backgroundLabels.add(btmLbl);
      }
      // Tepi kiri dan kanan
      for (int y = 0; y < gridH; y++) {
        final leftLbl = labels[y * gridW];
        if (leftLbl > 0) backgroundLabels.add(leftLbl);
        final rightLbl = labels[y * gridW + (gridW - 1)];
        if (rightLbl > 0) backgroundLabels.add(rightLbl);
      }

      final counts = <int, int>{};
      for (int i = 0; i < gridW * gridH; i++) {
        final lbl = labels[i];
        if (lbl > 0 && !backgroundLabels.contains(lbl)) {
          counts[lbl] = (counts[lbl] ?? 0) + 1;
        }
      }
      final validRegions = <int>{
        for (final entry in counts.entries)
          if (entry.value >= 4) entry.key,
      };

      final helper = ColoringRegionHelper._(
        gridWidth: gridW,
        gridHeight: gridH,
        labels: labels,
        backgroundLabels: backgroundLabels,
        validRegions: validRegions,
        totalRegions: currentLabel - 1,
      );

      // Pre-warm / buat mask untuk seluruh rongga valid sehingga langsung siap pakai
      await helper.preheatAllMasks();

      return helper;
    } catch (e) {
      debugPrint('Error generating ColoringRegionHelper: $e');
      return null;
    }
  }

  /// Cek apakah suatu label merupakan background luar
  bool isBackground(int label) =>
      label <= 0 || backgroundLabels.contains(label);

  /// Cek apakah label merupakan rongga valid yang memiliki mask siap pakai
  bool isValidRegion(int label) =>
      !isBackground(label) && validRegions.contains(label);

  /// Dapatkan Region ID dari koordinat kanvas sentuhan anak
  int? getRegionAt(Offset canvasPoint, Rect dstRect) {
    if (!dstRect.contains(canvasPoint)) return null;

    final u = ((canvasPoint.dx - dstRect.left) / dstRect.width).clamp(0.0, 1.0);
    final v =
        ((canvasPoint.dy - dstRect.top) / dstRect.height).clamp(0.0, 1.0);

    final gx = (u * (gridWidth - 1)).round().clamp(0, gridWidth - 1);
    final gy = (v * (gridHeight - 1)).round().clamp(0, gridHeight - 1);

    int label = labels[gy * gridWidth + gx];

    // Toleransi sentuhan: jika anak menyentuh pas di atas garis hitam (label == 0)
    // atau di titik artefak mikro (<4 px), snap ke rongga valid terdekat
    if (!isValidRegion(label)) {
      const maxRadius = 10;
      int bestLabel = 0;
      double bestDistSq = double.infinity;

      for (int dy = -maxRadius; dy <= maxRadius; dy++) {
        final ny = gy + dy;
        if (ny < 0 || ny >= gridHeight) continue;
        for (int dx = -maxRadius; dx <= maxRadius; dx++) {
          final nx = gx + dx;
          if (nx < 0 || nx >= gridWidth) continue;
          final cand = labels[ny * gridWidth + nx];
          if (isValidRegion(cand)) {
            final distSq = (dx * dx + dy * dy).toDouble();
            if (distSq < bestDistSq) {
              bestDistSq = distSq;
              bestLabel = cand;
            }
          }
        }
      }
      label = bestLabel;
    }

    // Jika di luar objek atau menyentuh background kanvas luar: tolak sentuhan
    if (!isValidRegion(label)) return null;

    return label;
  }

  /// Ambil mask gambar (ui.Image) untuk region tertentu
  ui.Image? getMask(int regionId) {
    return _maskCache[regionId];
  }

  /// Pastikan mask gambar tersedia (buat jika belum ada)
  Future<ui.Image?> ensureMask(int regionId) async {
    if (!isValidRegion(regionId)) return null;
    if (_maskCache.containsKey(regionId)) {
      return _maskCache[regionId];
    }
    return _createMaskImage(regionId);
  }

  Future<ui.Image?> _createMaskImage(int regionId) async {
    try {
      final totalPixels = gridWidth * gridHeight;
      final maskBytes = Uint8List(totalPixels * 4);

      for (int y = 0; y < gridHeight; y++) {
        final rowOffset = y * gridWidth;
        for (int x = 0; x < gridWidth; x++) {
          final i = rowOffset + x;
          bool include = labels[i] == regionId;

          // Perluas mask 1 sel ke piksel garis tepi (label == 0) agar anti-aliasing
          // tepi hitam tertutup halus, tanpa pernah menyentuh background atau region lain
          if (!include &&
              labels[i] == 0 &&
              x > 0 &&
              x < gridWidth - 1 &&
              y > 0 &&
              y < gridHeight - 1) {
            final left = labels[i - 1];
            final right = labels[i + 1];
            final up = labels[i - gridWidth];
            final down = labels[i + gridWidth];
            final touchesTarget = left == regionId ||
                right == regionId ||
                up == regionId ||
                down == regionId;
            final touchesOther = (left != 0 && left != regionId) ||
                (right != 0 && right != regionId) ||
                (up != 0 && up != regionId) ||
                (down != 0 && down != regionId);
            include = touchesTarget && !touchesOther;
          }

          if (include) {
            final offset = i * 4;
            maskBytes[offset + 0] = 255; // R
            maskBytes[offset + 1] = 255; // G
            maskBytes[offset + 2] = 255; // B
            maskBytes[offset + 3] = 255; // Opaque White Mask
          }
        }
      }

      final completer = Completer<ui.Image>();
      ui.decodeImageFromPixels(
        maskBytes,
        gridWidth,
        gridHeight,
        ui.PixelFormat.rgba8888,
        (img) => completer.complete(img),
      );

      final image = await completer.future;
      _maskCache[regionId] = image;
      return image;
    } catch (e) {
      debugPrint('Error creating mask image for region $regionId: $e');
      return null;
    }
  }

  Future<void> preheatAllMasks() async {
    // Buat mask untuk seluruh rongga valid (area >= 4 piksel)
    final futures = <Future<ui.Image?>>[
      for (final regionId in validRegions) _createMaskImage(regionId),
    ];
    await Future.wait(futures);
  }

  void dispose() {
    for (final img in _maskCache.values) {
      img.dispose();
    }
    _maskCache.clear();
  }
}
