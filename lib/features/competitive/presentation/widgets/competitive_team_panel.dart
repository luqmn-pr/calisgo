import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/competitive_questions.dart';
import '../../domain/competitive_provider.dart';
import 'berhitung_drag_game.dart';
import 'competitive_overlays.dart';
import 'membaca_challenge_widget.dart';
import 'menulis_challenge_widget.dart';

/// Panel stateful per tim di layar mode Kompetisi smartboard.
class CompetitiveTeamPanel extends ConsumerStatefulWidget {
  final CompetitiveState state;
  final bool isBlue;
  final double sw;
  final double sh;

  const CompetitiveTeamPanel({
    super.key,
    required this.state,
    required this.isBlue,
    required this.sw,
    required this.sh,
  });

  @override
  ConsumerState<CompetitiveTeamPanel> createState() =>
      _CompetitiveTeamPanelState();
}

class _CompetitiveTeamPanelState extends ConsumerState<CompetitiveTeamPanel> {
  bool _showPhaseTransition = false;
  String _transitionLabel = '';
  IconData _transitionIcon = Icons.sports_esports_rounded;
  GamePhase? _prevActivePhase;

  Color get teamColor =>
      widget.isBlue ? AppColors.primaryDark : const Color(0xFFC62828);

  TeamState get team =>
      widget.isBlue ? widget.state.blueTeam : widget.state.redTeam;

  String _phaseLabel(GamePhase p) => switch (p) {
        GamePhase.membaca => 'Fase Membaca',
        GamePhase.menulis => 'Fase Menulis',
        GamePhase.berhitung => 'Fase Berhitung',
        GamePhase.finished => 'Selesai!',
        _ => '',
      };

  @override
  void didUpdateWidget(CompetitiveTeamPanel old) {
    super.didUpdateWidget(old);
    final currentPhase = team.activePhase;
    if (_prevActivePhase != null &&
        _prevActivePhase != currentPhase &&
        currentPhase != GamePhase.countdown) {
      final label = _phaseLabel(currentPhase);
      if (label.isNotEmpty) {
        setState(() {
          _showPhaseTransition = true;
          _transitionLabel = label;
          _transitionIcon = competitivePhaseIcon(currentPhase);
        });
        Future.delayed(const Duration(milliseconds: 1800), () {
          if (mounted) setState(() => _showPhaseTransition = false);
        });
      }
    }
    _prevActivePhase = currentPhase;
  }

