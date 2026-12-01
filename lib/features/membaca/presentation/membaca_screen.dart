import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/audio/audio_provider.dart';
import '../../../core/audio/sound_generator.dart';
import '../../../core/audio/tts_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_sizes.dart';
import '../../../shared/widgets/score_badge.dart';
import '../data/membaca_data.dart';
import '../domain/membaca_provider.dart';
import 'widgets/membaca_drag_game.dart';

class MembacaScreen extends ConsumerWidget {
  const MembacaScreen({super.key});

  void _handleAudioFeedback(WidgetRef ref, MembacaState? prev, MembacaState next) {
    if (next.isCorrect && !(prev?.isCorrect ?? false)) {
      ref.read(audioServiceProvider).playSound(SoundType.correct);
      String textToSpeak = '';
      if (next.mode == MembacaMode.huruf) {
        textToSpeak = MembacaData.hurufAZ[next.currentIndex].huruf;
      } else if (next.mode == MembacaMode.kata) {
        textToSpeak = MembacaData.kataLatihan[next.currentIndex].kata;
      } else if (next.mode == MembacaMode.kalimat) {
        textToSpeak = MembacaData.kalimatLatihan[next.currentIndex].kalimatUtuh;
      }
      if (textToSpeak.isNotEmpty) {
        ref.read(ttsServiceProvider).speak(textToSpeak);
      }
    } else if (next.isError && !(prev?.isError ?? false)) {
      ref.read(audioServiceProvider).playSound(SoundType.incorrect);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<MembacaState>(
      membacaProvider,
      (prev, next) => _handleAudioFeedback(ref, prev, next),
    );

    final state = ref.watch(membacaProvider);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.membacaColor.withValues(alpha: 0.25),
                  AppColors.membacaColor.withValues(alpha: 0.05),
                ],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                _buildTopBar(context, ref, state),
                Expanded(
                  child: Builder(builder: (context) {
                    switch (state.mode) {
                      case MembacaMode.huruf:
                        return _HurufView(state: state, ref: ref);
                      case MembacaMode.kata:
                        return _KataView(state: state, ref: ref);
                      case MembacaMode.kalimat:
                        return _KalimatView(state: state, ref: ref);
                    }
                  }),
                ),
              ],
            ),
          ),

          // Status Feedback Overlay (Root Level for perfect centering)
          if (state.isCorrect || state.isError)
            Align(
              alignment: Alignment.center,
              child: Container(
                color: Colors.black.withValues(alpha: 0.3),
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    (state.isCorrect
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
                        .then(delay: state.isError ? 0.ms : null)
                        .shake(hz: state.isError ? 4 : 0),
                    SizedBox(height: context.sh(16)),
                    Text(
                      state.isCorrect ? 'Hebat!' : 'Salah',
                      style: GoogleFonts.nunito(
                        fontSize: context.fs(36),
                        color: state.isCorrect
                            ? AppColors.correct
                            : AppColors.incorrect,
                        fontWeight: FontWeight.w900,
                        shadows: [
                          Shadow(
                            color: Colors.white.withValues(alpha: 0.8),
                            blurRadius: 8,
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

  Widget _buildTopBar(
      BuildContext context, WidgetRef ref, MembacaState state) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.sw(20),
        vertical: context.sh(16),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      ref.read(audioServiceProvider).playSound(SoundType.tap);
                      context.pop();
                    },
                    child: Container(
                      padding: EdgeInsets.all(context.sw(10)),
                      decoration: BoxDecoration(
                        color: AppColors.membacaColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color:
                                AppColors.membacaColor.withValues(alpha: 0.3),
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
                  SizedBox(width: context.sw(16)),
                  Image.asset(
                    'assets/images/module_membaca.png',
                    width: context.sw(42),
                    height: context.sw(42),
                    cacheWidth: 120,
                    fit: BoxFit.contain,
                  ),
                ],
              ),
              ScoreBadge(
                score: state.score,
                color: AppColors.membacaColor,
                fontSize: context.fs(20),
              ),
            ],
          ),
          _ModeToggle(
            currentMode: state.mode,
            onChanged: (m) {
              ref.read(audioServiceProvider).playSound(SoundType.tap);
              ref.read(membacaProvider.notifier).setMode(m);
            },
          ),
        ],
      ),
    );
  }
}

