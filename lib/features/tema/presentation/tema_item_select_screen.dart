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
import '../data/tema_data_repository.dart';
import '../data/tumbuhan_model.dart';
import '../domain/tumbuhan_provider.dart';
import '../../siswa/domain/siswa_provider.dart';
import '../../siswa/presentation/widgets/dialog_pilih_siswa.dart';

/// Screen Pemilihan Objek / Item dalam Tema Pembelajaran TK Calisgo
/// Desain modern: floating 3D nature meadow theme, konsisten dengan ModeSelectScreen & TemaSelectScreen.
class TemaItemSelectScreen extends ConsumerStatefulWidget {
  final TemaType temaType;

  const TemaItemSelectScreen({
    super.key,
    required this.temaType,
  });

  @override
  ConsumerState<TemaItemSelectScreen> createState() =>
      _TemaItemSelectScreenState();
}

class _TemaItemSelectScreenState extends ConsumerState<TemaItemSelectScreen> {
  @override
  void initState() {
    super.initState();
    // Refresh completed badges from storage
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(tumbuhanProvider.notifier).loadCompletedBadges();
    });
  }

  @override
  Widget build(BuildContext context) {
    final sessionState = ref.watch(tumbuhanProvider);
    final completedIds = sessionState.completedTumbuhanIds;
    final allItems = TemaDataRepository.getItemsByTema(widget.temaType);
    final filteredList = allItems;
    final theme = widget.temaType;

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

          // ─── 3. Main Content: Top Bar & Grid Kartu Objek ───────────────────
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.sw(18),
                vertical: context.sh(8),
              ),
              child: Column(
                children: [
                  // ── Top Bar: Back button, Title & Active Student Pill ───────
                  Row(
                    children: [
                      // Back Button (Tactile 3D Red Circle)
                      GestureDetector(
                        onTap: () {
                          ref
                              .read(audioServiceProvider)
                              .playSound(SoundType.tap);
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/tema');
                          }
                        },
                        child: Container(
                          width: context.sw(44),
                          height: context.sw(44),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFEF5350),
                            border: Border.all(
                              color: Colors.white,
                              width: 2.0,
                            ),
                            boxShadow: [
                              const BoxShadow(
                                color: Color(0xFFC62828),
                                blurRadius: 0,
                                offset: Offset(0, 4),
                              ),
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.15),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Icon(
                              Icons.arrow_back_rounded,
                              color: Colors.white,
                              size: context.sw(22),
                            ),
                          ),
                        ),
                      ),

                      SizedBox(width: context.sw(14)),

                      // Screen Title Badge (Gold Border Pill, Fredoka)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.sw(18),
                          vertical: context.sh(6),
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: const Color(0xFFFFB300),
                            width: 2.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFFB300)
                                  .withValues(alpha: 0.25),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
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
                            Image.asset(
                              theme.assetPath,
                              width: context.fs(24),
                              height: context.fs(24),
                              cacheWidth: 96,
                              fit: BoxFit.contain,
                            ),
                            SizedBox(width: context.sw(10)),
                            Text(
                              theme.title,
                              style: GoogleFonts.fredoka(
                                fontSize: context.fs(18),
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const Spacer(),

                      // Active Student Pill (Teacher / Student switcher)
                      Builder(
                        builder: (ctx) {
                          final activeSiswa =
                              ref.watch(siswaProvider).activeSiswa;
                          return GestureDetector(
                            onTap: () {
                              ref
                                  .read(audioServiceProvider)
                                  .playSound(SoundType.tap);
                              DialogPilihSiswa.show(context);
                            },
                            child: Container(
                              constraints: BoxConstraints(
                                maxWidth: context.sw(220),
                              ),
                              padding: EdgeInsets.symmetric(
                                horizontal: context.sw(12),
                                vertical: context.sh(6),
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(0xFFFFB300),
                                  width: 2.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFFFB300)
                                        .withValues(alpha: 0.25),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xFFFFF3E0),
                                    ),
                                    child: Icon(
                                      Icons.face_rounded,
                                      size: context.fs(16),
                                      color: const Color(0xFFE65100),
                                    ),
                                  ),
                                  SizedBox(width: context.sw(6)),
                                  Flexible(
                                    child: Text(
                                      activeSiswa != null
                                          ? activeSiswa.nama
                                          : 'Pilih Siswa',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.nunito(
                                        fontSize: context.fs(12),
                                        fontWeight: FontWeight.w900,
                                        color: const Color(0xFFE65100),
                                      ),
                                    ),
                                  ),
                                  if (activeSiswa != null) ...[
                                    SizedBox(width: context.sw(6)),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: context.sw(6),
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
                                            size: 12,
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
                                  SizedBox(width: context.sw(4)),
                                  const Icon(
                                    Icons.arrow_drop_down_rounded,
                                    color: Color(0xFFE65100),
                                    size: 18,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),

                  SizedBox(height: context.sh(12)),

                  // ── Responsive Card Layout (Fills Screen Balancedly) ────────
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final totalItems = filteredList.length;
                        final isSingleRow = totalItems <= 4;
                        final crossAxisCount = isSingleRow
                            ? totalItems
                            : (totalItems <= 6 ? 3 : 4);

                        final horizSpacing = context.sw(14);
                        final vertSpacing = context.sh(12);

                        final numRows = (totalItems / crossAxisCount).ceil();
                        // For scrollable multi-row grids (> 2 rows like 10 items), sizing must target 2 visible rows
                        // so cards have optimal height without overflow.
                        final effectiveRows = math.min(numRows, 2);
                        final totalHorizGap =
                            horizSpacing * (crossAxisCount - 1);
                        final totalVertGap = vertSpacing * (effectiveRows - 1);

                        final cardWidth =
                            (constraints.maxWidth - totalHorizGap) /
                                crossAxisCount;
                        final cardHeight =
                            (constraints.maxHeight - totalVertGap) / effectiveRows;

                        final aspectRatio =
                            (cardWidth / cardHeight).clamp(0.65, 1.45);

                        return Center(
                          child: GridView.builder(
                            physics: isSingleRow
                                ? const NeverScrollableScrollPhysics()
                                : const BouncingScrollPhysics(),
                            shrinkWrap: true,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              crossAxisSpacing: horizSpacing,
                              mainAxisSpacing: vertSpacing,
                              childAspectRatio: aspectRatio,
                            ),
                            itemCount: totalItems,
                            itemBuilder: (context, index) {
                              final item = filteredList[index];
                              final isFinished = completedIds.contains(item.id);

                              return _ItemGridCard(
                                item: item,
                                isFinished: isFinished,
                                accentColor: theme.gradientColors.last,
                                onTap: () {
                                  ref
                                      .read(tumbuhanProvider.notifier)
                                      .startTumbuhan(item.id);
                                  context.push('/tema/journey/${item.id}');
                                },
                              )
                                  .animate(
                                      delay: Duration(milliseconds: 40 * index))
                                  .fadeIn(duration: 350.ms)
                                  .scale(
                                    begin: const Offset(0.88, 0.88),
                                    curve: Curves.easeOutBack,
                                  );
                            },
                          ),
                        );
                      },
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

  /// Dekorasi awan dan bintang pemandangan alam (identik dengan ModeSelectScreen & TemaSelectScreen)
  Widget _buildSceneDecoration(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          // Awan Kiri Atas
          Positioned(
            top: context.sh(12),
            left: context.sw(16),
            child: Icon(
              Icons.cloud_rounded,
              size: context.sw(70),
              color: Colors.white.withValues(alpha: 0.55),
            ),
          ),
          // Awan Kanan Atas
          Positioned(
            top: context.sh(18),
            right: context.sw(28),
            child: Icon(
              Icons.cloud_rounded,
              size: context.sw(80),
              color: Colors.white.withValues(alpha: 0.55),
            ),
          ),
          // Bintang Lembut Kiri Bawah
          Positioned(
            bottom: context.sh(30),
            left: context.sw(24),
            child: Icon(
              Icons.star_rounded,
              size: context.sw(18),
              color: const Color(0xFFFFD54F).withValues(alpha: 0.70),
            ),
          ),
          // Bintang Lembut Kanan Bawah
          Positioned(
            bottom: context.sh(36),
            right: context.sw(30),
            child: Icon(
              Icons.star_rounded,
              size: context.sw(20),
              color: const Color(0xFFFFD54F).withValues(alpha: 0.70),
            ),
          ),
        ],
      ),
    );
  }
}

