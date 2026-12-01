import 'package:flutter/material.dart';

enum TumbuhanCategory {
  // Tumbuhan
  pohon('🌳', 'Pohon'),
  bunga('🌸', 'Bunga'),
  buah('🍎', 'Buah'),
  sayur('🥦', 'Sayur'),

  // Binatang
  darat('🦁', 'Satwa Darat'),
  air('🐟', 'Satwa Air'),
  udara('🦅', 'Satwa Udara'),

  // Diriku Sendiri
  tubuh('👤', 'Anggota Tubuh'),
  pakaian('👕', 'Pakaian'),

  // Lingkunganku
  rumah('🏠', 'Benda Rumah'),
  sekolah('🏫', 'Benda Sekolah');

  final String emoji;
  final String label;
  const TumbuhanCategory(this.emoji, this.label);
}

class ColorZoneDefinition {
  final String id;
  final String label;
  final Color referenceColor; // Warna asli sesuai acuan
  final String hint;

  const ColorZoneDefinition({
    required this.id,
    required this.label,
    required this.referenceColor,
    required this.hint,
  });
}

class TumbuhanModel {
  final String id;
  final String nama;
  final TumbuhanCategory category;
  final String emoji;
  final String deskripsi;
  final List<String> karakteristik;
  final String audioSpeech; // Teks lengkap yang diucapkan oleh TTS

  // Step 1: Menyusun Suku Kata
  final List<String> sukuKata;

  // Step 2: Menulis (Tracing)
  final String kataTracing;

  // Step 3: Berhitung (2 Keranjang)
  final String itemNama;
  final String itemEmoji;
  final int totalItemDipohon;
  final int targetKeranjang1;
  final int targetKeranjang2;

  // Step 4: Mewarnai (Coloring)
  final List<ColorZoneDefinition> colorZones;
  final Color baseOutlineColor;

  // Asset PNG paths (opsional — jika null, fallback ke emoji)
  final String? itemAssetPath; // misal: 'assets/tema/tumbuhan/items/item_mangga.png'
  final String? treeAssetPath; // misal: 'assets/tema/tumbuhan/trees/pohon.png'
  final String? treeBareAssetPath; // pohon kosong tanpa buah untuk game petik buah
  final String? coloringAssetPath; // misal: 'assets/tema/tumbuhan/coloring/color_pohon_mangga.png'

  const TumbuhanModel({
    required this.id,
    required this.nama,
    required this.category,
    required this.emoji,
    required this.deskripsi,
    required this.karakteristik,
    required this.audioSpeech,
    this.sukuKata = const [],
    required this.kataTracing,
    required this.colorZones,
    this.baseOutlineColor = const Color(0xFF37474F),
    required this.itemNama,
    required this.itemEmoji,
    required this.totalItemDipohon,
    required this.targetKeranjang1,
    required this.targetKeranjang2,
    this.itemAssetPath,
    this.treeAssetPath,
    this.treeBareAssetPath,
    this.coloringAssetPath,
  });

  /// Mengembalikan daftar suku kata efektif (fallback otomatis jika sukuKata kosong)
  List<String> get effectiveSukuKata {
    if (sukuKata.isNotEmpty) return sukuKata;
    if (kataTracing.length <= 3) return [kataTracing];
    final mid = (kataTracing.length / 2).ceil();
    return [kataTracing.substring(0, mid), kataTracing.substring(mid)];
  }

  /// Mengembalikan daftar huruf satu per satu (misal 'JERUK' -> ['J', 'E', 'R', 'U', 'K'])
  List<String> get effectiveHuruf {
    return kataTracing.toUpperCase().replaceAll(' ', '').split('');
  }
}
