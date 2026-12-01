import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/audio/audio_provider.dart';
import '../../../core/audio/sound_generator.dart';
import '../../../core/audio/tts_provider.dart';
import '../../../core/utils/app_sizes.dart';
import '../../../shared/widgets/settings_dialog.dart';

/// Screen Landing Calisgo — 3D Pixar Clay Animated Menu Utama
/// Menghadirkan karakter 3D Chibi, tombol taktil 3D, dan lanskap alam cerah.
class LandingScreen extends ConsumerStatefulWidget {
  const LandingScreen({super.key});

  @override
  ConsumerState<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends ConsumerState<LandingScreen>
    with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _btnPulseController;
  late AnimationController _pressController;
  late Animation<double> _pressAnim;

  @override
  void initState() {
    super.initState();

    // Bobbing mengambang santai untuk karakter
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    // Pulse cahaya tombol main
    _btnPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    // Animasi haptic press feedback
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 90),
    );
    _pressAnim = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeInOut),
    );

    // Jalankan backsound
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(audioServiceProvider).startBgm();
    });
  }

  @override
  void dispose() {
    _floatController.dispose();
    _btnPulseController.dispose();
    _pressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = context.screenSize;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && mounted) {
          _showExitDialog(context);
        }
      },
      child: Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ─── 1. Background Lanskap 3D Alam Cerah ──────────────────────────
          Image.asset(
            'assets/images/landing_bg.png',
            fit: BoxFit.cover,
          ),

          // ─── 2. Bintang & Awan Dekorasi Latar (Non-interaktif) ────────────
          _buildDecorations(size),

          // ─── 3. Karakter 3D Chibi Perempuan (Kiri) ────────────────────────
          _buildGirlCharacter(size),

          // ─── 4. Karakter 3D Chibi Laki-laki (Kanan) ───────────────────────
          _buildBoyCharacter(size),

          // ─── 5. Konten Tengah: Logo, Judul & Tombol Main ──────────────────
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: context.sh(12)),

                // Judul CALISGO 3D
                _buildCalisgoTitle(context),

                SizedBox(height: context.sh(6)),

                // Subtitle Kapsul Bersih
                _buildSubtitle(context),

                SizedBox(height: context.sh(16)),

                // Tombol Main Taktil 3D Emas
                _buildPlayButton(context),
              ],
            ),
          ),

          // ─── 6. Tombol Aksi di Sudut Layar ────────────────────────────────
          _buildCornerButtons(context),
        ],
      ),
      ),
    );
  }

  // ─── Bintang Latar Berkelap-Kelip (Vector Icon Bebas Emoji) ───────────────
  Widget _buildDecorations(Size size) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: size.height * 0.08,
            left: size.width * 0.38,
            child: Icon(
              Icons.star_rounded,
              size: context.fs(22),
              color: const Color(0xFFFFD54F),
            )
                .animate(delay: 200.ms, onPlay: (c) => c.repeat(reverse: true))
                .fadeIn()
                .moveY(begin: 0, end: -6, duration: 1400.ms),
          ),
          Positioned(
            top: size.height * 0.12,
            right: size.width * 0.38,
            child: Icon(
              Icons.star_rounded,
              size: context.fs(18),
              color: const Color(0xFFFFF176),
            )
                .animate(delay: 500.ms, onPlay: (c) => c.repeat(reverse: true))
                .fadeIn()
                .moveY(begin: 0, end: -5, duration: 1200.ms),
          ),
        ],
      ),
    );
  }

  // ─── Karakter 3D Chibi Anak Perempuan (Kiri) ──────────────────────────────
  Widget _buildGirlCharacter(Size size) {
    return Positioned(
      bottom: size.height * 0.04,
      left: size.width * 0.04,
      child: AnimatedBuilder(
        animation: _floatController,
        builder: (_, child) => Transform.translate(
          offset: Offset(0, -6 * _floatController.value),
          child: child,
        ),
        child: Stack(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none,
          children: [
            // Ground shadow lembut pas tepat di bawah sepatu
            Positioned(
              bottom: 4,
              child: Container(
                width: context.sw(120),
                height: context.sh(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.22),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: size.height * 0.73,
              child: Image.asset(
                'assets/images/char_girl.png',
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            ),
          ],
        )
            .animate(delay: 250.ms)
            .fadeIn(duration: 650.ms)
            .slideX(begin: -0.4, end: 0, curve: Curves.easeOutCubic),
      ),
    );
  }

  // ─── Karakter 3D Chibi Anak Laki-Laki (Kanan) ─────────────────────────────
  Widget _buildBoyCharacter(Size size) {
    return Positioned(
      bottom: size.height * 0.04,
      right: size.width * 0.04,
      child: AnimatedBuilder(
        animation: _floatController,
        builder: (_, child) => Transform.translate(
          offset: Offset(0, -6 * (1 - _floatController.value)),
          child: child,
        ),
        child: Stack(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none,
          children: [
            // Ground shadow lembut pas tepat di bawah sepatu
            Positioned(
              bottom: 4,
              child: Container(
                width: context.sw(120),
                height: context.sh(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.22),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: size.height * 0.73,
              child: Image.asset(
                'assets/images/char_boy.png',
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            ),
          ],
        )
            .animate(delay: 350.ms)
            .fadeIn(duration: 650.ms)
            .slideX(begin: 0.4, end: 0, curve: Curves.easeOutCubic),
      ),
    );
  }

  // ─── Judul CALISGO 3D Tebal & Ceria (Fredoka w800) ────────────────────────
  Widget _buildCalisgoTitle(BuildContext context) {
    const letters = [
      ('C', Color(0xFFEF5350)),
      ('A', Color(0xFFFF9800)),
      ('L', Color(0xFFFFD54F)),
      ('I', Color(0xFF66BB6A)),
      ('S', Color(0xFF29B6F6)),
      ('G', Color(0xFFAB47BC)),
      ('O', Color(0xFFEC407A)),
    ];
    final fs = context.fs(50);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: letters.asMap().entries.map((e) {
        return Text(
          e.value.$1,
          style: GoogleFonts.fredoka(
            fontSize: fs,
            fontWeight: FontWeight.w800,
            color: e.value.$2,
            height: 1,
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 5,
                offset: const Offset(2, 3),
              ),
              Shadow(
                color: e.value.$2.withValues(alpha: 0.55),
                blurRadius: 12,
              ),
            ],
          ),
        )
            .animate(delay: Duration(milliseconds: 200 + e.key * 50))
            .fadeIn(duration: 300.ms)
            .slideY(begin: -0.5, end: 0, curve: Curves.easeOutBack);
      }).toList(),
    );
  }

  // ─── Subtitle Kapsul Elegan ───────────────────────────────────────────────
  Widget _buildSubtitle(BuildContext context) {
    final maxPillWidth = context.screenSize.width * 0.42;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxPillWidth),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.sw(16),
          vertical: context.sh(5),
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'Membaca \u2022 Menulis \u2022 Berhitung \u2022 Mewarnai',
            maxLines: 1,
            style: GoogleFonts.nunito(
              fontSize: context.fs(13),
              color: const Color(0xFF2E7D32),
              fontWeight: FontWeight.w900,
              letterSpacing: 0.4,
            ),
          ),
        ),
      ),
    ).animate(delay: 500.ms).fadeIn(duration: 400.ms);
  }

  // ─── Tombol Main Taktil 3D Emas (Mulai Bermain) ───────────────────────────
  Widget _buildPlayButton(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _pressController.forward(),
      onTapUp: (_) => _pressController.reverse(),
      onTapCancel: () => _pressController.reverse(),
      onTap: () {
        ref.read(audioServiceProvider).playSound(SoundType.pop);
        context.go('/mode-select');
      },
      child: AnimatedBuilder(
        animation: Listenable.merge([_btnPulseController, _pressAnim]),
        builder: (_, child) {
          final glow = 14.0 + _btnPulseController.value * 18;
          final pulseScale = 1.0 + _btnPulseController.value * 0.04;
          return Transform.scale(
            scale: pulseScale * _pressAnim.value,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF8F00).withValues(alpha: 0.65),
                    blurRadius: glow,
                    spreadRadius: 3,
                  ),
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.4),
                    blurRadius: glow * 0.5,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: child,
            ),
          );
        },
        child: Container(
          width: context.sw(88),
          height: context.sw(88),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(
              colors: [Color(0xFFFFF9C4), Color(0xFFFFB300), Color(0xFFF57C00)],
              center: Alignment(-0.3, -0.3),
            ),
            border: Border.all(
              color: Colors.white,
              width: 3.5,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFBF360C).withValues(alpha: 0.9),
                blurRadius: 0,
                offset: const Offset(0, 4.5),
              ),
            ],
          ),
          child: Icon(
            Icons.play_arrow_rounded,
            color: Colors.white,
            size: context.sw(52),
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 4,
                offset: const Offset(1, 2),
              ),
            ],
          ),
        ),
      ),
    ).animate(delay: 650.ms).fadeIn().scale(curve: Curves.elasticOut);
  }

  // ─── Tombol-Tombol Sudut Layar (3D Tactile Buttons) ───────────────────────
  Widget _buildCornerButtons(BuildContext context) {
    return Stack(
      children: [
        // Tombol Pengaturan (Kiri Atas)
        Positioned(
          top: context.sh(14),
          left: context.sw(14),
          child: _Tactile3DCircleButton(
            icon: Icons.settings_rounded,
            color: const Color(0xFF29B6F6),
            shadowColor: const Color(0xFF0288D1),
            size: context.sh(44),
            onTap: () {
              ref.read(audioServiceProvider).playSound(SoundType.tap);
              SettingsDialog.show(context);
            },
          ).animate(delay: 800.ms).fadeIn().scale(),
        ),

        // Tombol Suara (Kiri Atas - Baris Kedua)
        Positioned(
          top: context.sh(66),
          left: context.sw(14),
          child: Consumer(
            builder: (context, ref, _) {
              final isMuted = ref.watch(audioSettingsProvider).isMuted;
              return _Tactile3DCircleButton(
                icon: isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                color: isMuted ? const Color(0xFF9E9E9E) : const Color(0xFFFB8C00),
                shadowColor: isMuted ? const Color(0xFF616161) : const Color(0xFFE65100),
                size: context.sh(44),
                onTap: () {
                  ref.read(audioServiceProvider).playSound(SoundType.tap);
                  ref.read(audioSettingsProvider.notifier).toggleMute();
                },
              );
            },
          ).animate(delay: 900.ms).fadeIn().scale(),
        ),

        // Tombol Keluar (Kanan Atas)
        Positioned(
          top: context.sh(14),
          right: context.sw(14),
          child: _Tactile3DCircleButton(
            icon: Icons.close_rounded,
            color: const Color(0xFFEF5350),
            shadowColor: const Color(0xFFC62828),
            size: context.sh(44),
            onTap: () {
              ref.read(audioServiceProvider).playSound(SoundType.tap);
              _showExitDialog(context);
            },
          ).animate(delay: 800.ms).fadeIn().scale(),
        ),
      ],
    );
  }

  /// Dialog Konfirmasi Keluar (Bebas Emoji, Font Ramah Anak)
  void _showExitDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        title: Text(
          'Keluar Aplikasi',
          textAlign: TextAlign.center,
          style: GoogleFonts.fredoka(
            fontWeight: FontWeight.w700,
            fontSize: context.fs(22),
            color: const Color(0xFF212121),
          ),
        ),
        content: Text(
          'Apakah kamu yakin ingin keluar dari Calisgo?',
          textAlign: TextAlign.center,
          style: GoogleFonts.nunito(
            fontWeight: FontWeight.w700,
            fontSize: context.fs(15),
            color: const Color(0xFF555555),
          ),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFF29B6F6), width: 2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              padding: EdgeInsets.symmetric(horizontal: context.sw(20), vertical: context.sh(10)),
            ),
            child: Text(
              'Tidak',
              style: GoogleFonts.nunito(
                fontWeight: FontWeight.w900,
                fontSize: context.fs(14),
                color: const Color(0xFF0288D1),
              ),
            ),
          ),
          SizedBox(width: context.sw(10)),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await ref.read(audioServiceProvider).stopAll();
              await ref.read(ttsServiceProvider).stop();
              await SystemNavigator.pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF5350),
              foregroundColor: Colors.white,
              elevation: 3,
              shadowColor: const Color(0xFFC62828).withValues(alpha: 0.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              padding: EdgeInsets.symmetric(horizontal: context.sw(20), vertical: context.sh(10)),
            ),
            child: Text(
              'Ya, Keluar',
              style: GoogleFonts.nunito(
                fontWeight: FontWeight.w900,
                fontSize: context.fs(14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Reusable 3D Tactile Circle Button ────────────────────────────────────────
class _Tactile3DCircleButton extends StatefulWidget {
  final IconData icon;
  final Color color;
  final Color shadowColor;
  final double size;
  final VoidCallback onTap;

  const _Tactile3DCircleButton({
    required this.icon,
    required this.color,
    required this.shadowColor,
    required this.size,
    required this.onTap,
  });

  @override
  State<_Tactile3DCircleButton> createState() => _Tactile3DCircleButtonState();
}

class _Tactile3DCircleButtonState extends State<_Tactile3DCircleButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 90));
    _scale = Tween<double>(begin: 1.0, end: 0.90).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) => _ctrl.reverse(),
      onTapCancel: () => _ctrl.reverse(),
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (_, child) => Transform.scale(
          scale: _scale.value,
          child: child,
        ),
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color,
            border: Border.all(color: Colors.white, width: 2.2),
            boxShadow: [
              BoxShadow(
                color: widget.shadowColor.withValues(alpha: 0.9),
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
            widget.icon,
            color: Colors.white,
            size: widget.size * 0.52,
          ),
        ),
      ),
    );
  }
}
