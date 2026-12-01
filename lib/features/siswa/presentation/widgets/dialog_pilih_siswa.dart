import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/audio/audio_provider.dart';
import '../../../../core/audio/sound_generator.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_sizes.dart';
import '../../data/siswa_model.dart';
import '../../domain/siswa_provider.dart';
import 'siswa_form_dialog.dart';

/// Pop-up modal untuk memilih siswa mana yang sedang maju ke smartboard
class DialogPilihSiswa extends ConsumerWidget {
  const DialogPilihSiswa({super.key});

  /// Helper statis untuk memunculkan dialog dari mana saja
  static Future<SiswaModel?> show(BuildContext context) {
    return showDialog<SiswaModel?>(
      context: context,
      barrierDismissible: true,
      builder: (_) => const DialogPilihSiswa(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final siswaState = ref.watch(siswaProvider);
    final activeSiswa = siswaState.activeSiswa;
    final daftar = siswaState.daftarSiswa;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: context.sw(24),
        vertical: context.sh(14),
      ),
      child: Container(
        width: context.sw(680),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ─── Header ──────────────────────────────────────────
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.sw(20),
                vertical: context.sh(12),
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFFF9C4), Color(0xFFFFECB3)],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFB300),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.star_rounded, size: 24, color: Colors.white),
                  ),
                  SizedBox(width: context.sw(12)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Siapa yang Mau Bermain?',
                          style: GoogleFonts.nunito(
                            fontSize: context.fs(18),
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFFE65100),
                          ),
                        ),
                        Text(
                          'Pilih namamu agar bintang prestasimu bertambah!',
                          style: GoogleFonts.nunito(
                            fontSize: context.fs(11),
                            fontWeight: FontWeight.w700,
                            color: AppColors.textMedium,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Indikator aktif saat ini
                  if (activeSiswa != null)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.sw(10),
                        vertical: context.sh(4),
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFFFFB300),
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.face_rounded, size: 16, color: Color(0xFFE65100)),
                          SizedBox(width: context.sw(4)),
                          Text(
                            activeSiswa.nama,
                            style: GoogleFonts.nunito(
                              fontSize: context.fs(11),
                              fontWeight: FontWeight.w900,
                              color: AppColors.textDark,
                            ),
                          ),
                        ],
                      ),
                    ),

                  SizedBox(width: context.sw(8)),

                  // Tombol Tutup
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close_rounded, size: 20, color: Colors.black54),
                    ),
                  ),
                ],
              ),
            ),

            // ─── Grid Siswa / Empty State ────────────────────────
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.sw(16),
                vertical: context.sh(12),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: context.sh(160),
                  maxHeight: context.sh(240),
                ),
                child: daftar.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.group_add_rounded,
                              size: context.fs(38),
                              color: const Color(0xFFFFB300),
                            ),
                            SizedBox(height: context.sh(6)),
                            Text(
                              'Belum ada data murid terdaftar',
                              style: GoogleFonts.nunito(
                                fontSize: context.fs(14),
                                fontWeight: FontWeight.w900,
                                color: AppColors.textDark,
                              ),
                            ),
                            SizedBox(height: context.sh(2)),
                            Text(
                              'Tambahkan murid terlebih dahulu atau lanjutkan dengan Mode Guru.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.nunito(
                                fontSize: context.fs(11),
                                fontWeight: FontWeight.w700,
                                color: AppColors.textMedium,
                              ),
                            ),
                            SizedBox(height: context.sh(10)),
                            ElevatedButton.icon(
                              onPressed: () {
                                ref
                                    .read(audioServiceProvider)
                                    .playSound(SoundType.tap);
                                SiswaFormDialog.showCreate(
                                  context,
                                  onSubmit: (result) async {
                                    final created = await ref
                                        .read(siswaProvider.notifier)
                                        .tambahSiswa(
                                          nama: result.nama,
                                          avatar: result.avatar,
                                          colorValue: result.colorValue,
                                        );
                                    if (created != null) {
                                      await ref
                                          .read(siswaProvider.notifier)
                                          .pilihSiswa(created.id);
                                    }
                                  },
                                );
                              },
                              icon: const Icon(Icons.person_add_rounded, size: 18),
                              label: Text(
                                'Tambah Murid Baru',
                                style: GoogleFonts.nunito(
                                  fontSize: context.fs(12),
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0288D1),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : GridView.builder(
                        shrinkWrap: true,
                        physics: const BouncingScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 5,
                          crossAxisSpacing: context.sw(10),
                          mainAxisSpacing: context.sh(10),
                          childAspectRatio: 1.15,
                        ),
                        itemCount: daftar.length,
                        itemBuilder: (context, index) {
                          final siswa = daftar[index];
                          final isSelected = siswa.id == siswaState.activeSiswaId;

                          return _SiswaItemCard(
                            siswa: siswa,
                            isSelected: isSelected,
                            onTap: () async {
                              ref
                                  .read(audioServiceProvider)
                                  .playSound(SoundType.pop);
                              await ref
                                  .read(siswaProvider.notifier)
                                  .pilihSiswa(siswa.id);
                              if (context.mounted) {
                                Navigator.of(context).pop(siswa);
                              }
                            },
                          )
                              .animate(delay: Duration(milliseconds: 30 * index))
                              .fadeIn()
                              .scale(begin: const Offset(0.88, 0.88));
                        },
                      ),
              ),
            ),

            const Divider(height: 1, thickness: 1),

            // ─── Bottom Actions ──────────────────────────────────
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.sw(16),
                vertical: context.sh(8),
              ),
              child: Wrap(
                spacing: context.sw(8),
                runSpacing: context.sh(6),
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  // Tombol Mode Guru / Latihan Bebas
                  OutlinedButton.icon(
                    onPressed: () async {
                      ref.read(audioServiceProvider).playSound(SoundType.tap);
                      await ref.read(siswaProvider.notifier).pilihSiswa(null);
                      if (context.mounted) {
                        Navigator.of(context).pop(null);
                      }
                    },
                    icon: const Icon(Icons.school_rounded, size: 16, color: Color(0xFF5D4037)),
                    label: Text(
                      'Mode Guru (Tanpa Bintang)',
                      style: GoogleFonts.nunito(
                        fontSize: context.fs(11),
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF5D4037),
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: activeSiswa == null
                            ? const Color(0xFFFFB300)
                            : Colors.grey.shade400,
                        width: activeSiswa == null ? 2 : 1,
                      ),
                      backgroundColor: activeSiswa == null
                          ? const Color(0xFFFFF8E1)
                          : Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: context.sw(12),
                        vertical: context.sh(8),
                      ),
                    ),
                  ),

                  if (daftar.isNotEmpty)
                    OutlinedButton.icon(
                      onPressed: () {
                        ref.read(audioServiceProvider).playSound(SoundType.tap);
                        SiswaFormDialog.showCreate(
                          context,
                          onSubmit: (result) async {
                            final created = await ref
                                .read(siswaProvider.notifier)
                                .tambahSiswa(
                                  nama: result.nama,
                                  avatar: result.avatar,
                                  colorValue: result.colorValue,
                                );
                            if (created != null) {
                              await ref
                                  .read(siswaProvider.notifier)
                                  .pilihSiswa(created.id);
                            }
                          },
                        );
                      },
                      icon: const Icon(
                        Icons.person_add_rounded,
                        size: 16,
                        color: Color(0xFF0288D1),
                      ),
                      label: Text(
                        'Tambah Murid',
                        style: GoogleFonts.nunito(
                          fontSize: context.fs(11),
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF0288D1),
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF0288D1)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: context.sw(12),
                          vertical: context.sh(8),
                        ),
                      ),
                    ),

                  // Tombol Buka Rapor / Buku Prestasi Siswa
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      context.push('/profil-siswa');
                    },
                    icon: const Icon(Icons.menu_book_rounded, size: 18),
                    label: Text(
                      'Buku Prestasi Siswa',
                      style: GoogleFonts.nunito(
                        fontSize: context.fs(12),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4CAF50),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: context.sw(14),
                        vertical: context.sh(9),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SiswaItemCard extends StatelessWidget {
  final SiswaModel siswa;
  final bool isSelected;
  final VoidCallback onTap;

  const _SiswaItemCard({
    required this.siswa,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = Color(siswa.colorValue);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFF8E1) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? const Color(0xFFFFB300) : cardColor.withValues(alpha: 0.35),
            width: isSelected ? 3 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? const Color(0xFFFFB300).withValues(alpha: 0.35)
                  : Colors.black.withValues(alpha: 0.05),
              blurRadius: isSelected ? 8 : 4,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.sw(6),
                vertical: context.sh(4),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Avatar lingkaran
                  Container(
                    width: context.sw(36),
                    height: context.sw(36),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: cardColor.withValues(alpha: 0.15),
                    ),
                    child: Center(
                      child: Text(
                        siswa.avatar,
                        style: TextStyle(fontSize: context.sw(20)),
                      ),
                    ),
                  ),

                  SizedBox(height: context.sh(4)),

                  // Nama Siswa
                  Text(
                    siswa.nama,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.nunito(
                      fontSize: context.fs(11),
                      fontWeight: FontWeight.w900,
                      color: AppColors.textDark,
                    ),
                  ),

                  SizedBox(height: context.sh(2)),

                  // Badge Bintang
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.sw(6),
                      vertical: context.sh(1.5),
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF9C4),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 12,
                          color: Color(0xFFFFB300),
                        ),
                        SizedBox(width: context.sw(2)),
                        Text(
                          '${siswa.totalBintang}',
                          style: GoogleFonts.nunito(
                            fontSize: context.fs(10),
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFFE65100),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Checkmark badge jika sedang aktif
            if (isSelected)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: Color(0xFF4CAF50),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 12,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
