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
import 'belanja_tema_parts.dart';
import 'tema_step_shared_ui.dart';

/// ===========================================================================
/// BelanjaTemaWidget — Step 3 Khusus Tema "Lingkunganku"
/// ===========================================================================
class BelanjaTemaWidget extends ConsumerStatefulWidget {
  final TumbuhanModel plant;

  const BelanjaTemaWidget({super.key, required this.plant});

  @override
  ConsumerState<BelanjaTemaWidget> createState() => _BelanjaTemaWidgetState();
}

class _BelanjaTemaWidgetState extends ConsumerState<BelanjaTemaWidget> {
  late ConfettiController _confettiCtrl;
  int _bag1Count = 0;
  int _bag2Count = 0;
  bool _isSuccess = false;
  String? _wrongFeedback;
  Timer? _feedbackTimer;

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
    final plant = widget.plant;
    final speechText =
        'Ayo belanja di Koperasi Sekolah! Beli ${plant.targetKeranjang1} ${plant.itemNama} ke Kantong Biru, dan ${plant.targetKeranjang2} ${plant.itemNama} ke Kantong Hijau!';
    ref.read(ttsServiceProvider).speak(speechText);
  }

  void _onItemDroppedToBag1() {
    ref.read(audioServiceProvider).playSound(SoundType.pop);
    setState(() {
      _bag1Count++;
      _isSuccess = false;
      _wrongFeedback = null;
    });
    ref.read(tumbuhanProvider.notifier).setBasketsDirectly(
          _bag1Count,
          _bag2Count,
          widget.plant.totalItemDipohon,
        );
  }

  void _onItemDroppedToBag2() {
    ref.read(audioServiceProvider).playSound(SoundType.pop);
    setState(() {
      _bag2Count++;
      _isSuccess = false;
      _wrongFeedback = null;
    });
    ref.read(tumbuhanProvider.notifier).setBasketsDirectly(
          _bag1Count,
          _bag2Count,
          widget.plant.totalItemDipohon,
        );
  }

  void _onWrongItemDropped(TumbuhanModel wrongItem) {
    ref.read(audioServiceProvider).playSound(SoundType.incorrect);
    final msg =
        'Itu ${wrongItem.nama}! Yang dicari ${widget.plant.itemNama} ya!';
    setState(() {
      _wrongFeedback = msg;
    });
    ref.read(ttsServiceProvider).speak(msg);

    _feedbackTimer?.cancel();
    _feedbackTimer = Timer(const Duration(milliseconds: 3000), () {
      if (mounted) {
        setState(() {
          _wrongFeedback = null;
        });
      }
    });
  }

  void _removeItemFromBag1() {
    if (_bag1Count > 0) {
      ref.read(audioServiceProvider).playSound(SoundType.tap);
      setState(() {
        _bag1Count--;
        _isSuccess = false;
      });
      ref.read(tumbuhanProvider.notifier).setBasketsDirectly(
            _bag1Count,
            _bag2Count,
            widget.plant.totalItemDipohon,
          );
    }
  }

  void _removeItemFromBag2() {
    if (_bag2Count > 0) {
      ref.read(audioServiceProvider).playSound(SoundType.tap);
      setState(() {
        _bag2Count--;
        _isSuccess = false;
      });
      ref.read(tumbuhanProvider.notifier).setBasketsDirectly(
            _bag1Count,
            _bag2Count,
            widget.plant.totalItemDipohon,
          );
    }
  }

  void _resetBags() {
    ref.read(audioServiceProvider).playSound(SoundType.tap);
    setState(() {
      _bag1Count = 0;
      _bag2Count = 0;
      _isSuccess = false;
      _wrongFeedback = null;
    });
    ref.read(tumbuhanProvider.notifier).setBasketsDirectly(
          0,
          0,
          widget.plant.totalItemDipohon,
        );
  }

  void _checkAnswers() {
    final plant = widget.plant;
    final isBag1Correct = _bag1Count == plant.targetKeranjang1;
    final isBag2Correct = _bag2Count == plant.targetKeranjang2;

    if (isBag1Correct && isBag2Correct) {
      setState(() {
        _isSuccess = true;
        _wrongFeedback = null;
      });
      _confettiCtrl.play();
      ref.read(audioServiceProvider).playSound(SoundType.correct);

      ref.read(tumbuhanProvider.notifier).markStepCompleted(TumbuhanStep.berhitung);
      ref.read(siswaProvider.notifier).beriBintang(plant.id, bintang: 1);

      final activeSiswa = ref.read(siswaProvider).activeSiswa;
      final speechMsg = activeSiswa != null
          ? 'Hebat sekali ${activeSiswa.nama}! Belanjaan ${plant.itemNama} di koperasi sudah lengkap dan tepat! Kamu dapat satu bintang!'
          : 'Luar biasa! Belanjaan ${plant.itemNama} di koperasi sudah lengkap dan tepat!';
      ref.read(ttsServiceProvider).speak(speechMsg);
    } else {
      ref.read(audioServiceProvider).playSound(SoundType.incorrect);

      String hint = 'Ups, belanjaanmu belum pas.';
      if (!isBag1Correct && !isBag2Correct) {
        hint =
            'Di Kantong Biru butuh ${plant.targetKeranjang1}, di Kantong Hijau butuh ${plant.targetKeranjang2}. Coba lagi ya!';
      } else if (!isBag1Correct) {
        hint =
            'Kantong Hijau sudah pas, tapi Kantong Biru butuh ${plant.targetKeranjang1} ${plant.itemNama}.';
      } else {
        hint =
            'Kantong Biru sudah pas, tapi Kantong Hijau butuh ${plant.targetKeranjang2} ${plant.itemNama}.';
      }
      ref.read(ttsServiceProvider).speak(hint);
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
              // 1. Top Instruction Bar
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.sw(12),
                  vertical: context.sh(7),
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.black.withValues(alpha: 0.08),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Tactile3DButton(
                      onPressed: _speakInstruction,
                      label: '',
                      icon: const Icon(
                        Icons.volume_up_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      primaryColor: const Color(0xFF0288D1),
                      shadowColor: const Color(0xFF01579B),
                      padding: const EdgeInsets.all(7),
                      borderRadius: 14,
                      depth: 3.0,
                    ),
                    SizedBox(width: context.sw(10)),
                    Container(
                      width: context.sw(28),
                      height: context.sw(28),
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8E1),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFFFB300),
                          width: 1.5,
                        ),
                      ),
                      child: KoperasiItemImage(plant: plant),
                    ),
                    SizedBox(width: context.sw(8)),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          style: GoogleFonts.nunito(
                            fontSize: context.fs(13),
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                          children: [
                            const TextSpan(text: 'Beli '),
                            TextSpan(
                              text: '${plant.targetKeranjang1} ${plant.itemNama}',
                              style: const TextStyle(
                                color: Color(0xFF1976D2),
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const TextSpan(text: ' ke '),
                            const TextSpan(
                              text: 'Kantong Biru',
                              style: TextStyle(
                                color: Color(0xFF1976D2),
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const TextSpan(text: ', dan '),
                            TextSpan(
                              text: '${plant.targetKeranjang2} ${plant.itemNama}',
                              style: const TextStyle(
                                color: Color(0xFF2E7D32),
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const TextSpan(text: ' ke '),
                            const TextSpan(
                              text: 'Kantong Hijau',
                              style: TextStyle(
                                color: Color(0xFF2E7D32),
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const TextSpan(text: '!'),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: context.sw(8)),
                    Tactile3DButton(
                      onPressed:
                          (_bag1Count > 0 || _bag2Count > 0) ? _resetBags : null,
                      label: 'Ulangi',
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      primaryColor: const Color(0xFFFF9800),
                      shadowColor: const Color(0xFFE65100),
                      padding: EdgeInsets.symmetric(
                        horizontal: context.sw(10),
                        vertical: context.sh(6),
                      ),
                      borderRadius: 14,
                      depth: 3.0,
                    ),
                    SizedBox(width: context.sw(8)),
                    if (_isSuccess)
                      Tactile3DButton(
                        onPressed: () {
                          ref.read(audioServiceProvider).playSound(SoundType.tap);
                          ref.read(tumbuhanProvider.notifier).nextStep();
                        },
                        icon: const Icon(
                          Icons.palette_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                        label: 'Lanjut Mewarnai!',
                        suffixIcon: const Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                        primaryColor: const Color(0xFF43A047),
                        shadowColor: const Color(0xFF2E7D32),
                        padding: EdgeInsets.symmetric(
                          horizontal: context.sw(14),
                          vertical: context.sh(6),
                        ),
                        borderRadius: 14,
                        depth: 3.5,
                      )
                    else
                      Tactile3DButton(
                        onPressed: (_bag1Count > 0 || _bag2Count > 0)
                            ? _checkAnswers
                            : null,
                        label: 'Periksa!',
                        icon: const Icon(Icons.check_circle_rounded, size: 16),
                        primaryColor: const Color(0xFF43A047),
                        shadowColor: const Color(0xFF2E7D32),
                        padding: EdgeInsets.symmetric(
                          horizontal: context.sw(12),
                          vertical: context.sh(6),
                        ),
                        borderRadius: 14,
                        depth: 3.0,
                      ),
                  ],
                ),
              ),
              SizedBox(height: context.sh(8)),

              // 2. Main Game View
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 50,
                      child: KoperasiShelfView(
                        targetPlant: plant,
                        wrongFeedback: _wrongFeedback,
                        onDragStarted: () =>
                            ref.read(audioServiceProvider).playSound(SoundType.pop),
                      ),
                    ),
                    SizedBox(width: context.sw(10)),
                    Expanded(
                      flex: 50,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: ShoppingBagTarget(
                              targetPlant: plant,
                              bagIndex: 1,
                              title: 'Kantong Biru',
                              colorTheme: const Color(0xFF1976D2),
                              bgContainerColor: const Color(0xFFE3F2FD),
                              borderColor: const Color(0xFF90CAF9),
                              assetBagPath:
                                  'assets/tema/lingkungan/bags/shopping_bag_blue.png',
                              assetFrontRimPath:
                                  'assets/tema/lingkungan/bags/shopping_bag_blue_front.png',
                              currentCount: _bag1Count,
                              targetCount: plant.targetKeranjang1,
                              onDropped: _onItemDroppedToBag1,
                              onWrongDropped: _onWrongItemDropped,
                              onRemoveOne: _removeItemFromBag1,
                            ),
                          ),
                          SizedBox(width: context.sw(10)),
                          Expanded(
                            child: ShoppingBagTarget(
                              targetPlant: plant,
                              bagIndex: 2,
                              title: 'Kantong Hijau',
                              colorTheme: const Color(0xFF2E7D32),
                              bgContainerColor: const Color(0xFFE8F5E9),
                              borderColor: const Color(0xFFA5D6A7),
                              assetBagPath:
                                  'assets/tema/lingkungan/bags/shopping_bag_green.png',
                              assetFrontRimPath:
                                  'assets/tema/lingkungan/bags/shopping_bag_green_front.png',
                              currentCount: _bag2Count,
                              targetCount: plant.targetKeranjang2,
                              onDropped: _onItemDroppedToBag2,
                              onWrongDropped: _onWrongItemDropped,
                              onRemoveOne: _removeItemFromBag2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        TemaConfettiOverlay(controller: _confettiCtrl),
      ],
    );
  }
}
