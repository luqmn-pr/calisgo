import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/app_sizes.dart';

/// ===========================================================================
/// PlayfulUI Kit — Sistem Desain Terpadu Calisgo (Playful Flat Cartoon UI)
///
/// Karakteristik Komponen:
/// - Bentuk membulat bersahabat (BorderRadius 20–28 dp)
/// - Warna cerah terkontrol (Palet Terpadu: Biru, Hijau, Oranye, Ungu, Merah, Krem)
/// - Outline lembut (Border 2.0–2.5 dp)
/// - Bayangan berlapis ringan (Soft Cheerful Shadows)
/// - Tipografi ganda: Fredoka untuk judul utama, Nunito untuk deskripsi & tombol
/// - Responsivitas tinggi untuk Smartboard & Tablet
/// ===========================================================================

/// 1. Latar Belakang Pemandangan Alam Kartun 2D Datar (Playful Flat Scenery)
/// Tidak mengganggu konten, memberikan kedalaman lembut dan atmosfer ceria.
class PlayfulBackgroundScenery extends StatelessWidget {
  final Widget child;
  final List<Color>? skyColors;
  final Color hillColor1;
  final Color hillColor2;

  const PlayfulBackgroundScenery({
    super.key,
    required this.child,
    this.skyColors,
    this.hillColor1 = const Color(0xFFC8E6C9),
    this.hillColor2 = const Color(0xFFA5D6A7),
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // ── 1. Langit Bergradasi Ceria & Hangat ───────────────────
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: skyColors ??
                  const [
                    Color(0xFF80D8FF), // Biru langit cerah atas
                    Color(0xFFB3E5FC), // Biru muda tengah
                    Color(0xFFE1F5FE), // Transisi lembut
                    Color(0xFFDCEDC8), // Bukit hijau muda
                    Color(0xFF81C784), // Rumput segar bawah
                  ],
              stops: skyColors != null
                  ? null
                  : const [0.0, 0.30, 0.60, 0.82, 1.0],
            ),
          ),
        ),

        // ── 2. Lukisan Perbukitan Rumput 2D Kartun ───────────────
        Positioned.fill(
          child: CustomPaint(
            painter: _RollingHillsPainter(
              hillColorBack: hillColor1,
              hillColorFront: hillColor2,
            ),
          ),
        ),

        // ── 3. Awan Lembut & Bintang Latar ────────────────────────
        Positioned(
          top: 14,
          left: 20,
          child: Icon(
            Icons.cloud_rounded,
            size: 68,
            color: Colors.white.withValues(alpha: 0.55),
          ),
        ),
        Positioned(
          top: 20,
          right: 32,
          child: Icon(
            Icons.cloud_rounded,
            size: 78,
            color: Colors.white.withValues(alpha: 0.55),
          ),
        ),
        Positioned(
          bottom: 24,
          left: 28,
          child: Icon(
            Icons.star_rounded,
            size: 18,
            color: const Color(0xFFFFD54F).withValues(alpha: 0.65),
          ),
        ),
        Positioned(
          bottom: 30,
          right: 36,
          child: Icon(
            Icons.star_rounded,
            size: 16,
            color: const Color(0xFFFFD54F).withValues(alpha: 0.65),
          ),
        ),

        // ── 4. Konten Layar Utama ────────────────────────────────
        child,
      ],
    );
  }
}

class _RollingHillsPainter extends CustomPainter {
  final Color hillColorBack;
  final Color hillColorFront;

