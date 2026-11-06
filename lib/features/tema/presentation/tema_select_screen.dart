import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_sizes.dart';
import 'widgets/playful_ui_kit.dart';

class TemaSelectScreen extends StatelessWidget {
  const TemaSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Playful Natural Scenery Background
          Positioned.fill(
            child: PlayfulBackgroundScenery(
              skyColors: const [
                Color(0xFFFFF8E1), // Warm Light Morning Sky
                Color(0xFFFFFDF7), // Neutral Soft Cream
                Color(0xFFF1F8E9), // Gentle Meadow
              ],
              hillColor1: const Color(0xFFFFE082),
              hillColor2: const Color(0xFFC8E6C9),
              child: const SizedBox.shrink(),
            ),
          ),

          // Main Content
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.sw(18),
                vertical: context.sh(10),
              ),
              child: Column(
                children: [
                  SizedBox(height: context.sh(6)),

                  // Header Title
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.sw(24),
                      vertical: context.sh(8),
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          'assets/tema/lingkungan/items/item_tas.png',
                          width: context.fs(26),
                          height: context.fs(26),
                          fit: BoxFit.contain,
                        ),
                        SizedBox(width: context.sw(8)),
                        Text(
                          'Pilih Tema Pembelajaran TK',
                          style: GoogleFonts.fredoka(
                            fontSize: context.fs(22),
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                        SizedBox(width: context.sw(8)),
                        const Icon(Icons.auto_awesome_rounded, color: Colors.amber, size: 22),
                      ],
                    ),
                  ).animate().fadeIn().slideY(begin: -0.3, end: 0),

                  SizedBox(height: context.sh(14)),

                  // 4 Theme Cards (Full row landscape)
                  Expanded(
                    child: Row(
                      children: [
                        // 1. Tema "Diriku Sendiri"
                        Expanded(
                          child: _TemaCard(
                            imageAsset: 'assets/images/tema_diriku.png',
                            emoji: '👧',
                            title: 'Diriku Sendiri',
                            subtitle:
                                'Pengenalan Anggota Tubuh, Pakaian & Identitas',
                            statusText: '8 Anggota Tubuh',
                            statusColor: const Color(0xFFD84315),
                            gradientColors: const [
                              Color(0xFFFF7043),
                              Color(0xFFE64A19),
                            ],
                            shadowColor: const Color(0xFFBF360C),
                            onTap: () => context.push('/tema/diriku'),
                          )
                              .animate(delay: 100.ms)
                              .fadeIn()
                              .slideX(begin: -0.2, end: 0),
                        ),

                        SizedBox(width: context.sw(12)),

                        // 2. Tema "Lingkunganku"
                        Expanded(
                          child: _TemaCard(
                            imageAsset: 'assets/images/tema_lingkungan.png',
                            emoji: '🏫',
                            title: 'Lingkunganku',
                            subtitle:
                                'Benda-benda di Sekitar Rumah & Sekolah',
                            statusText: '8 Benda Sekitar',
                            statusColor: const Color(0xFFE65100),
                            gradientColors: const [
                              Color(0xFFFFA726),
                              Color(0xFFFB8C00),
                            ],
                            shadowColor: const Color(0xFFE65100),
                            onTap: () => context.push('/tema/lingkunganku'),
                          )
                              .animate(delay: 200.ms)
                              .fadeIn()
                              .slideY(begin: 0.2, end: 0),
                        ),

                        SizedBox(width: context.sw(12)),

                        // 3. Tema "Binatang"
                        Expanded(
                          child: _TemaCard(
                            imageAsset: 'assets/images/tema_binatang.png',
                            emoji: '🦁',
                            title: 'Binatang',
                            subtitle:
                                'Ragam Satwa Darat, Air, dan Udara',
                            statusText: '10 Satwa Lucu',
                            statusColor: const Color(0xFFE65100),
                            gradientColors: const [
                              Color(0xFFFFB74D),
                              Color(0xFFF57C00),
                            ],
                            shadowColor: const Color(0xFFE65100),
                            onTap: () => context.push('/tema/binatang'),
                          )
                              .animate(delay: 300.ms)
                              .fadeIn()
                              .slideY(begin: 0.2, end: 0),
                        ),

                        SizedBox(width: context.sw(12)),

                        // 4. Tema "Tumbuhan"
                        Expanded(
                          child: _TemaCard(
                            imageAsset: 'assets/images/tema_tumbuhan.png',
                            emoji: '🌳',
                            title: 'Tumbuhan',
                            subtitle:
                                'Pohon, Bunga, Buah-buahan & Sayuran',
                            statusText: '10 Tanaman',
                            statusColor: const Color(0xFF2E7D32),
                            gradientColors: const [
                              Color(0xFF66BB6A),
                              Color(0xFF388E3C),
                            ],
                            shadowColor: const Color(0xFF1B5E20),
                            onTap: () => context.push('/tema/tumbuhan'),
                          )
                              .animate(delay: 400.ms)
                              .fadeIn()
                              .slideX(begin: 0.2, end: 0),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: context.sh(8)),
                ],
              ),
            ),
          ),

          // Back Button
          Positioned(
            top: context.sh(14),
            left: context.sw(14),
            child: GestureDetector(
              onTap: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/mode-select');
                }
              },
              child: Container(
                width: context.sw(42),
                height: context.sw(42),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFEF5350),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFEF5350).withValues(alpha: 0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.arrow_back_rounded,
                  color: Colors.white,
                  size: context.sw(22),
                ),
              ),
            ).animate().fadeIn().scale(),
          ),
        ],
      ),
    );
  }
}

