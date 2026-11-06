import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/audio/audio_provider.dart';
import '../../../core/audio/sound_generator.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_sizes.dart';
import '../../tema/data/tema_data_repository.dart';
import '../data/siswa_model.dart';
import '../domain/siswa_provider.dart';

/// Halaman Buku Prestasi & Profil Siswa TK (Landscape Smartboard)
class ProfilSiswaScreen extends ConsumerStatefulWidget {
  const ProfilSiswaScreen({super.key});

  @override
  ConsumerState<ProfilSiswaScreen> createState() => _ProfilSiswaScreenState();
}

class _ProfilSiswaScreenState extends ConsumerState<ProfilSiswaScreen> {
  String? _selectedSiswaId;

  @override
  Widget build(BuildContext context) {
    final siswaState = ref.watch(siswaProvider);
    final daftar = siswaState.daftarSiswa;

    // Default pilih siswa pertama jika belum memilih
    final activeId = siswaState.activeSiswaId;
    _selectedSiswaId ??= activeId ?? (daftar.isNotEmpty ? daftar.first.id : null);

    final selectedSiswa = daftar.firstWhere(
      (s) => s.id == _selectedSiswaId,
      orElse: () => daftar.isNotEmpty ? daftar.first : SiswaModel.defaultStudents.first,
    );

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ─── Background Ceria Ruang Kelas TK ────────────────────────
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFE1F5FE), // Langit biru pastel
                  Color(0xFFFFF9C4), // Kuning cerah lembut
                ],
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.sw(16),
                vertical: context.sh(10),
              ),
              child: Column(
                children: [
                  // ─── Top Bar ──────────────────────────────────────────
                  _buildTopBar(context, siswaState),

                  SizedBox(height: context.sh(10)),

                  // ─── Konten Utama 2 Kolom ─────────────────────────────
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Kolom Kiri: Daftar 10 Siswa
                        Expanded(
                          flex: 42,
                          child: _buildDaftarSiswaPanel(daftar, selectedSiswa.id),
                        ),

                        SizedBox(width: context.sw(12)),

                        // Kolom Kanan: Lembar Detail Prestasi Murid
                        Expanded(
                          flex: 58,
                          child: _buildDetailSiswaPanel(selectedSiswa, activeId),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Widget: Top Bar ──────────────────────────────────────────────
  Widget _buildTopBar(BuildContext context, SiswaState state) {
    return Row(
      children: [
        // Tombol Kembali
        GestureDetector(
          onTap: () => context.pop(),
          child: Container(
            width: context.sw(38),
            height: context.sw(38),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFEF5350),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFEF5350).withValues(alpha: 0.35),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(
              Icons.arrow_back_rounded,
              color: Colors.white,
              size: context.sw(20),
            ),
          ),
        ),

        SizedBox(width: context.sw(12)),

        // Judul Halaman
        Flexible(
          child: Text(
            '📋 Buku Prestasi & Profil Siswa TK',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.nunito(
              fontSize: context.fs(18),
              fontWeight: FontWeight.w900,
              color: AppColors.textDark,
            ),
          ),
        ),

        const Spacer(),

        // Total Bintang Seluruh Kelas
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.sw(14),
            vertical: context.sh(6),
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFFB300), width: 2),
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
              const Icon(Icons.stars_rounded, color: Color(0xFFFFB300), size: 20),
              SizedBox(width: context.sw(6)),
              Text(
                'Total Bintang Kelas: ${state.totalBintangKelas} ⭐',
                style: GoogleFonts.nunito(
                  fontSize: context.fs(12),
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFFE65100),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ─── Widget: Panel Kiri (Daftar 10 Siswa) ──────────────────────────
  Widget _buildDaftarSiswaPanel(List<SiswaModel> daftar, String currentSelectedId) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.sw(12),
        vertical: context.sh(10),
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🧒', style: TextStyle(fontSize: 16)),
              SizedBox(width: context.sw(6)),
              Text(
                'Daftar Murid Kelas (${daftar.length} Anak)',
                style: GoogleFonts.nunito(
                  fontSize: context.fs(13),
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF2E7D32),
                ),
              ),
            ],
          ),

          SizedBox(height: context.sh(8)),

          // Grid Daftar Siswa
          Expanded(
            child: ListView.separated(
              itemCount: daftar.length,
              separatorBuilder: (ctx, idx) => SizedBox(height: context.sh(6)),
              itemBuilder: (context, i) {
                final siswa = daftar[i];
                final isSelected = siswa.id == currentSelectedId;
                final isActiveInGame = siswa.id == ref.watch(siswaProvider).activeSiswaId;

                return GestureDetector(
                  onTap: () {
                    ref.read(audioServiceProvider).playSound(SoundType.pop);
                    setState(() => _selectedSiswaId = siswa.id);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: EdgeInsets.symmetric(
                      horizontal: context.sw(10),
                      vertical: context.sh(6),
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFFFFF8E1) : const Color(0xFFF9FBE7),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFFFFB300)
                            : Colors.transparent,
                        width: isSelected ? 2.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        // Avatar
                        Container(
                          width: context.sw(32),
                          height: context.sw(32),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(siswa.colorValue).withValues(alpha: 0.2),
                          ),
                          child: Center(
                            child: Text(
                              siswa.avatar,
                              style: TextStyle(fontSize: context.sw(17)),
                            ),
                          ),
                        ),

                        SizedBox(width: context.sw(10)),

                        // Nama
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                siswa.nama,
                                style: GoogleFonts.nunito(
                                  fontSize: context.fs(12),
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textDark,
                                ),
                              ),
                              if (isActiveInGame)
                                Text(
                                  '🟢 Sedang giliran main',
                                  style: GoogleFonts.nunito(
                                    fontSize: context.fs(9),
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF2E7D32),
                                  ),
                                ),
                            ],
                          ),
                        ),

                        // Stars Pill
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: context.sw(8),
                            vertical: context.sh(3),
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFECB3),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 14,
                                color: Color(0xFFFFB300),
                              ),
                              SizedBox(width: context.sw(2)),
                              Text(
                                '${siswa.totalBintang}',
                                style: GoogleFonts.nunito(
                                  fontSize: context.fs(11),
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ─── Widget: Panel Kanan (Detail Lembar Siswa) ─────────────────────
  Widget _buildDetailSiswaPanel(SiswaModel siswa, String? activeId) {
    final isActiveInGame = siswa.id == activeId;
    final cardColor = Color(siswa.colorValue);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.sw(18),
        vertical: context.sh(14),
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profil Header
          Row(
            children: [
              // Avatar Besar
              Container(
                width: context.sw(54),
                height: context.sw(54),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: cardColor.withValues(alpha: 0.15),
                  border: Border.all(color: cardColor, width: 3),
                ),
                child: Center(
                  child: Text(
                    siswa.avatar,
                    style: TextStyle(fontSize: context.sw(30)),
                  ),
                ),
              ),

              SizedBox(width: context.sw(14)),

              // Info Nama & Edit
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      siswa.nama,
                      style: GoogleFonts.nunito(
                        fontSize: context.fs(18),
                        fontWeight: FontWeight.w900,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: context.sh(2)),
                    GestureDetector(
                      onTap: () => _showEditNamaDialog(siswa),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.edit_rounded, size: 14, color: Color(0xFF0288D1)),
                          SizedBox(width: context.sw(3)),
                          Text(
                            'Ubah Nama Murid',
                            style: GoogleFonts.nunito(
                              fontSize: context.fs(11),
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0288D1),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Tombol Pilih Sebagai Pemain Aktif
              ElevatedButton.icon(
                onPressed: () async {
                  ref.read(audioServiceProvider).playSound(SoundType.pop);
                  await ref.read(siswaProvider.notifier).pilihSiswa(siswa.id);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${siswa.nama} terpilih sebagai pemain aktif! 🌟',
                          style: GoogleFonts.nunito(fontWeight: FontWeight.w800),
                        ),
                        backgroundColor: const Color(0xFF4CAF50),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  }
                },
                icon: Icon(
                  isActiveInGame ? Icons.check_circle_rounded : Icons.play_arrow_rounded,
                  size: 18,
                ),
                label: Text(
                  isActiveInGame ? 'Sedang Aktif' : 'Pilih Siswa Ini',
                  style: GoogleFonts.nunito(
                    fontSize: context.fs(11),
                    fontWeight: FontWeight.w900,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isActiveInGame ? const Color(0xFF4CAF50) : const Color(0xFFFFB300),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(
                    horizontal: context.sw(12),
                    vertical: context.sh(8),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: context.sh(12)),

          // Banner Total Bintang Siswa
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: context.sw(14),
              vertical: context.sh(10),
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFF8E1), Color(0xFFFFECB3)],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFFB300), width: 1.5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.workspace_premium_rounded, color: Color(0xFFE65100), size: 28),
                SizedBox(width: context.sw(8)),
                Text(
                  '${siswa.totalBintang} Bintang Prestasi Terkumpul!',
                  style: GoogleFonts.nunito(
                    fontSize: context.fs(15),
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFFE65100),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: context.sh(12)),

          // Riwayat Lencana Materi
          Text(
            '🌟 Lencana Materi yang Selesai (${siswa.completedItems.length} Materi):',
            style: GoogleFonts.nunito(
              fontSize: context.fs(12),
              fontWeight: FontWeight.w800,
              color: const Color(0xFF2E7D32),
            ),
          ),

          SizedBox(height: context.sh(6)),

          Expanded(
            child: siswa.completedItems.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🌱', style: TextStyle(fontSize: 36)),
                        SizedBox(height: context.sh(4)),
                        Text(
                          'Belum ada materi yang selesai.\nAyo ajak ${siswa.nama} bermain game tematik!',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.nunito(
                            fontSize: context.fs(11),
                            fontWeight: FontWeight.w700,
                            color: AppColors.textMedium,
                          ),
                        ),
                      ],
                    ),
                  )
                : GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: context.sw(8),
                      mainAxisSpacing: context.sh(8),
                      childAspectRatio: 2.2,
                    ),
                    itemCount: siswa.completedItems.length,
                    itemBuilder: (context, i) {
                      final itemId = siswa.completedItems[i];
                      final itemModel = TemaDataRepository.getItemById(itemId);
                      final stars = siswa.starsPerItem[itemId] ?? 1;

                      return Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.sw(8),
                          vertical: context.sh(4),
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFFA5D6A7),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              itemModel.emoji,
                              style: TextStyle(fontSize: context.fs(18)),
                            ),
                            SizedBox(width: context.sw(6)),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    itemModel.nama,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.nunito(
                                      fontSize: context.fs(10),
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF1B5E20),
                                    ),
                                  ),
                                  Text(
                                    '+$stars Bintang ⭐',
                                    style: GoogleFonts.nunito(
                                      fontSize: context.fs(9),
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFFE65100),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // ─── Dialog: Edit Nama Murid ──────────────────────────────────────
  void _showEditNamaDialog(SiswaModel siswa) {
    final textCtrl = TextEditingController(text: siswa.nama);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Text(siswa.avatar, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 8),
            Text(
              'Ubah Nama Murid',
              style: GoogleFonts.nunito(fontWeight: FontWeight.w900, fontSize: 16),
            ),
          ],
        ),
        content: TextField(
          controller: textCtrl,
          autofocus: true,
          style: GoogleFonts.nunito(fontWeight: FontWeight.w800),
          decoration: InputDecoration(
            labelText: 'Nama Lengkap Siswa',
            hintText: 'Ketik nama murid di sini...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Batal', style: GoogleFonts.nunito(fontWeight: FontWeight.w800)),
          ),
          ElevatedButton(
            onPressed: () async {
              final newName = textCtrl.text.trim();
              if (newName.isNotEmpty) {
                await ref.read(siswaProvider.notifier).updateProfilSiswa(
                      siswa.id,
                      namaBaru: newName,
                    );
              }
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('Simpan', style: GoogleFonts.nunito(fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }
}
