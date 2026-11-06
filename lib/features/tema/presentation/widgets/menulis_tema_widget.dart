import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/audio/audio_provider.dart';
import '../../../../core/audio/sound_generator.dart';
import '../../../../core/audio/tts_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_sizes.dart';
import '../../../menulis/data/menulis_data.dart';
import '../../data/tumbuhan_model.dart';
import '../../domain/tumbuhan_provider.dart';
import '../../../siswa/domain/siswa_provider.dart';
import '../../../siswa/presentation/widgets/dialog_pilih_siswa.dart';
import 'playful_ui_kit.dart';

/// ===========================================================================
/// MenulisTemaWidget — Step 3: Tebalkan & Tulis Huruf (Stroke-by-Stroke)
///
/// Fitur Pedagogis Standar Menulis:
/// 1. Urutan Garis Wajib (Stroke 1, lalu Stroke 2, lalu Stroke 3).
/// 2. Arah Garis Wajib: Dimulai dari titik hijau 🟢 bertuliskan nomor garis,
///    mengikuti garis huruf secara berurutan melewati checkpoint 🟡,
///    dan berhenti di titik merah 🔴 di ujung garis.
/// 3. Anti-Scribble & Anti-Wandering:
///    - Coretan acak/zig-zag di luar jalur huruf ditolak.
///    - Menarik garis sembarangan tidak akan membuka garis berikutnya.
/// 4. Panduan Visual & Suara (TTS):
///    - Setiap garis dibacakan arah alaminya (misal: "Tarik dari atas ke bawah kiri ↙️").
/// ===========================================================================
class MenulisTemaWidget extends ConsumerStatefulWidget {
  final TumbuhanModel plant;

  const MenulisTemaWidget({super.key, required this.plant});

  @override
  ConsumerState<MenulisTemaWidget> createState() => _MenulisTemaWidgetState();
}

class _MenulisTemaWidgetState extends ConsumerState<MenulisTemaWidget> {
  int _activeLetterIndex = 0;
  final Set<int> _completedIndices = {};

  // Tracing stroke state per huruf (Stroke-by-Stroke):
  int _currentStrokeIndex = 0; // Index garis aktif: 0, 1, 2...
  final List<List<Offset>> _completedStrokes = []; // Garis yang sukses diselesaikan
  List<Offset> _currentStroke = []; // Garis yang sedang ditarik
  final Set<int> _clearedCheckpoints = {}; // Checkpoint pada stroke aktif yang sudah terlewati
  bool _isOffTrack = false; // Deteksi coretan melenceng keluar jalur

  String get _word => widget.plant.kataTracing.toUpperCase();

  LetterStroke? get _currentLetterStroke {
    if (_activeLetterIndex >= _word.length) return null;
    final char = _word[_activeLetterIndex];
    try {
      return MenulisData.huruf.firstWhere(
        (l) => l.character.toUpperCase() == char,
        orElse: () => LetterStroke(
          character: char,
          displayLabel: char,
          strokes: [
            [const Offset(0.3, 0.1), const Offset(0.3, 0.9)],
            [const Offset(0.3, 0.5), const Offset(0.7, 0.5)],
            [const Offset(0.7, 0.1), const Offset(0.7, 0.9)],
          ],
        ),
      );
    } catch (_) {
      return null;
    }
  }

  bool get _isWordCompleted => _completedIndices.length == _word.length;

  bool get _isCurrentLetterDone {
    final letter = _currentLetterStroke;
    if (letter == null) return false;
    return _currentStrokeIndex >= letter.strokes.length ||
        _completedIndices.contains(_activeLetterIndex);
  }

  late ConfettiController _confettiCtrl;