class _TemaCard extends StatefulWidget {
  final String? imageAsset;
  final String emoji;
  final String title;
  final String subtitle;
  final String statusText;
  final Color statusColor;
  final List<Color> gradientColors;
  final Color shadowColor;
  final VoidCallback onTap;

  const _TemaCard({
    this.imageAsset,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.statusText,
    required this.statusColor,
    required this.gradientColors,
    required this.shadowColor,
    required this.onTap,
  });

  @override
  State<_TemaCard> createState() => _TemaCardState();
}

class _TemaCardState extends State<_TemaCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressCtrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _pressCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnim,
      builder: (context, child) => Transform.scale(
        scale: _scaleAnim.value,
        child: child,
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _pressCtrl.forward(),
        onTap: () {
          _pressCtrl.reverse();
          widget.onTap();
        },
        onTapCancel: () => _pressCtrl.reverse(),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(context.sw(22)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: widget.gradientColors,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.shadowColor.withValues(alpha: 0.35),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.7),
              width: 2.5,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.sw(12),
              vertical: context.sh(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 3D Medallion Avatar
                Container(
                  width: context.sw(88),
                  height: context.sw(88),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: widget.imageAsset != null
                      ? Image.asset(
                          widget.imageAsset!,
                          fit: BoxFit.contain,
                        )
                      : Center(
                          child: Text(
                            widget.emoji,
                            style: TextStyle(fontSize: context.sw(42)),
                          ),
                        ),
                ),

                SizedBox(height: context.sh(8)),

                // Title
                Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(
                    fontSize: context.fs(16),
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                SizedBox(height: context.sh(4)),

                // Subtitle
                Expanded(
                  child: Text(
                    widget.subtitle,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                      fontSize: context.fs(10.5),
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.95),
                      height: 1.2,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                SizedBox(height: context.sh(8)),

                // Status Pill
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.sw(10),
                    vertical: context.sh(4),
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.statusText,
                        style: GoogleFonts.nunito(
                          fontSize: context.fs(10.5),
                          fontWeight: FontWeight.w800,
                          color: widget.statusColor,
                        ),
                      ),
                      SizedBox(width: context.sw(4)),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: context.sw(12),
                        color: widget.statusColor,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
