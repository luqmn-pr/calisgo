import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/audio/audio_provider.dart';
import '../../../core/audio/sound_generator.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_sizes.dart';
import '../../../shared/widgets/score_badge.dart';
import '../domain/menulis_provider.dart';
import 'widgets/tracing_canvas.dart';

class MenulisScreen extends ConsumerWidget {
  const MenulisScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<MenulisState>(menulisProvider, (prev, next) {
      if (prev?.phase != next.phase) {
        if (next.phase == TracingPhase.complete) {
          ref.read(audioServiceProvider).playSound(SoundType.correct);
        } else if (next.phase == TracingPhase.error) {
          ref.read(audioServiceProvider).playSound(SoundType.incorrect);
        }
      }
    });

    final state = ref.watch(menulisProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF1F8E9), Color(0xFFDCEDC8)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  // ─── Top Bar ──────────────────────────────────────────────
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.sw(20),
                      vertical: context.sh(14),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Back button
                        GestureDetector(
                          onTap: () {
                            ref
                                .read(audioServiceProvider)
                                .playSound(SoundType.tap);
                            context.pop();
                          },
                          child: Container(
                            padding: EdgeInsets.all(context.sw(10)),
                            decoration: BoxDecoration(
                              color: AppColors.menulisColor,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.menulisColor
                                      .withValues(alpha: 0.3),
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
                        ),

                        // Title
                        Row(
                          children: [
                            Image.asset(
                              'assets/images/module_menulis.png',
                              width: context.sw(38),
                              height: context.sw(38),
                              cacheWidth: 120,
                              fit: BoxFit.contain,
                            ),
                            SizedBox(width: context.sw(8)),
                            Text(
                              'Menulis',
                              style: GoogleFonts.fredoka(
                                fontSize: context.fs(28),
                                fontWeight: FontWeight.w700,
                                color: AppColors.menulisColor,
                              ),
                            ),
                          ],
                        ),

                        // Score
                        ScoreBadge(
                          score: state.score,
                          color: AppColors.menulisColor,
                          fontSize: context.fs(20),
                        ),
                      ],
                    ),
                  ),

                  // ─── Main Content Area ─────────────────────────────────────
                  Expanded(
                    child: Row(
                      children: [
                        // Left Sidebar (Categories & Retry)
                        _SidebarCategory(state: state, ref: ref),

                        // Center Tracing Canvas
                        Expanded(
                          flex: 5,
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              context.sw(20),
                              0,
                              context.sw(20),
                              context.sh(18),
                            ),
                            child: Column(
                              children: [
                                // Canvas
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(24),
                                      color: Colors.white,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.08),
                                          blurRadius: 24,
                                          offset: const Offset(0, 12),
                                        ),
                                      ],
                                    ),
                                    child: const ClipRRect(
                                      borderRadius:
                                          BorderRadius.all(Radius.circular(24)),
                                      child: TracingCanvas(),
                                    ),
                                  ),
                                ),
                                SizedBox(height: context.sh(14)),
                                // Stroke Progress
                                _StrokeProgress(state: state),
                              ],
                            ),
                          ),
                        ),

                        // Right Sidebar (Items Selector)
                        _LetterSelector(state: state, ref: ref),
                      ],
                    ),
                  ),
                ],
              ),

              // ─── Feedback Overlay ───────────────────────────────────────
              if (state.phase == TracingPhase.complete ||
                  state.phase == TracingPhase.error)
                _FeedbackOverlay(state: state, ref: ref),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Left Sidebar Category ──────────────────────────────────────────
