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

/// Screen Pemilihan Tema Pembelajaran TK Calisgo — Floating Game Style
/// Selaras 100% dengan ModeSelectScreen dan HomeScreen:
/// Menggunakan floating 3D medallion tanpa card, animasi bobbing RPG, dan background pemandangan cerah.
class TemaSelectScreen extends ConsumerWidget {
  const TemaSelectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ─── 1. Background Langit Biru Cerah & Bukit Alam ───────────────────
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

          // ─── 3. Main Content: Header & 4 Tema Mengambang ────────────────────
          SafeArea(
            child: Column(
              children: [
                SizedBox(height: context.sh(8)),

                // Header Pill "Pilih Tema Petualangan"
                _buildHeaderTitle(context),

                SizedBox(height: context.sh(4)),

                // 4 Floating Game Items (Tanpa Kotak/Card)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: context.sw(14)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // 1. Diriku Sendiri
                        Expanded(
                          child: _FloatingTemaItem(
                            imageAsset: 'assets/images/tema_diriku.png',
                            title: 'Diriku Sendiri',
                            subtitle: '8 Bagian Tubuh',
                            accentColor: const Color(0xFFC62828),
                            glowColor: const Color(0xFFEF5350),
                            buttonColor: const Color(0xFFE53935),
                            buttonShadow: const Color(0xFFB71C1C),
                            floatIndex: 0,
                            onTap: () {
                              ref.read(audioServiceProvider).playSound(SoundType.pop);
                              context.push('/tema/diriku');
                            },
                          ),
                        ),

                        SizedBox(width: context.sw(12)),

                        // 2. Lingkunganku
                        Expanded(
                          child: _FloatingTemaItem(
                            imageAsset: 'assets/images/tema_lingkungan.png',
                            title: 'Lingkunganku',
                            subtitle: '6 Benda Kelas',
                            accentColor: const Color(0xFF0D47A1),
                            glowColor: const Color(0xFF29B6F6),
                            buttonColor: const Color(0xFF1E88E5),
                            buttonShadow: const Color(0xFF0D47A1),
                            floatIndex: 1,
                            onTap: () {
                              ref.read(audioServiceProvider).playSound(SoundType.pop);
                              context.push('/tema/lingkunganku');
                            },
                          ),
                        ),

                        SizedBox(width: context.sw(12)),

                        // 3. Binatang
                        Expanded(
                          child: _FloatingTemaItem(
                            imageAsset: 'assets/images/tema_binatang.png',
                            title: 'Binatang',
                            subtitle: '6 Satwa Lucu',
                            accentColor: const Color(0xFFBF360C),
                            glowColor: const Color(0xFFFF9800),
                            buttonColor: const Color(0xFFFB8C00),
                            buttonShadow: const Color(0xFFBF360C),
                            floatIndex: 2,
                            onTap: () {
                              ref.read(audioServiceProvider).playSound(SoundType.pop);
                              context.push('/tema/binatang');
                            },
                          ),
                        ),

                        SizedBox(width: context.sw(12)),

                        // 4. Tumbuhan
                        Expanded(
                          child: _FloatingTemaItem(
                            imageAsset: 'assets/images/tema_tumbuhan.png',
                            title: 'Tumbuhan',
                            subtitle: '6 Pohon Buah',
                            accentColor: const Color(0xFF1B5E20),
                            glowColor: const Color(0xFF4CAF50),
                            buttonColor: const Color(0xFF43A047),
                            buttonShadow: const Color(0xFF1B5E20),
                            floatIndex: 3,
                            onTap: () {
                              ref.read(audioServiceProvider).playSound(SoundType.pop);
                              context.push('/tema/tumbuhan');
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

  /// Header pill "Pilih Tema Petualangan"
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
        'Pilih Tema Petualangan',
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
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/mode-select');
          }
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

  /// Tombol Buku Siswa & Pengaturan di Pojok Kanan Atas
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
}

// ═══════════════════════════════════════════════════════════════════════════════
// _FloatingTemaItem — Item Tema Petualangan Mengambang (100% Responsif & Taktil)
// ═══════════════════════════════════════════════════════════════════════════════

class _FloatingTemaItem extends StatefulWidget {
  final String imageAsset;
  final String title;
  final String subtitle;
  final Color accentColor;
  final Color glowColor;
  final Color buttonColor;
  final Color buttonShadow;
  final int floatIndex;
  final VoidCallback onTap;

  const _FloatingTemaItem({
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
  State<_FloatingTemaItem> createState() => _FloatingTemaItemState();
}

class _FloatingTemaItemState extends State<_FloatingTemaItem>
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
    // Phase offset untuk bobbing agar 4 item tidak bergerak seragam
    final phase = widget.floatIndex * (math.pi * 2 / 4);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: (_) => _pressController.forward(),
      onTapUp: (_) => _pressController.reverse(),
      onTapCancel: () => _pressController.reverse(),
      child: AnimatedBuilder(
        animation: Listenable.merge([_floatController, _pressAnim]),
        builder: (context, child) {
          // Hitung posisi bobbing sinusoidal (±5.5 px)
          final floatOffset = math.sin(_floatController.value * math.pi + phase) * 5.5;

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
            // ── 1. Floating 3D Artwork dengan Ground Shadow ────────────────────
            Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                // Ground shadow langsung pas di bawah objek 3D
                Positioned(
                  bottom: -context.sh(3),
                  child: Container(
                    width: context.sh(105),
                    height: context.sh(12),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.18),
                          blurRadius: 14,
                          spreadRadius: 2,
                        ),
                        BoxShadow(
                          color: widget.glowColor.withValues(alpha: 0.30),
                          blurRadius: 18,
                          spreadRadius: 3,
                        ),
                      ],
                    ),
                  ),
                ),

                // Gambar Karakter / Objek 3D Mengambang
                SizedBox(
                  width: context.sh(160),
                  height: context.sh(160),
                  child: Image.asset(
                    widget.imageAsset,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ],
            ),

            SizedBox(height: context.sh(6)),

            // ── 2. Judul Tema (Snug & Jelas) ──────────────────────────────────
            Text(
              widget.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: GoogleFonts.fredoka(
                fontSize: context.fs(20),
                fontWeight: FontWeight.w700,
                color: widget.accentColor,
                letterSpacing: 0.4,
                shadows: [
                  Shadow(
                    color: Colors.white.withValues(alpha: 0.95),
                    blurRadius: 4,
                    offset: const Offset(0, 1.5),
                  ),
                  Shadow(
                    color: widget.glowColor.withValues(alpha: 0.5),
                    blurRadius: 8,
                  ),
                ],
              ),
            ),

            SizedBox(height: context.sh(4)),

            // ── 3. Subtitle Pill ──────────────────────────────────────────────
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.sw(10),
                vertical: context.sh(3),
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.88),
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
                  fontSize: context.fs(11),
                  fontWeight: FontWeight.w800,
                  color: widget.accentColor,
                ),
              ),
            ),

            SizedBox(height: context.sh(6)),

            // ── 4. Tactile 3D Action Pill Button ("Pilih →") ──────────────────
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.sw(22),
                vertical: context.sh(6),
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
              child: Text(
                'Pilih \u2192',
                maxLines: 1,
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  fontSize: context.fs(13),
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
