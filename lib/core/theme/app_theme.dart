import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ===========================================================================
/// AppColors — Palet Warna Terpadu Calisgo (Playful Flat Cartoon UI)
///
/// Filosofi Warna:
/// - 🔵 Biru (#1E88E5)   : Membaca (Fokus, cerdas, ramah)
/// - 🟢 Hijau (#43A047)  : Menulis (Tumbuh, segar, motorik)
/// - 🟠 Oranye (#FB8C00) : Berhitung (Energi, logika, ceria)
/// - 🟣 Ungu (#8E24AA)   : Aktivitas Kreatif / Tematik & Mewarnai (Imajinasi)
/// - 🔴 Merah (#E53935)  : Aksen Kompetisi & Tombol Batal/Keluar (Adrenalin, penting)
/// - 🍦 Krem (#FFFDF7)   : Latar Netral Ramah Mata (Kenyamanan visual Smartboard)
/// ===========================================================================
class AppColors {
  AppColors._();

  // ── Unified Subject & Mode Colors ───────────────────────────
  static const Color membacaColor = Color(0xFF1E88E5);    // Biru
  static const Color menulisColor = Color(0xFF43A047);    // Hijau
  static const Color berhitungColor = Color(0xFFFB8C00);  // Oranye
  static const Color kreatifColor = Color(0xFF8E24AA);    // Ungu
  static const Color competitiveColor = Color(0xFFE53935);// Merah
  static const Color neutralCream = Color(0xFFFFFDF7);    // Krem Netral

  // ── Brand Primaries ──────────────────────────────────────────
  static const Color primary = Color(0xFF1E88E5);
  static const Color primaryDark = Color(0xFF1565C0);
  static const Color primaryLight = Color(0xFFBBDEFB);

  // ── Teams ────────────────────────────────────────────────────
  static const Color teamBlue = Color(0xFF1E88E5);
  static const Color teamRed = Color(0xFFE53935);

  // ── Surfaces & Backgrounds ───────────────────────────────────
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFFFFDF7); // Krem Netral Utama
  static const Color scaffoldAlt = Color(0xFFFFF8E7); // Krem Hangat Lembut

  // ── Text & Contrast ──────────────────────────────────────────
  static const Color textDark = Color(0xFF263238);   // Charcoal ramah anak
  static const Color textMedium = Color(0xFF546E7A); // Slate abu-abu lembut
  static const Color textLight = Color(0xFF90A4AE);

  // ── Feedback ─────────────────────────────────────────────────
  static const Color correct = Color(0xFF43A047);
  static const Color incorrect = Color(0xFFE53935);
  static const Color neutral = Color(0xFFFFB300);
}

/// ===========================================================================
/// AppTypography — Standar Tipografi Ramah Anak Calisgo
///
/// Standar Huruf:
/// - Fredoka : Judul Halaman & Judul Kartu (Membulat, tegas, ceria, mudah dieja)
/// - Nunito  : Deskripsi, Instruksi, Label & Tombol (Keterbacaan tinggi, bersih)
/// ===========================================================================
class AppTypography {
  AppTypography._();

  /// Judul Halaman Utama (28–36 sp)
  static TextStyle pageTitle({
    double fontSize = 32,
    Color color = AppColors.textDark,
    FontWeight fontWeight = FontWeight.w700,
  }) =>
      GoogleFonts.fredoka(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: 0.5,
      );

  /// Judul Kartu & Kategori (22–28 sp)
  static TextStyle cardTitle({
    double fontSize = 24,
    Color color = AppColors.textDark,
    FontWeight fontWeight = FontWeight.w700,
  }) =>
      GoogleFonts.fredoka(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
      );

  /// Deskripsi & Instruksi Pembelajaran (16–22 sp)
  static TextStyle body({
    double fontSize = 16,
    Color color = AppColors.textDark,
    FontWeight fontWeight = FontWeight.w700,
  }) =>
      GoogleFonts.nunito(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
      );

  /// Tombol & Tindakan Interaktif (14–18 sp)
  static TextStyle button({
    double fontSize = 16,
    Color color = Colors.white,
    FontWeight fontWeight = FontWeight.w900,
  }) =>
      GoogleFonts.nunito(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: 0.5,
      );
}

/// ===========================================================================
/// AppTheme — Konfigurasi Global Material 3
/// ===========================================================================
class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
        surface: AppColors.surface,
      ),
      scaffoldBackgroundColor: AppColors.background,
      textTheme: GoogleFonts.nunitoTextTheme().copyWith(
        displayLarge: GoogleFonts.fredoka(
          fontSize: 44,
          fontWeight: FontWeight.w700,
          color: AppColors.textDark,
        ),
        displayMedium: GoogleFonts.fredoka(
          fontSize: 34,
          fontWeight: FontWeight.w700,
          color: AppColors.textDark,
        ),
        headlineLarge: GoogleFonts.fredoka(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: AppColors.textDark,
        ),
        headlineMedium: GoogleFonts.fredoka(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: AppColors.textDark,
        ),
        titleLarge: GoogleFonts.fredoka(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.textDark,
        ),
        bodyLarge: GoogleFonts.nunito(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.textDark,
        ),
        bodyMedium: GoogleFonts.nunito(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textMedium,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 6,
        shadowColor: Colors.black.withValues(alpha: 0.12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        color: AppColors.surface,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          elevation: 4,
          textStyle: GoogleFonts.nunito(
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}
