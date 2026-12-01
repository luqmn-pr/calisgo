import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/competitive_provider.dart';
import 'widgets/competitive_overlays.dart';
import 'widgets/competitive_team_panel.dart';

class CompetitiveScreen extends ConsumerStatefulWidget {
  const CompetitiveScreen({super.key});

  @override
  ConsumerState<CompetitiveScreen> createState() => _CompetitiveScreenState();
}

class _CompetitiveScreenState extends ConsumerState<CompetitiveScreen> {
  Timer? _countdownTimer;
  Timer? _gameTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(competitiveProvider.notifier).restart();
      ref.read(competitiveProvider.notifier).startCountdown();
      _startCountdown();
    });
  }

  void _doRestart() {
    _countdownTimer?.cancel();
    _gameTimer?.cancel();
    ref.read(competitiveProvider.notifier).restart();
    ref.read(competitiveProvider.notifier).startCountdown();
    _startCountdown();
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      final s = ref.read(competitiveProvider);
      if (s.phase != GamePhase.countdown) {
        t.cancel();
        _startGameTimer();
      } else {
        ref.read(competitiveProvider.notifier).tickCountdown();
      }
    });
  }

  void _startGameTimer() {
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      final s = ref.read(competitiveProvider);
      if (s.phase == GamePhase.finished) {
        t.cancel();
      } else if (s.phase != GamePhase.countdown) {
        ref.read(competitiveProvider.notifier).tickTimer();
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _gameTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(competitiveProvider);

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final sw = constraints.maxWidth;
          final sh = constraints.maxHeight;
          return Stack(
            children: [
              _GameBody(state: state, sw: sw, sh: sh),
              if (state.phase == GamePhase.countdown)
                CompetitiveCountdownOverlay(
                  value: state.countdownValue,
                  sw: sw,
                  sh: sh,
                ),
              if (state.phase == GamePhase.finished)
                CompetitiveResultOverlay(
                  state: state,
                  sw: sw,
                  sh: sh,
                  onRestart: _doRestart,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _GameBody extends StatelessWidget {
  final CompetitiveState state;
  final double sw;
  final double sh;

  const _GameBody({required this.state, required this.sw, required this.sh});

  @override
  Widget build(BuildContext context) {
    final dividerW = sw * 0.065;
    final panelW = (sw - dividerW) / 2;

    return Row(
      children: [
        Expanded(
          child: CompetitiveTeamPanel(
            state: state,
            isBlue: true,
            sw: panelW,
            sh: sh,
          ),
        ),
        CompetitiveCenterDivider(state: state, dividerW: dividerW, sh: sh),
        Expanded(
          child: CompetitiveTeamPanel(
            state: state,
            isBlue: false,
            sw: panelW,
            sh: sh,
          ),
        ),
      ],
    );
  }
}
