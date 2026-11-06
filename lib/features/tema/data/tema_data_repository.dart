import 'package:flutter/material.dart';
import 'binatang_data.dart';
import 'diriku_data.dart';
import 'lingkungan_data.dart';
import 'tumbuhan_data.dart';
import 'tumbuhan_model.dart';

enum TemaType {
  diriku(
    id: 'diriku',
    title: 'Tema "Diriku Sendiri"',
    shortTitle: 'Diriku Sendiri',
    subtitle: 'Pengenalan Anggota Tubuh, Pakaian & Identitas Diri',
    emoji: '👧',
    assetPath: 'assets/images/tema_diriku.png',
    gradientColors: [Color(0xFFFF7043), Color(0xFFF4511E)], // Warm Orange / Coral
    shadowColor: Color(0xFFBF360C),
    headerBgColors: [Color(0xFFFBE9E7), Color(0xFFFFCCBC)],
    filterCategories: [
      TumbuhanCategory.tubuh,
      TumbuhanCategory.pakaian,
    ],
  ),
  lingkunganku(
    id: 'lingkunganku',
    title: 'Tema "Lingkunganku"',
    shortTitle: 'Lingkunganku',
    subtitle: 'Benda-benda di Sekitar Rumah & Sekolah Kita',
    emoji: '🏫',
    assetPath: 'assets/images/tema_lingkungan.png',
    gradientColors: [Color(0xFFFFA726), Color(0xFFFB8C00)], // Warm Amber Orange
    shadowColor: Color(0xFFE65100),
    headerBgColors: [Color(0xFFFFF3E0), Color(0xFFFFE0B2)],
    filterCategories: [
      TumbuhanCategory.rumah,
      TumbuhanCategory.sekolah,
    ],
  ),
  binatang(
    id: 'binatang',
    title: 'Tema "Binatang"',
    shortTitle: 'Binatang',
    subtitle: 'Ragam Satwa Darat, Air, dan Udara yang Menggemaskan',
    emoji: '🦁',
    assetPath: 'assets/images/tema_binatang.png',
    gradientColors: [Color(0xFFFFB74D), Color(0xFFF57C00)], // Lion Golden Orange
    shadowColor: Color(0xFFE65100),
    headerBgColors: [Color(0xFFFFF8E1), Color(0xFFFFECB3)],
    filterCategories: [
      TumbuhanCategory.darat,
      TumbuhanCategory.air,
      TumbuhanCategory.udara,
    ],
  ),
  tumbuhan(
    id: 'tumbuhan',
    title: 'Tema "Tumbuhan"',
    shortTitle: 'Tumbuhan',
    subtitle: 'Pohon-pohon Buah di Alam Terbuka',
    emoji: '🌳',
    assetPath: 'assets/images/tema_tumbuhan.png',
    gradientColors: [Color(0xFF66BB6A), Color(0xFF388E3C)], // Fresh Garden Green
    shadowColor: Color(0xFF1B5E20),
    headerBgColors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
    filterCategories: [
      TumbuhanCategory.pohon,
    ],
  );

  final String id;
  final String title;
  final String shortTitle;
  final String subtitle;
  final String emoji;
  final String assetPath;
  final List<Color> gradientColors;
  final Color shadowColor;
  final List<Color> headerBgColors;
  final List<TumbuhanCategory> filterCategories;

  const TemaType({
    required this.id,
    required this.title,
    required this.shortTitle,
    required this.subtitle,
    required this.emoji,
    required this.assetPath,
    required this.gradientColors,
    required this.shadowColor,
    required this.headerBgColors,
    required this.filterCategories,
  });

  static TemaType fromId(String id) {
    return TemaType.values.firstWhere(
      (t) => t.id == id,
      orElse: () => TemaType.tumbuhan,
    );
  }
}

class TemaDataRepository {
  TemaDataRepository._();

  /// Mengambil semua item berdasarkan tema
  static List<TumbuhanModel> getItemsByTema(TemaType type) {
    switch (type) {
      case TemaType.diriku:
        return DirikuData.listDiriku;
      case TemaType.lingkunganku:
        return LingkunganData.listLingkungan;
      case TemaType.binatang:
        return BinatangData.listBinatang;
      case TemaType.tumbuhan:
        return TumbuhanData.listTumbuhan;
    }
  }

  /// Mengambil seluruh item dari 4 tema
  static List<TumbuhanModel> getAllItems() {
    return [
      ...DirikuData.listDiriku,
      ...LingkunganData.listLingkungan,
      ...BinatangData.listBinatang,
      ...TumbuhanData.listTumbuhan,
    ];
  }

  /// Menemukan item tunggal berdasarkan id dari seluruh 4 tema
  static TumbuhanModel getItemById(String id) {
    if (id.startsWith('diriku_')) {
      return DirikuData.getById(id);
    } else if (id.startsWith('lingkungan_')) {
      return LingkunganData.getById(id);
    } else if (id.startsWith('binatang_')) {
      return BinatangData.getById(id);
    } else {
      return TumbuhanData.getById(id);
    }
  }

  /// Menentukan TemaType dari sebuah item ID
  static TemaType getTemaTypeByItemId(String id) {
    if (id.startsWith('diriku_')) {
      return TemaType.diriku;
    } else if (id.startsWith('lingkungan_')) {
      return TemaType.lingkunganku;
    } else if (id.startsWith('binatang_')) {
      return TemaType.binatang;
    } else {
      return TemaType.tumbuhan;
    }
  }
}