class _SidebarCategory extends StatelessWidget {
  final MenulisState state;
  final WidgetRef ref;
  const _SidebarCategory({required this.state, required this.ref});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: context.sw(96),
      margin: EdgeInsets.only(left: context.sw(20), bottom: context.sh(18)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Kategori Angka
          _CategoryItem(
            isActive: state.category == MenulisCategory.angka,
            text: '1',
            color: AppColors.primary,
            onTap: () {
              ref
                  .read(menulisProvider.notifier)
                  .setCategory(MenulisCategory.angka);
            },
          ),

          // Kategori Huruf
          _CategoryItem(
            isActive: state.category == MenulisCategory.huruf,
            text: 'A',
            color: AppColors.menulisColor,
            onTap: () {
              ref
                  .read(menulisProvider.notifier)
                  .setCategory(MenulisCategory.huruf);
            },
          ),

          const Divider(thickness: 2, indent: 20, endIndent: 20),

          // Ulangi Button
          GestureDetector(
            onTap: () => ref.read(menulisProvider.notifier).reset(),
            child: Container(
              width: context.sw(58),
              height: context.sw(58),
              decoration: BoxDecoration(
                color: Colors.amber.shade400,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.amber.withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(
                Icons.refresh_rounded,
                color: Colors.white,
                size: context.fs(32),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryItem extends StatelessWidget {
  final bool isActive;
  final String text;
  final Color color;
  final VoidCallback onTap;

  const _CategoryItem({
    required this.isActive,
    required this.text,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: context.sw(66),
        height: context.sw(66),
        decoration: BoxDecoration(
          color: isActive ? color : color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ]
              : const [],
        ),
        child: Center(
          child: Text(
            text,
            style: GoogleFonts.nunito(
              fontSize: context.fs(32),
              fontWeight: FontWeight.w900,
              color: isActive ? Colors.white : color,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Stroke Progress ─────────────────────────────────────────
class _StrokeProgress extends StatelessWidget {
  final MenulisState state;
  const _StrokeProgress({required this.state});

  @override
  Widget build(BuildContext context) {
    final totalStrokes = state.currentLetter.strokes.length;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Stroke: ',
          style: GoogleFonts.nunito(
            color: AppColors.textMedium,
            fontSize: context.fs(15),
            fontWeight: FontWeight.w700,
          ),
        ),
        ...List.generate(
          totalStrokes,
          (i) => AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: EdgeInsets.symmetric(horizontal: context.sw(4)),
            width: context.sw(36),
            height: context.sh(9),
            decoration: BoxDecoration(
              color: i < state.completedStrokes.length
                  ? AppColors.correct
                  : (i == state.currentStrokeIndex
                      ? AppColors.menulisColor
                      : Colors.grey.shade300),
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Right Letter Selector ──────────────────────────────────
class _LetterSelector extends StatelessWidget {
  final MenulisState state;
  final WidgetRef ref;
  const _LetterSelector({required this.state, required this.ref});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: context.sw(80),
      margin: EdgeInsets.only(right: context.sw(20), bottom: context.sh(18)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: ListView.builder(
          padding: EdgeInsets.symmetric(vertical: context.sh(10)),
          itemCount: state.items.length,
          itemBuilder: (context, i) {
            final isActive = i == state.currentLetterIndex;
            final item = state.items[i];
            return GestureDetector(
              onTap: () {
                if (!isActive) {
                  ref.read(menulisProvider.notifier).selectLetter(i);
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: EdgeInsets.symmetric(
                  vertical: context.sh(3),
                  horizontal: context.sw(8),
                ),
                padding: EdgeInsets.symmetric(vertical: context.sh(10)),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.menulisColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    item.displayLabel,
                    style: GoogleFonts.nunito(
                      fontSize: context.fs(20),
                      fontWeight: FontWeight.w900,
                      color: isActive ? Colors.white : AppColors.textMedium,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ─── Feedback Overlay ───────────────────────────────────────
class _FeedbackOverlay extends StatelessWidget {
  final MenulisState state;
  final WidgetRef ref;
  const _FeedbackOverlay({required this.state, required this.ref});

  @override
  Widget build(BuildContext context) {
    final isCorrect = state.phase == TracingPhase.complete;

    return Positioned.fill(
      child: GestureDetector(
        onTap: () {
          if (!isCorrect) {
            ref.read(menulisProvider.notifier).clearStroke();
          }
        },
        child: Container(
          color: Colors.black.withValues(alpha: 0.3),
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              (isCorrect
                      ? Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.correct,
                          size: context.fs(110),
                        )
                      : Icon(
                          Icons.cancel_rounded,
                          color: AppColors.incorrect,
                          size: context.fs(110),
                        ))
                  .animate()
                  .scale(curve: Curves.elasticOut)
                  .then(delay: !isCorrect ? 0.ms : null)
                  .shake(hz: !isCorrect ? 4 : 0),
              SizedBox(height: context.sh(14)),
              Text(
                isCorrect ? 'Hebat!' : 'Salah',
                style: GoogleFonts.nunito(
                  fontSize: context.fs(42),
                  color: isCorrect ? AppColors.correct : AppColors.incorrect,
                  fontWeight: FontWeight.w900,
                  shadows: [
                    Shadow(
                      color: Colors.white.withValues(alpha: 0.8),
                      blurRadius: 12,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ).animate().fadeIn(duration: const Duration(milliseconds: 200)),
    );
  }
}
