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
import '../../../../shared/widgets/playful_ui_kit.dart';
import '../../../menulis/data/menulis_data.dart';
import '../../../menulis/domain/tracing_validator.dart';
import '../../../siswa/domain/siswa_provider.dart';
import '../../data/tumbuhan_model.dart';
import '../../domain/tumbuhan_provider.dart';
import 'menulis_tema_painter.dart';
import 'tema_step_shared_ui.dart';

/// ===========================================================================
/// MenulisTemaWidget — Step 2: Tebalkan & Tulis Huruf (Stroke-by-Stroke)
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

  int _currentStrokeIndex = 0;
  final List<List<Offset>> _completedStrokes = [];
  List<Offset> _currentStroke = [];
  final Set<int> _clearedCheckpoints = {};
  bool _isOffTrack = false;

  late ConfettiController _confettiCtrl;

  String get _word => widget.plant.kataTracing.toUpperCase();

  LetterStroke? get _currentLetterStroke {
    if (_activeLetterIndex >= _word.length) return null;
    final char = _word[_activeLetterIndex];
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
  }

  bool get _isWordCompleted => _completedIndices.length == _word.length;

  bool get _isCurrentLetterDone {
    final letter = _currentLetterStroke;
    if (letter == null) return false;
    return _currentStrokeIndex >= letter.strokes.length ||
        _completedIndices.contains(_activeLetterIndex);
  }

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
        final hint = TracingValidator.getStrokeDirectionHint(
          letter.strokes[_currentStrokeIndex],
        );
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

  void _onPanStart(DragStartDetails details, Size canvasSize) {
    final letter = _currentLetterStroke;
    if (letter == null || _isCurrentLetterDone) return;
    if (_currentStrokeIndex >= letter.strokes.length) return;

    final box = TracingValidator.computeLetterBox(canvasSize);
    final cps = TracingValidator.getCheckpointsForStroke(
      letter.strokes[_currentStrokeIndex],
    );
    final startPixel = TracingValidator.mapFromLetterBox(cps.first, canvasSize);

    final startTolerance = (box.width * 0.14).clamp(34.0, 48.0);
    if ((details.localPosition - startPixel).distance <= startTolerance) {
      setState(() {
        _currentStroke = [details.localPosition];
        _clearedCheckpoints.clear();
        _clearedCheckpoints.add(0);
        _isOffTrack = false;
      });
      ref.read(audioServiceProvider).playSound(SoundType.pop);
    } else {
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

    final box = TracingValidator.computeLetterBox(canvasSize);
    final cps = TracingValidator.getCheckpointsForStroke(
      letter.strokes[_currentStrokeIndex],
    )
        .map((o) => TracingValidator.mapFromLetterBox(o, canvasSize))
        .toList();
    if (cps.isEmpty) return;

    final local = details.localPosition;
    final prevPoint = _currentStroke.last;
    final maxCorridorWidth = (box.width * 0.14).clamp(34.0, 46.0);

    if (!TracingValidator.isWithinActiveCorridor(
      point: local,
      pixelCheckpoints: cps,
      clearedCount: _clearedCheckpoints.length,
      maxCorridorWidth: maxCorridorWidth,
    )) {
      setState(() {
        _isOffTrack = true;
      });
      return;
    }

    setState(() {
      _currentStroke.add(local);

      final nextTargetIdx = _clearedCheckpoints.length;
      if (nextTargetIdx < cps.length) {
        final targetCpPixel = cps[nextTargetIdx];
        final cpTolerance = (box.width * 0.13).clamp(30.0, 44.0);
        final distToCp =
            TracingValidator.distanceToSegment(targetCpPixel, prevPoint, local);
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
    final cps = TracingValidator.getCheckpointsForStroke(targetStroke)
        .map((o) => TracingValidator.mapFromLetterBox(o, canvasSize))
        .toList();
    if (cps.isEmpty) return;

    final pixelStroke = targetStroke
        .map((o) => TracingValidator.mapFromLetterBox(o, canvasSize))
        .toList();

    final isValidStroke = TracingValidator.validateCompletedStroke(
      userStroke: _currentStroke,
      pixelStroke: pixelStroke,
      pixelCheckpoints: cps,
      clearedCheckpoints: _clearedCheckpoints,
      isOffTrack: _isOffTrack,
      canvasSize: canvasSize,
    );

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
        final hint = TracingValidator.getStrokeDirectionHint(
          letter.strokes[_currentStrokeIndex],
        );
        ref.read(ttsServiceProvider).speak(
              'Hebat! Sekarang garis ke-${_currentStrokeIndex + 1}: $hint',
            );
      } else {
        _completedIndices.add(_activeLetterIndex);
        ref.read(audioServiceProvider).playSound(SoundType.celebration);
        _confettiCtrl.play();

        if (_isWordCompleted) {
          ref.read(tumbuhanProvider.notifier).markStepCompleted(TumbuhanStep.menulis);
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
      setState(() {
        _currentStroke.clear();
        _clearedCheckpoints.clear();
        _isOffTrack = false;
      });
      ref.read(audioServiceProvider).playSound(SoundType.incorrect);

      final hint = TracingValidator.getStrokeDirectionHint(targetStroke);
      ref.read(ttsServiceProvider).speak(
            'Ayo coba lagi ya! Garis ke-${_currentStrokeIndex + 1}: $hint',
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
      return 'Huruf ${letter.character} selesai! Sentuh Selesai Huruf Ini';
    }
    if (_currentStrokeIndex < letter.strokes.length) {
      final dirHint = TracingValidator.getStrokeDirectionHint(
        letter.strokes[_currentStrokeIndex],
      );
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
              _buildWordLettersBar(context),
              SizedBox(height: context.sh(8)),

              // 2. Main Center Area (Hint Panel + Digital Slate Canvas)
              Expanded(
                child: Row(
                  children: [
                    Expanded(flex: 28, child: _buildHintPanel(context, letter)),
                    SizedBox(width: context.sw(12)),
                    Expanded(
                      flex: 72,
                      child: _buildTracingCanvas(context, letter, isDone),
                    ),
                  ],
                ),
              ),
              SizedBox(height: context.sh(8)),

              // 3. Bottom Action Bar
              _buildBottomBar(context, letter, isDone),
            ],
          ),
        ),
        TemaConfettiOverlay(controller: _confettiCtrl),
      ],
    );
  }

  Widget _buildWordLettersBar(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.sw(14),
        vertical: context.sh(6),
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFFE082), width: 2.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFD54F).withValues(alpha: 0.35),
            blurRadius: 0,
            offset: const Offset(0, 3.5),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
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

          final tileColor = isLetterFinished
              ? const Color(0xFF4CAF50)
              : isCurrent
                  ? const Color(0xFFFF9800)
                  : const Color(0xFFFFF8E1);

          final tileShadowColor = isLetterFinished
              ? const Color(0xFF2E7D32)
              : isCurrent
                  ? const Color(0xFFE65100)
                  : const Color(0xFFFFE082);

          final tileBorderColor = isLetterFinished
              ? const Color(0xFF81C784)
              : isCurrent
                  ? const Color(0xFFFFB74D)
                  : const Color(0xFFFFE082);

          return GestureDetector(
            onTap: () => _selectLetter(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: EdgeInsets.symmetric(horizontal: context.sw(4)),
              width: context.sw(44),
              height: context.sw(44),
              decoration: BoxDecoration(
                color: tileColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: tileBorderColor, width: 2.0),
                boxShadow: [
                  BoxShadow(
                    color: tileShadowColor,
                    blurRadius: 0,
                    offset: const Offset(0, 3.5),
                  ),
                  if (isCurrent || isLetterFinished)
                    BoxShadow(
                      color: tileColor.withValues(alpha: 0.35),
                      blurRadius: 6,
                      offset: const Offset(0, 4),
                    ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    top: 2,
                    child: Container(
                      width: context.sw(28),
                      height: context.sh(4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  Text(
                    char,
                    style: GoogleFonts.fredoka(
                      fontSize: context.fs(22),
                      fontWeight: FontWeight.w700,
                      color: (isLetterFinished || isCurrent)
                          ? Colors.white
                          : const Color(0xFF8D6E63),
                    ),
                  ),
                  if (isLetterFinished)
                    Positioned(
                      top: 2,
                      right: 2,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: Color(0xFFFFD54F),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          size: 10,
                          color: Color(0xFF2E7D32),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildHintPanel(BuildContext context, LetterStroke? letter) {
    return GameCard(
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
          SizedBox(height: context.sh(6)),
          Container(
            width: context.sw(92),
            height: context.sw(92),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(
                colors: [Colors.white, Color(0xFFE8F5E9)],
                stops: [0.5, 1.0],
              ),
              border: Border.all(
                color: const Color(0xFF81C784),
                width: 3.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF66BB6A).withValues(alpha: 0.35),
                  blurRadius: 0,
                  offset: const Offset(0, 4.0),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                letter?.character ?? '',
                style: GoogleFonts.fredoka(
                  fontSize: context.fs(54),
                  fontWeight: FontWeight.w700,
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
    );
  }

  Widget _buildTracingCanvas(
    BuildContext context,
    LetterStroke? letter,
    bool isDone,
  ) {
    return GameCard(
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
                ? TracingValidator.getCheckpointsForStroke(
                    letter.strokes[_currentStrokeIndex],
                  )
                    .map(
                      (p) => TracingValidator.mapFromLetterBox(p, canvasSize),
                    )
                    .toList()
                : <Offset>[];

            return GestureDetector(
              onPanStart: (details) => _onPanStart(details, canvasSize),
              onPanUpdate: (details) => _onPanUpdate(details, canvasSize),
              onPanEnd: (details) => _onPanEnd(details, canvasSize),
              child: CustomPaint(
                size: canvasSize,
                painter: LetterTracingPainter(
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
    );
  }

  Widget _buildBottomBar(
    BuildContext context,
    LetterStroke? letter,
    bool isDone,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (_isWordCompleted)
          const Flexible(child: TemaSiswaRewardPill())
        else
          Flexible(
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.sw(12),
                vertical: context.sh(5),
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFDF8),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFFFE082),
                  width: 1.8,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFD54F).withValues(alpha: 0.30),
                    blurRadius: 0,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.edit_rounded,
                    size: 16,
                    color: Color(0xFFE65100),
                  ),
                  SizedBox(width: context.sw(6)),
                  Flexible(
                    child: Text(
                      _getActiveHintText(letter),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.nunito(
                        fontSize: context.fs(12),
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFFE65100),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        SizedBox(width: context.sw(8)),
        if (_isWordCompleted)
          TemaCompletionActions(
            nextLabel: widget.plant.id.startsWith('diriku_')
                ? 'Lanjut Pasang Tubuh'
                : 'Lanjut Menghitung',
            nextIcon: widget.plant.id.startsWith('diriku_')
                ? Icons.accessibility_new_rounded
                : Icons.shopping_basket_rounded,
            onNext: () => ref.read(tumbuhanProvider.notifier).nextStep(),
          )
        else
          Tactile3DButton(
            onPressed: isDone ? _completeCurrentLetter : null,
            icon: Icon(
              isDone ? Icons.check_circle_rounded : Icons.edit_rounded,
              color: Colors.white,
              size: 18,
            ),
            label: isDone
                ? 'Selesai Huruf Ini'
                : 'Garis ${_currentStrokeIndex + 1}/${letter?.strokes.length ?? 1}',
            primaryColor:
                isDone ? const Color(0xFF1E88E5) : const Color(0xFFCFD8DC),
            shadowColor:
                isDone ? const Color(0xFF1565C0) : const Color(0xFF90A4AE),
            textColor: isDone ? Colors.white : const Color(0xFF546E7A),
            padding: EdgeInsets.symmetric(
              horizontal: context.sw(14),
              vertical: context.sh(8),
            ),
            borderRadius: 16,
            depth: 3.5,
          ),
      ],
    );
  }
}
