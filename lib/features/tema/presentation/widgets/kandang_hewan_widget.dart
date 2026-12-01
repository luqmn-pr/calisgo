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
import 'kandang_hewan_parts.dart';
import 'tema_step_shared_ui.dart';

/// ===========================================================================
/// KandangHewanWidget — Step 3 Khusus Tema "Binatang"
/// ===========================================================================
class KandangHewanWidget extends ConsumerStatefulWidget {
  final TumbuhanModel plant;

  const KandangHewanWidget({super.key, required this.plant});

  @override
  ConsumerState<KandangHewanWidget> createState() => _KandangHewanWidgetState();
}

class _KandangHewanWidgetState extends ConsumerState<KandangHewanWidget> {
  late ConfettiController _confettiCtrl;
  late List<int> _kittenLocations;
  bool _isSuccess = false;

  int get _blueCageCount => _kittenLocations.where((loc) => loc == 1).length;
  int get _greenCageCount => _kittenLocations.where((loc) => loc == 2).length;

  @override
  void initState() {
    super.initState();
    _confettiCtrl = ConfettiController(duration: const Duration(seconds: 3));
    _initKittens();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _speakInstruction();
    });
  }

  @override
  void didUpdateWidget(KandangHewanWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.plant.id != widget.plant.id) {
      _initKittens();
      _speakInstruction();
    }
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    super.dispose();
  }

  void _initKittens() {
    final total = widget.plant.totalItemDipohon;
    _kittenLocations = List<int>.filled(total, 0);
    _isSuccess = false;
  }

  void _speakInstruction() {
    final plant = widget.plant;
    final wadahNama = plant.id == 'binatang_ikan' ? 'Akuarium' : 'Kandang';
    final text =
        'Ayo bantu pindahkan ${plant.targetKeranjang1} ${plant.itemNama} ke $wadahNama Biru, dan ${plant.targetKeranjang2} ${plant.itemNama} ke $wadahNama Hijau!';
    ref.read(ttsServiceProvider).speak(text);
  }

  void _onKittenDroppedToCage(int kittenIndex, int cageIndex) {
    ref.read(audioServiceProvider).playSound(SoundType.pop);
    setState(() {
      _kittenLocations[kittenIndex] = cageIndex;
      _isSuccess = false;
    });

    ref.read(tumbuhanProvider.notifier).setBasketsDirectly(
          _blueCageCount,
          _greenCageCount,
          widget.plant.totalItemDipohon,
        );
  }

  void _returnKittenToPlayground(int kittenIndex) {
    ref.read(audioServiceProvider).playSound(SoundType.tap);
    setState(() {
      _kittenLocations[kittenIndex] = 0;
      _isSuccess = false;
    });

    ref.read(tumbuhanProvider.notifier).setBasketsDirectly(
          _blueCageCount,
          _greenCageCount,
          widget.plant.totalItemDipohon,
        );
  }

  void _resetGame() {
    ref.read(audioServiceProvider).playSound(SoundType.tap);
    setState(() {
      _initKittens();
    });
    ref.read(tumbuhanProvider.notifier).setBasketsDirectly(
          0,
          0,
          widget.plant.totalItemDipohon,
        );
    ref.read(ttsServiceProvider).speak('Yuk coba pindahkan lagi dari awal!');
  }

  void _checkAnswers() {
    final target1 = widget.plant.targetKeranjang1;
    final target2 = widget.plant.targetKeranjang2;

    if (_blueCageCount == target1 && _greenCageCount == target2) {
      ref.read(audioServiceProvider).playSound(SoundType.celebration);
      _confettiCtrl.play();
      setState(() => _isSuccess = true);

      ref.read(tumbuhanProvider.notifier).markStepCompleted(TumbuhanStep.berhitung);
      ref.read(siswaProvider.notifier).beriBintang(widget.plant.id, bintang: 1);

      final activeSiswa = ref.read(siswaProvider).activeSiswa;
      final msg = activeSiswa != null
          ? 'Hore! Hebat sekali ${activeSiswa.nama}! Semua ${widget.plant.itemNama} masuk ke kandang dengan jumlah yang tepat dan kamu dapat satu bintang!'
          : 'Hore! Hebat sekali! Semua ${widget.plant.itemNama} sudah berada di kandang yang tepat!';
      ref.read(ttsServiceProvider).speak(msg);
    } else {
      ref.read(audioServiceProvider).playSound(SoundType.incorrect);
      ref.read(ttsServiceProvider).speak(
            'Hitungan belum pas, coba periksa dan hitung kembali ${widget.plant.itemNama} di dalam kandang ya!',
          );
    }
  }

  ({String base, String front}) _cageAssetPair(String plantId, int cageIndex) {
    final prefix = switch (plantId) {
      'binatang_gajah' => 'cage_gajah',
      'binatang_ikan' => 'aquarium',
      'binatang_burung' => 'birdcage',
      _ => 'cage',
    };
    final colorKey = cageIndex == 1 ? 'blue' : 'green';
    return (
      base: 'assets/tema/binatang/cages/${prefix}_$colorKey.png',
      front: 'assets/tema/binatang/cages/${prefix}_${colorKey}_front.png',
    );
  }

  @override
  Widget build(BuildContext context) {
    final plant = widget.plant;
    final target1 = plant.targetKeranjang1;
    final target2 = plant.targetKeranjang2;
    final wadahNama = plant.id == 'binatang_ikan' ? 'Akuarium' : 'Kandang';
    final blueCage = _cageAssetPair(plant.id, 1);
    final greenCage = _cageAssetPair(plant.id, 2);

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
              Padding(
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
                              onTap: _speakInstruction,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFE1F5FE),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.volume_up_rounded,
                                  size: 20,
                                  color: Color(0xFF0288D1),
                                ),
                              ),
                            ),
                            SizedBox(width: context.sw(10)),
                            Expanded(
                              child: RichText(
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                text: TextSpan(
                                  style: GoogleFonts.nunito(
                                    fontSize: context.fs(12.5),
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textDark,
                                  ),
                                  children: [
                                    const TextSpan(text: 'Pindahkan '),
                                    TextSpan(
                                      text: '$target1 ${plant.itemNama}',
                                      style: const TextStyle(
                                        color: Color(0xFF1976D2),
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    TextSpan(text: ' ke $wadahNama Biru, dan '),
                                    TextSpan(
                                      text: '$target2 ${plant.itemNama}',
                                      style: const TextStyle(
                                        color: Color(0xFF2E7D32),
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    TextSpan(text: ' ke $wadahNama Hijau!'),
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
                    SizedBox(width: context.sw(8)),
                    if (_isSuccess)
                      Tactile3DButton(
                        onPressed: () {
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
                          vertical: context.sh(7),
                        ),
                        borderRadius: 14,
                        depth: 3.5,
                      )
                    else
                      Tactile3DButton(
                        onPressed: (_blueCageCount > 0 || _greenCageCount > 0)
                            ? _checkAnswers
                            : null,
                        label: 'Periksa!',
                        icon: const Icon(Icons.check_circle_rounded, size: 16),
                        primaryColor: const Color(0xFF43A047),
                        shadowColor: const Color(0xFF2E7D32),
                        fontSize: context.fs(12.5),
                        padding: EdgeInsets.symmetric(
                          horizontal: context.sw(14),
                          vertical: context.sh(7),
                        ),
                        borderRadius: 14,
                        depth: 3.5,
                      ),
                  ],
                ),
              ),

              // 2. Main Game Area: Habitat (Kiri) & 2 Kandang (Kanan)
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 48,
                      child: AnimalPlaygroundArea(
                        plant: plant,
                        animalLocations: _kittenLocations,
                        onDragStart: () =>
                            ref.read(audioServiceProvider).playSound(SoundType.pop),
                      ),
                    ),
                    SizedBox(width: context.sw(10)),
                    Expanded(
                      flex: 52,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: AnimalCageTarget(
                              plant: plant,
                              cageIndex: 1,
                              title: '$wadahNama Biru',
                              colorTheme: const Color(0xFF1976D2),
                              bgContainerColor: const Color(0xFFE3F2FD),
                              borderColor: const Color(0xFF90CAF9),
                              assetCagePath: blueCage.base,
                              assetCageFrontPath: blueCage.front,
                              animalLocations: _kittenLocations,
                              currentCount: _blueCageCount,
                              targetCount: target1,
                              onDropped: (idx) => _onKittenDroppedToCage(idx, 1),
                              onReturnToPlayground: _returnKittenToPlayground,
                            ),
                          ),
                          SizedBox(width: context.sw(10)),
                          Expanded(
                            child: AnimalCageTarget(
                              plant: plant,
                              cageIndex: 2,
                              title: '$wadahNama Hijau',
                              colorTheme: const Color(0xFF2E7D32),
                              bgContainerColor: const Color(0xFFE8F5E9),
                              borderColor: const Color(0xFFA5D6A7),
                              assetCagePath: greenCage.base,
                              assetCageFrontPath: greenCage.front,
                              animalLocations: _kittenLocations,
                              currentCount: _greenCageCount,
                              targetCount: target2,
                              onDropped: (idx) => _onKittenDroppedToCage(idx, 2),
                              onReturnToPlayground: _returnKittenToPlayground,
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