  _RollingHillsPainter({
    required this.hillColorBack,
    required this.hillColorFront,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Bukit Belakang
    final paintBack = Paint()
      ..color = hillColorBack.withValues(alpha: 0.50)
      ..style = PaintingStyle.fill;

    final pathBack = Path()
      ..moveTo(0, h * 0.72)
      ..quadraticBezierTo(w * 0.25, h * 0.64, w * 0.52, h * 0.72)
      ..quadraticBezierTo(w * 0.82, h * 0.80, w, h * 0.70)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(pathBack, paintBack);

    // Bukit Depan
    final paintFront = Paint()
      ..color = hillColorFront.withValues(alpha: 0.70)
      ..style = PaintingStyle.fill;

    final pathFront = Path()
      ..moveTo(0, h * 0.82)
      ..quadraticBezierTo(w * 0.35, h * 0.75, w * 0.68, h * 0.84)
      ..quadraticBezierTo(w * 0.88, h * 0.88, w, h * 0.80)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(pathFront, paintFront);

    // Titik-titik Bunga Padang Rumput Ceria
    final flowerPaint = Paint()..style = PaintingStyle.fill;
    final flowerSpots = [
      Offset(w * 0.10, h * 0.90),
      Offset(w * 0.25, h * 0.93),
      Offset(w * 0.45, h * 0.88),
      Offset(w * 0.65, h * 0.94),
      Offset(w * 0.82, h * 0.91),
      Offset(w * 0.94, h * 0.87),
    ];

    for (int i = 0; i < flowerSpots.length; i++) {
      flowerPaint.color = (i % 2 == 0)
          ? const Color(0xFFFFEB3B).withValues(alpha: 0.6)
          : Colors.white.withValues(alpha: 0.6);
      canvas.drawCircle(flowerSpots[i], 3.5, flowerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RollingHillsPainter oldDelegate) => false;
}

/// 2. Tombol Speaker Audio Standar Ramah Anak TK
/// Membantu anak yang belum lancar membaca untuk mendengar instruksi / kata.
class CalisgoSpeakerButton extends StatefulWidget {
  final VoidCallback onPressed;
  final double size;
  final Color color;
  final String? tooltip;

  const CalisgoSpeakerButton({
    super.key,
    required this.onPressed,
    this.size = 52,
    this.color = const Color(0xFF0288D1),
    this.tooltip,
  });

  @override
  State<CalisgoSpeakerButton> createState() => _CalisgoSpeakerButtonState();
}

class _CalisgoSpeakerButtonState extends State<CalisgoSpeakerButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.90).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveSize = context.sw(widget.size).clamp(44.0, 60.0);

    return ScaleTransition(
      scale: _scaleAnimation,
      child: GestureDetector(
        onTapDown: (_) {
          setState(() => _isPressed = true);
          _pulseController.forward();
        },
        onTapUp: (_) {
          setState(() => _isPressed = false);
          _pulseController.reverse();
          widget.onPressed();
        },
        onTapCancel: () {
          setState(() => _isPressed = false);
          _pulseController.reverse();
        },
        child: Container(
          width: effectiveSize,
          height: effectiveSize,
          decoration: BoxDecoration(
            color: widget.color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
            border: Border.all(
              color: widget.color.withValues(alpha: 0.4),
              width: 2.2,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: _isPressed ? 0.35 : 0.15),
                blurRadius: _isPressed ? 3 : 8,
                offset: Offset(0, _isPressed ? 1 : 3),
              ),
            ],
          ),
          child: Center(
            child: Icon(
              Icons.volume_up_rounded,
              color: widget.color,
              size: effectiveSize * 0.54,
            ),
          ),
        ),
      ),
    );
  }
}

/// 3. Tombol 3D Tactile Bergaya Mainan (Duolingo Toy Block Button)
/// Memiliki ketebalan fisik, respons sentuh 150 ms, dan target sentuh besar.
class Tactile3DButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final Widget? icon;
  final Widget? suffixIcon;
  final String label;
  final Color primaryColor;
  final Color? shadowColor;
  final Color textColor;
  final double? fontSize;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final double depth;

  const Tactile3DButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon,
    this.suffixIcon,
    this.primaryColor = AppColors.menulisColor,
    this.shadowColor,
    this.textColor = Colors.white,
    this.fontSize,
    this.padding,
    this.borderRadius = 18,
    this.depth = 4.0,
  });

  @override
  State<Tactile3DButton> createState() => _Tactile3DButtonState();
}

class _Tactile3DButtonState extends State<Tactile3DButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final effectiveShadowColor = widget.shadowColor ??
        HSLColor.fromColor(widget.primaryColor)
            .withLightness((HSLColor.fromColor(widget.primaryColor).lightness - 0.22).clamp(0.0, 1.0))
            .toColor();

    final isDisabled = widget.onPressed == null;

    return GestureDetector(
      onTapDown: isDisabled ? null : (_) => setState(() => _isPressed = true),
      onTapUp: isDisabled
          ? null
          : (_) {
              setState(() => _isPressed = false);
              widget.onPressed?.call();
            },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 70),
        margin: EdgeInsets.only(
          top: _isPressed ? widget.depth : 0,
          bottom: _isPressed ? 0 : widget.depth,
        ),
        padding: widget.padding ??
            EdgeInsets.symmetric(
              horizontal: context.sw(18),
              vertical: context.sh(10),
            ),
        decoration: BoxDecoration(
          color: isDisabled ? Colors.grey.shade400 : widget.primaryColor,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          boxShadow: [
            if (!_isPressed && !isDisabled)
              BoxShadow(
                color: effectiveShadowColor,
                offset: Offset(0, widget.depth),
                blurRadius: 0,
              ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.icon != null) ...[
              widget.icon!,
              SizedBox(width: context.sw(6)),
            ],
            Flexible(
              child: Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.nunito(
                  fontSize: widget.fontSize ?? context.fs(13.5),
                  fontWeight: FontWeight.w900,
                  color: widget.textColor,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            if (widget.suffixIcon != null) ...[
              SizedBox(width: context.sw(6)),
              widget.suffixIcon!,
            ],
          ],
        ),
      ),
    );
  }
}

