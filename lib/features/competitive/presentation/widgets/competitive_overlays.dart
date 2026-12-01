import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/competitive_provider.dart';

IconData competitivePhaseIcon(GamePhase p) => switch (p) {
      GamePhase.membaca => Icons.menu_book_rounded,
      GamePhase.menulis => Icons.edit_rounded,
      GamePhase.berhitung => Icons.calculate_rounded,
      GamePhase.finished => Icons.emoji_events_rounded,
      _ => Icons.sports_esports_rounded,
    };

class CompetitiveTeamDot extends StatelessWidget {
  final Color color;
  final double size;

  const CompetitiveTeamDot({super.key, required this.color, this.size = 12});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.5),
      ),
    );
  }
}

class CompetitiveCenterDivider extends StatelessWidget {
  final CompetitiveState state;
  final double dividerW;
  final double sh;

  const CompetitiveCenterDivider({
    super.key,
    required this.state,
    required this.dividerW,
    required this.sh,
  });

  @override
  Widget build(BuildContext context) {
    final fs = (dividerW * 0.25).clamp(8.0, 14.0);
    final timerFs = (dividerW * 0.38).clamp(14.0, 22.0);
    final iconSize = (dividerW * 0.36).clamp(14.0, 22.0);

    Widget buildTimer(int timeLeft, bool isFinished, [Color? teamColor]) {
      final isUrgent =
          timeLeft <= 10 && !isFinished && state.phase != GamePhase.countdown;
      return AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: EdgeInsets.symmetric(
          horizontal: dividerW * 0.10,
          vertical: sh * 0.008,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: isUrgent ? 0.25 : 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isUrgent
                ? Colors.red.shade400
                : (teamColor?.withValues(alpha: 0.6) ?? Colors.white24),
            width: isUrgent ? 2 : 1.5,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: GoogleFonts.nunito(
                color: isUrgent ? Colors.red.shade300 : Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: isUrgent ? timerFs * 1.1 : timerFs,
              ),
              child: Text(isFinished ? '-' : '$timeLeft'),
            ),
            Text(
              'detik',
              style: GoogleFonts.nunito(
                color: Colors.white.withValues(alpha: 0.55),
                fontSize: fs * 0.65,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: dividerW,
      height: sh,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/mode-select');
              }
            },
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close_rounded,
                color: Colors.white,
                size: 14,
              ),
            ),
          ),
          SizedBox(height: sh * 0.025),

          // Tim Biru
          Icon(
            competitivePhaseIcon(state.blueTeam.activePhase),
            color: Colors.lightBlueAccent,
            size: iconSize,
          ),
          SizedBox(height: sh * 0.008),
          buildTimer(
            state.blueTeam.timeLeft,
            state.blueTeam.activePhase == GamePhase.finished,
            AppColors.teamBlue,
          ),

          SizedBox(height: sh * 0.015),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'VS',
              style: GoogleFonts.fredoka(
                color: Colors.amberAccent,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ),
          SizedBox(height: sh * 0.015),

          // Tim Merah
          buildTimer(
            state.redTeam.timeLeft,
            state.redTeam.activePhase == GamePhase.finished,
            AppColors.teamRed,
          ),
          SizedBox(height: sh * 0.008),
          Icon(
            competitivePhaseIcon(state.redTeam.activePhase),
            color: Colors.redAccent.shade100,
            size: iconSize,
          ),
        ],
      ),
    );
  }
}

class CompetitiveCountdownOverlay extends StatelessWidget {
  final int value;
  final double sw;
  final double sh;

  const CompetitiveCountdownOverlay({
    super.key,
    required this.value,
    required this.sw,
    required this.sh,
  });

