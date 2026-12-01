import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/utils/app_sizes.dart';

/// Screen Splash Calisgo — 3D Pixar Clay Animated Intro
/// Mengusung 3D App Logo, Karakter 3D Chibi, dan Lanskap Alam 3D tanpa emoji.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _glowController;
  late Animation<double> _glowAnim;
  late Animation<double> _logoScale;

  @override
  void initState() {
    super.initState();

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _glowAnim = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _logoScale = CurvedAnimation(
      parent: _logoController,
      curve: Curves.elasticOut,
    );
    _logoController.forward();

    // Navigasi ke landing setelah 2.6 detik
    Future.delayed(const Duration(milliseconds: 2600), () {
      if (mounted) context.go('/landing');
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = context.screenSize;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ─── 1. Background Lanskap 3D Alam Cerah ──────────────────────────
          Image.asset(
            'assets/images/landing_bg.png',
            fit: BoxFit.cover,
          ),

          // ─── 2. Overlay Lembut untuk Kontras UI ────────────────────────────
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.12),
                  Colors.black.withValues(alpha: 0.28),
                ],
              ),
            ),
          ),

          // ─── 3. Karakter 3D Chibi (Kiri: Anak Perempuan) ──────────────────
          Positioned(
            left: -context.sw(10),
            bottom: -context.sh(15),
            child: Image.asset(
              'assets/images/char_girl.png',
              height: context.sh(340),
              fit: BoxFit.contain,
            )
                .animate(delay: 300.ms)
                .fadeIn(duration: 700.ms)
                .slideX(begin: -0.25, end: 0, curve: Curves.easeOutCubic),
          ),

          // ─── 4. Karakter 3D Chibi (Kanan: Anak Laki-laki) ─────────────────
          Positioned(
            right: -context.sw(10),
            bottom: -context.sh(15),
            child: Image.asset(
              'assets/images/char_boy.png',
              height: context.sh(340),
              fit: BoxFit.contain,
            )
                .animate(delay: 400.ms)
                .fadeIn(duration: 700.ms)
                .slideX(begin: 0.25, end: 0, curve: Curves.easeOutCubic),
          ),

          // ─── 5. Dekorasi Bintang Bercahaya (Vector Icon, Tanpa Emoji) ─────
          ..._buildSparkles(size),

          // ─── 6. Konten Utama (3D Logo, Judul CALISGO, Loading Bar) ────────
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 3D App Logo dengan Golden Aura Glow
                ScaleTransition(
                  scale: _logoScale,
                  child: _buildLogo(context),
                ),

                SizedBox(height: context.sh(18)),

                // Judul CALISGO 3D Font
                _buildCalisgoTitle(context),

                SizedBox(height: context.sh(6)),

                // Subtitle
                Text(
                  'Belajar Sambil Bermain!',
                  style: GoogleFonts.nunito(
                    fontSize: context.fs(16),
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    shadows: [
                      Shadow(
                        color: Colors.black.withValues(alpha: 0.45),
                        blurRadius: 6,
                        offset: const Offset(1, 2),
                      ),
                    ],
                  ),
                )
                    .animate(delay: 600.ms)
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.3, end: 0),

                SizedBox(height: context.sh(22)),

                // Loading Indicator
                _buildLoadingBar(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Logo 3D dengan Efek Glow Emas
  Widget _buildLogo(BuildContext context) {
    return AnimatedBuilder(
      animation: _glowAnim,
      builder: (_, child) => Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(context.sw(28)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFFD700).withValues(alpha: 0.6 * _glowAnim.value),
              blurRadius: 40,
              spreadRadius: 8,
            ),
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.35 * _glowAnim.value),
              blurRadius: 20,
              spreadRadius: 3,
            ),
          ],
        ),
        child: child,
      ),
      child: Container(
        width: context.sw(120),
        height: context.sw(120),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(context.sw(28)),
          border: Border.all(
            color: Colors.white,
            width: 3.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(context.sw(24)),
          child: Image.asset(
            'assets/images/app_logo.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }

  /// Judul CALISGO Warna-Warni Berkarakter 3D (Fredoka w800)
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
    final fs = context.fs(48);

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
                color: Colors.black.withValues(alpha: 0.4),
                blurRadius: 5,
                offset: const Offset(2, 3),
              ),
              Shadow(
                color: e.value.$2.withValues(alpha: 0.6),
                blurRadius: 12,
              ),
            ],
          ),
        )
            .animate(delay: Duration(milliseconds: 300 + e.key * 60))
            .fadeIn(duration: 300.ms)
            .slideY(begin: -0.5, end: 0, curve: Curves.easeOutBack);
      }).toList(),
    );
  }

  /// Indikator Memuat Modern
  Widget _buildLoadingBar(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: context.sw(190),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              backgroundColor: Colors.white.withValues(alpha: 0.3),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 6,
            ),
          ),
        ).animate(delay: 800.ms).fadeIn(),
        SizedBox(height: context.sh(6)),
        Text(
          'Memuat...',
          style: GoogleFonts.nunito(
            fontSize: context.fs(12.5),
            color: Colors.white.withValues(alpha: 0.85),
            fontWeight: FontWeight.w700,
          ),
        ).animate(delay: 800.ms).fadeIn(),
      ],
    );
  }

  /// Bintang Latar Berkelap-kelip (Menggunakan Vector Icon, Bebas Emoji)
  List<Widget> _buildSparkles(Size size) {
    final sparkles = [
      _SparkleData(top: 0.08, left: 0.08, size: 24, delay: 200),
      _SparkleData(top: 0.12, right: 0.10, size: 20, delay: 500),
      _SparkleData(top: 0.75, left: 0.12, size: 16, delay: 300),
      _SparkleData(top: 0.80, right: 0.08, size: 22, delay: 700),
      _SparkleData(top: 0.35, left: 0.04, size: 15, delay: 900),
      _SparkleData(top: 0.50, right: 0.05, size: 18, delay: 100),
    ];

    return sparkles.map((s) {
      return Positioned(
        top: s.top != null ? size.height * s.top! : null,
        left: s.left != null ? size.width * s.left! : null,
        right: s.right != null ? size.width * s.right! : null,
        child: Icon(
          Icons.star_rounded,
          color: const Color(0xFFFFD54F),
          size: s.size.toDouble(),
        )
            .animate(
              delay: Duration(milliseconds: s.delay),
              onPlay: (c) => c.repeat(reverse: true),
            )
            .fadeIn(duration: 600.ms)
            .scale(
              begin: const Offset(0.6, 0.6),
              end: const Offset(1.15, 1.15),
              duration: 1200.ms,
              curve: Curves.easeInOut,
            ),
      );
    }).toList();
  }
}

class _SparkleData {
  final double? top, left, right;
  final int size, delay;
  const _SparkleData({
    this.top,
    this.left,
    this.right,
    required this.size,
    required this.delay,
  });
}
