import 'dart:math';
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
import '../../../siswa/domain/siswa_provider.dart';
import '../../../siswa/presentation/widgets/dialog_pilih_siswa.dart';
import '../../data/tumbuhan_model.dart';
import '../../domain/tumbuhan_provider.dart';
import 'susun_kata_parts.dart';
import 'tema_step_shared_ui.dart';

/// ===========================================================================
/// SusunSukuKataTemaWidget — Step 1: Menyusun Balok Huruf Kata (Drag & Drop 3D)
/// ===========================================================================
class SusunSukuKataTemaWidget extends ConsumerStatefulWidget {
  final TumbuhanModel plant;

  const SusunSukuKataTemaWidget({super.key, required this.plant});

  @override
  ConsumerState<SusunSukuKataTemaWidget> createState() =>
      _SusunSukuKataTemaWidgetState();
}

class _SusunSukuKataTemaWidgetState
    extends ConsumerState<SusunSukuKataTemaWidget> {
  late ConfettiController _confettiCtrl;
  late List<String> _targetLetters;
  late List<LetterTileItem> _availableItems;
  late List<LetterTileItem?> _placedSlots;

  bool _isSuccess = false;
  bool _isWrong = false;

  @override
  void initState() {
    super.initState();
    _confettiCtrl = ConfettiController(duration: const Duration(seconds: 3));
    _initGame();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _speakIntro();
    });
  }

  @override
  void didUpdateWidget(SusunSukuKataTemaWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.plant.id != widget.plant.id) {
      _initGame();
      _speakIntro();
    }
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    super.dispose();
  }

  void _initGame() {
    final word = widget.plant.kataTracing.toUpperCase().replaceAll(' ', '');
    _targetLetters = word.split('');
    _placedSlots = List<LetterTileItem?>.filled(_targetLetters.length, null);

    final items = <LetterTileItem>[];
    for (int i = 0; i < _targetLetters.length; i++) {
      final pal = LetterTileItem
          .blockPalettes[i % LetterTileItem.blockPalettes.length];
      items.add(
        LetterTileItem(
          id: i,
          letter: _targetLetters[i],
          color: pal['color']!,
          shadowColor: pal['shadow']!,
          borderColor: pal['border']!,
        ),
      );
    }

    final rng = Random();
    final shuffled = List<LetterTileItem>.from(items)..shuffle(rng);
    if (shuffled.length > 1 &&
        shuffled.map((e) => e.letter).join('') == _targetLetters.join('')) {
      shuffled.insert(0, shuffled.removeLast());
    }

    _availableItems = shuffled;
    _isSuccess = false;
    _isWrong = false;
  }

  void _speakIntro() {
    final lettersSpaced = _targetLetters.join(', ');
    ref.read(ttsServiceProvider).speak(
          'Ayo seret balok huruf untuk menyusun kata ${widget.plant.kataTracing}: $lettersSpaced!',
        );
  }

  void _speakLetter(String letter) {
    ref.read(audioServiceProvider).playSound(SoundType.pop);
    ref.read(ttsServiceProvider).speak(letter);
  }

  void _onDropBlockToSlot(LetterTileItem item, int targetSlotIndex) {
    ref.read(audioServiceProvider).playSound(SoundType.tap);

    setState(() {
      final oldSlotIdx = _placedSlots.indexOf(item);
      if (oldSlotIdx != -1) {
        _placedSlots[oldSlotIdx] = null;
      }

      final existingItemInSlot = _placedSlots[targetSlotIndex];
      if (existingItemInSlot != null && existingItemInSlot.id != item.id) {
        if (!_availableItems.contains(existingItemInSlot)) {
          _availableItems.add(existingItemInSlot);
        }
      }

      _placedSlots[targetSlotIndex] = item;
      _availableItems.removeWhere((b) => b.id == item.id);
      _isWrong = false;
    });

    _checkCompletion();
  }

  void _returnBlockToTray(int slotIndex) {
    final item = _placedSlots[slotIndex];
    if (item == null) return;

    ref.read(audioServiceProvider).playSound(SoundType.pop);
    setState(() {
      _placedSlots[slotIndex] = null;
      if (!_availableItems.contains(item)) {
        _availableItems.add(item);
      }
      _isSuccess = false;
      _isWrong = false;
    });
  }

  void _resetGame() {
    ref.read(audioServiceProvider).playSound(SoundType.tap);
    setState(() {
      _initGame();
    });
    ref.read(ttsServiceProvider).speak('Yuk coba susun lagi dari awal!');
  }

  void _checkCompletion() {
    if (_placedSlots.contains(null)) {
      if (_isSuccess || _isWrong) {
        setState(() {
          _isSuccess = false;
          _isWrong = false;
        });
      }
      return;
    }

    bool isMatch = true;
    for (int i = 0; i < _targetLetters.length; i++) {
      if (_placedSlots[i]?.letter != _targetLetters[i]) {
        isMatch = false;
        break;
      }
    }

    if (isMatch) {
      ref.read(audioServiceProvider).playSound(SoundType.celebration);
      _confettiCtrl.play();
      setState(() {
        _isSuccess = true;
        _isWrong = false;
      });

      ref
          .read(tumbuhanProvider.notifier)
          .markStepCompleted(TumbuhanStep.susunKata);
      ref.read(siswaProvider.notifier).beriBintang(widget.plant.id, bintang: 1);

      final activeSiswa = ref.read(siswaProvider).activeSiswa;
      final word = _targetLetters.join('');
      final msg = activeSiswa != null
          ? 'Hebat sekali ${activeSiswa.nama}! Kata $word berhasil kamu susun dengan benar dan kamu mendapat satu bintang!'
          : 'Hebat sekali! Kata $word!';
      ref.read(ttsServiceProvider).speak(msg);
    } else {
      ref.read(audioServiceProvider).playSound(SoundType.incorrect);
      setState(() {
        _isWrong = true;
        _isSuccess = false;
      });
      ref.read(ttsServiceProvider).speak(
            'Susunan hurufnya belum pas, coba ketuk atau seret untuk menukar huruf ya!',
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final plant = widget.plant;

    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.sw(14),
            vertical: context.sh(6),
          ),
          child: Column(
            children: [
              // 1. Top Bar: Instruksi & Tombol Aksi
              _buildTopInstructionBar(context, plant),

              // 2. Main Play Area
              Expanded(
                child: GameCard(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.sw(18),
                    vertical: context.sh(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 52,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: context.sw(14),
                            vertical: context.sh(8),
                          ),
                          decoration: BoxDecoration(
                            color: _isSuccess
                                ? const Color(0xFFE8F5E9)
                                : (_isWrong
                                    ? const Color(0xFFFFEBEE)
                                    : const Color(0xFFFFFDF8)),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _isSuccess
                                  ? const Color(0xFF4CAF50)
                                  : (_isWrong
                                      ? const Color(0xFFEF5350)
                                      : const Color(0xFFFFE082)),
                              width: 2.2,
                            ),
                          ),
                          child: Row(
                            children: [
                              SusunKataMascotPodium(plant: plant),
                              SizedBox(width: context.sw(16)),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.flag_rounded,
                                          size: 15,
                                          color: _isSuccess
                                              ? const Color(0xFF2E7D32)
                                              : const Color(0xFFE65100),
                                        ),
                                        SizedBox(width: context.sw(4)),
                                        Flexible(
                                          child: Text(
                                            _isSuccess
                                                ? 'Hore! Kata tersusun sempurna!'
                                                : (_isWrong
                                                    ? 'Susunan belum pas, tukar baloknya ya!'
                                                    : 'Kotak Target: Lepaskan balok huruf di sini'),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.nunito(
                                              fontSize: context.fs(12),
                                              fontWeight: FontWeight.w800,
                                              color: _isSuccess
                                                  ? const Color(0xFF2E7D32)
                                                  : (_isWrong
                                                      ? const Color(0xFFC62828)
                                                      : const Color(0xFFE65100)),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: context.sh(6)),
                                    Expanded(
                                      child: SusunKataTargetSlotsRow(
                                        targetLength: _targetLetters.length,
                                        placedSlots: _placedSlots,
                                        onDropBlock: _onDropBlockToSlot,
                                        onReturnBlock: _returnBlockToTray,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: context.sh(10)),
                      Expanded(
                        flex: 48,
                        child: SusunKataWoodenTray(
                          targetLength: _targetLetters.length,
                          availableItems: _availableItems,
                          onSpeakLetter: _speakLetter,
                        ),
                      ),
                      if (_isSuccess) ...[
                        SizedBox(height: context.sh(8)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Flexible(child: TemaSiswaRewardPill()),
                            OutlinedButton.icon(
                              onPressed: () => DialogPilihSiswa.show(context),
                              icon: const Icon(Icons.people_alt_rounded, size: 16),
                              label: Text(
                                'Ganti Siswa',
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
                                  vertical: context.sh(6),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        TemaConfettiOverlay(controller: _confettiCtrl),
      ],
    );
  }

  Widget _buildTopInstructionBar(BuildContext context, TumbuhanModel plant) {
    return Padding(
      padding: EdgeInsets.only(bottom: context.sh(6)),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.sw(14),
                vertical: context.sh(7),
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
                children: [
                  GestureDetector(
                    onTap: _speakIntro,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFF3E0),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.volume_up_rounded,
                        size: 20,
                        color: Color(0xFFE65100),
                      ),
                    ),
                  ),
                  SizedBox(width: context.sw(10)),
                  Text(
                    'Susun balok kata: ',
                    style: GoogleFonts.nunito(
                      fontSize: context.fs(14),
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.sw(10),
                      vertical: context.sh(3),
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3E0),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFFFB300),
                        width: 1.8,
                      ),
                    ),
                    child: Text(
                      plant.kataTracing.toUpperCase(),
                      style: GoogleFonts.fredoka(
                        fontSize: context.fs(16),
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFE65100),
                        letterSpacing: 2.0,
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
          SizedBox(width: context.sw(8)),
          if (_isSuccess)
            Tactile3DButton(
              onPressed: () {
                ref.read(tumbuhanProvider.notifier).nextStep();
              },
              icon: const Icon(
                Icons.edit_rounded,
                color: Colors.white,
                size: 16,
              ),
              label: 'Lanjut Menulis!',
              suffixIcon: const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 16,
              ),
              primaryColor: const Color(0xFF43A047),
              shadowColor: const Color(0xFF2E7D32),
              fontSize: context.fs(12.5),
              padding: EdgeInsets.symmetric(
                horizontal: context.sw(14),
                vertical: context.sh(7),
              ),
              borderRadius: 14,
              depth: 3.5,
            ).animate().scale(curve: Curves.elasticOut),
        ],
      ),
    );
  }
}