  @override
  Widget build(BuildContext context) {
    final hintFs = (sh * 0.025).clamp(11.0, 16.0);
    return Container(
      color: Colors.black.withValues(alpha: 0.8),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value > 0 ? '$value' : 'MULAI!',
              style: GoogleFonts.fredoka(
                color: Colors.white,
                fontSize: (sh * 0.25).clamp(60.0, 120.0),
                fontWeight: FontWeight.w700,
              ),
            )
                .animate(key: ValueKey(value))
                .scale(
                  begin: const Offset(1.5, 1.5),
                  end: const Offset(1.0, 1.0),
                  curve: Curves.easeOut,
                )
                .fadeIn(),
            SizedBox(height: sh * 0.02),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.menu_book_rounded, color: Colors.white70, size: hintFs + 2),
                const SizedBox(width: 4),
                Text(
                  'Membaca  →  ',
                  style: GoogleFonts.nunito(
                    color: Colors.white70,
                    fontSize: hintFs,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Icon(Icons.edit_rounded, color: Colors.white70, size: hintFs + 2),
                const SizedBox(width: 4),
                Text(
                  'Menulis  →  ',
                  style: GoogleFonts.nunito(
                    color: Colors.white70,
                    fontSize: hintFs,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Icon(Icons.calculate_rounded, color: Colors.white70, size: hintFs + 2),
                const SizedBox(width: 4),
                Text(
                  'Berhitung',
                  style: GoogleFonts.nunito(
                    color: Colors.white70,
                    fontSize: hintFs,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            SizedBox(height: sh * 0.01),
            Text(
              'Masing-masing 60 detik • 5 soal per fase',
              style: GoogleFonts.nunito(
                color: Colors.white54,
                fontSize: (sh * 0.02).clamp(9.0, 13.0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CompetitiveResultOverlay extends StatelessWidget {
  final CompetitiveState state;
  final double sw;
  final double sh;
  final VoidCallback onRestart;

  const CompetitiveResultOverlay({
    super.key,
    required this.state,
    required this.sw,
    required this.sh,
    required this.onRestart,
  });

  @override
  Widget build(BuildContext context) {
    final winner = state.winner;
    final isDraw = winner == null;
    final containerW = (sw * 0.52).clamp(300.0, 480.0);
    final fs = (sh * 0.028).clamp(11.0, 16.0);
    final titleColor = isDraw
        ? AppColors.textDark
        : (winner == TeamId.blue ? AppColors.primaryDark : AppColors.competitiveColor);

    return Container(
      color: Colors.black.withValues(alpha: 0.85),
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: sw * 0.04,
            vertical: sh * 0.04,
          ),
          child: Container(
            width: containerW,
            padding: EdgeInsets.all(containerW * 0.07),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 40,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isDraw
                          ? Icons.handshake_rounded
                          : Icons.emoji_events_rounded,
                      color: isDraw ? AppColors.neutral : Colors.amber.shade600,
                      size: (sh * 0.05).clamp(22.0, 32.0),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        isDraw
                            ? 'Seri!'
                            : (winner == TeamId.blue
                                ? '${state.blueTeam.teamName} Menang!'
                                : '${state.redTeam.teamName} Menang!'),
                        style: GoogleFonts.fredoka(
                          fontSize: (sh * 0.04).clamp(16.0, 26.0),
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ).animate().scale(curve: Curves.elasticOut),
                SizedBox(height: containerW * 0.05),
                _PhaseScoreTable(state: state, fs: fs),
                SizedBox(height: containerW * 0.05),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: onRestart,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: containerW * 0.08,
                          vertical: sh * 0.015,
                        ),
                      ),
                      icon: Icon(Icons.replay, size: fs),
                      label: Text('Main Lagi', style: TextStyle(fontSize: fs)),
                    ),
                    SizedBox(width: containerW * 0.04),
                    ElevatedButton.icon(
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/mode-select');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade600,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: containerW * 0.08,
                          vertical: sh * 0.015,
                        ),
                      ),
                      icon: Icon(Icons.home, size: fs),
                      label: Text('Menu', style: TextStyle(fontSize: fs)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PhaseScoreTable extends StatelessWidget {
  final CompetitiveState state;
  final double fs;

  const _PhaseScoreTable({required this.state, required this.fs});

  @override
  Widget build(BuildContext context) {
    final rows = [
      (
        Icons.menu_book_rounded,
        'Membaca',
        state.blueTeam.membacaCorrect,
        state.redTeam.membacaCorrect,
      ),
      (
        Icons.edit_rounded,
        'Menulis',
        state.blueTeam.menulisCorrect,
        state.redTeam.menulisCorrect,
      ),
      (
        Icons.calculate_rounded,
        'Berhitung',
        state.blueTeam.berhitungCorrect,
        state.redTeam.berhitungCorrect,
      ),
    ];

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CompetitiveTeamDot(color: AppColors.teamBlue, size: 10),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      state.blueTeam.teamName,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.nunito(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w800,
                        fontSize: fs,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 90,
              child: Text(
                'Fase',
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(fontSize: fs * 0.8, color: Colors.black45),
              ),
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CompetitiveTeamDot(color: AppColors.teamRed, size: 10),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      state.redTeam.teamName,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.nunito(
                        color: AppColors.competitiveColor,
                        fontWeight: FontWeight.w800,
                        fontSize: fs,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const Divider(height: 12),
        ...rows.map(
          (r) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${r.$3}/5',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                      fontSize: fs * 1.1,
                      fontWeight: FontWeight.w800,
                      color:
                          r.$3 > r.$4 ? AppColors.primaryDark : Colors.black38,
                    ),
                  ),
                ),
                SizedBox(
                  width: 90,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(r.$1, size: fs * 0.9, color: Colors.black54),
                      const SizedBox(width: 4),
                      Text(
                        r.$2,
                        style: GoogleFonts.nunito(
                          fontSize: fs * 0.85,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Text(
                    '${r.$4}/5',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                      fontSize: fs * 1.1,
                      fontWeight: FontWeight.w800,
                      color: r.$4 > r.$3
                          ? AppColors.competitiveColor
                          : Colors.black38,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const Divider(height: 12),
        Row(
          children: [
            Expanded(
              child: Text(
                '${state.blueTeam.totalScore} pts',
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  fontSize: fs * 1.3,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
            const SizedBox(
              width: 90,
              child: Text(
                'TOTAL',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 9,
                  color: Colors.black45,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Expanded(
              child: Text(
                '${state.redTeam.totalScore} pts',
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  fontSize: fs * 1.3,
                  fontWeight: FontWeight.w900,
                  color: AppColors.competitiveColor,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class CompetitiveDoneWidget extends StatelessWidget {
  final Color teamColor;
  final double sh;

  const CompetitiveDoneWidget({
    super.key,
    required this.teamColor,
    required this.sh,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.emoji_events_rounded,
          color: Colors.amber.shade600,
          size: 56,
        )
            .animate(onPlay: (c) => c.repeat())
            .scale(begin: const Offset(0.9, 0.9), end: const Offset(1.1, 1.1))
            .then()
            .scale(begin: const Offset(1.1, 1.1), end: const Offset(0.9, 0.9)),
        SizedBox(height: sh * 0.015),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.hourglass_top_rounded, color: teamColor, size: 18),
            const SizedBox(width: 6),
            Text(
              'Semua Selesai!\nMenunggu lawan...',
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                fontSize: (sh * 0.028).clamp(12.0, 16.0),
                color: teamColor,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