  @override
  void initState() {
    super.initState();
    _confettiCtrl = ConfettiController(duration: const Duration(seconds: 3));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _speakCurrentLetter();
    });
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    super.dispose();
  }

  void _resetLetterState() {
    _currentStrokeIndex = 0;
    _completedStrokes.clear();
    _currentStroke.clear();
    _clearedCheckpoints.clear();
    _isOffTrack = false;
  }

  void _selectLetter(int index) {
    if (index == _activeLetterIndex) return;
    setState(() {
      _activeLetterIndex = index;
      _resetLetterState();
    });
    _speakCurrentLetter();
  }

  void _speakCurrentLetter() {
    final letter = _currentLetterStroke;
    if (letter != null && letter.strokes.isNotEmpty) {
      if (_currentStrokeIndex < letter.strokes.length) {
        final hint = _getStrokeDirectionHint(letter.strokes[_currentStrokeIndex]);
        ref.read(ttsServiceProvider).speak(
              'Ayo tulis huruf ${letter.character}. Garis ${_currentStrokeIndex + 1}: $hint',
            );
      } else {
        ref.read(ttsServiceProvider).speak(
              'Huruf ${letter.character} sudah selesai! Sentuh Selesai Huruf Ini untuk lanjut!',
            );
      }
    }
  }

  /// Menghitung petunjuk arah alami berdasarkan titik awal dan titik akhir garis
  String _getStrokeDirectionHint(List<Offset> stroke) {
    if (stroke.length < 2) return 'Tarik garis dari titik hijau ke titik merah';

    final start = stroke.first;
    final end = stroke.last;
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;

    // Deteksi lengkungan khusus (lingkaran atau kurva O, C, S, dsb.)
    if (stroke.length > 5) {
      if ((start - end).distance < 0.15) {
        return 'Buat lingkaran memutar ↺';
      }
      if (start.dy < end.dy && stroke.any((p) => p.dx > start.dx + 0.18)) {
        return 'Buat lengkungan ke kanan ↷';
      }
      if (stroke.any((p) => p.dx < start.dx - 0.18)) {
        return 'Buat lengkungan ke kiri ↶';
      }
    }

    // Deteksi arah garis standar
    if (dy.abs() < 0.15 && dx > 0.15) {
      return 'Tarik garis mendatar ke kanan ➡️';
    } else if (dy.abs() < 0.15 && dx < -0.15) {
      return 'Tarik garis mendatar ke kiri ⬅️';
    } else if (dy > 0.15 && dx.abs() < 0.15) {
      return 'Tarik garis lurus dari atas ke bawah ⬇️';
    } else if (dy < -0.15 && dx.abs() < 0.15) {
      return 'Tarik garis lurus dari bawah ke atas ⬆️';
    } else if (dy > 0.15 && dx < -0.12) {
      return 'Tarik dari atas ke bawah kiri ↙️';
    } else if (dy > 0.15 && dx > 0.12) {
      return 'Tarik dari atas ke bawah kanan ↘️';
    } else if (dy < -0.15 && dx < -0.12) {
      return 'Tarik garis miring ke atas kiri ↖️';
    } else if (dy < -0.15 && dx > 0.12) {
      return 'Tarik garis miring ke atas kanan ↗️';
    }
    return 'Tarik garis dari titik hijau ke titik merah';
  }

  /// Ekstraksi checkpoint untuk stroke tertentu (Start -> Interpolasi Lekukan -> End).
  /// Mempertahankan SELURUH titik lekukan esensial huruf agar coretan acak tidak bisa lolos.
  List<Offset> _getCheckpointsForStroke(List<Offset> stroke) {
    if (stroke.isEmpty) return [];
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

  /// Jarak terdekat dari titik p ke segmen garis v-w (dalam piksel)
  double _distanceToSegment(Offset p, Offset v, Offset w) {
    final l2 = (v.dx - w.dx) * (v.dx - w.dx) + (v.dy - w.dy) * (v.dy - w.dy);
    if (l2 == 0) return (p - v).distance;
    double t = ((p.dx - v.dx) * (w.dx - v.dx) + (p.dy - v.dy) * (w.dy - v.dy)) / l2;
    t = t.clamp(0.0, 1.0);
    final projection = Offset(v.dx + t * (w.dx - v.dx), v.dy + t * (w.dy - v.dy));
    return (p - projection).distance;
  }

  /// Jarak terdekat dari titik p ke polyline stroke
  double _distanceToStroke(Offset p, List<Offset> pixelStroke) {
    if (pixelStroke.isEmpty) return double.infinity;
    if (pixelStroke.length == 1) return (p - pixelStroke.first).distance;
    double minD = double.infinity;
    for (int i = 0; i < pixelStroke.length - 1; i++) {
      final d = _distanceToSegment(p, pixelStroke[i], pixelStroke[i + 1]);
      if (d < minD) minD = d;
    }
    return minD;
  }

  /// Total panjang polyline
  double _pathLength(List<Offset> points) {
    if (points.length < 2) return 0.0;
    double len = 0.0;
    for (int i = 0; i < points.length - 1; i++) {
      len += (points[i + 1] - points[i]).distance;
    }
    return len;
  }

  void _onPanStart(DragStartDetails details, Size canvasSize) {
    final letter = _currentLetterStroke;
    if (letter == null || _isCurrentLetterDone) return;
    if (_currentStrokeIndex >= letter.strokes.length) return;

    final targetStroke = letter.strokes[_currentStrokeIndex];
    final cps = _getCheckpointsForStroke(targetStroke);
    final startPixel = Offset(
      cps.first.dx * canvasSize.width,
      cps.first.dy * canvasSize.height,
    );

    // Toleransi mulai: jari anak harus berada dekat titik awal hijau (nomor urut garis)
    final startTolerance = (canvasSize.width * 0.10).clamp(32.0, 48.0);
    final distToStart = (details.localPosition - startPixel).distance;

    if (distToStart <= startTolerance) {
      setState(() {
        _currentStroke = [details.localPosition];
        _clearedCheckpoints.clear();
        _clearedCheckpoints.add(0); // Titik awal 0 berhasil disentuh!
        _isOffTrack = false;
      });
      ref.read(audioServiceProvider).playSound(SoundType.pop);
    } else {
      // Anak tidak memulai dari titik awal hijau
      setState(() {
        _currentStroke = [];
        _clearedCheckpoints.clear();
        _isOffTrack = true;
      });
      ref.read(ttsServiceProvider).speak(
            'Mulai dari titik hijau nomor ${_currentStrokeIndex + 1} ya!',
          );
    }
  }

  void _onPanUpdate(DragUpdateDetails details, Size canvasSize) {
    if (_currentStroke.isEmpty || _isOffTrack) return;
    final letter = _currentLetterStroke;
    if (letter == null || _currentStrokeIndex >= letter.strokes.length) return;

    final targetStroke = letter.strokes[_currentStrokeIndex];
    final cps = _getCheckpointsForStroke(targetStroke)
        .map((o) => Offset(o.dx * canvasSize.width, o.dy * canvasSize.height))
        .toList();
    if (cps.isEmpty) return;

    final local = details.localPosition;
    final prevPoint = _currentStroke.last;

    // Index checkpoint yang sedang aktif dituju
    final lastClearedIdx = _clearedCheckpoints.isEmpty ? 0 : _clearedCheckpoints.length - 1;
    final nextTargetIdx = _clearedCheckpoints.length;

    // VALIDASI KORIDOR AKTIF (Anti-Shortcut & Anti-Wandering):
    // Jarak dihitung terhadap segmen yang SEDANG DITELUSURI saat ini [lastClearedIdx - 1 .. nextTargetIdx].
    // Ini secara mutlak menggagalkan potong kompas melintasi rongga tengah huruf (seperti huruf G atau O).
    final startSeg = (lastClearedIdx > 0) ? lastClearedIdx - 1 : 0;
    final endSeg = (nextTargetIdx < cps.length) ? nextTargetIdx : cps.length - 1;

    double distToActiveCorridor = double.infinity;
    for (int i = startSeg; i < endSeg; i++) {
      final d = _distanceToSegment(local, cps[i], cps[i + 1]);
      if (d < distToActiveCorridor) distToActiveCorridor = d;
    }

    if (nextTargetIdx >= cps.length) {
      final d = (local - cps.last).distance;
      if (d < distToActiveCorridor) distToActiveCorridor = d;
    }

    // Toleransi melenceng dari koridor jalur aktif (~36-46px)
    final maxCorridorWidth = (canvasSize.width * 0.08).clamp(34.0, 46.0);
    if (distToActiveCorridor > maxCorridorWidth) {
      setState(() {
        _isOffTrack = true; // Langsung off-track jika keluar jalur aktif!
      });
      return;
    }

    setState(() {
      _currentStroke.add(local);

      // Cek apakah jari anak melintasi checkpoint berikutnya
      if (nextTargetIdx < cps.length) {
        final targetCpPixel = cps[nextTargetIdx];
        final cpTolerance = (canvasSize.width * 0.085).clamp(30.0, 44.0);

        // Periksa jarak dari titik sekarang ATAU segmen gerakan jari (mencegah skip saat swipe cepat)
        final distToCp = _distanceToSegment(targetCpPixel, prevPoint, local);
        if (distToCp <= cpTolerance) {
          _clearedCheckpoints.add(nextTargetIdx);
          ref.read(audioServiceProvider).playSound(SoundType.pop);
        }
      }
    });
  }

  void _onPanEnd(DragEndDetails details, Size canvasSize) {
    if (_currentStroke.isEmpty) return;
    final letter = _currentLetterStroke;
    if (letter == null || _currentStrokeIndex >= letter.strokes.length) return;

    final targetStroke = letter.strokes[_currentStrokeIndex];
    final cps = _getCheckpointsForStroke(targetStroke)
        .map((o) => Offset(o.dx * canvasSize.width, o.dy * canvasSize.height))
        .toList();
    if (cps.isEmpty) return;

    final pixelStroke = targetStroke
        .map((o) => Offset(o.dx * canvasSize.width, o.dy * canvasSize.height))
        .toList();

    // 1. Tidak melenceng keluar jalur selama tracing
    final isNotOffTrack = !_isOffTrack;

    // 2. Wajib mengenai SEMUA titik checkpoint secara berurutan
    final isAllCpsCleared = _clearedCheckpoints.length == cps.length;

    // 3. Wajib berakhir di dekat titik akhir merah
    final endPixel = cps.last;
    final endTolerance = (canvasSize.width * 0.10).clamp(32.0, 48.0);
    final isNearEnd = (_currentStroke.last - endPixel).distance <= endTolerance;

    // 4. Anti-Scribble & Anti-Cutting: Panjang coretan proporsional (65% s/d 160%)
    final targetLen = _pathLength(pixelStroke);
    final userLen = _pathLength(_currentStroke);
    final isLengthValid = (targetLen <= 0) || (userLen >= targetLen * 0.65 && userLen <= targetLen * 1.60);

    // 5. Validasi Deviasi Global: Setiap titik coretan harus berada dalam jarak wajar dari polyline
    final maxAllowedWandering = (canvasSize.width * 0.10).clamp(38.0, 52.0);
    bool isAllPointsClose = true;
    for (final pt in _currentStroke) {
      if (_distanceToStroke(pt, pixelStroke) > maxAllowedWandering) {
        isAllPointsClose = false;
        break;
      }
    }

    // Stroke dinyatakan berhasil HANYA JIKA memenuhi kelima syarat pedagogis ketat ini
    final isValidStroke = isNotOffTrack && isAllCpsCleared && isNearEnd && isLengthValid && isAllPointsClose;

    if (isValidStroke) {
      ref.read(audioServiceProvider).playSound(SoundType.correct);
      setState(() {
        _completedStrokes.add(List.from(_currentStroke));
        _currentStroke.clear();
        _clearedCheckpoints.clear();
        _isOffTrack = false;
        _currentStrokeIndex++;
      });

      if (_currentStrokeIndex < letter.strokes.length) {
        // Lanjut ke garis berikutnya dari huruf yang sama
        final nextStroke = letter.strokes[_currentStrokeIndex];
        final hint = _getStrokeDirectionHint(nextStroke);
        ref.read(ttsServiceProvider).speak(
              'Hebat! Sekarang garis ke-${_currentStrokeIndex + 1}: $hint',
            );
      } else {
        // SELURUH GARIS PADA HURUF INI SELESAI!
        _completedIndices.add(_activeLetterIndex);
        ref.read(audioServiceProvider).playSound(SoundType.celebration);
        _confettiCtrl.play();

        if (_isWordCompleted) {
          // Seluruh kata selesai! Beri bintang
          ref.read(siswaProvider.notifier).beriBintang(widget.plant.id, bintang: 1);
          final activeSiswa = ref.read(siswaProvider).activeSiswa;
          final speechMsg = activeSiswa != null
              ? 'Luar biasa ${activeSiswa.nama}! Kamu berhasil menulis seluruh kata ${_word.toLowerCase()} dan mendapatkan satu bintang!'
              : 'Luar biasa! Kamu berhasil menulis seluruh kata ${_word.toLowerCase()}!';
          ref.read(ttsServiceProvider).speak(speechMsg);
        } else {
          ref.read(ttsServiceProvider).speak(
                'Bagus sekali! Huruf ${letter.character} selesai! Sentuh Selesai Huruf Ini untuk lanjut!',
              );
        }
      }
    } else {
      // Stroke gagal: jari diangkat sebelum selesai, coretan melenceng atau zig-zag
      setState(() {
        _currentStroke.clear();
        _clearedCheckpoints.clear();
        _isOffTrack = false;
      });
      ref.read(audioServiceProvider).playSound(SoundType.incorrect);

      final hint = _getStrokeDirectionHint(targetStroke);
      ref.read(ttsServiceProvider).speak(
            'Ayo coba lagi ya! Garis ke-${_currentStrokeIndex + 1}: $hint',
          );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Tarik garis dari titik hijau sampai titik merah!',
            style: GoogleFonts.nunito(
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          backgroundColor: const Color(0xFFEF5350),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _clearCanvas() {
    ref.read(audioServiceProvider).playSound(SoundType.tap);
    setState(() {
      _resetLetterState();
    });
    _speakCurrentLetter();
  }

  void _completeCurrentLetter() {
    if (!_isCurrentLetterDone) return;

    if (_activeLetterIndex < _word.length - 1) {
      setState(() {
        _activeLetterIndex++;
        _resetLetterState();
      });
      _speakCurrentLetter();
    }
  }

  String _getActiveHintText(LetterStroke? letter) {
    if (letter == null) return '';
    if (_isCurrentLetterDone) {
      return 'Huruf ${letter.character} selesai! Sentuh Selesai Huruf Ini ✅';
    }
    if (_currentStrokeIndex < letter.strokes.length) {
      final targetStroke = letter.strokes[_currentStrokeIndex];
      final dirHint = _getStrokeDirectionHint(targetStroke);
      return 'Garis ${_currentStrokeIndex + 1}/${letter.strokes.length}: $dirHint';
    }
    return 'Tebalkan huruf mengikuti panduan titik';
  }

  @override
  Widget build(BuildContext context) {
    final letter = _currentLetterStroke;
    final isDone = _isCurrentLetterDone;

    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.sw(14),
            vertical: context.sh(6),
          ),
          child: Column(
            children: [
              // 1. Word Letters Progress Bar
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.sw(14),
                  vertical: context.sh(6),
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.black.withValues(alpha: 0.08),
                    width: 2.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(_word.length, (i) {
                    final char = _word[i];
                    final isLetterFinished = _completedIndices.contains(i);
                    final isCurrent = i == _activeLetterIndex && !_isWordCompleted;

                    return GestureDetector(
                      onTap: () => _selectLetter(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        margin: EdgeInsets.symmetric(horizontal: context.sw(4)),
                        width: context.sw(44),
                        height: context.sw(44),
                        decoration: BoxDecoration(
                          color: isLetterFinished
                              ? const Color(0xFF4CAF50)
                              : isCurrent
                                  ? const Color(0xFFFF9800)
                                  : const Color(0xFFECEFF1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isCurrent
                                ? const Color(0xFFE65100)
                                : isLetterFinished
                                    ? const Color(0xFF2E7D32)
                                    : Colors.transparent,
                            width: 2.2,
                          ),
                          boxShadow: [
                            if (isCurrent || isLetterFinished)
                              BoxShadow(
                                color: (isCurrent
                                        ? const Color(0xFFFF9800)
                                        : const Color(0xFF4CAF50))
                                    .withValues(alpha: 0.35),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              )
                          ],
                        ),
                        child: Center(
                          child: Text(
                            char,
                            style: GoogleFonts.nunito(
                              fontSize: context.fs(20),
                              fontWeight: FontWeight.w900,
                              color: (isLetterFinished || isCurrent)
                                  ? Colors.white
                                  : AppColors.textMedium,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),

              SizedBox(height: context.sh(8)),

              // 2. Main Center Area (Hint Panel + Digital Slate Canvas)
              Expanded(
                child: Row(
                  children: [
                    // Left Hint Panel (Pedestal Kartu Petunjuk)
                    Expanded(
                      flex: 28,
                      child: GameCard(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.sw(14),
                          vertical: context.sh(12),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Tebalkan Huruf:',
                              style: GoogleFonts.nunito(
                                fontSize: context.fs(13),
                                fontWeight: FontWeight.w800,
                                color: AppColors.textMedium,
                              ),
                            ),
                            SizedBox(height: context.sh(4)),
                            Container(
                              width: context.sw(90),
                              height: context.sw(90),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F5E9),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFFA5D6A7),
                                  width: 3.5,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  letter?.character ?? '',
                                  style: GoogleFonts.nunito(
                                    fontSize: context.fs(52),
                                    fontWeight: FontWeight.w900,
                                    color: const Color(0xFF2E7D32),
                                  ),
                                ).animate(key: ValueKey(letter?.character)).scale(),
                              ),
                            ),
                            SizedBox(height: context.sh(12)),
                            Tactile3DButton(
                              onPressed: _clearCanvas,
                              label: 'Hapus Goresan',
                              icon: const Icon(
                                Icons.refresh_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                              primaryColor: const Color(0xFFFF7043),
                              shadowColor: const Color(0xFFD84315),
                              padding: EdgeInsets.symmetric(
                                horizontal: context.sw(12),
                                vertical: context.sh(8),
                              ),
                              borderRadius: 14,
                              depth: 3.5,
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(width: context.sw(12)),

                    // Center & Right Drawing Slate Canvas
                    Expanded(
                      flex: 72,
                      child: GameCard(
                        padding: EdgeInsets.zero,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final canvasSize = Size(
                                constraints.maxWidth,
                                constraints.maxHeight,
                              );

                              final activeCps = (letter != null &&
                                      _currentStrokeIndex < letter.strokes.length)
                                  ? _getCheckpointsForStroke(
                                          letter.strokes[_currentStrokeIndex])
                                      .map((p) => Offset(
                                            p.dx * canvasSize.width,
                                            p.dy * canvasSize.height,
                                          ))
                                      .toList()
                                  : <Offset>[];

                              return GestureDetector(
                                onPanStart: (details) =>
                                    _onPanStart(details, canvasSize),
                                onPanUpdate: (details) =>
                                    _onPanUpdate(details, canvasSize),
                                onPanEnd: (details) =>
                                    _onPanEnd(details, canvasSize),
                                child: CustomPaint(
                                  size: canvasSize,
                                  painter: _LetterTracingPainter(
                                    letterStroke: letter,
                                    currentStrokeIndex: _currentStrokeIndex,
                                    completedStrokes: _completedStrokes,
                                    currentStroke: _currentStroke,
                                    isOffTrack: _isOffTrack,
                                    activeCheckpoints: activeCps,
                                    clearedCheckpoints: _clearedCheckpoints,
                                    isLetterDone: isDone,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: context.sh(8)),

              // 3. Bottom Action Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Text Hint / Star Badge
                  if (_isWordCompleted)
                    Flexible(
                      child: Builder(
                        builder: (ctx) {
                          final activeSiswa = ref.watch(siswaProvider).activeSiswa;
                          if (activeSiswa != null) {
                            return Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: context.sw(10),
                                vertical: context.sh(5),
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF8E1),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: const Color(0xFFFFB300),
                                  width: 2,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    activeSiswa.avatar,
                                    style: TextStyle(fontSize: context.fs(16)),
                                  ),
                                  SizedBox(width: context.sw(6)),
                                  Flexible(
                                    child: Text(
                                      '+1 Bintang untuk ${activeSiswa.nama}! ⭐ (${activeSiswa.totalBintang})',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.nunito(
                                        fontSize: context.fs(11),
                                        fontWeight: FontWeight.w900,
                                        color: const Color(0xFFE65100),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          } else {
                            return Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: context.sw(10),
                                vertical: context.sh(5),
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEDE7F6),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                'Mode Guru (Demonstrasi)',
                                style: GoogleFonts.nunito(
                                  fontSize: context.fs(11),
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF5E35B1),
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    )
                  else
                    Flexible(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.sw(10),
                          vertical: context.sh(4),
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.black.withValues(alpha: 0.08),
                          ),
                        ),
                        child: Text(
                          _getActiveHintText(letter),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.nunito(
                            fontSize: context.fs(11),
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                    ),

                  SizedBox(width: context.sw(8)),

                  // Selesai Huruf Ini / Next Step Buttons
                  if (_isWordCompleted)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => DialogPilihSiswa.show(context),
                          icon: const Icon(Icons.people_alt_rounded, size: 16),
                          label: Text(
                            'Ganti Siswa',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.nunito(
                              fontSize: context.fs(11),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFE65100),
                            side: const BorderSide(
                              color: Color(0xFFFFB300),
                              width: 1.5,
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: context.sw(10),
                              vertical: context.sh(7),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                        SizedBox(width: context.sw(8)),
                        Tactile3DButton(
                          onPressed: () {
                            ref.read(tumbuhanProvider.notifier).nextStep();
                          },
                          icon: Icon(
                            widget.plant.id.startsWith('diriku_')
                                ? Icons.accessibility_new_rounded
                                : Icons.shopping_basket_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                          label: widget.plant.id.startsWith('diriku_')
                              ? 'Lanjut Pasang Tubuh 🧍 ➡️'
                              : 'Lanjut Menghitung 🧺 ➡️',
                          primaryColor: const Color(0xFF4CAF50),
                          shadowColor: const Color(0xFF2E7D32),
                          fontSize: context.fs(12),
                          padding: EdgeInsets.symmetric(
                            horizontal: context.sw(12),
                            vertical: context.sh(7),
                          ),
                          borderRadius: 16,
                          depth: 3.5,
                        ).animate().scale(curve: Curves.elasticOut),
                      ],
                    )
                  else
                    Tactile3DButton(
                      onPressed: isDone ? _completeCurrentLetter : null,
                      icon: Icon(
                        isDone
                            ? Icons.check_circle_rounded
                            : Icons.edit_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      label: isDone
                          ? 'Selesai Huruf Ini ✅'
                          : 'Garis ${_currentStrokeIndex + 1}/${letter?.strokes.length ?? 1} ✏️',
                      primaryColor: isDone
                          ? const Color(0xFF1E88E5)
                          : const Color(0xFFCFD8DC),
                      shadowColor: isDone
                          ? const Color(0xFF1565C0)
                          : const Color(0xFF90A4AE),
                      textColor: isDone
                          ? Colors.white
                          : const Color(0xFF546E7A),
                      padding: EdgeInsets.symmetric(
                        horizontal: context.sw(14),
                        vertical: context.sh(8),
                      ),
                      borderRadius: 16,
                      depth: 3.5,
                    ),
                ],
              ),
            ],
          ),
        ),

        // Confetti Overlay
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiCtrl,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [
              Colors.green,
              Colors.orange,
              Colors.blue,
              Colors.yellow,
              Colors.purple,
              Colors.pink,
            ],
          ),
        ),
      ],
    );
  }
}

/// ===========================================================================
/// _LetterTracingPainter — CustomPainter untuk Menggambar Tracing Huruf
/// ===========================================================================
class _LetterTracingPainter extends CustomPainter {
  final LetterStroke? letterStroke;
  final int currentStrokeIndex;
  final List<List<Offset>> completedStrokes;
  final List<Offset> currentStroke;
  final bool isOffTrack;
  final List<Offset> activeCheckpoints;
  final Set<int> clearedCheckpoints;
  final bool isLetterDone;

  _LetterTracingPainter({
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
    // 1. Grid Garis Bantu Digital Slate (Halus di tengah)
    final gridPaint = Paint()
      ..color = const Color(0xFFECEFF1)
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(0, size.height * 0.5),
      Offset(size.width, size.height * 0.5),
      gridPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.5, 0),
      Offset(size.width * 0.5, size.height),
      gridPaint,
    );

    if (letterStroke == null) return;

    // 2. Gambar Siluet Seluruh Garis Huruf Asli (Abu-abu Lembut #CFD8DC)
    final guidePaint = Paint()
      ..color = const Color(0xFFCFD8DC)
      ..strokeWidth = 24.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final stroke in letterStroke!.strokes) {
      if (stroke.isNotEmpty) {
        final path = Path();
        path.moveTo(stroke.first.dx * size.width, stroke.first.dy * size.height);
        for (int i = 1; i < stroke.length; i++) {
          path.lineTo(stroke[i].dx * size.width, stroke[i].dy * size.height);
        }
        canvas.drawPath(path, guidePaint);
      }
    }

    // 3. Gambar Garis yang Sudah Sukses Diselesaikan (Biru Solid #1E88E5)
    final completedPaint = Paint()
      ..color = const Color(0xFF1E88E5)
      ..strokeWidth = 16.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final stroke in completedStrokes) {
      if (stroke.length > 1) {
        final path = Path();
        path.moveTo(stroke.first.dx, stroke.first.dy);
        for (int i = 1; i < stroke.length; i++) {
          path.lineTo(stroke[i].dx, stroke[i].dy);
        }
        canvas.drawPath(path, completedPaint);

        // Gambar Centang Hijau di Awal Garis yang Berhasil
        _drawCheckmarkBadge(canvas, stroke.first);
      } else if (stroke.length == 1) {
        canvas.drawCircle(stroke.first, 8.0, completedPaint);
      }
    }

    // 4. Gambar Garis yang Sedang Ditarik Jari Anak (Biru atau Oranye jika Off-Track)
    if (currentStroke.isNotEmpty) {
      final userPaint = Paint()
        ..color = isOffTrack ? const Color(0xFFFF5722) : const Color(0xFF1E88E5)
        ..strokeWidth = 15.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      if (currentStroke.length > 1) {
        final path = Path();
        path.moveTo(currentStroke.first.dx, currentStroke.first.dy);
        for (int i = 1; i < currentStroke.length; i++) {
          path.lineTo(currentStroke[i].dx, currentStroke[i].dy);
        }
        canvas.drawPath(path, userPaint);
      } else {
        canvas.drawCircle(currentStroke.first, 8.0, userPaint);
      }
    }

    // 5. Gambar Panduan Garis Aktif & Titik-Titik Checkpoint
    if (!isLetterDone && currentStrokeIndex < letterStroke!.strokes.length) {
      // a. Gambar Garis Putus-putus Oranye/Kuning pada Garis Aktif
      final activeGuidePaint = Paint()
        ..color = const Color(0xFFFFB300)
        ..strokeWidth = 8.0
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      final activeStroke = letterStroke!.strokes[currentStrokeIndex];
      if (activeStroke.isNotEmpty) {
        final path = Path();
        path.moveTo(
            activeStroke.first.dx * size.width, activeStroke.first.dy * size.height);
        for (int i = 1; i < activeStroke.length; i++) {
          path.lineTo(
              activeStroke[i].dx * size.width, activeStroke[i].dy * size.height);
        }
        canvas.drawPath(path, activeGuidePaint);
      }

      // b. Gambar Titik-Titik Checkpoint pada Garis Aktif
      for (int i = 0; i < activeCheckpoints.length; i++) {
        final pt = activeCheckpoints[i];
        final isCleared = clearedCheckpoints.contains(i);

        if (isCleared) {
          // Checkpoint sudah tertutupi goresan biru anak yang mulus
          continue;
        } else if (i == 0) {
          // Titik Awal 🟢 (Nomor urut garis aktif)
          final glowPaint = Paint()
            ..color = const Color(0xFF4CAF50).withValues(alpha: 0.3)
            ..style = PaintingStyle.fill;
          canvas.drawCircle(pt, 18.0, glowPaint);

          final dotPaint = Paint()..color = const Color(0xFF4CAF50);
          canvas.drawCircle(pt, 13.0, dotPaint);

          final borderPaint = Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5;
          canvas.drawCircle(pt, 13.0, borderPaint);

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
          // Titik Akhir / Target Ujung 🔴
          final glowPaint = Paint()
            ..color = const Color(0xFFFF5722).withValues(alpha: 0.3)
            ..style = PaintingStyle.fill;
          canvas.drawCircle(pt, 17.0, glowPaint);

          final dotPaint = Paint()..color = const Color(0xFFFF5722);
          canvas.drawCircle(pt, 12.0, dotPaint);

          final borderPaint = Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5;
          canvas.drawCircle(pt, 12.0, borderPaint);

          canvas.drawCircle(pt, 4.0, Paint()..color = Colors.white);
        } else {
          // Checkpoint Belokan / Tengah 🟡
          final dotPaint = Paint()..color = const Color(0xFFFFB300);
          canvas.drawCircle(pt, 8.0, dotPaint);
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

  void _drawCheckmarkBadge(Canvas canvas, Offset pt) {
    final bgPaint = Paint()..color = const Color(0xFF4CAF50);
    canvas.drawCircle(pt, 12.0, bgPaint);

    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(pt, 12.0, borderPaint);

    final checkPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.5;
    final checkPath = Path()
      ..moveTo(pt.dx - 4.5, pt.dy)
      ..lineTo(pt.dx - 1.0, pt.dy + 3.5)
      ..lineTo(pt.dx + 5.0, pt.dy - 3.5);
    canvas.drawPath(checkPath, checkPaint);
  }

  @override
  bool shouldRepaint(covariant _LetterTracingPainter old) => true;
}
