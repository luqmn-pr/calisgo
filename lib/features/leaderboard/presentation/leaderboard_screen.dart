import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/database/battle_database.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_sizes.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  List<BattleResult> _history = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final history = await BattleDatabase.getHistory();
    if (!mounted) return;
    setState(() {
      _history = history;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.sw(16),
                vertical: context.sh(14),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: AppColors.textDark,
                    ),
                    onPressed: () => context.pop(),
                  ),
                  SizedBox(width: context.sw(8)),
                  Icon(
                    Icons.emoji_events_rounded,
                    color: Colors.amber.shade700,
                    size: context.fs(28),
                  ),
                  SizedBox(width: context.sw(8)),
                  Text(
                    'Riwayat Pertarungan',
                    style: GoogleFonts.fredoka(
                      fontSize: context.fs(24),
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _history.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.sports_esports_rounded,
                                size: context.fs(48),
                                color: AppColors.textLight,
                              ),
                              SizedBox(height: context.sh(8)),
                              Text(
                                'Belum ada pertarungan!\nAyo mulai mode Kompetisi!',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.nunito(
                                  fontSize: context.fs(18),
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textMedium,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.symmetric(
                            horizontal: context.sw(20),
                            vertical: context.sh(8),
                          ),
                          itemCount: _history.length,
                          itemBuilder: (context, i) {
                            return _ResultCard(res: _history[i]);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final BattleResult res;

  const _ResultCard({required this.res});

  @override
  Widget build(BuildContext context) {
    final dateObj = DateTime.tryParse(res.date);
    final dateStr = dateObj != null
        ? '${dateObj.day}/${dateObj.month}/${dateObj.year} ${dateObj.hour}:${dateObj.minute.toString().padLeft(2, '0')}'
        : res.date;

    final isBlueWin = res.blueScore > res.redScore;
    final isRedWin = res.redScore > res.blueScore;
    final isDraw = res.blueScore == res.redScore;

    return Container(
      margin: EdgeInsets.only(bottom: context.sh(12)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: context.sh(6)),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Text(
              dateStr,
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                fontSize: context.fs(12),
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(context.sw(16)),
            child: Row(
              children: [
                Expanded(
                  child: _TeamResultColumn(
                    name: res.blueName,
                    score: res.blueScore,
                    color: AppColors.teamBlue,
                    isWinner: isBlueWin,
                  ),
                ),
                Text(
                  'VS',
                  style: GoogleFonts.fredoka(
                    fontWeight: FontWeight.w700,
                    fontSize: context.fs(20),
                    color: Colors.grey.shade400,
                  ),
                ),
                Expanded(
                  child: _TeamResultColumn(
                    name: res.redName,
                    score: res.redScore,
                    color: AppColors.teamRed,
                    isWinner: isRedWin,
                  ),
                ),
              ],
            ),
          ),
          if (isDraw)
            Padding(
              padding: EdgeInsets.only(bottom: context.sh(8)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.handshake_rounded,
                    size: context.fs(14),
                    color: Colors.grey.shade600,
                  ),
                  SizedBox(width: context.sw(4)),
                  Text(
                    'SERI',
                    style: GoogleFonts.nunito(
                      fontSize: context.fs(12),
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _TeamResultColumn extends StatelessWidget {
  final String name;
  final int score;
  final Color color;
  final bool isWinner;

  const _TeamResultColumn({
    required this.name,
    required this.score,
    required this.color,
    required this.isWinner,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: context.sw(10),
              height: context.sw(10),
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            SizedBox(width: context.sw(6)),
            Flexible(
              child: Text(
                name,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.nunito(
                  fontWeight: FontWeight.w800,
                  fontSize: context.fs(15),
                  color: color,
                ),
              ),
            ),
          ],
        ),
        Text(
          '$score',
          style: GoogleFonts.nunito(
            fontWeight: FontWeight.w900,
            fontSize: context.fs(26),
            color: color,
          ),
        ),
        if (isWinner)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.military_tech_rounded,
                size: context.fs(13),
                color: Colors.orange,
              ),
              SizedBox(width: context.sw(2)),
              Text(
                'WINNER',
                style: GoogleFonts.nunito(
                  fontSize: context.fs(10),
                  color: Colors.orange,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
