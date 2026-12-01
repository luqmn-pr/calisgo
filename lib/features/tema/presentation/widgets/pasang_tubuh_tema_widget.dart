import 'dart:async';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/audio/audio_provider.dart';
import '../../../../core/audio/sound_generator.dart';
import '../../../../core/audio/tts_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_sizes.dart';
import '../../../../shared/widgets/playful_ui_kit.dart';
import '../../../siswa/domain/siswa_provider.dart';
import '../../data/tumbuhan_model.dart';
import '../../domain/tumbuhan_provider.dart';
import 'pasang_tubuh_parts.dart';
import 'tema_step_shared_ui.dart';

/// ===========================================================================
/// PasangTubuhTemaWidget — Aktivitas Susun Anggota Tubuh & Pakaian Tema Diriku
/// ===========================================================================
class PasangTubuhTemaWidget extends ConsumerStatefulWidget {
  final TumbuhanModel plant;

  const PasangTubuhTemaWidget({super.key, required this.plant});

  @override
  ConsumerState<PasangTubuhTemaWidget> createState() =>
      _PasangTubuhTemaWidgetState();
}

class _PasangTubuhTemaWidgetState extends ConsumerState<PasangTubuhTemaWidget> {
  late ConfettiController _confettiCtrl;

  final Set<String> _placedParts = {};
  String? _selectedPartId;
  String? _wrongFeedback;
  Timer? _feedbackTimer;
  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    _confettiCtrl = ConfettiController(duration: const Duration(seconds: 3));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _speakInstruction();
    });
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    _feedbackTimer?.cancel();
    super.dispose();
  }

  void _speakInstruction() {
    ref.read(ttsServiceProvider).speak(
          'Ayo pasangkan semua anggota tubuh dan pakaian ke posisinya pada teman barumu!',
        );
  }

  void _resetGame() {
    _feedbackTimer?.cancel();
    setState(() {
      _placedParts.clear();
      _selectedPartId = null;
      _wrongFeedback = null;
      _isSuccess = false;
    });
    ref.read(audioServiceProvider).playSound(SoundType.tap);
    ref.read(ttsServiceProvider).speak('Ayo pasang kembali semua bagiannya!');
  }

  void _placePart(String partId) {
    if (_placedParts.contains(partId)) return;

    final part = BodyPuzzleConfig.allParts.firstWhere((p) => p.id == partId);
    _feedbackTimer?.cancel();
    setState(() {
      _placedParts.add(partId);
      _selectedPartId = null;
      _wrongFeedback = null;
    });

    ref.read(audioServiceProvider).playSound(SoundType.pop);
    ref.read(ttsServiceProvider).speak('Bagus! ${part.nama}. ${part.funFact}');

    if (_placedParts.length == BodyPuzzleConfig.allParts.length) {
      _onAllPartsCompleted();
    }
  }

  void _onWrongPlacement(String draggedId, BodyPartDef expectedTarget) {
    final dragged =
        BodyPuzzleConfig.allParts.firstWhere((p) => p.id == draggedId);
    ref.read(audioServiceProvider).playSound(SoundType.incorrect);
    final msg =
        'Itu ${dragged.nama}! Bagian ini tempat untuk ${expectedTarget.nama} ya!';
    setState(() {
      _wrongFeedback = msg;
    });
    ref.read(ttsServiceProvider).speak(msg);

    _feedbackTimer?.cancel();
    _feedbackTimer = Timer(const Duration(milliseconds: 2800), () {
      if (mounted) {
        setState(() {
          _wrongFeedback = null;
        });
      }
    });
  }

  void _onAllPartsCompleted() {
    setState(() {
      _isSuccess = true;
    });

    _confettiCtrl.play();
    ref.read(audioServiceProvider).playSound(SoundType.celebration);

    final activeSiswa = ref.read(siswaProvider).activeSiswa;
    ref.read(tumbuhanProvider.notifier).markStepCompleted(TumbuhanStep.berhitung);
    ref.read(siswaProvider.notifier).beriBintang(widget.plant.id, bintang: 1);

    final congratText = activeSiswa != null
        ? 'Hore! Hebat sekali ${activeSiswa.nama}! Semua anggota tubuh sudah lengkap dan terpasang dengan tepat!'
        : 'Hore! Hebat sekali! Semua anggota tubuh sudah lengkap dan terpasang dengan tepat!';
    ref.read(ttsServiceProvider).speak(congratText);
  }

  @override
  Widget build(BuildContext context) {
    final activeSiswa = ref.watch(siswaProvider).activeSiswa;

    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.sw(14),
            vertical: context.sh(6),
          ),
          child: Column(
            children: [
              _buildTopInstructionBar(context),
              SizedBox(height: context.sh(8)),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      flex: 52,
                      child: BodyMannequinCanvas(
                        plantId: widget.plant.id,
                        placedParts: _placedParts,
                        selectedPartId: _selectedPartId,
                        onPlacePart: _placePart,
                        onWrongPlacement: _onWrongPlacement,
                        onTapPlacedPart: (part) {
                          ref.read(audioServiceProvider).playSound(SoundType.pop);
                          ref.read(ttsServiceProvider).speak(
                                '${part.nama}. ${part.funFact}',
                              );
                        },
                        onTapEmptyHotspot: (part) {
                          ref.read(audioServiceProvider).playSound(SoundType.tap);
                          ref.read(ttsServiceProvider).speak(
                                'Ini tempat untuk ${part.nama}, ada di ${part.hint}!',
                              );
                        },
                      ),
                    ),
                    SizedBox(width: context.sw(12)),
                    Expanded(
                      flex: 48,
                      child: BodyPartsTray(
                        plantId: widget.plant.id,
                        placedParts: _placedParts,
                        selectedPartId: _selectedPartId,
                        onTapPart: (part) {
                          setState(() {
                            _selectedPartId =
                                _selectedPartId == part.id ? null : part.id;
                          });
                          ref.read(audioServiceProvider).playSound(SoundType.pop);
                          ref.read(ttsServiceProvider).speak(
                                '${part.nama}. Sentuh titik pada ${part.hint}!',
                              );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        TemaConfettiOverlay(controller: _confettiCtrl),
        if (_isSuccess)
          BodyPuzzleSuccessOverlay(
            activeStudentName: activeSiswa?.nama,
            onNextStep: () => ref.read(tumbuhanProvider.notifier).nextStep(),
          ),
      ],
    );
  }

  Widget _buildTopInstructionBar(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.symmetric(
              horizontal: context.sw(12),
              vertical: context.sh(6),
            ),
            decoration: BoxDecoration(
              color: _wrongFeedback != null
                  ? const Color(0xFFFFEBEE)
                  : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: _wrongFeedback != null
                    ? const Color(0xFFE53935)
                    : Colors.black.withValues(alpha: 0.08),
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
              children: [
                GestureDetector(
                  onTap: _speakInstruction,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: _wrongFeedback != null
                          ? const Color(0xFFFFCDD2)
                          : const Color(0xFFE8F5E9),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _wrongFeedback != null
                          ? Icons.info_rounded
                          : Icons.volume_up_rounded,
                      size: 20,
                      color: _wrongFeedback != null
                          ? const Color(0xFFC62828)
                          : const Color(0xFF2E7D32),
                    ),
                  ),
                ),
                SizedBox(width: context.sw(10)),
                Expanded(
                  child: _wrongFeedback != null
                      ? Text(
                          _wrongFeedback!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.nunito(
                            fontSize: context.fs(13),
                            color: const Color(0xFFC62828),
                            fontWeight: FontWeight.w900,
                          ),
                        )
                      : RichText(
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          text: TextSpan(
                            style: GoogleFonts.nunito(
                              fontSize: context.fs(13),
                              color: AppColors.textDark,
                              fontWeight: FontWeight.w700,
                            ),
                            children: [
                              const TextSpan(text: 'Seret '),
                              TextSpan(
                                text: 'Anggota Tubuh & Baju ',
                                style: TextStyle(
                                  color: const Color(0xFF1565C0),
                                  fontWeight: FontWeight.w900,
                                  fontSize: context.fs(13.5),
                                ),
                              ),
                              const TextSpan(
                                text: 'ke bagian badan boneka yang tepat!',
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: context.sw(10)),
        Tactile3DButton(
          onPressed: _resetGame,
          label: 'Ulangi',
          icon: const Icon(
            Icons.refresh_rounded,
            color: Colors.white,
            size: 16,
          ),
          primaryColor: const Color(0xFFFF9800),
          shadowColor: const Color(0xFFE65100),
          fontSize: context.fs(12),
          padding: EdgeInsets.symmetric(
            horizontal: context.sw(12),
            vertical: context.sh(7),
          ),
          borderRadius: 14,
          depth: 3.5,
        ),
      ],
    );
  }
}
