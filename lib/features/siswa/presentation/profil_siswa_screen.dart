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
import 'widgets/siswa_form_dialog.dart';

/// Halaman Buku Prestasi & Profil Siswa TK (Landscape Smartboard)
class ProfilSiswaScreen extends ConsumerStatefulWidget {
  const ProfilSiswaScreen({super.key});

  @override
  ConsumerState<ProfilSiswaScreen> createState() => _ProfilSiswaScreenState();
}

class _ProfilSiswaScreenState extends ConsumerState<ProfilSiswaScreen> {
  String? _selectedSiswaId;

  SiswaModel? _resolveSelectedSiswa(List<SiswaModel> daftar, String? activeId) {
    if (daftar.isEmpty) {
      _selectedSiswaId = null;
      return null;
    }

    if (_selectedSiswaId != null) {
      for (final s in daftar) {
        if (s.id == _selectedSiswaId) return s;
      }
    }

    if (activeId != null) {
      for (final s in daftar) {
        if (s.id == activeId) {
          _selectedSiswaId = s.id;
          return s;
        }
      }
    }

    _selectedSiswaId = daftar.first.id;
    return daftar.first;
  }

  @override
  Widget build(BuildContext context) {
    final siswaState = ref.watch(siswaProvider);
    final daftar = siswaState.daftarSiswa;
    final activeId = siswaState.activeSiswaId;
    final selectedSiswa = _resolveSelectedSiswa(daftar, activeId);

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
                        // Kolom Kiri: Daftar Siswa & Tombol Tambah
                        Expanded(
                          flex: 42,
                          child: _buildDaftarSiswaPanel(
                            daftar,
                            selectedSiswa?.id,
                          ),
                        ),

                        SizedBox(width: context.sw(12)),

                        // Kolom Kanan: Lembar Detail Prestasi Murid / Empty State
                        Expanded(
                          flex: 58,
                          child: selectedSiswa == null
                              ? _buildEmptyDetailPanel()
                              : _buildDetailSiswaPanel(selectedSiswa, activeId),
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
        Expanded(
          child: Row(
            children: [
              Icon(
                Icons.assignment_ind_rounded,
                color: const Color(0xFF1E88E5),
                size: context.fs(20),
              ),
              SizedBox(width: context.sw(6)),
              Expanded(
                child: Text(
                  'Buku Prestasi & Profil Siswa TK',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.fredoka(
                    fontSize: context.fs(16.5),
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ),
            ],
          ),
        ),

        SizedBox(width: context.sw(8)),

        // Tombol Hapus Semua (jika ada murid)
        if (state.daftarSiswa.isNotEmpty) ...[
          OutlinedButton.icon(
            onPressed: _showConfirmHapusSemuaDialog,
            icon: const Icon(
              Icons.delete_sweep_rounded,
              color: Color(0xFFD32F2F),
              size: 16,
            ),
            label: Text(
              'Hapus Semua',
              style: GoogleFonts.nunito(
                fontSize: context.fs(10.5),
                fontWeight: FontWeight.w800,
                color: const Color(0xFFD32F2F),
              ),
            ),
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              side: const BorderSide(color: Color(0xFFEF9A9A), width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: context.sw(9),
                vertical: context.sh(5),
              ),
            ),
          ),
          SizedBox(width: context.sw(6)),
        ],

        // Total Bintang Seluruh Kelas
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.sw(11),
            vertical: context.sh(5),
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
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.stars_rounded, color: Color(0xFFFFB300), size: 18),
              SizedBox(width: context.sw(5)),
              Text(
                'Total Bintang Kelas: ${state.totalBintangKelas}',
                style: GoogleFonts.nunito(
                  fontSize: context.fs(11.5),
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

  // ─── Widget: Panel Kiri (Daftar Siswa & Tambah) ───────────────────
  Widget _buildDaftarSiswaPanel(List<SiswaModel> daftar, String? currentSelectedId) {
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
              Icon(
                Icons.child_care_rounded,
                size: context.fs(18),
                color: const Color(0xFF2E7D32),
              ),
              SizedBox(width: context.sw(6)),
              Expanded(
                child: Text(
                  'Daftar Murid (${daftar.length})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.nunito(
                    fontSize: context.fs(13),
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF2E7D32),
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _showTambahMuridDialog,
                icon: const Icon(Icons.person_add_rounded, size: 15),
                label: Text(
                  'Tambah',
                  style: GoogleFonts.nunito(
                    fontSize: context.fs(11),
                    fontWeight: FontWeight.w900,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0288D1),
                  foregroundColor: Colors.white,
                  elevation: 1,
                  padding: EdgeInsets.symmetric(
                    horizontal: context.sw(10),
                    vertical: context.sh(5),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: context.sh(8)),

          // Daftar Siswa atau Empty State
          Expanded(
            child: daftar.isEmpty
                ? Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: context.sw(10)),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.person_outline_rounded,
                            size: context.fs(40),
                            color: Colors.grey.shade400,
                          ),
                          SizedBox(height: context.sh(6)),
                          Text(
                            'Belum ada murid',
                            style: GoogleFonts.nunito(
                              fontSize: context.fs(13),
                              fontWeight: FontWeight.w900,
                              color: AppColors.textDark,
                            ),
                          ),
                          SizedBox(height: context.sh(2)),
                          Text(
                            'Tekan Tambah untuk mendaftarkan murid.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.nunito(
                              fontSize: context.fs(10.5),
                              fontWeight: FontWeight.w700,
                              color: AppColors.textMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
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
                                Row(
                                  children: [
                                    Container(
                                      width: context.sw(7),
                                      height: context.sw(7),
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF4CAF50),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    SizedBox(width: context.sw(4)),
                                    Text(
                                      'Sedang giliran main',
                                      style: GoogleFonts.nunito(
                                        fontSize: context.fs(9),
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF2E7D32),
                                      ),
                                    ),
                                  ],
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

  // ─── Widget: Panel Kanan Saat Data Murid Kosong ───────────────────
  Widget _buildEmptyDetailPanel() {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.sw(24),
        vertical: context.sh(18),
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
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(context.sw(18)),
                decoration: const BoxDecoration(
                  color: Color(0xFFE1F5FE),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.group_add_rounded,
                  size: context.fs(46),
                  color: const Color(0xFF0288D1),
                ),
              ),
              SizedBox(height: context.sh(12)),
              Text(
                'Data Murid Masih Kosong',
                textAlign: TextAlign.center,
                style: GoogleFonts.fredoka(
                  fontSize: context.fs(20),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              SizedBox(height: context.sh(4)),
              Text(
                'Tambahkan profil murid terlebih dahulu agar perolehan bintang dan lencana materi anak tersimpan rapi.',
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  fontSize: context.fs(12),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMedium,
                ),
              ),
              SizedBox(height: context.sh(14)),
              ElevatedButton.icon(
                onPressed: _showTambahMuridDialog,
                icon: const Icon(Icons.person_add_rounded, size: 20),
                label: Text(
                  'Tambah Murid Pertama',
                  style: GoogleFonts.nunito(
                    fontSize: context.fs(13),
                    fontWeight: FontWeight.w900,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(
                    horizontal: context.sw(18),
                    vertical: context.sh(10),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
            ],
          ),
        ),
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

              // Info Nama + Aksi Edit & Hapus
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      siswa.nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.nunito(
                        fontSize: context.fs(18),
                        fontWeight: FontWeight.w900,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: context.sh(4)),
                    Wrap(
                      spacing: context.sw(8),
                      runSpacing: context.sh(4),
                      children: [
                        _DetailActionChip(
                          icon: Icons.edit_rounded,
                          label: 'Edit Profil',
                          color: const Color(0xFF0288D1),
                          bgColor: const Color(0xFFE1F5FE),
                          onTap: () => _showEditMuridDialog(siswa),
                        ),
                        _DetailActionChip(
                          icon: Icons.delete_outline_rounded,
                          label: 'Hapus',
                          color: const Color(0xFFD32F2F),
                          bgColor: const Color(0xFFFFEBEE),
                          onTap: () => _showConfirmHapusSiswaDialog(siswa),
                        ),
                      ],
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
                          '${siswa.nama} terpilih sebagai pemain aktif!',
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

          // Banner Total Bintang Siswa + Reset Progres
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
              children: [
                const Icon(
                  Icons.workspace_premium_rounded,
                  color: Color(0xFFE65100),
                  size: 26,
                ),
                SizedBox(width: context.sw(8)),
                Expanded(
                  child: Text(
                    '${siswa.totalBintang} Bintang Prestasi Terkumpul!',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.nunito(
                      fontSize: context.fs(14),
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFFE65100),
                    ),
                  ),
                ),
                if (siswa.totalBintang > 0 || siswa.completedItems.isNotEmpty)
                  TextButton.icon(
                    onPressed: () => _showConfirmResetProgresDialog(siswa),
                    icon: const Icon(
                      Icons.restart_alt_rounded,
                      size: 16,
                      color: Color(0xFFE65100),
                    ),
                    label: Text(
                      'Reset Bintang',
                      style: GoogleFonts.nunito(
                        fontSize: context.fs(10.5),
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFFE65100),
                      ),
                    ),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.75),
                      padding: EdgeInsets.symmetric(
                        horizontal: context.sw(8),
                        vertical: context.sh(4),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          SizedBox(height: context.sh(12)),

          // Riwayat Lencana Materi
          Row(
            children: [
              Icon(
                Icons.workspace_premium_rounded,
                size: context.fs(16),
                color: const Color(0xFF2E7D32),
              ),
              SizedBox(width: context.sw(4)),
              Text(
                'Lencana Materi yang Selesai (${siswa.completedItems.length} Materi):',
                style: GoogleFonts.nunito(
                  fontSize: context.fs(12),
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF2E7D32),
                ),
              ),
            ],
          ),

          SizedBox(height: context.sh(6)),

          Expanded(
            child: siswa.completedItems.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.eco_rounded,
                          size: context.fs(36),
                          color: const Color(0xFF66BB6A),
                        ),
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
                      final thumbPath =
                          itemModel.itemAssetPath ?? itemModel.treeAssetPath;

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
                            if (thumbPath != null)
                              Image.asset(
                                thumbPath,
                                width: context.sw(24),
                                height: context.sw(24),
                                cacheWidth: 96,
                                fit: BoxFit.contain,
                              )
                            else
                              Icon(
                                Icons.check_circle_rounded,
                                size: context.fs(18),
                                color: const Color(0xFF2E7D32),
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
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '+$stars Bintang',
                                        style: GoogleFonts.nunito(
                                          fontSize: context.fs(9),
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFFE65100),
                                        ),
                                      ),
                                      SizedBox(width: context.sw(2)),
                                      Icon(
                                        Icons.star_rounded,
                                        size: context.fs(10),
                                        color: const Color(0xFFFFB300),
                                      ),
                                    ],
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

  // ─── Dialog: Tambah Murid Baru (Create) ───────────────────────────
  void _showTambahMuridDialog() {
    ref.read(audioServiceProvider).playSound(SoundType.tap);
    SiswaFormDialog.showCreate(
      context,
      onSubmit: (result) async {
        final created = await ref.read(siswaProvider.notifier).tambahSiswa(
              nama: result.nama,
              avatar: result.avatar,
              colorValue: result.colorValue,
            );
        if (created != null && mounted) {
          setState(() => _selectedSiswaId = created.id);
        }
      },
    );
  }

  // ─── Dialog: Edit Profil Murid (Update) ──────────────────────────
  void _showEditMuridDialog(SiswaModel siswa) {
    ref.read(audioServiceProvider).playSound(SoundType.tap);
    SiswaFormDialog.showEdit(
      context,
      siswa: siswa,
      onSubmit: (result) => ref.read(siswaProvider.notifier).updateProfilSiswa(
            siswa.id,
            namaBaru: result.nama,
            avatarBaru: result.avatar,
            colorBaru: result.colorValue,
          ),
    );
  }

  // ─── Dialog: Konfirmasi Hapus 1 Murid (Delete) ───────────────────
  void _showConfirmHapusSiswaDialog(SiswaModel siswa) {
    ref.read(audioServiceProvider).playSound(SoundType.tap);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Hapus Data Murid?',
          style: GoogleFonts.fredoka(
            fontWeight: FontWeight.w700,
            color: const Color(0xFFD32F2F),
          ),
        ),
        content: Text(
          'Data ${siswa.nama} beserta ${siswa.totalBintang} bintang dan progres materinya akan dihapus permanen.',
          style: GoogleFonts.nunito(fontWeight: FontWeight.w700),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Batal',
              style: GoogleFonts.nunito(fontWeight: FontWeight.w800),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await ref.read(siswaProvider.notifier).hapusSiswa(siswa.id);
              if (mounted) {
                setState(() {
                  if (_selectedSiswaId == siswa.id) {
                    _selectedSiswaId = null;
                  }
                });
              }
            },
            icon: const Icon(Icons.delete_rounded, size: 18),
            label: Text(
              'Ya, Hapus',
              style: GoogleFonts.nunito(fontWeight: FontWeight.w900),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF5350),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Dialog: Konfirmasi Reset Bintang 1 Murid ────────────────────
  void _showConfirmResetProgresDialog(SiswaModel siswa) {
    ref.read(audioServiceProvider).playSound(SoundType.tap);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Reset Bintang Murid?',
          style: GoogleFonts.fredoka(
            fontWeight: FontWeight.w700,
            color: const Color(0xFFE65100),
          ),
        ),
        content: Text(
          'Semua bintang dan lencana materi milik ${siswa.nama} akan dikembalikan ke 0.',
          style: GoogleFonts.nunito(fontWeight: FontWeight.w700),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Batal',
              style: GoogleFonts.nunito(fontWeight: FontWeight.w800),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await ref.read(siswaProvider.notifier).resetProgresSiswa(siswa.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF9800),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Reset',
              style: GoogleFonts.nunito(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Dialog: Konfirmasi Kosongkan Semua Murid ────────────────────
  void _showConfirmHapusSemuaDialog() {
    ref.read(audioServiceProvider).playSound(SoundType.tap);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Hapus Semua Data Murid?',
          style: GoogleFonts.fredoka(
            fontWeight: FontWeight.w700,
            color: const Color(0xFFD32F2F),
          ),
        ),
        content: Text(
          'Seluruh daftar murid dan bintang kelas akan dikosongkan. Tindakan ini tidak dapat dibatalkan.',
          style: GoogleFonts.nunito(fontWeight: FontWeight.w700),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Batal',
              style: GoogleFonts.nunito(fontWeight: FontWeight.w800),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await ref.read(siswaProvider.notifier).resetSemua();
              if (mounted) {
                setState(() => _selectedSiswaId = null);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF5350),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Ya, Kosongkan',
              style: GoogleFonts.nunito(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color bgColor;
  final VoidCallback onTap;

  const _DetailActionChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.sw(8),
            vertical: context.sh(3),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: color),
              SizedBox(width: context.sw(4)),
              Text(
                label,
                style: GoogleFonts.nunito(
                  fontSize: context.fs(10.5),
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
