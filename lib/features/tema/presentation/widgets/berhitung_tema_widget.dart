import 'package:confetti/confetti.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/audio/audio_provider.dart';
import '../../../../core/audio/sound_generator.dart';
import '../../../../core/audio/tts_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_sizes.dart';
import '../../data/tumbuhan_model.dart';
import '../../domain/tumbuhan_provider.dart';
import '../../../siswa/domain/siswa_provider.dart';
import '../../../siswa/presentation/widgets/dialog_pilih_siswa.dart';
import 'petik_buah_game.dart';
import '../../../../shared/widgets/playful_ui_kit.dart';

/// ===========================================================================
/// BerhitungTemaWidget — Step 4: Petik & Hitung (2 Keranjang)
///
/// Upgrade dari versi tap sederhana → Flame real drag-drop menggunakan
/// [PetikBuahGame]. Anak menyeret buah dari pohon ke keranjang yang tepat.
/// ===========================================================================
class BerhitungTemaWidget extends ConsumerStatefulWidget {
  final TumbuhanModel plant;

  const BerhitungTemaWidget({super.key, required this.plant});

  @override
  ConsumerState<BerhitungTemaWidget> createState() =>
      _BerhitungTemaWidgetState();
}

class _BerhitungTemaWidgetState extends ConsumerState<BerhitungTemaWidget> {
  late ConfettiController _confettiCtrl;
  late PetikBuahGame _game;

  // State lokal counter keranjang (dari callback Flame game)
  int _basket1Count = 0;
  int _basket2Count = 0;
  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    _confettiCtrl = ConfettiController(duration: const Duration(seconds: 3));

    // Tentukan dekorasi area sumber sesuai tema/kategori
    String sourceEmoji = '🌳';
    String sourceLabel = 'Pohon (Seret buahnya!)';
    switch (widget.plant.category) {
      case TumbuhanCategory.darat:
      case TumbuhanCategory.air:
      case TumbuhanCategory.udara:
        sourceEmoji = '🐾';
        sourceLabel = 'Habitat (Seret hewannya!)';
        break;
      case TumbuhanCategory.tubuh:
      case TumbuhanCategory.pakaian:
        sourceEmoji = '👤';
        sourceLabel = 'Tubuh (Seret bendanya!)';
        break;
      case TumbuhanCategory.rumah:
      case TumbuhanCategory.sekolah:
        sourceEmoji = '🏫';
        sourceLabel = 'Ruangan (Seret bendanya!)';
        break;
      default:
        sourceEmoji =
            widget.plant.category == TumbuhanCategory.bunga ? '🪴' : '🌳';
        sourceLabel = 'Tanaman (Seret itemnya!)';
        break;
    }