  @override
  Widget build(BuildContext context) {
    final t = team;
    final headerH = widget.sh * 0.1;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            teamColor.withValues(alpha: 0.1),
            teamColor.withValues(alpha: 0.03),
          ],
        ),
      ),
      child: Stack(
        children: [
          Column(
            children: [
              _TeamHeader(
                team: t,
                teamColor: teamColor,
                headerH: headerH,
                phaseIcon: competitivePhaseIcon(t.activePhase),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(widget.sw * 0.025),
                  child: _buildChallenge(context, t),
                ),
              ),
            ],
          ),

          if (_showPhaseTransition)
            Positioned.fill(
              child: AnimatedOpacity(
                opacity: _showPhaseTransition ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 250),
                child: Container(
                  color: Colors.black.withValues(alpha: 0.78),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Fase Berikutnya',
                        style: GoogleFonts.nunito(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: (widget.sh * 0.025).clamp(10.0, 15.0),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: widget.sh * 0.01),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _transitionIcon,
                            color: teamColor,
                            size: (widget.sh * 0.075).clamp(22.0, 44.0),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _transitionLabel,
                            style: GoogleFonts.fredoka(
                              color: teamColor,
                              fontSize: (widget.sh * 0.075).clamp(22.0, 44.0),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ).animate().scale(curve: Curves.elasticOut).fadeIn(),
                      SizedBox(height: widget.sh * 0.01),
                      Text(
                        '60 detik • 5 soal',
                        style: GoogleFonts.nunito(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: (widget.sh * 0.02).clamp(9.0, 13.0),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          if (t.lastFeedback.isNotEmpty)
            Positioned.fill(
              key: ValueKey(t.lastFeedback),
              child: IgnorePointer(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.3),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          (t.lastIsCorrect
                                  ? Icon(
                                      Icons.check_circle_rounded,
                                      color: Colors.green,
                                      size: widget.sh * 0.15,
                                    )
                                  : Icon(
                                      Icons.cancel_rounded,
                                      color: AppColors.incorrect,
                                      size: widget.sh * 0.15,
                                    ))
                              .animate(key: ValueKey('icon_${t.lastFeedback}'))
                              .scale(curve: Curves.elasticOut)
                              .then(delay: t.lastIsCorrect ? null : 0.ms)
                              .shake(hz: t.lastIsCorrect ? 0 : 4),
                          if (t.lastFeedback.isNotEmpty) ...[
                            SizedBox(width: widget.sw * 0.02),
                            Text(
                              t.lastFeedback,
                              style: GoogleFonts.nunito(
                                fontSize: t.lastIsCorrect
                                    ? (widget.sh * 0.08).clamp(24.0, 48.0)
                                    : (widget.sh * 0.06).clamp(16.0, 32.0),
                                fontWeight: FontWeight.w900,
                                color: t.lastIsCorrect
                                    ? Colors.greenAccent
                                    : AppColors.incorrect,
                                shadows: const [
                                  Shadow(
                                    color: Colors.black54,
                                    blurRadius: 4,
                                    offset: Offset(2, 2),
                                  ),
                                ],
                              ),
                            )
                                .animate(
                                    key: ValueKey('text_${t.lastFeedback}'))
                                .fadeIn()
                                .slideX(begin: 0.3),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            )
                .animate(key: ValueKey('overlay_${t.lastFeedback}'))
                .fadeIn(duration: 150.ms)
                .then(delay: 800.ms)
                .fadeOut(duration: 300.ms),
        ],
      ),
    );
  }

  Widget _buildChallenge(BuildContext context, TeamState t) {
    if (t.activePhase == GamePhase.finished) {
      return CompetitiveDoneWidget(teamColor: teamColor, sh: widget.sh);
    }

    final challenge = widget.state.currentChallengeFor(t);
    final qi = t.questionIndex;

    if (t.activePhase == GamePhase.membaca && challenge is MembacaChallenge) {
      return MembacaChallengeWidget(
        key: ValueKey('membaca_${widget.isBlue}_$qi'),
        challenge: challenge,
        teamColor: teamColor,
        isFlipped: false,
        questionIndex: qi,
        onComplete: () => widget.isBlue
            ? ref.read(competitiveProvider.notifier).completeBlue()
            : ref.read(competitiveProvider.notifier).completeRed(),
        onWrong: () => widget.isBlue
            ? ref.read(competitiveProvider.notifier).wrongBlue()
            : ref.read(competitiveProvider.notifier).wrongRed(),
      );
    }

    if (t.activePhase == GamePhase.menulis && challenge is MenulisChallenge) {
      return MenulisChallengeWidget(
        key: ValueKey('menulis_${widget.isBlue}_$qi'),
        challenge: challenge,
        teamColor: teamColor,
        questionIndex: qi,
        onComplete: () => widget.isBlue
            ? ref.read(competitiveProvider.notifier).completeBlue()
            : ref.read(competitiveProvider.notifier).completeRed(),
        onWrong: () => widget.isBlue
            ? ref.read(competitiveProvider.notifier).wrongBlue()
            : ref.read(competitiveProvider.notifier).wrongRed(),
      );
    }

    if (t.activePhase == GamePhase.berhitung &&
        challenge is BerhitungChallenge) {
      return _BerhitungPanel(
        key: ValueKey('berhitung_${widget.isBlue}_$qi'),
        challenge: challenge,
        teamColor: teamColor,
        isFlipped: false,
        questionIndex: qi,
        onComplete: () => widget.isBlue
            ? ref.read(competitiveProvider.notifier).completeBlue()
            : ref.read(competitiveProvider.notifier).completeRed(),
        onWrong: () => widget.isBlue
            ? ref.read(competitiveProvider.notifier).wrongBlue()
            : ref.read(competitiveProvider.notifier).wrongRed(),
      );
    }

    return const SizedBox.shrink();
  }
}

class _TeamHeader extends StatelessWidget {
  final TeamState team;
  final Color teamColor;
  final double headerH;
  final IconData phaseIcon;

  const _TeamHeader({
    required this.team,
    required this.teamColor,
    required this.headerH,
    required this.phaseIcon,
  });

  @override
  Widget build(BuildContext context) {
    final isBlue = team.id == TeamId.blue;
    final fs = (headerH * 0.3).clamp(10.0, 15.0);
    final teamTitle = team.teamName.isEmpty
        ? (isBlue ? 'Tim Biru' : 'Tim Merah')
        : team.teamName;

    return Container(
      height: headerH,
      padding: EdgeInsets.symmetric(horizontal: headerH * 0.3),
      child: Row(
        children: [
          CompetitiveTeamDot(color: teamColor, size: fs * 0.8),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              teamTitle,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.nunito(
                color: teamColor,
                fontWeight: FontWeight.w900,
                fontSize: fs,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Icon(phaseIcon, color: teamColor, size: fs * 1.1),
          const Spacer(),
          _Chip(
            label: '${team.questionIndex}/5',
            bg: Colors.white,
            fg: teamColor,
            fs: fs * 0.9,
          ),
          const SizedBox(width: 6),
          _Chip(
            icon: Icons.star_rounded,
            iconColor: Colors.amber.shade600,
            label: '${team.totalScore}',
            bg: Colors.white,
            fg: teamColor,
            fs: fs * 0.9,
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;
  final double fs;
  final IconData? icon;
  final Color? iconColor;

  const _Chip({
    required this.label,
    required this.bg,
    required this.fg,
    required this.fs,
    this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: fs, color: iconColor ?? fg),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: GoogleFonts.nunito(
              color: fg,
              fontWeight: FontWeight.w800,
              fontSize: fs,
            ),
          ),
        ],
      ),
    );
  }
}

class _BerhitungPanel extends StatefulWidget {
  final BerhitungChallenge challenge;
  final Color teamColor;
  final bool isFlipped;
  final int questionIndex;
  final VoidCallback onComplete;
  final VoidCallback onWrong;

  const _BerhitungPanel({
    super.key,
    required this.challenge,
    required this.teamColor,
    required this.isFlipped,
    required this.questionIndex,
    required this.onComplete,
    required this.onWrong,
  });

  @override
  State<_BerhitungPanel> createState() => _BerhitungPanelState();
}

class _BerhitungPanelState extends State<_BerhitungPanel> {
  late BerhitungDragGame _game;
  bool _completed = false;
  int _currentCount = 0;
  bool _showWrong = false;
  bool _showCorrect = false;

  @override
  void initState() {
    super.initState();
    _initGame();
  }

  @override
  void didUpdateWidget(_BerhitungPanel old) {
    super.didUpdateWidget(old);
    if (old.challenge.emoji != widget.challenge.emoji ||
        old.questionIndex != widget.questionIndex) {
      setState(() {
        _completed = false;
        _currentCount = 0;
        _showWrong = false;
        _showCorrect = false;
        _initGame();
      });
    }
  }

  void _initGame() {
    _game = BerhitungDragGame(
      emoji: widget.challenge.emoji,
      targetCount: widget.challenge.targetCount,
      totalSpawned: widget.challenge.totalSpawned,
      isFlipped: widget.isFlipped,
      onCountChanged: (count) {
        _currentCount = count;
      },
    );
  }

  void _onSubmit() {
    if (_completed || _showWrong || _showCorrect) return;
    if (_currentCount == widget.challenge.targetCount) {
      setState(() => _showCorrect = true);
      _completed = true;
      Future.delayed(const Duration(milliseconds: 600), widget.onComplete);
    } else {
      setState(() => _showWrong = true);
      widget.onWrong();
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (mounted) setState(() => _showWrong = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final h = constraints.maxHeight;
        return Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: constraints.maxWidth * 0.04,
                vertical: h * 0.03,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: widget.teamColor.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Text(
                widget.challenge.question,
                style: GoogleFonts.nunito(
                  fontSize: (h * 0.06).clamp(11.0, 16.0),
                  fontWeight: FontWeight.w800,
                  color: widget.teamColor,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: h * 0.02),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: GameWidget(game: _game),
              ),
            ),
            SizedBox(height: h * 0.02),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _onSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.teamColor,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: h * 0.04),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Submit Jawaban',
                  style: GoogleFonts.nunito(
                    fontSize: (h * 0.05).clamp(12.0, 16.0),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
