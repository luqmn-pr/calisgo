import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/utils/app_sizes.dart';
import '../../../../shared/widgets/playful_ui_kit.dart';
import '../../../siswa/domain/siswa_provider.dart';
import '../../../siswa/presentation/widgets/dialog_pilih_siswa.dart';

/// Overlay confetti terpadu untuk selebrasi penyelesaian step tematik.
class TemaConfettiOverlay extends StatelessWidget {
  final ConfettiController controller;

  const TemaConfettiOverlay({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConfettiWidget(
        confettiController: controller,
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
    );
  }
}

/// Pill informasi bintang yang diperoleh siswa aktif (atau penanda Mode Guru).
class TemaSiswaRewardPill extends ConsumerWidget {
  const TemaSiswaRewardPill({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeSiswa = ref.watch(siswaProvider).activeSiswa;
    if (activeSiswa == null) {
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

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.sw(10),
        vertical: context.sh(5),
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFB300), width: 2),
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
              size: 16,
              color: Color(0xFFE65100),
            ),
          ),
          SizedBox(width: context.sw(6)),
          Flexible(
            child: Text(
              '+1 Bintang untuk ${activeSiswa.nama}!',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.nunito(
                fontSize: context.fs(11),
                fontWeight: FontWeight.w900,
                color: const Color(0xFFE65100),
              ),
            ),
          ),
          SizedBox(width: context.sw(5)),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: context.sw(5),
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
    );
  }
}

/// Footer aksi terpadu saat suatu aktivitas langkah tematik selesai.
class TemaCompletionActions extends StatelessWidget {
  final String nextLabel;
  final IconData nextIcon;
  final VoidCallback onNext;

  const TemaCompletionActions({
    super.key,
    required this.nextLabel,
    required this.nextIcon,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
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
            side: const BorderSide(color: Color(0xFFFFB300), width: 1.5),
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
          onPressed: onNext,
          icon: Icon(nextIcon, color: Colors.white, size: 16),
          label: nextLabel,
          suffixIcon: const Icon(
            Icons.arrow_forward_rounded,
            color: Colors.white,
            size: 16,
          ),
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
    );
  }
}

/// Lencana indikator angka 3D pada wadah berhitung (keranjang, kandang, tas).
class TemaTargetCountBadge extends StatelessWidget {
  final int currentCount;
  final int targetCount;
  final Color colorTheme;

  const TemaTargetCountBadge({
    super.key,
    required this.currentCount,
    required this.targetCount,
    required this.colorTheme,
  });

  @override
  Widget build(BuildContext context) {
    final isTargetReached = currentCount == targetCount;
    final isOverTarget = currentCount > targetCount;

    final bgColor = isTargetReached
        ? const Color(0xFF4CAF50)
        : isOverTarget
            ? const Color(0xFFE53935)
            : Colors.white;

    final borderColor = isTargetReached
        ? const Color(0xFF2E7D32)
        : isOverTarget
            ? const Color(0xFFC62828)
            : colorTheme;

    final textColor =
        (isTargetReached || isOverTarget) ? Colors.white : colorTheme;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.sw(14),
        vertical: context.sh(4),
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: borderColor,
          width: 3.0,
        ),
        boxShadow: [
          BoxShadow(
            color: (isTargetReached ? const Color(0xFF2E7D32) : colorTheme)
                .withValues(alpha: 0.35),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (isTargetReached) ...[
            const Icon(
              Icons.check_circle_rounded,
              color: Colors.white,
              size: 18,
            ),
            SizedBox(width: context.sw(5)),
          ],
          Text(
            '$currentCount',
            style: GoogleFonts.nunito(
              fontSize: context.fs(18),
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
          Text(
            ' / $targetCount',
            style: GoogleFonts.nunito(
              fontSize: context.fs(14),
              fontWeight: FontWeight.w800,
              color: (isTargetReached || isOverTarget)
                  ? Colors.white.withValues(alpha: 0.88)
                  : Colors.black45,
            ),
          ),
        ],
      ),
    );
  }
}