/// ===========================================================================
/// _ItemGridCard — Kartu Objek Pembelajaran Bertema Ramah Anak Smartboard
/// Desain 3D tactile, menampilkan asset 3D Pixar clay pieces beresolusi tinggi.
/// ===========================================================================
class _ItemGridCard extends ConsumerStatefulWidget {
  final TumbuhanModel item;
  final bool isFinished;
  final Color accentColor;
  final VoidCallback onTap;

  const _ItemGridCard({
    required this.item,
    required this.isFinished,
    required this.accentColor,
    required this.onTap,
  });

  @override
  ConsumerState<_ItemGridCard> createState() => _ItemGridCardState();
}

class _ItemGridCardState extends ConsumerState<_ItemGridCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressCtrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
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
        onTap: () {
          ref.read(audioServiceProvider).playSound(SoundType.pop);
          widget.onTap();
        },
        onTapDown: (_) => _pressCtrl.forward(),
        onTapUp: (_) => _pressCtrl.reverse(),
        onTapCancel: () => _pressCtrl.reverse(),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: widget.isFinished
                  ? const Color(0xFFFFB300)
                  : const Color(0xFFFFE082),
              width: widget.isFinished ? 3.0 : 2.0,
            ),
            boxShadow: [
              // 3D Bottom Bevel Shadow
              BoxShadow(
                color: widget.isFinished
                    ? const Color(0xFFFFB300).withValues(alpha: 0.40)
                    : const Color(0xFFFFD54F).withValues(alpha: 0.35),
                blurRadius: 0,
                offset: const Offset(0, 5),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 8,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.sw(10),
              vertical: context.sh(5),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Top Mini Header inside Card: Category Pill & Status Badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.sw(8),
                        vertical: context.sh(3),
                      ),
                      decoration: BoxDecoration(
                        color: widget.accentColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        widget.item.category.label,
                        style: GoogleFonts.nunito(
                          fontSize: context.fs(10),
                          fontWeight: FontWeight.w800,
                          color: widget.accentColor,
                        ),
                      ),
                    ),
                    if (widget.isFinished)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.sw(6),
                          vertical: context.sh(2),
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFF81C784),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 13,
                              color: Color(0xFF2E7D32),
                            ),
                            SizedBox(width: context.sw(3)),
                            Text(
                              'Selesai',
                              style: GoogleFonts.nunito(
                                fontSize: context.fs(9),
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFF2E7D32),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.sw(6),
                          vertical: context.sh(2),
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8E1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFFFFE082),
                            width: 1.2,
                          ),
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
                              'Baru',
                              style: GoogleFonts.nunito(
                                fontSize: context.fs(9),
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFFE65100),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),

                // Center 3D Illustration Pedestal Circle
                Container(
                  width: context.sw(64),
                  height: context.sw(64),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(
                      colors: [
                        Color(0xFFFFFFFF),
                        Color(0xFFFFF8E1),
                      ],
                      radius: 0.8,
                    ),
                    border: Border.all(
                      color: const Color(0xFFFFE082),
                      width: 2.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFD54F).withValues(alpha: 0.20),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: (widget.item.itemAssetPath != null ||
                            widget.item.treeAssetPath != null)
                        ? Image.asset(
                            widget.item.category == TumbuhanCategory.pohon
                                ? (widget.item.treeAssetPath ??
                                    widget.item.itemAssetPath!)
                                : (widget.item.itemAssetPath ??
                                    widget.item.treeAssetPath!),
                            width: context.sw(58),
                            height: context.sw(58),
                            cacheWidth: 240,
                            fit: BoxFit.contain,
                            errorBuilder: (ctx, err, stack) => Icon(
                              Icons.extension_rounded,
                              size: context.sw(34),
                              color: widget.accentColor,
                            ),
                          )
                        : Icon(
                            Icons.extension_rounded,
                            size: context.sw(34),
                            color: widget.accentColor,
                          ),
                  ),
                ),

                // Name & Subtitle
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.item.nama,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.fredoka(
                        fontSize: context.fs(16),
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: context.sh(2)),
                    Text(
                      '4 Petualangan Calistung',
                      style: GoogleFonts.nunito(
                        fontSize: context.fs(10),
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMedium,
                      ),
                    ),
                  ],
                ),

                // Bottom Tactile Play Button
                SizedBox(
                  width: double.infinity,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      vertical: context.sh(6),
                    ),
                    decoration: BoxDecoration(
                      color: widget.isFinished
                          ? const Color(0xFFFF9800)
                          : const Color(0xFFFB8C00),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: widget.isFinished
                              ? const Color(0xFFE65100)
                              : const Color(0xFFBF360C),
                          blurRadius: 0,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          widget.isFinished
                              ? Icons.replay_rounded
                              : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                        SizedBox(width: context.sw(4)),
                        Text(
                          widget.isFinished ? 'Main Lagi' : 'Mulai Main',
                          style: GoogleFonts.nunito(
                            fontSize: context.fs(11),
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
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
