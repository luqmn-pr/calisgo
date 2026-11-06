import 'package:flutter/material.dart';
import 'tumbuhan_model.dart';

class TumbuhanData {
  TumbuhanData._();

  static const List<TumbuhanModel> listTumbuhan = [
    // 1. Pohon Mangga (Prototype Unggulan)
    TumbuhanModel(
      id: 'mangga',
      nama: 'Pohon Mangga',
      category: TumbuhanCategory.pohon,
      emoji: '🥭',
      deskripsi:
          'Pohon buah yang rindang dengan daun hijau lebat dan buah mangga yang manis serta kaya vitamin C.',
      karakteristik: [
        'Batangnya kokoh berwarna coklat gelap.',
        'Daunnya rimbun berwarna hijau tua.',
        'Buah mangga matang berwarna kuning atau oranye keemasan.',
        'Rasa buahnya manis, segar, dan menyehatkan!',
      ],
      audioSpeech:
          'Halo teman-teman! Ini adalah Pohon Mangga. Batangnya kuat berwarna coklat, daunnya lebat berwarna hijau, dan buah mangganya manis sekali berwarna kuning oranye!',
      sukuKata: ['MANG', 'GA'],
      kataTracing: 'MANGGA',
      colorZones: [
        ColorZoneDefinition(
          id: 'batang',
          label: 'Batang Pohon',
          referenceColor: Color(0xFF795548), // Coklat
          hint: 'Warna coklat untuk batang pohon',
        ),
        ColorZoneDefinition(
          id: 'daun',
          label: 'Daun Pohon',
          referenceColor: Color(0xFF4CAF50), // Hijau
          hint: 'Warna hijau untuk daun rimbun',
        ),
        ColorZoneDefinition(
          id: 'buah',
          label: 'Buah Mangga',
          referenceColor: Color(0xFFFFB300), // Kuning oranye
          hint: 'Warna kuning atau oranye untuk buah mangga',
        ),
      ],
      itemNama: 'Mangga',
      itemEmoji: '🥭',
      totalItemDipohon: 10,
      targetKeranjang1: 3,
      targetKeranjang2: 4,
      itemAssetPath: 'assets/tema/tumbuhan/items/item_mangga.png',
      treeAssetPath: 'assets/tema/tumbuhan/trees/pohon.png',
    ),

    // 2. Pohon Apel
    TumbuhanModel(
      id: 'apel',
      nama: 'Pohon Apel',
      category: TumbuhanCategory.pohon,
      emoji: '🍎',
      deskripsi:
          'Pohon apel berbuah bulat merah ranum yang renyah dan disukai semua anak.',
      karakteristik: [
        'Tumbuh subur di daerah pegunungan yang sejuk.',
        'Daunnya lonjong berwarna hijau cerah.',
        'Buah apel matang berwarna merah menyala.',
        'Daging buahnya manis, renyah, dan segar.',
      ],
      audioSpeech:
          'Ini adalah Pohon Apel! Buah apel bentuknya bulat dan berwarna merah manis. Sangat renyah saat dimakan!',
      sukuKata: ['A', 'PEL'],
      kataTracing: 'APEL',
      colorZones: [
        ColorZoneDefinition(
          id: 'batang',
          label: 'Batang Pohon',
          referenceColor: Color(0xFF6D4C41),
          hint: 'Warna coklat kayu',
        ),
        ColorZoneDefinition(
          id: 'daun',
          label: 'Daun Pohon',
          referenceColor: Color(0xFF43A047),
          hint: 'Warna hijau daun',
        ),
        ColorZoneDefinition(
          id: 'buah',
          label: 'Buah Apel',
          referenceColor: Color(0xFFE53935), // Merah
          hint: 'Warna merah apel',
        ),
      ],
      itemNama: 'Apel',
      itemEmoji: '🍎',
      totalItemDipohon: 10,
      targetKeranjang1: 2,
      targetKeranjang2: 5,
      itemAssetPath: 'assets/tema/tumbuhan/items/item_apel.png',
      treeAssetPath: 'assets/tema/tumbuhan/trees/pohon.png',
    ),

    // 3. Pohon Jeruk
    TumbuhanModel(
      id: 'jeruk',
      nama: 'Pohon Jeruk',
      category: TumbuhanCategory.pohon,
      emoji: '🍊',
      deskripsi:
          'Pohon jeruk memiliki buah bulat berwarna oranye cerah dan kaya akan vitamin C.',
      karakteristik: [
        'Pohonnya tidak terlalu tinggi tetapi bercabang banyak.',
        'Daunnya mengkilap dan beraroma harum.',
        'Buah jeruk berbentuk bulat berwarna oranye segar.',
        'Rasa buahnya manis bercampur asam menyegarkan!',
      ],
      audioSpeech:
          'Kenalkan, ini Pohon Jeruk! Buahnya bulat berwarna oranye cerah, banyak mengandung air dan vitamin C untuk tubuh sehat!',
      sukuKata: ['JE', 'RUK'],
      kataTracing: 'JERUK',
      colorZones: [
        ColorZoneDefinition(
          id: 'batang',
          label: 'Batang Pohon',
          referenceColor: Color(0xFF8D6E63),
          hint: 'Warna coklat pohon',
        ),
        ColorZoneDefinition(
          id: 'daun',
          label: 'Daun Pohon',
          referenceColor: Color(0xFF2E7D32),
          hint: 'Warna hijau segar',
        ),
        ColorZoneDefinition(
          id: 'buah',
          label: 'Buah Jeruk',
          referenceColor: Color(0xFFFF9800), // Oranye
          hint: 'Warna oranye cerah',
        ),
      ],
      itemNama: 'Jeruk',
      itemEmoji: '🍊',
      totalItemDipohon: 9,
      targetKeranjang1: 4,
      targetKeranjang2: 3,
      itemAssetPath: 'assets/tema/tumbuhan/items/item_jeruk.png',
      treeAssetPath: 'assets/tema/tumbuhan/trees/pohon.png',
    ),

    // 4. Pohon Pisang
    TumbuhanModel(
      id: 'pisang',
      nama: 'Pohon Pisang',
      category: TumbuhanCategory.pohon,
      emoji: '🍌',
      deskripsi:
          'Tanaman dengan daun sangat lebar dan buah pisang yang berkumpul dalam tandan.',
      karakteristik: [
        'Batangnya berlapis-lapis dan banyak mengandung air.',
        'Daunnya sangat lebar dan panjang.',
        'Buah pisang matang berwarna kuning lembut.',
        'Bisa dimakan langsung atau dibuat kue lezat!',
      ],
      audioSpeech:
          'Wah, ini Pohon Pisang! Daunnya sangat lebar dan buah pisangnya berwarna kuning lembut. Monyet juga suka sekali makan pisang!',
      sukuKata: ['PI', 'SANG'],
      kataTracing: 'PISANG',
      colorZones: [
        ColorZoneDefinition(
          id: 'batang',
          label: 'Batang Pisang',
          referenceColor: Color(0xFF81C784),
          hint: 'Warna hijau muda kecoklatan',
        ),
        ColorZoneDefinition(
          id: 'daun',
          label: 'Daun Lebar',
          referenceColor: Color(0xFF388E3C),
          hint: 'Warna hijau daun lebar',
        ),
        ColorZoneDefinition(
          id: 'buah',
          label: 'Sisir Pisang',
          referenceColor: Color(0xFFFFEB3B), // Kuning
          hint: 'Warna kuning pisang',
        ),
      ],
      itemNama: 'Pisang',
      itemEmoji: '🍌',
      totalItemDipohon: 8,
      targetKeranjang1: 2,
      targetKeranjang2: 3,
      itemAssetPath: 'assets/tema/tumbuhan/items/item_pisang.png',
      treeAssetPath: 'assets/tema/tumbuhan/trees/pohon_pisang.png',
    ),
  ];

  static TumbuhanModel getById(String id) {
    return listTumbuhan.firstWhere(
      (element) => element.id == id,
      orElse: () => listTumbuhan.first,
    );
  }
}