// ── Mode Toggle ──────────────────────────────────────────────────
class _ModeToggle extends StatelessWidget {
  final MembacaMode currentMode;
  final ValueChanged<MembacaMode> onChanged;
  const _ModeToggle({required this.currentMode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ToggleChip(
            label: 'Huruf',
            icon: Icons.abc_rounded,
            isActive: currentMode == MembacaMode.huruf,
            onTap: () => onChanged(MembacaMode.huruf),
          ),
          _ToggleChip(
            label: 'Kata',
            icon: Icons.menu_book_rounded,
            isActive: currentMode == MembacaMode.kata,
            onTap: () => onChanged(MembacaMode.kata),
          ),
          _ToggleChip(
            label: 'Kalimat',
            icon: Icons.auto_stories_rounded,
            isActive: currentMode == MembacaMode.kalimat,
            onTap: () => onChanged(MembacaMode.kalimat),
          ),
        ],
      ),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;
  const _ToggleChip({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: context.sw(12),
          vertical: context.sh(5),
        ),
        decoration: BoxDecoration(
          color: isActive ? AppColors.membacaColor : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: context.fs(16),
              color: isActive ? Colors.white : AppColors.membacaColor,
            ),
            SizedBox(width: context.sw(4)),
            Text(
              label,
              style: GoogleFonts.nunito(
                color: isActive ? Colors.white : AppColors.membacaColor,
                fontWeight: FontWeight.w700,
                fontSize: context.fs(13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Huruf View ─────────────────────────────────────────────────
class _HurufView extends StatelessWidget {
  final MembacaState state;
  final WidgetRef ref;
  const _HurufView({required this.state, required this.ref});

  @override
  Widget build(BuildContext context) {
    final huruf = MembacaData.hurufAZ[state.currentIndex];

    return Row(
      children: [
        _ArrowBtn(
          icon: Icons.chevron_left_rounded,
          onTap: () {
            ref.read(audioServiceProvider).playSound(SoundType.tap);
            ref.read(membacaProvider.notifier).prevHuruf();
          },
        ),
        Expanded(
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _HurufCard(huruf: huruf, ref: ref)
                    .animate(key: ValueKey(state.currentIndex))
                    .scale(
                      begin: const Offset(0.7, 0.7),
                      end: const Offset(1.0, 1.0),
                      duration: 400.ms,
                      curve: Curves.elasticOut,
                    )
                    .fadeIn(duration: 300.ms),
                SizedBox(width: context.sw(32)),
                _ContohCard(huruf: huruf, ref: ref)
                    .animate(key: ValueKey('c${state.currentIndex}'))
                    .fadeIn(duration: 400.ms)
                    .slideX(begin: 0.3, end: 0),
              ],
            ),
          ),
        ),
        _ArrowBtn(
          icon: Icons.chevron_right_rounded,
          onTap: () {
            ref.read(audioServiceProvider).playSound(SoundType.tap);
            ref.read(membacaProvider.notifier).nextHuruf();
          },
        ),
      ],
    );
  }
}

class _HurufCard extends StatelessWidget {
  final HurufModel huruf;
  final WidgetRef ref;
  const _HurufCard({required this.huruf, required this.ref});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        ref.read(audioServiceProvider).playSound(SoundType.tap);
        ref.read(ttsServiceProvider).speak(huruf.huruf);
        ref.read(membacaProvider.notifier).toggleAnswer();
      },
      child: Container(
        width: context.sw(210),
        height: context.sh(240),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(context.sw(24)),
          boxShadow: [
            BoxShadow(
              color: AppColors.membacaColor.withValues(alpha: 0.35),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              huruf.huruf,
              style: GoogleFonts.nunito(
                fontSize: context.fs(110),
                fontWeight: FontWeight.w900,
                color: AppColors.membacaColor,
                height: 1,
              ),
            ),
            Text(
              huruf.hurufKecil,
              style: GoogleFonts.nunito(
                fontSize: context.fs(50),
                fontWeight: FontWeight.w700,
                color: AppColors.textMedium,
                height: 1,
              ),
            ),
            SizedBox(height: context.sh(8)),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.sw(10),
                vertical: context.sh(3),
              ),
              decoration: BoxDecoration(
                color: AppColors.membacaColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Tap untuk contoh',
                style: GoogleFonts.nunito(
                  fontSize: context.fs(10),
                  color: AppColors.textMedium,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContohCard extends StatelessWidget {
  final HurufModel huruf;
  final WidgetRef ref;
  const _ContohCard({required this.huruf, required this.ref});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        ref.read(audioServiceProvider).playSound(SoundType.tap);
        ref.read(ttsServiceProvider).speak(huruf.contohKata);
      },
      child: Container(
        width: context.sw(200),
        height: context.sh(230),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(context.sw(20)),
          boxShadow: [
            BoxShadow(
              color: AppColors.membacaColor.withValues(alpha: 0.2),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            huruf.assetPath != null
                ? Image.asset(
                    huruf.assetPath!,
                    width: context.sw(85),
                    height: context.sw(85),
                    cacheWidth: 200,
                    fit: BoxFit.contain,
                  )
                : Text(
                    huruf.emoji,
                    style: TextStyle(fontSize: context.sw(75)),
                  ),
            SizedBox(height: context.sh(12)),
            Text(
              huruf.contohKata,
              style: GoogleFonts.nunito(
                fontSize: context.fs(26),
                color: AppColors.textDark,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: context.sh(6)),
            RichText(
              text: TextSpan(children: [
                TextSpan(
                  text: huruf.huruf,
                  style: GoogleFonts.nunito(
                    color: AppColors.membacaColor,
                    fontWeight: FontWeight.w900,
                    fontSize: context.fs(18),
                  ),
                ),
                TextSpan(
                  text: huruf.contohKata.substring(1).toLowerCase(),
                  style: GoogleFonts.nunito(
                    color: AppColors.textMedium,
                    fontSize: context.fs(18),
                  ),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArrowBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _ArrowBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: context.sw(12)),
        padding: EdgeInsets.all(context.sw(16)),
        decoration: BoxDecoration(
          color: AppColors.membacaColor.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.membacaColor.withValues(alpha: 0.3),
            width: 2,
          ),
        ),
        child: Icon(
          icon,
          color: AppColors.membacaColor,
          size: context.sw(64),
        ),
      ),
    );
  }
}

// ─── Kata View ──────────────────────────────────────────────────
class _KataView extends StatelessWidget {
  final MembacaState state;
  final WidgetRef ref;
  const _KataView({required this.state, required this.ref});

  @override
  Widget build(BuildContext context) {
    final kata = MembacaData.kataLatihan[state.currentIndex];

    return Stack(
      children: [
        Transform.translate(
          offset: Offset(0, context.sh(-20)),
          child: Column(
            children: [
              (kata.assetPath != null
                      ? Image.asset(
                          kata.assetPath!,
                          width: context.sw(70),
                          height: context.sw(70),
                          cacheWidth: 160,
                          fit: BoxFit.contain,
                        )
                      : Text(
                          kata.emoji,
                          style: TextStyle(fontSize: context.sw(48)),
                        ))
                  .animate(key: ValueKey(state.currentIndex))
                  .scale(
                    begin: const Offset(0, 0),
                    end: const Offset(1, 1),
                    curve: Curves.elasticOut,
                  ),
              SizedBox(height: context.sh(10)),
              Text(
                'Susun suku kata berikut!',
                style: GoogleFonts.nunito(
                  fontSize: context.fs(16),
                  color: AppColors.textMedium,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: context.sh(16)),
              Expanded(
                child: MembacaGameWidget(
                  correctSequence: kata.sukuKata,
                  shuffledPieces: state.shuffledSukuKata,
                  currentIndex: state.currentIndex,
                  audioService: ref.read(audioServiceProvider),
                  onAnswerSubmitted: (isCorrect) {
                    ref.read(membacaProvider.notifier).submitAnswer(isCorrect);
                  },
                ),
              ),
            ],
          ),
        ),

        // Dot progress
        Positioned(
          bottom: context.sh(12),
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              MembacaData.kataLatihan.length,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: EdgeInsets.symmetric(horizontal: context.sw(3)),
                width: i == state.currentIndex ? 18 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: i == state.currentIndex
                      ? AppColors.membacaColor
                      : AppColors.membacaColor.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Kalimat View ────────────────────────────────────────────────
class _KalimatView extends StatelessWidget {
  final MembacaState state;
  final WidgetRef ref;
  const _KalimatView({required this.state, required this.ref});

  @override
  Widget build(BuildContext context) {
    final kalimat = MembacaData.kalimatLatihan[state.currentIndex];

    return Stack(
      children: [
        Transform.translate(
          offset: Offset(0, context.sh(-20)),
          child: Column(
            children: [
              (kalimat.assetPath != null
                      ? Image.asset(
                          kalimat.assetPath!,
                          width: context.sw(70),
                          height: context.sw(70),
                          cacheWidth: 160,
                          fit: BoxFit.contain,
                        )
                      : Text(
                          kalimat.emoji,
                          style: TextStyle(fontSize: context.sw(48)),
                        ))
                  .animate(key: ValueKey(state.currentIndex))
                  .scale(
                    begin: const Offset(0, 0),
                    end: const Offset(1, 1),
                    curve: Curves.elasticOut,
                  ),
              SizedBox(height: context.sh(6)),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Susun kata menjadi kalimat!',
                    style: GoogleFonts.nunito(
                      fontSize: context.fs(16),
                      color: AppColors.textMedium,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.volume_up_rounded,
                      color: AppColors.membacaColor,
                    ),
                    onPressed: () {
                      ref
                          .read(ttsServiceProvider)
                          .speak(kalimat.kalimatUtuh);
                    },
                  ),
                ],
              ),
              SizedBox(height: context.sh(10)),
              Expanded(
                child: MembacaGameWidget(
                  correctSequence: kalimat.potonganKata,
                  shuffledPieces: state.shuffledSukuKata,
                  currentIndex: state.currentIndex,
                  audioService: ref.read(audioServiceProvider),
                  onAnswerSubmitted: (isCorrect) {
                    ref.read(membacaProvider.notifier).submitAnswer(isCorrect);
                  },
                ),
              ),
            ],
          ),
        ),

        Positioned(
          bottom: context.sh(12),
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              MembacaData.kalimatLatihan.length,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: EdgeInsets.symmetric(horizontal: context.sw(3)),
                width: i == state.currentIndex ? 18 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: i == state.currentIndex
                      ? AppColors.membacaColor
                      : AppColors.membacaColor.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