/// 4. Kartu Bermain Playful 3D Tactile UI
/// Sudut melengkung ramah anak (22–26 dp), garis tepi ceria, bayangan 3D berkedalaman.
class GameCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color backgroundColor;
  final Color? borderColor;
  final double borderRadius;
  final double elevation;

  const GameCard({
    super.key,
    required this.child,
    this.padding,
    this.backgroundColor = Colors.white,
    this.borderColor,
    this.borderRadius = 22,
    this.elevation = 4.5,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBorder = borderColor ?? const Color(0xFFFFE082);
    final bevelColor = (borderColor != null)
        ? HSLColor.fromColor(borderColor!)
            .withLightness((HSLColor.fromColor(borderColor!).lightness - 0.18).clamp(0.0, 1.0))
            .toColor()
            .withValues(alpha: 0.35)
        : const Color(0xFFFFD54F).withValues(alpha: 0.35);

    return Container(
      padding: padding ??
          EdgeInsets.symmetric(
            horizontal: context.sw(16),
            vertical: context.sh(12),
          ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: effectiveBorder,
          width: 2.2,
        ),
        boxShadow: [
          // 3D Bottom Bevel Shadow
          BoxShadow(
            color: bevelColor,
            blurRadius: 0,
            offset: Offset(0, elevation),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: elevation * 2,
            offset: Offset(0, elevation),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// 5. Balok Huruf Mainan 3D Tactile untuk Anak TK
class TactileAlphabetBlock extends StatefulWidget {
  final String letter;
  final Color color;
  final VoidCallback? onTap;
  final double size;
  final String? subLabel;

  const TactileAlphabetBlock({
    super.key,
    required this.letter,
    required this.color,
    this.onTap,
    this.size = 56,
    this.subLabel,
  });

  @override
  State<TactileAlphabetBlock> createState() => _TactileAlphabetBlockState();
}

class _TactileAlphabetBlockState extends State<TactileAlphabetBlock> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    const depth = 4.5;
    final shadowColor = HSLColor.fromColor(widget.color)
        .withLightness((HSLColor.fromColor(widget.color).lightness - 0.22).clamp(0.0, 1.0))
        .toColor();

    final highlightColor = HSLColor.fromColor(widget.color)
        .withLightness((HSLColor.fromColor(widget.color).lightness + 0.15).clamp(0.0, 1.0))
        .toColor();

    return GestureDetector(
      onTapDown: widget.onTap == null ? null : (_) => setState(() => _isPressed = true),
      onTapUp: widget.onTap == null
          ? null
          : (_) {
              setState(() => _isPressed = false);
              widget.onTap?.call();
            },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 60),
        width: context.sw(widget.size),
        height: context.sw(widget.size),
        margin: EdgeInsets.only(
          top: _isPressed ? depth : 0,
          bottom: _isPressed ? 0 : depth,
        ),
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: highlightColor,
            width: 2.0,
          ),
          boxShadow: [
            if (!_isPressed)
              BoxShadow(
                color: shadowColor,
                offset: const Offset(0, depth),
                blurRadius: 0,
              ),
          ],
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.letter,
                style: GoogleFonts.fredoka(
                  fontSize: context.fs(widget.size * 0.44),
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      offset: const Offset(0, 1.5),
                    ),
                  ],
                ),
              ),
              if (widget.subLabel != null) ...[
                Text(
                  widget.subLabel!,
                  style: GoogleFonts.nunito(
                    fontSize: context.fs(8),
                    fontWeight: FontWeight.w800,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 6. Slot Baki Balok Huruf
class IndentedPuzzleSlot extends StatelessWidget {
  final Widget? content;
  final int index;
  final VoidCallback? onTap;
  final double size;

  const IndentedPuzzleSlot({
    super.key,
    this.content,
    required this.index,
    this.onTap,
    this.size = 56,
  });

  @override
  Widget build(BuildContext context) {
    final isOccupied = content != null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: context.sw(size),
        height: context.sw(size),
        decoration: BoxDecoration(
          color: isOccupied ? Colors.transparent : const Color(0xFFF1F3F4),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isOccupied
                ? Colors.transparent
                : const Color(0xFFB0BEC5),
            width: 2.2,
            strokeAlign: BorderSide.strokeAlignCenter,
          ),
          boxShadow: isOccupied
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 3,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: isOccupied
            ? content!
            : Center(
                child: Container(
                  width: context.sw(10),
                  height: context.sw(10),
                  decoration: const BoxDecoration(
                    color: Color(0xFFCFD8DC),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
      ),
    );
  }
}
