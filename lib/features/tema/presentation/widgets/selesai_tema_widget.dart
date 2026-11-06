import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/audio/audio_provider.dart';
import '../../../../core/audio/sound_generator.dart';
import '../../../../core/audio/tts_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_sizes.dart';
import '../../../siswa/domain/siswa_provider.dart';
import '../../data/tema_data_repository.dart';
import '../../data/tumbuhan_model.dart';
import '../../domain/tumbuhan_provider.dart';
import 'playful_ui_kit.dart';

/// ===========================================================================
/// SelesaiTemaWidget — Layar Puncak Kemenangan Setelah 4 Aktivitas Selesai
/// ===========================================================================
class SelesaiTemaWidget extends ConsumerStatefulWidget {
  final TumbuhanModel plant;

  const SelesaiTemaWidget({super.key, required this.plant});

  @override
  ConsumerState<SelesaiTemaWidget> createState() => _SelesaiTemaWidgetState();
}

class _SelesaiTemaWidgetState extends ConsumerState<SelesaiTemaWidget> {
  late ConfettiController _confettiCtrl;

  @override
  void initState() {
    super.initState();
    _confettiCtrl = ConfettiController(duration: const Duration(seconds: 4));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _confettiCtrl.play();
      ref.read(audioServiceProvider).playSound(SoundType.celebration);

      final activeSiswa = ref.read(siswaProvider).activeSiswa;
      final speechText = activeSiswa != null
          ? 'Hore! Hebat sekali ${activeSiswa.nama}! Kamu telah menyelesaikan semua petualangan ${widget.plant.nama} dan meraih bintang!'
          : 'Hore! Hebat sekali! Seluruh petualangan ${widget.plant.nama} telah selesai dengan gemilang!';
      ref.read(ttsServiceProvider).speak(speechText);
    });
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeSiswa = ref.watch(siswaProvider).activeSiswa;
    final plant = widget.plant;
    final themeType = TemaDataRepository.getTemaTypeByItemId(plant.id);

    return Stack(
      children: [
        // Main Content Card
        Center(
          child: SingleChildScrollView(
            child: Container(
              width: (context.screenWidth * 0.72).clamp(400.0, 680.0),
              constraints: BoxConstraints(
                maxWidth: context.screenWidth * 0.92,
              ),
              margin: EdgeInsets.symmetric(
                horizontal: context.sw(14),
                vertical: context.sh(8),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: context.sw(20),
                vertical: context.sh(14),
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
                border: Border.all(
                  color: const Color(0xFFFFD54F),
                  width: 3,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icon Puncak / Trophy / Emoji
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('🌟', style: TextStyle(fontSize: context.fs(28))),
                      SizedBox(width: context.sw(8)),
                      Container(
                        width: context.sw(56),
                        height: context.sw(56),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8E1),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFFFB300),
                            width: 2.5,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            plant.emoji,
                            style: TextStyle(fontSize: context.fs(30)),
                          ),
                        ),
                      ).animate().scale(curve: Curves.elasticOut),
                      SizedBox(width: context.sw(8)),
                      Text('🎉', style: TextStyle(fontSize: context.fs(28))),
                    ],
                  ),

                  SizedBox(height: context.sh(6)),

                  // Headline
                  Text(
                    activeSiswa != null
                        ? 'HEBAT SEKALI, ${activeSiswa.nama.toUpperCase()}!'
                        : 'HEBAT SEKALI!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                      fontSize: context.fs(20),
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF2E7D32),
                    ),
                  ),

                  SizedBox(height: context.sh(4)),

                  // Subheadline
                  Text(
                    'Kamu berhasil menyelesaikan seluruh 4 petualangan ${plant.nama}!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                      fontSize: context.fs(12),
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMedium,
                    ),
                  ),

                  SizedBox(height: context.sh(10)),

                  // Badge Bintang Siswa Aktif
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.sw(14),
                      vertical: context.sh(6),
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFFFB300),
                        width: 2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (activeSiswa != null) ...[
                          Text(
                            activeSiswa.avatar,
                            style: TextStyle(fontSize: context.fs(22)),
                          ),
                          SizedBox(width: context.sw(8)),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  activeSiswa.nama,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.nunito(
                                    fontSize: context.fs(13),
                                    fontWeight: FontWeight.w900,
                                    color: const Color(0xFFE65100),
                                  ),
                                ),
                                Text(
                                  '⭐ Total Koleksi: ${activeSiswa.totalBintang} Bintang',
                                  style: GoogleFonts.nunito(
                                    fontSize: context.fs(11),
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFFF57F17),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          const Icon(
                            Icons.school_rounded,
                            color: Color(0xFF5E35B1),
                            size: 22,
                          ),
                          SizedBox(width: context.sw(8)),
                          Flexible(
                            child: Text(
                              'Mode Guru (Demonstrasi Pembelajaran Selesai)',
                              style: GoogleFonts.nunito(
                                fontSize: context.fs(11),
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF5E35B1),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  SizedBox(height: context.sh(10)),

                  // 4 Checklist Badges (Semua Tuntas) - WRAP agar responsive
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: context.sw(6),
                    runSpacing: context.sh(4),
                    children: [
                      _buildMiniBadge(context, '🧩 Susun Huruf'),
                      _buildMiniBadge(context, '✏️ Tulis Kata'),
                      _buildMiniBadge(
                        context,
                        themeType == TemaType.diriku
                            ? '🧍 Pasang Tubuh'
                            : '🧺 Menghitung',
                      ),
                      _buildMiniBadge(context, '🎨 Mewarnai'),
                    ],
                  ),

                  SizedBox(height: context.sh(14)),

                  // Action Buttons - WRAP agar aman pada berbagai resolusi landscape
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: context.sw(10),
                    runSpacing: context.sh(8),
                    children: [
                      // Ulangi Main Lagi 3D
                      Tactile3DButton(
                        onPressed: () {
                          ref.read(tumbuhanProvider.notifier).startTumbuhan(plant.id);
                        },
                        icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 16),
                        label: 'Main Lagi 🔄',
                        primaryColor: const Color(0xFF00ACC1),
                        shadowColor: const Color(0xFF00838F),
                        fontSize: context.fs(12),
                        padding: EdgeInsets.symmetric(
                          horizontal: context.sw(14),
                          vertical: context.sh(8),
                        ),
                        borderRadius: 16,
                        depth: 3.5,
                      ),

                      // Lihat Profil Siswa 3D
                      Tactile3DButton(
                        onPressed: () {
                          context.push('/profil-siswa');
                        },
                        icon: const Icon(Icons.star_rounded, color: Colors.white, size: 16),
                        label: 'Buku Bintang ⭐',
                        primaryColor: const Color(0xFFFF9800),
                        shadowColor: const Color(0xFFE65100),
                        fontSize: context.fs(12),
                        padding: EdgeInsets.symmetric(
                          horizontal: context.sw(14),
                          vertical: context.sh(8),
                        ),
                        borderRadius: 16,
                        depth: 3.5,
                      ),

                      // Pilih Objek Lain 3D
                      Tactile3DButton(
                        onPressed: () {
                          context.go('/tema/${themeType.id}');
                        },
                        icon: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 16),
                        label: 'Pilih Objek Lain ➡️',
                        primaryColor: const Color(0xFF4CAF50),
                        shadowColor: const Color(0xFF2E7D32),
                        fontSize: context.fs(12),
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
            ).animate().scale(curve: Curves.elasticOut),
          ),
        ),

        // Confetti Burst Overlay
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiCtrl,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [
              Colors.green,
              Colors.blue,
              Colors.orange,
              Colors.yellow,
              Colors.purple,
              Colors.pink,
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMiniBadge(BuildContext context, String title) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.sw(8),
        vertical: context.sh(4),
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF81C784),
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: Color(0xFF2E7D32),
            size: 14,
          ),
          SizedBox(width: context.sw(4)),
          Text(
            title,
            style: GoogleFonts.nunito(
              fontSize: context.fs(10),
              fontWeight: FontWeight.w800,
              color: const Color(0xFF1B5E20),
            ),
          ),
        ],
      ),
    );
  }
}
