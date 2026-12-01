import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/audio/audio_provider.dart';
import '../../../core/audio/sound_generator.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_sizes.dart';
import '../../../shared/widgets/settings_dialog.dart';
import '../../competitive/domain/competitive_provider.dart';

/// Screen Pemilihan Mode Calisgo — Floating Game Style
/// Icon mengambang tanpa card, responsif 100%, animasi bobbing game RPG.
class ModeSelectScreen extends ConsumerWidget {
  const ModeSelectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ─── 1. Background Langit Biru Cerah & Alam ───────────────────────
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF80D8FF), // Biru langit cerah atas
                  Color(0xFFB3E5FC), // Biru muda tengah
                  Color(0xFFE1F5FE), // Transisi lembut
                  Color(0xFFDCEDC8), // Bukit hijau muda
                  Color(0xFF81C784), // Rumput segar bawah
                ],
                stops: [0.0, 0.30, 0.60, 0.82, 1.0],
              ),
            ),
          ),

          // ─── 2. Dekorasi Awan & Bintang Latar (Non-interaktif) ─────────────
          _buildSceneDecoration(context),

          // ─── 3. Main Content: Header & 3 Menu Mengambang ──────────────────
          SafeArea(
            child: Column(
              children: [
                SizedBox(height: context.sh(8)),

                // Header Cloud "✨ Pilih Menu ✨"
                _buildHeaderTitle(context),

                SizedBox(height: context.sh(4)),

                // 3 Floating Game Items (Tanpa Card)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: context.sw(16)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // 1. Tematik
                        Expanded(
                          child: _FloatingMenuItem(
                            imageAsset: 'assets/images/menu_tematik.png',
                            title: 'Tematik',
                            subtitle: '4 Tema Petualangan',
                            accentColor: const Color(0xFF1B5E20),
                            glowColor: const Color(0xFF4CAF50),
                            buttonColor: const Color(0xFF43A047),
                            buttonShadow: const Color(0xFF1B5E20),
                            floatIndex: 0,
                            onTap: () {
                              ref.read(audioServiceProvider).playSound(SoundType.pop);
                              context.push('/tema');
                            },
                          ),
                        ),

                        SizedBox(width: context.sw(20)),

                        // 2. Calistung
                        Expanded(
                          child: _FloatingMenuItem(
                            imageAsset: 'assets/images/menu_calistung.png',
                            title: 'Calistung',
                            subtitle: 'Baca • Tulis • Hitung',
                            accentColor: const Color(0xFF0D47A1),
                            glowColor: const Color(0xFF29B6F6),
                            buttonColor: const Color(0xFF1E88E5),
                            buttonShadow: const Color(0xFF0D47A1),
                            floatIndex: 1,
                            onTap: () {
                              ref.read(audioServiceProvider).playSound(SoundType.pop);
                              context.push('/');
                            },
                          ),
                        ),

                        SizedBox(width: context.sw(20)),

                        // 3. Bermain Bersama
                        Expanded(
                          child: _FloatingMenuItem(
                            imageAsset: 'assets/images/menu_bermain.png',
                            title: 'Bermain Bersama',
                            subtitle: '2 Pemain (1 Layar)',
                            accentColor: const Color(0xFFBF360C),
                            glowColor: const Color(0xFFFF9800),
                            buttonColor: const Color(0xFFFB8C00),
                            buttonShadow: const Color(0xFFBF360C),
                            floatIndex: 2,
                            onTap: () {
                              ref.read(audioServiceProvider).playSound(SoundType.pop);
                              _showTeamNameDialog(context, ref);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: context.sh(8)),
              ],
            ),
          ),

          // ─── 4. Tombol Kembali di Pojok Kiri Atas ─────────────────────────
          _buildBackButton(context, ref),

          // ─── 5. Tombol Buku Siswa & Pengaturan di Pojok Kanan Atas ────────
          _buildTopRightActions(context, ref),
        ],
      ),
    );
  }

  /// Header pill "✨ Pilih Menu ✨"
  Widget _buildHeaderTitle(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.sw(28),
        vertical: context.sh(6),
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: const Color(0xFFFFB300),
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF8F00).withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
          const BoxShadow(
            color: Color(0xFFFFECB3),
            blurRadius: 0,
            offset: Offset(0, 3.5),
          ),
        ],
      ),
      child: Text(
        'Pilih Menu',
        style: GoogleFonts.fredoka(
          fontSize: context.fs(24),
          fontWeight: FontWeight.w700,
          color: AppColors.textDark,
          letterSpacing: 0.6,
        ),
      ),
    ).animate().fadeIn(duration: 350.ms).slideY(begin: -0.4, end: 0);
  }

  /// Dekorasi awan dan bintang di background (IgnorePointer agar tidak menghalangi sentuhan)
  Widget _buildSceneDecoration(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            Positioned(
              top: context.sh(14),
              left: context.sw(10),
              child: Opacity(
                opacity: 0.7,
                child: Icon(Icons.cloud_rounded, size: context.sw(85), color: Colors.white),
              ),
            ),
            Positioned(
              top: context.sh(25),
              right: context.sw(15),
              child: Opacity(
                opacity: 0.6,
                child: Icon(Icons.cloud_rounded, size: context.sw(70), color: Colors.white),
              ),
            ),
            Positioned(
              bottom: context.sh(16),
              left: context.sw(20),
              child: Icon(
                Icons.star_rounded,
                size: context.fs(20),
                color: const Color(0xFFFFD54F),
              ),
            ),
            Positioned(
              bottom: context.sh(20),
              right: context.sw(24),
              child: Opacity(
                opacity: 0.9,
                child: Icon(
                  Icons.star_rounded,
                  size: context.fs(16),
                  color: const Color(0xFFFFF176),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Tombol Back di Pojok Kiri Atas
  Widget _buildBackButton(BuildContext context, WidgetRef ref) {
    return Positioned(
      top: context.sh(12),
      left: context.sw(14),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          ref.read(audioServiceProvider).playSound(SoundType.tap);
          context.go('/landing');
        },
        child: Container(
          width: context.sh(46),
          height: context.sh(46),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFEF5350),
            border: Border.all(color: Colors.white, width: 2.4),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFC62828).withValues(alpha: 0.9),
                blurRadius: 0,
                offset: const Offset(0, 3.5),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            Icons.arrow_back_rounded,
            color: Colors.white,
            size: context.fs(24),
          ),
        ),
      ).animate().fadeIn(duration: 300.ms).scale(),
    );
  }

  /// Tombol Aksi di Pojok Kanan Atas
  Widget _buildTopRightActions(BuildContext context, WidgetRef ref) {
    return Positioned(
      top: context.sh(12),
      right: context.sw(14),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              ref.read(audioServiceProvider).playSound(SoundType.tap);
              context.push('/profil-siswa');
            },
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.sw(14),
                vertical: context.sh(6),
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFFFB300), width: 2.2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF8F00).withValues(alpha: 0.5),
                    blurRadius: 0,
                    offset: const Offset(0, 3.5),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 14),
                  SizedBox(width: context.sw(6)),
                  Text(
                    'Buku Siswa',
                    style: GoogleFonts.nunito(
                      fontSize: context.fs(13),
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFFE65100),
                    ),
                  ),
                ],
              ),
            ),
          ).animate().fadeIn(duration: 300.ms).scale(),

          SizedBox(width: context.sw(10)),

          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              ref.read(audioServiceProvider).playSound(SoundType.tap);
              SettingsDialog.show(context);
            },
            child: Container(
              width: context.sh(44),
              height: context.sh(44),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF29B6F6),
                border: Border.all(color: Colors.white, width: 2.2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0288D1).withValues(alpha: 0.9),
                    blurRadius: 0,
                    offset: const Offset(0, 3.5),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                Icons.settings_rounded,
                color: Colors.white,
                size: context.fs(22),
              ),
            ),
          ).animate().fadeIn(duration: 300.ms).scale(),
        ],
      ),
    );
  }

  /// Dialog Nama Tim Kompetisi
  void _showTeamNameDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => _TeamNameDialog(
        onStart: (blueName, redName) {
          ref.read(competitiveProvider.notifier).setTeamNames(blueName, redName);
          context.push('/competitive');
        },
      ),
    );
  }
}

