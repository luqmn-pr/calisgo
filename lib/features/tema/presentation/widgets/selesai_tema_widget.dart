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
import '../../../../shared/widgets/playful_ui_kit.dart';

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
      final sessionState = ref.read(tumbuhanProvider);
      final isAllDone = sessionState.areAllStepsCompleted;
      final activeSiswa = ref.read(siswaProvider).activeSiswa;

      if (isAllDone) {
        _confettiCtrl.play();
        ref.read(audioServiceProvider).playSound(SoundType.celebration);

        final speechText = activeSiswa != null
            ? 'Hore! Hebat sekali ${activeSiswa.nama}! Kamu telah menyelesaikan seluruh 4 petualangan ${widget.plant.nama} dan meraih bintang!'
            : 'Hore! Hebat sekali! Seluruh 4 petualangan ${widget.plant.nama} telah selesai dengan gemilang!';
        ref.read(ttsServiceProvider).speak(speechText);
      } else {
        ref.read(audioServiceProvider).playSound(SoundType.correct);
        final completedCount = sessionState.completedStepsCount;
        final speechText = activeSiswa != null
            ? 'Bagus sekali ${activeSiswa.nama}! Kamu telah menyelesaikan $completedCount petualangan. Ayo selesaikan semua petualangan lainnya!'
            : 'Bagus sekali! Kamu telah menyelesaikan $completedCount petualangan. Ayo selesaikan petualangan lainnya!';
        ref.read(ttsServiceProvider).speak(speechText);
      }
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
    final sessionState = ref.watch(tumbuhanProvider);
    final isAllDone = sessionState.areAllStepsCompleted;
    final completedCount = sessionState.completedStepsCount;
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
                  color: isAllDone
                      ? const Color(0xFFFFD54F)
                      : const Color(0xFF81C784),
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
                      Icon(
                        isAllDone
                            ? Icons.military_tech_rounded
                            : Icons.auto_awesome_rounded,
                        size: context.fs(32),
                        color: isAllDone
                            ? const Color(0xFFFFB300)
                            : const Color(0xFF4CAF50),
                      ),
                      SizedBox(width: context.sw(8)),
                      Container(
                        width: context.sw(56),
                        height: context.sw(56),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8E1),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isAllDone
                                ? const Color(0xFFFFB300)
                                : const Color(0xFF81C784),
                            width: 2.5,
                          ),
                        ),
                        child: Center(
                          child: (plant.treeAssetPath != null ||
                                  plant.itemAssetPath != null)
                              ? Image.asset(
                                  plant.treeAssetPath ??
                                      plant.itemAssetPath!,
                                  width: context.sw(36),
                                  height: context.sw(36),
                                  cacheWidth: 120,
                                  fit: BoxFit.contain,
                                )
                              : Icon(
                                  isAllDone
                                      ? Icons.check_circle_rounded
                                      : Icons.palette_rounded,
                                  size: context.fs(30),
                                  color: const Color(0xFF2E7D32),
                                ),
                        ),
                      ).animate().scale(curve: Curves.elasticOut),
                      SizedBox(width: context.sw(8)),
                      Icon(
                        isAllDone
                            ? Icons.celebration_rounded
                            : Icons.thumb_up_rounded,
                        size: context.fs(32),
                        color: isAllDone
                            ? const Color(0xFFFF9800)
                            : const Color(0xFF2E7D32),
                      ),
                    ],
                  ),

                  SizedBox(height: context.sh(6)),

                  // Headline
                  Text(
                    isAllDone
                        ? (activeSiswa != null
                            ? 'HEBAT SEKALI, ${activeSiswa.nama.toUpperCase()}!'
                            : 'HEBAT SEKALI!')
                        : (activeSiswa != null
                            ? 'BAGUS SEKALI, ${activeSiswa.nama.toUpperCase()}!'
                            : 'BAGUS SEKALI!'),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                      fontSize: context.fs(20),
                      fontWeight: FontWeight.w900,
                      color: isAllDone
                          ? const Color(0xFF2E7D32)
                          : const Color(0xFFE65100),
                    ),
                  ),

                  SizedBox(height: context.sh(4)),

                  // Subheadline
                  Text(
                    isAllDone
                        ? 'Kamu berhasil menyelesaikan seluruh 4 petualangan ${plant.nama}!'
                        : 'Kamu telah menyelesaikan $completedCount dari 4 petualangan ${plant.nama}.\nYuk tuntaskan semua petualangan untuk meraih kelulusan materi ini!',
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
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFFFFF3E0),
                            ),
                            child: Icon(
                              Icons.face_rounded,
                              size: context.fs(22),
                              color: const Color(0xFFE65100),
                            ),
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
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 13,
                                      color: Color(0xFFFFB300),
                                    ),
                                    SizedBox(width: context.sw(2)),
                                    Text(
                                      'Total Koleksi: ${activeSiswa.totalBintang} Bintang',
                                      style: GoogleFonts.nunito(
                                        fontSize: context.fs(11),
                                        fontWeight: FontWeight.w800,
                                        color: const Color(0xFFF57F17),
                                      ),
                                    ),
                                  ],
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

                  // 4 Checklist Badges (Real-Time Completion Status)
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: context.sw(6),
                    runSpacing: context.sh(4),
                    children: [
                      _buildMiniBadge(
                        context,
                        title: 'Susun Huruf',
                        isCompleted: sessionState.completedSteps
                            .contains(TumbuhanStep.susunKata),
                        onTap: () {
                          ref
                              .read(tumbuhanProvider.notifier)
                              .goToStep(TumbuhanStep.susunKata);
                        },
                      ),
                      _buildMiniBadge(
                        context,
                        title: 'Tulis Kata',
                        isCompleted: sessionState.completedSteps
                            .contains(TumbuhanStep.menulis),
                        onTap: () {
                          ref
                              .read(tumbuhanProvider.notifier)
                              .goToStep(TumbuhanStep.menulis);
                        },
                      ),
                      _buildMiniBadge(
                        context,
                        title: themeType == TemaType.diriku
                            ? 'Pasang Tubuh'
                            : (themeType == TemaType.lingkunganku
                                ? 'Belanja'
                                : (themeType == TemaType.binatang
                                    ? 'Kandang'
                                    : 'Menghitung')),
                        isCompleted: sessionState.completedSteps
                            .contains(TumbuhanStep.berhitung),
                        onTap: () {
                          ref
                              .read(tumbuhanProvider.notifier)
                              .goToStep(TumbuhanStep.berhitung);
                        },
                      ),
                      _buildMiniBadge(
                        context,
                        title: 'Mewarnai',
                        isCompleted: sessionState.completedSteps
                            .contains(TumbuhanStep.mewarnai),
                        onTap: () {
                          ref
                              .read(tumbuhanProvider.notifier)
                              .goToStep(TumbuhanStep.mewarnai);
                        },
                      ),
                    ],
                  ),

                  SizedBox(height: context.sh(14)),

                  // Action Buttons
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: context.sw(10),
                    runSpacing: context.sh(8),
                    children: [
                      if (!isAllDone) ...[
                        // Tombol Lanjutkan Petualangan (Utama / Hijau)
                        Tactile3DButton(
                          onPressed: () {
                            final targetStep = sessionState.firstUnfinishedStep ??
                                TumbuhanStep.susunKata;
                            ref
                                .read(tumbuhanProvider.notifier)
                                .goToStep(targetStep);
                          },
                          icon: const Icon(Icons.play_arrow_rounded,
                              color: Colors.white, size: 18),
                          label: 'Lanjutkan Petualangan',
                          suffixIcon: const Icon(Icons.arrow_forward_rounded,
                              color: Colors.white, size: 16),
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
                        // Buku Bintang (Oranye)
                        Tactile3DButton(
                          onPressed: () {
                            context.push('/profil-siswa');
                          },
                          icon: const Icon(Icons.star_rounded,
                              color: Colors.white, size: 16),
                          label: 'Buku Bintang',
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
                        // Pilih Objek Lain (Biru Muda / Cyan)
                        Tactile3DButton(
                          onPressed: () {
                            context.go('/tema/${themeType.id}');
                          },
                          icon: const Icon(Icons.grid_view_rounded,
                              color: Colors.white, size: 16),
                          label: 'Pilih Objek Lain',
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
                      ] else ...[
                        // Ulangi Main Lagi 3D
                        Tactile3DButton(
                          onPressed: () {
                            ref
                                .read(tumbuhanProvider.notifier)
                                .startTumbuhan(plant.id);
                          },
                          icon: const Icon(Icons.refresh_rounded,
                              color: Colors.white, size: 16),
                          label: 'Main Lagi',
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
                          icon: const Icon(Icons.star_rounded,
                              color: Colors.white, size: 16),
                          label: 'Buku Bintang',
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
                          icon: const Icon(Icons.arrow_forward_rounded,
                              color: Colors.white, size: 16),
                          label: 'Pilih Objek Lain',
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
                    ],
                  ),
                ],
              ),
            ).animate().scale(curve: Curves.elasticOut),
          ),
        ),

        // Confetti Burst Overlay (Hanya saat seluruh 4 petualangan tuntas)
        if (isAllDone)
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

  Widget _buildMiniBadge(
    BuildContext context, {
    required String title,
    required bool isCompleted,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.sw(8),
          vertical: context.sh(4),
        ),
        decoration: BoxDecoration(
          color:
              isCompleted ? const Color(0xFFE8F5E9) : const Color(0xFFFFF8E1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isCompleted
                ? const Color(0xFF81C784)
                : const Color(0xFFFFD54F),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isCompleted ? Icons.check_circle_rounded : Icons.pending_rounded,
              color: isCompleted
                  ? const Color(0xFF2E7D32)
                  : const Color(0xFFF57F17),
              size: 14,
            ),
            SizedBox(width: context.sw(4)),
            Text(
              isCompleted ? title : '$title (Belum)',
              style: GoogleFonts.nunito(
                fontSize: context.fs(10),
                fontWeight: FontWeight.w800,
                color: isCompleted
                    ? const Color(0xFF1B5E20)
                    : const Color(0xFFE65100),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
