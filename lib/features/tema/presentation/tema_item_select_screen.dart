import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_sizes.dart';
import '../data/tema_data_repository.dart';
import '../data/tumbuhan_model.dart';
import '../domain/tumbuhan_provider.dart';
import '../../siswa/domain/siswa_provider.dart';
import '../../siswa/presentation/widgets/dialog_pilih_siswa.dart';
import 'widgets/playful_ui_kit.dart';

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
      body: PlayfulBackgroundScenery(
        skyColors: [
          theme.headerBgColors.first.withValues(alpha: 0.7),
          const Color(0xFFFFFDF7),
          theme.headerBgColors.last.withValues(alpha: 0.3),
        ],
        hillColor1: theme.gradientColors.first.withValues(alpha: 0.25),
        hillColor2: theme.gradientColors.last.withValues(alpha: 0.35),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.sw(18),
              vertical: context.sh(8),
            ),
            child: Column(
              children: [
                // ── 1. Top Bar: Back button, Title & Active Student Pill ────────
                Row(
                  children: [
                    // Back Button (Red Circle)
                    GestureDetector(
                      onTap: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/tema');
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
                              color: const Color(0xFFEF5350).withValues(alpha: 0.35),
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
                    ),

                    SizedBox(width: context.sw(14)),

                    // Screen Title Badge
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.sw(16),
                        vertical: context.sh(6),
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.black.withValues(alpha: 0.08),
                          width: 2.0,
                        ),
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
                          Image.asset(
                            theme.assetPath,
                            width: context.fs(24),
                            height: context.fs(24),
                            fit: BoxFit.contain,
                          ),
                          SizedBox(width: context.sw(8)),
                          Text(
                            theme.title,
                            style: GoogleFonts.fredoka(
                              fontSize: context.fs(18),
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),

                    // Active Student Pill (Teacher / Student switcher)
                    Builder(
                      builder: (ctx) {
                        final activeSiswa = ref.watch(siswaProvider).activeSiswa;
                        return GestureDetector(
                          onTap: () => DialogPilihSiswa.show(context),
                          child: Container(
                            constraints: BoxConstraints(
                              maxWidth: context.sw(200),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: context.sw(10),
                              vertical: context.sh(5),
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: const Color(0xFFFFB300),
                                width: 2.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFFB300).withValues(alpha: 0.25),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  activeSiswa != null ? activeSiswa.avatar : '👩',
                                  style: TextStyle(fontSize: context.fs(16)),
                                ),
                                SizedBox(width: context.sw(6)),
                                Flexible(
                                  child: Text(
                                    activeSiswa != null
                                        ? '${activeSiswa.nama} (⭐ ${activeSiswa.totalBintang})'
                                        : 'Pilih Siswa 🌟',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.nunito(
                                      fontSize: context.fs(12),
                                      fontWeight: FontWeight.w900,
                                      color: const Color(0xFFE65100),
                                    ),
                                  ),
                                ),
                                SizedBox(width: context.sw(2)),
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

                // ── 2. Responsive Card Layout (Fills Screen Balancedly) ────────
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
                      final totalHorizGap = horizSpacing * (crossAxisCount - 1);
                      final totalVertGap = vertSpacing * (numRows - 1);

                      final cardWidth = (constraints.maxWidth - totalHorizGap) / crossAxisCount;
                      final cardHeight = (constraints.maxHeight - totalVertGap) / numRows;

                      final aspectRatio = (cardWidth / cardHeight).clamp(0.65, 1.45);

                      return Center(
                        child: GridView.builder(
                          physics: isSingleRow
                              ? const NeverScrollableScrollPhysics()
                              : const BouncingScrollPhysics(),
                          shrinkWrap: true,
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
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
                                .animate(delay: Duration(milliseconds: 50 * index))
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
      ),
    );
  }
}

/// ===========================================================================
/// _ItemGridCard — Kartu Objek Pembelajaran Bertema Ramah Anak Smartboard
/// ===========================================================================
class _ItemGridCard extends StatefulWidget {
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
  State<_ItemGridCard> createState() => _ItemGridCardState();
}

class _ItemGridCardState extends State<_ItemGridCard>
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
        onTapDown: (_) => _pressCtrl.forward(),
        onTapUp: (_) {
          _pressCtrl.reverse();
          widget.onTap();
        },
        onTapCancel: () => _pressCtrl.reverse(),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: widget.isFinished
                  ? const Color(0xFFFFB300)
                  : widget.accentColor.withValues(alpha: 0.35),
              width: widget.isFinished ? 3.0 : 2.0,
            ),
            boxShadow: [
              // 3.5D Bottom Bevel Shadow
              BoxShadow(
                color: widget.isFinished
                    ? const Color(0xFFFFB300).withValues(alpha: 0.35)
                    : widget.accentColor.withValues(alpha: 0.20),
                blurRadius: 0,
                offset: const Offset(0, 5),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.sw(10),
              vertical: context.sh(8),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Top Mini Header inside Card: Category Pill & Star Badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.sw(8),
                        vertical: context.sh(2),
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
                          color: const Color(0xFFFFF8E1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFFFFB300),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              size: 13,
                              color: Color(0xFFFF8F00),
                            ),
                            SizedBox(width: context.sw(2)),
                            Text(
                              'Selesai',
                              style: GoogleFonts.nunito(
                                fontSize: context.fs(9),
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFFE65100),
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
                          color: const Color(0xFFECEFF1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Baru ⭐',
                          style: GoogleFonts.nunito(
                            fontSize: context.fs(9),
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF78909C),
                          ),
                        ),
                      ),
                  ],
                ),

                // Center Illustration / Emoji Halo Circle
                Container(
                  width: context.sw(68),
                  height: context.sw(68),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.accentColor.withValues(alpha: 0.10),
                    border: Border.all(
                      color: widget.accentColor.withValues(alpha: 0.25),
                      width: 2.5,
                    ),
                  ),
                  child: Center(
                    child: widget.item.treeAssetPath != null
                        ? Image.asset(
                            widget.item.treeAssetPath!,
                            width: context.sw(48),
                            height: context.sw(48),
                            fit: BoxFit.contain,
                            errorBuilder: (ctx, err, stack) => Text(
                              widget.item.emoji,
                              style: TextStyle(fontSize: context.sw(34)),
                            ),
                          )
                        : Text(
                            widget.item.emoji,
                            style: TextStyle(fontSize: context.sw(34)),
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
                        fontSize: context.fs(15),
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
                          : widget.accentColor,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: widget.isFinished
                              ? const Color(0xFFE65100)
                              : Color.lerp(widget.accentColor, Colors.black, 0.25)!,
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