class _TeamNameDialog extends StatefulWidget {
  final void Function(String blueName, String redName) onStart;

  const _TeamNameDialog({required this.onStart});

  @override
  State<_TeamNameDialog> createState() => _TeamNameDialogState();
}

class _TeamNameDialogState extends State<_TeamNameDialog> {
  late final TextEditingController _blueCtrl;
  late final TextEditingController _redCtrl;

  @override
  void initState() {
    super.initState();
    _blueCtrl = TextEditingController(text: 'Tim Biru');
    _redCtrl = TextEditingController(text: 'Tim Merah');
  }

  @override
  void dispose() {
    _blueCtrl.dispose();
    _redCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.white,
      child: SingleChildScrollView(
        child: Container(
          width: (context.screenWidth * 0.52).clamp(360.0, 480.0),
          padding: EdgeInsets.symmetric(
            horizontal: context.sw(20),
            vertical: context.sh(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.groups_rounded,
                    color: const Color(0xFFE65100),
                    size: context.fs(28),
                  ),
                  SizedBox(width: context.sw(8)),
                  Flexible(
                    child: Text(
                      'Bermain Bersama',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.fredoka(
                        fontSize: context.fs(22),
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: context.sh(4)),
              Text(
                'Siapkan nama 2 tim untuk bermain bergantian di satu layar!',
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  fontSize: context.fs(12),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMedium,
                ),
              ),
              SizedBox(height: context.sh(14)),
              _buildTeamField(
                context,
                _blueCtrl,
                'Tim Biru (Kiri)',
                const Color(0xFF1565C0),
                Icons.face_rounded,
              ),
              SizedBox(height: context.sh(10)),
              _buildTeamField(
                context,
                _redCtrl,
                'Tim Merah (Kanan)',
                const Color(0xFFC62828),
                Icons.face_3_rounded,
              ),
              SizedBox(height: context.sh(18)),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    final blue = _blueCtrl.text.trim().isEmpty
                        ? 'Tim Biru'
                        : _blueCtrl.text.trim();
                    final red = _redCtrl.text.trim().isEmpty
                        ? 'Tim Merah'
                        : _redCtrl.text.trim();
                    Navigator.pop(context);
                    widget.onStart(blue, red);
                  },
                  icon: const Icon(Icons.play_arrow_rounded, size: 24),
                  label: Text(
                    'Mulai Bermain!',
                    style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w900,
                      fontSize: context.fs(16),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE65100),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: context.sh(12)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 4,
                    shadowColor:
                        const Color(0xFFE65100).withValues(alpha: 0.5),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTeamField(
    BuildContext context,
    TextEditingController ctrl,
    String label,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.sw(12),
        vertical: context.sh(3),
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35), width: 2),
      ),
      child: TextField(
        controller: ctrl,
        style: GoogleFonts.nunito(
          fontSize: context.fs(14),
          fontWeight: FontWeight.w800,
          color: color,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.nunito(
            color: color.withValues(alpha: 0.8),
            fontWeight: FontWeight.w800,
            fontSize: context.fs(12),
          ),
          border: InputBorder.none,
          icon: Icon(icon, color: color, size: 20),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// _FloatingMenuItem — Item Game Mengambang (100% Responsif & Taktil)
// ═══════════════════════════════════════════════════════════════════════════════

class _FloatingMenuItem extends StatefulWidget {
  final String imageAsset;
  final String title;
  final String subtitle;
  final Color accentColor;
  final Color glowColor;
  final Color buttonColor;
  final Color buttonShadow;
  final int floatIndex;
  final VoidCallback onTap;

  const _FloatingMenuItem({
    required this.imageAsset,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.glowColor,
    required this.buttonColor,
    required this.buttonShadow,
    required this.floatIndex,
    required this.onTap,
  });

  @override
  State<_FloatingMenuItem> createState() => _FloatingMenuItemState();
}

class _FloatingMenuItemState extends State<_FloatingMenuItem>
    with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _pressController;
  late Animation<double> _pressAnim;

  @override
  void initState() {
    super.initState();

    // Bobbing mengambang naik-turun halus (1800ms)
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    // Animasi press tactile feedback
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 90),
    );
    _pressAnim = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _floatController.dispose();
    _pressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Phase offset untuk bobbing agar 3 item tidak bergerak seragam
    final phase = widget.floatIndex * (math.pi * 2 / 3);

    return GestureDetector(
      // HitTestBehavior.opaque menjamin SELURUH area Expanded bisa ditekan
      behavior: HitTestBehavior.opaque,
      onTap: () {
        // Menjamin navigasi PASTI dipanggil
        widget.onTap();
      },
      onTapDown: (_) => _pressController.forward(),
      onTapUp: (_) => _pressController.reverse(),
      onTapCancel: () => _pressController.reverse(),
      child: AnimatedBuilder(
        animation: Listenable.merge([_floatController, _pressAnim]),
        builder: (context, child) {
          // Hitung posisi bobbing sinusoidal (±6.0 px)
          final floatOffset = math.sin(_floatController.value * math.pi + phase) * 6.0;

          return Transform.translate(
            offset: Offset(0, floatOffset),
            child: Transform.scale(
              scale: _pressAnim.value,
              child: child,
            ),
          );
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ── 1. Floating 3D Medallion (Ukuran Besar & Proporsional) ─────────
            Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                // Ground shadow langsung pas di bawah medali
                Positioned(
                  bottom: -context.sh(4),
                  child: Container(
                    width: context.sh(125),
                    height: context.sh(15),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.20),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                        BoxShadow(
                          color: widget.glowColor.withValues(alpha: 0.35),
                          blurRadius: 22,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ),

                // Gambar Medali 3D Mengambang (Besar, Megah & Proporsional)
                SizedBox(
                  width: context.sh(195),
                  height: context.sh(195),
                  child: Image.asset(
                    widget.imageAsset,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ],
            ),

            SizedBox(height: context.sh(8)),

            // ── 2. Judul Game (Snug & Dekat di Bawah Medali) ──────────────────
            Text(
              widget.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: GoogleFonts.fredoka(
                fontSize: context.fs(22),
                fontWeight: FontWeight.w700,
                color: widget.accentColor,
                letterSpacing: 0.5,
                shadows: [
                  Shadow(
                    color: Colors.white.withValues(alpha: 0.95),
                    blurRadius: 4,
                    offset: const Offset(0, 1.5),
                  ),
                  Shadow(
                    color: widget.glowColor.withValues(alpha: 0.6),
                    blurRadius: 10,
                  ),
                ],
              ),
            ),

            SizedBox(height: context.sh(4)),

            // ── 3. Subtitle Pill ──────────────────────────────────────────
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.sw(12),
                vertical: context.sh(3),
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: widget.accentColor.withValues(alpha: 0.25),
                  width: 1,
                ),
              ),
              child: Text(
                widget.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  fontSize: context.fs(12),
                  fontWeight: FontWeight.w800,
                  color: widget.accentColor,
                ),
              ),
            ),

            SizedBox(height: context.sh(8)),

            // ── 4. Tactile 3D Action Pill Button ─────────────────────────────
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.sw(28),
                vertical: context.sh(7),
              ),
              decoration: BoxDecoration(
                color: widget.buttonColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.4),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: widget.buttonShadow,
                    blurRadius: 0,
                    offset: const Offset(0, 3.5),
                  ),
                  BoxShadow(
                    color: widget.buttonColor.withValues(alpha: 0.45),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Pilih',
                    style: GoogleFonts.nunito(
                      fontSize: context.fs(14),
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 0.3,
                    ),
                  ),
                  SizedBox(width: context.sw(5)),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: context.fs(15),
                    color: Colors.white,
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