    // Buat instance Flame game
    _game = PetikBuahGame(
      itemEmoji: widget.plant.itemEmoji,
      totalBuah: widget.plant.totalItemDipohon,
      targetBlue: widget.plant.targetKeranjang1,
      targetGreen: widget.plant.targetKeranjang2,
      sourceEmoji: sourceEmoji,
      sourceLabel: sourceLabel,
      itemAssetPath: widget.plant.itemAssetPath,
      treeAssetPath:
          widget.plant.treeBareAssetPath ?? widget.plant.treeAssetPath,
      onBasketChanged: _onBasketChanged,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _speakInstruction();
    });
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    super.dispose();
  }

  /// Callback dari PetikBuahGame setiap kali isi keranjang berubah
  void _onBasketChanged(int basket1, int basket2) {
    if (!mounted) return;
    // Update state lokal provider agar sinkron
    final notifier = ref.read(tumbuhanProvider.notifier);
    // Sinkronkan: set langsung dari nilai absolut Flame game
    // Caranya: reset lalu set ulang (pakai helper baru yang kita tambahkan)
    setState(() {
      _basket1Count = basket1;
      _basket2Count = basket2;
    });

    // Sinkron ke provider state
    notifier.setBasketsDirectly(basket1, basket2, widget.plant.totalItemDipohon);

    // Suara pop kecil setiap kali buah bergerak
    ref.read(audioServiceProvider).playSound(SoundType.pop);
  }

  void _speakInstruction() {
    final plant = widget.plant;
    ref.read(ttsServiceProvider).speak(
          'Ayo seret ${plant.itemNama} ke Keranjang Biru sebanyak ${plant.targetKeranjang1}, '
          'dan ke Keranjang Hijau sebanyak ${plant.targetKeranjang2}!',
        );
  }

  void _checkAnswer() {
    final target1 = widget.plant.targetKeranjang1;
    final target2 = widget.plant.targetKeranjang2;

    if (_basket1Count == target1 && _basket2Count == target2) {
      // ✅ Benar!
      ref.read(audioServiceProvider).playSound(SoundType.celebration);
      _confettiCtrl.play();
      setState(() => _isSuccess = true);

      // Berikan +1 bintang untuk siswa aktif jika bukan mode guru
      ref.read(tumbuhanProvider.notifier).markStepCompleted(TumbuhanStep.berhitung);
      ref.read(siswaProvider.notifier).beriBintang(widget.plant.id, bintang: 1);

      final activeSiswa = ref.read(siswaProvider).activeSiswa;
      final speechMsg = activeSiswa != null
          ? 'Hore! Hebat sekali ${activeSiswa.nama}! Hitunganmu tepat sekali dan kamu mendapat satu bintang!'
          : 'Hore! Hebat sekali! Semua keranjang terisi dengan jumlah yang tepat!';
      ref.read(ttsServiceProvider).speak(speechMsg);
    } else {
      // ❌ Salah (Jangan berikan bocoran angka, dorong anak untuk menghitung ulang sendiri)
      ref.read(audioServiceProvider).playSound(SoundType.incorrect);
      ref.read(ttsServiceProvider).speak(
            'Hitungan belum pas, coba periksa dan hitung kembali buah di dalam keranjang ya!',
          );

    }
  }

  void _resetGame() {
    _game.resetAll();
    setState(() {
      _basket1Count = 0;
      _basket2Count = 0;
    });
    ref.read(tumbuhanProvider.notifier).setBasketsDirectly(
          0,
          0,
          widget.plant.totalItemDipohon,
        );
    ref.read(ttsServiceProvider).speak('Yuk coba lagi dari awal!');
  }

  @override
  Widget build(BuildContext context) {
    final plant = widget.plant;
    final target1 = plant.targetKeranjang1;
    final target2 = plant.targetKeranjang2;

    return Stack(
      children: [
        Column(
          children: [
            // ----------------------------------------------------------------
            // Top Bar: Instruksi & Tombol Aksi (Bersih, Tanpa Bocoran Angka)
            // ----------------------------------------------------------------
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.sw(14),
                vertical: context.sh(6),
              ),
              child: Row(
                children: [
                  // Instruksi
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
                          // Speaker button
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
                              text: TextSpan(
                                style: GoogleFonts.nunito(
                                  fontSize: context.fs(14),
                                  color: AppColors.textDark,
                                  fontWeight: FontWeight.w700,
                                ),
                                children: [
                                  const TextSpan(text: 'Petik '),
                                  TextSpan(
                                    text: '$target1 ${plant.itemNama} ',
                                    style: const TextStyle(
                                      color: Color(0xFF1E88E5),
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const TextSpan(text: 'ke Keranjang Biru, dan '),
                                  TextSpan(
                                    text: '$target2 ${plant.itemNama} ',
                                    style: const TextStyle(
                                      color: Color(0xFF2E7D32),
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const TextSpan(text: 'ke Keranjang Hijau!'),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(width: context.sw(10)),

                  // Tombol Reset / Ulangi 3D
                  Tactile3DButton(
                    onPressed: _resetGame,
                    label: 'Ulangi',
                    icon: const Icon(
                      Icons.refresh_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                    primaryColor: const Color(0xFFFF9800),
                    shadowColor: const Color(0xFFE65100),
                    fontSize: context.fs(12),
                    padding: EdgeInsets.symmetric(
                      horizontal: context.sw(12),
                      vertical: context.sh(8),
                    ),
                    borderRadius: 14,
                    depth: 3.5,
                  ),

                  SizedBox(width: context.sw(8)),

                  // Tombol Periksa 3D
                  Tactile3DButton(
                    onPressed: _checkAnswer,
                    icon: const Icon(
                      Icons.check_circle_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                    label: 'Periksa!',
                    primaryColor: const Color(0xFF4CAF50),
                    shadowColor: const Color(0xFF2E7D32),
                    fontSize: context.fs(13),
                    padding: EdgeInsets.symmetric(
                      horizontal: context.sw(16),
                      vertical: context.sh(8),
                    ),
                    borderRadius: 14,
                    depth: 3.5,
                  ),
                ],
              ),
            ),

            // ----------------------------------------------------------------
            // Game Area: Flame Canvas (Pohon + Keranjang)
            // ----------------------------------------------------------------
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  left: context.sw(12),
                  right: context.sw(12),
                  bottom: context.sh(10),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    decoration: BoxDecoration(
                      // Latar hijau muda seperti halaman taman
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFFE8F5E9), // atas: hijau sangat muda
                          Color(0xFFC8E6C9), // bawah: hijau muda
                        ],
                      ),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: const Color(0xFF81C784),
                        width: 2.5,
                      ),
                    ),
                    child: GameWidget(game: _game),
                  ),
                ),
              ),
            ),
          ],
        ),

        // ----------------------------------------------------------------
        // Confetti Overlay
        // ----------------------------------------------------------------
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiCtrl,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [
              Colors.green,
              Colors.blue,
              Colors.pink,
              Colors.orange,
              Colors.purple,
              Colors.yellow,
            ],
          ),
        ),

        // ----------------------------------------------------------------
        // Success Dialog Overlay (Melanjutkan ke Step 4: Mewarnai)
        // ----------------------------------------------------------------
        if (_isSuccess)
          Builder(
            builder: (ctx) {
              final activeSiswa = ref.watch(siswaProvider).activeSiswa;
              final headline = activeSiswa != null
                  ? 'HITUNGAN TEPAT, ${activeSiswa.nama.toUpperCase()}!'
                  : 'HITUNGAN TEPAT!';
              const subheadline =
                  'Kamu berhasil memetik dan membagi buah dengan jumlah yang benar!';

              return Positioned.fill(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.65),
                  child: Center(
                    child: Container(
                      width: (context.screenWidth * 0.72).clamp(360.0, 520.0),
                      constraints: BoxConstraints(
                        maxWidth: context.screenWidth * 0.94,
                        maxHeight: context.screenHeight * 0.92,
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: context.sw(18),
                        vertical: context.sh(14),
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                      child: SingleChildScrollView(
                        child: SizedBox(
                          width: double.infinity,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFE8F5E9),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.shopping_basket_rounded,
                                  size: context.fs(44),
                                  color: const Color(0xFF2E7D32),
                                ),
                              ),
                              SizedBox(height: context.sh(4)),
                              Text(
                                headline,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.nunito(
                                  fontSize: context.fs(18),
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFF2E7D32),
                                ),
                              ),
                              SizedBox(height: context.sh(4)),
                              Text(
                                subheadline,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.nunito(
                                  fontSize: context.fs(12),
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textDark,
                                ),
                              ),
                              SizedBox(height: context.sh(10)),
                              // Status checklist / Bintang
                              Builder(
                                builder: (ctx) {
                                  if (activeSiswa != null) {
                                    return ConstrainedBox(
                                      constraints: BoxConstraints(
                                        maxWidth: (context.screenWidth * 0.65).clamp(280.0, 460.0),
                                      ),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: context.sw(12),
                                          vertical: context.sh(6),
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
                                            Container(
                                              padding: const EdgeInsets.all(2),
                                              decoration: const BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Color(0xFFFFF3E0),
                                              ),
                                              child: const Icon(
                                                Icons.face_rounded,
                                                size: 18,
                                                color: Color(0xFFE65100),
                                              ),
                                            ),
                                            SizedBox(width: context.sw(6)),
                                            Flexible(
                                              child: Text(
                                                '+1 Bintang untuk ${activeSiswa.nama}!',
                                                overflow: TextOverflow.ellipsis,
                                                maxLines: 1,
                                                style: GoogleFonts.nunito(
                                                  fontSize: context.fs(12),
                                                  fontWeight: FontWeight.w900,
                                                  color: const Color(0xFFE65100),
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: context.sw(6)),
                                            Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: context.sw(6),
                                                vertical: context.sh(2),
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFFFB300),
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Icon(
                                                    Icons.star_rounded,
                                                    size: 11,
                                                    color: Colors.white,
                                                  ),
                                                  SizedBox(width: context.sw(2)),
                                                  Text(
                                                    '${activeSiswa.totalBintang}',
                                                    style: GoogleFonts.nunito(
                                                      fontSize: context.fs(10),
                                                      fontWeight: FontWeight.w900,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  } else {
                                    return Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: context.sw(14),
                                        vertical: context.sh(6),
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
                              SizedBox(height: context.sh(14)),
                              Row(
                                children: [
                                  Expanded(
                                    flex: 4,
                                    child: OutlinedButton.icon(
                                      onPressed: () => DialogPilihSiswa.show(context),
                                      icon: const Icon(Icons.people_alt_rounded, size: 15),
                                      label: Text(
                                        'Ganti Siswa',
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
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
                                          vertical: context.sh(8),
                                          horizontal: context.sw(4),
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(14),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: context.sw(8)),
                                  Expanded(
                                    flex: 6,
                                    child: Tactile3DButton(
                                      onPressed: () {
                                        ref.read(tumbuhanProvider.notifier).nextStep();
                                      },
                                      icon: const Icon(
                                        Icons.brush_rounded,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                      label: 'Lanjut Mewarnai',
                                      suffixIcon: const Icon(
                                        Icons.arrow_forward_rounded,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                      primaryColor: const Color(0xFF4CAF50),
                                      shadowColor: const Color(0xFF2E7D32),
                                      fontSize: context.fs(11),
                                      padding: EdgeInsets.symmetric(
                                        vertical: context.sh(8),
                                        horizontal: context.sw(6),
                                      ),
                                      borderRadius: 14,
                                      depth: 3.5,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ).animate().scale(curve: Curves.elasticOut),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
