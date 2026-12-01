import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/app_sizes.dart';

/// Badge skor responsif untuk ditampilkan di header layar belajar & tim.
class ScoreBadge extends StatelessWidget {
  final int score;
  final Color? color;
  final double? fontSize;

  const ScoreBadge({
    super.key,
    required this.score,
    this.color,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    final badgeColor = color ?? AppColors.primary;
    final resolvedFontSize = fontSize ?? context.fs(18);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: EdgeInsets.symmetric(
        horizontal: context.sw(14),
        vertical: context.sh(6),
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: badgeColor.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.star_rounded,
            color: Colors.amber.shade600,
            size: context.fs(22),
          ),
          SizedBox(width: context.sw(6)),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: Text(
              '$score',
              key: ValueKey(score),
              style: GoogleFonts.nunito(
                color: badgeColor,
                fontWeight: FontWeight.w900,
                fontSize: resolvedFontSize,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
