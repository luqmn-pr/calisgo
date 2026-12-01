import 'package:flutter/material.dart';
import 'tumbuhan_model.dart';

/// Data untuk Tema Diriku Sendiri
/// Konten: anggota tubuh, identitas diri, pakaian
class DirikuData {
  DirikuData._();

  static const List<TumbuhanModel> listDiriku = [
    // 1. Mata
    TumbuhanModel(
      id: 'diriku_mata',
      nama: 'Mata',
      category: TumbuhanCategory.tubuh,
      emoji: '👁️',
      deskripsi:
          'Mata adalah indera penglihatan kita. Dengan mata kita bisa melihat warna, bentuk, dan semua keindahan di sekitar kita.',
      karakteristik: [
        'Mata berwarna coklat, hitam, atau warna lain.',
        'Kita punya 2 mata di wajah.',
        'Mata bisa berkedip untuk menjaga kebersihan.',
        'Kita harus jaga mata agar tetap sehat!',
      ],
      audioSpeech:
          'Halo teman-teman! Ini adalah Mata. Kita punya dua mata yang bisa melihat segala sesuatu. Mata berwarna-warni dan bisa berkedip. Jaga matamu baik-baik ya!',
      kataTracing: 'MATA',
      colorZones: [
        ColorZoneDefinition(
          id: 'bola_mata',
          label: 'Bola Mata',
          referenceColor: Color(0xFF4E342E),
          hint: 'Warna coklat gelap untuk bola mata',
        ),
        ColorZoneDefinition(
          id: 'putih_mata',
          label: 'Putih Mata',
          referenceColor: Color(0xFFFFFFFF),
          hint: 'Warna putih untuk bagian putih mata',
        ),
      ],
      itemNama: 'Bola Mata',
      itemEmoji: '👁️',
      totalItemDipohon: 8,
      targetKeranjang1: 3,
      targetKeranjang2: 4,
      itemAssetPath: 'assets/tema/diriku/items/item_mata.png',
      treeAssetPath: 'assets/tema/diriku/items/item_mata.png',
      coloringAssetPath: 'assets/tema/diriku/coloring/color_mata.png',
    ),

    // 2. Hidung
    TumbuhanModel(
      id: 'diriku_hidung',
      nama: 'Hidung',
      category: TumbuhanCategory.tubuh,
      emoji: '👃',
      deskripsi:
          'Hidung adalah indera penciuman kita. Hidung membantu kita mencium wangi bunga, harum makanan, dan menghirup udara segar.',
      karakteristik: [
        'Hidung terletak di tengah-tengah wajah.',
        'Kita punya 2 lubang hidung.',
        'Hidung bisa mencium berbagai bau.',
        'Bersin lewat hidung adalah hal yang wajar!',
      ],
      audioSpeech:
          'Ini adalah Hidung! Hidung ada di tengah wajah kita. Dengan hidung kita bisa mencium wanginya bunga dan harum makanan. Ada dua lubang hidung untuk menghirup udara!',
      kataTracing: 'HIDUNG',
      colorZones: [
        ColorZoneDefinition(
          id: 'hidung_utama',
          label: 'Hidung',
          referenceColor: Color(0xFFFFCBA4),
          hint: 'Warna kulit untuk hidung',
        ),
        ColorZoneDefinition(
          id: 'lubang',
          label: 'Lubang Hidung',
          referenceColor: Color(0xFF6D4C41),
          hint: 'Warna coklat tua untuk lubang hidung',
        ),
      ],
      itemNama: 'Hidung',
      itemEmoji: '👃',
      totalItemDipohon: 6,
      targetKeranjang1: 2,
      targetKeranjang2: 3,
      itemAssetPath: 'assets/tema/diriku/items/item_hidung.png',
      treeAssetPath: 'assets/tema/diriku/items/item_hidung.png',
      coloringAssetPath: 'assets/tema/diriku/coloring/color_hidung.png',
    ),

    // 3. Telinga
    TumbuhanModel(
      id: 'diriku_telinga',
      nama: 'Telinga',
      category: TumbuhanCategory.tubuh,
      emoji: '👂',
      deskripsi:
          'Telinga adalah indera pendengaran kita. Dengan telinga kita bisa mendengar suara musik, suara teman, dan suara alam.',
      karakteristik: [
        'Kita punya 2 telinga, di kiri dan kanan.',
        'Telinga berbentuk seperti daun yang melengkung.',
        'Jangan memasukkan benda ke dalam telinga.',
        'Telinga membantu kita mendengar dengan jelas!',
      ],
      audioSpeech:
          'Ini adalah Telinga! Kita punya dua telinga, satu di kanan dan satu di kiri. Telinga membantu kita mendengar semua suara indah di sekitar kita!',
      kataTracing: 'TELINGA',
      colorZones: [
        ColorZoneDefinition(
          id: 'telinga_utama',
          label: 'Daun Telinga',
          referenceColor: Color(0xFFFFCBA4),
          hint: 'Warna kulit untuk telinga',
        ),
        ColorZoneDefinition(
          id: 'lubang_telinga',
          label: 'Lubang Telinga',
          referenceColor: Color(0xFFA1887F),
          hint: 'Warna coklat muda untuk lubang telinga',
        ),
      ],
      itemNama: 'Telinga',
      itemEmoji: '👂',
      totalItemDipohon: 8,
      targetKeranjang1: 4,
      targetKeranjang2: 3,
      itemAssetPath: 'assets/tema/diriku/items/item_telinga.png',
      treeAssetPath: 'assets/tema/diriku/items/item_telinga.png',
      coloringAssetPath: 'assets/tema/diriku/coloring/color_telinga.png',
    ),

    // 4. Tangan
    TumbuhanModel(
      id: 'diriku_tangan',
      nama: 'Tangan',
      category: TumbuhanCategory.tubuh,
      emoji: '🤚',
      deskripsi:
          'Tangan adalah anggota tubuh yang sangat berguna. Kita bisa memegang, menulis, menggambar, dan memeluk orang yang kita sayangi.',
      karakteristik: [
        'Kita punya 2 tangan: kanan dan kiri.',
        'Setiap tangan punya 5 jari.',
        'Total jari kita ada 10 buah!',
        'Cuci tangan selalu sebelum makan ya!',
      ],
      audioSpeech:
          'Ini adalah Tangan! Kita punya dua tangan dengan total 10 jari. Dengan tangan kita bisa memegang pensil, bermain, dan membantu teman. Jangan lupa cuci tangan!',
      kataTracing: 'TANGAN',
      colorZones: [
        ColorZoneDefinition(
          id: 'telapak',
          label: 'Telapak Tangan',
          referenceColor: Color(0xFFFFCBA4),
          hint: 'Warna kulit untuk telapak tangan',
        ),
        ColorZoneDefinition(
          id: 'kuku',
          label: 'Kuku Jari',
          referenceColor: Color(0xFFF8BBD0),
          hint: 'Warna pink muda untuk kuku',
        ),
      ],
      itemNama: 'Jari',
      itemEmoji: '🖐️',
      totalItemDipohon: 10,
      targetKeranjang1: 5,
      targetKeranjang2: 4,
      itemAssetPath: 'assets/tema/diriku/items/item_tangan.png',
      treeAssetPath: 'assets/tema/diriku/items/item_tangan.png',
      coloringAssetPath: 'assets/tema/diriku/coloring/color_tangan.png',
    ),

    // 5. Kaki
    TumbuhanModel(
      id: 'diriku_kaki',
      nama: 'Kaki',
      category: TumbuhanCategory.tubuh,
      emoji: '🦶',
      deskripsi:
          'Kaki membantu kita berdiri, berjalan, berlari, dan melompat! Kaki juga punya 5 jari di setiap kaki.',
      karakteristik: [
        'Kita punya 2 kaki: kanan dan kiri.',
        'Setiap kaki punya 5 jari kaki.',
        'Kita pakai sepatu untuk melindungi kaki.',
        'Kaki membantu kita bergerak ke mana-mana!',
      ],
      audioSpeech:
          'Ini adalah Kaki! Kita punya dua kaki yang membantu kita berjalan dan berlari. Setiap kaki punya 5 jari. Pakai sepatu untuk melindungi kakimu ya!',
      kataTracing: 'KAKI',
      colorZones: [
        ColorZoneDefinition(
          id: 'telapak_kaki',
          label: 'Telapak Kaki',
          referenceColor: Color(0xFFFFCBA4),
          hint: 'Warna kulit untuk telapak kaki',
        ),
        ColorZoneDefinition(
          id: 'kuku_kaki',
          label: 'Kuku Kaki',
          referenceColor: Color(0xFFF8BBD0),
          hint: 'Warna pink untuk kuku kaki',
        ),
      ],
      itemNama: 'Jari Kaki',
      itemEmoji: '🦶',
      totalItemDipohon: 8,
      targetKeranjang1: 3,
      targetKeranjang2: 4,
      itemAssetPath: 'assets/tema/diriku/items/item_kaki.png',
      treeAssetPath: 'assets/tema/diriku/items/item_kaki.png',
      coloringAssetPath: 'assets/tema/diriku/coloring/color_kaki.png',
    ),

    // 6. Rambut
    TumbuhanModel(
      id: 'diriku_rambut',
      nama: 'Rambut',
      category: TumbuhanCategory.tubuh,
      emoji: '💇',
      deskripsi:
          'Rambut tumbuh di atas kepala kita. Rambut melindungi kepala dan bisa disisir agar rapi dan indah.',
      karakteristik: [
        'Rambut tumbuh di kepala kita.',
        'Ada yang rambutnya lurus, ada yang keriting.',
        'Rambut harus disisir agar tetap rapi.',
        'Rambut tumbuh sedikit demi sedikit setiap hari!',
      ],
      audioSpeech:
          'Ini adalah Rambut! Rambut tumbuh di atas kepala dan melindungi kepala kita. Ada rambut yang hitam, coklat, atau warna lainnya. Sisir rambutmu setiap hari ya!',
      kataTracing: 'RAMBUT',
      colorZones: [
        ColorZoneDefinition(
          id: 'rambut_utama',
          label: 'Rambut',
          referenceColor: Color(0xFF3E2723),
          hint: 'Warna coklat gelap atau hitam untuk rambut',
        ),
        ColorZoneDefinition(
          id: 'kilap',
          label: 'Kilap Rambut',
          referenceColor: Color(0xFF8D6E63),
          hint: 'Warna coklat muda untuk efek kilap rambut',
        ),
      ],
      itemNama: 'Helai Rambut',
      itemEmoji: '💇',
      totalItemDipohon: 8,
      targetKeranjang1: 3,
      targetKeranjang2: 4,
      itemAssetPath: 'assets/tema/diriku/items/item_rambut.png',
      treeAssetPath: 'assets/tema/diriku/items/item_rambut.png',
      coloringAssetPath: 'assets/tema/diriku/coloring/color_rambut.png',
    ),

    // 7. Mulut
    TumbuhanModel(
      id: 'diriku_mulut',
      nama: 'Mulut',
      category: TumbuhanCategory.tubuh,
      emoji: '👄',
      deskripsi:
          'Mulut digunakan untuk makan, minum, berbicara, dan tersenyum. Di dalam mulut ada gigi dan lidah yang penting!',
      karakteristik: [
        'Mulut ada di bagian bawah wajah kita.',
        'Di dalam mulut ada gigi dan lidah.',
        'Gigi harus disikat 2 kali sehari.',
        'Mulut juga dipakai untuk berbicara dan bernyanyi!',
      ],
      audioSpeech:
          'Ini adalah Mulut! Dengan mulut kita bisa makan, minum, berbicara, dan bernyanyi. Di dalam mulut ada gigi yang harus disikat setiap hari. Jangan lupa sikat gigi pagi dan malam ya!',
      kataTracing: 'MULUT',
      colorZones: [
        ColorZoneDefinition(
          id: 'bibir',
          label: 'Bibir',
          referenceColor: Color(0xFFE53935),
          hint: 'Warna merah untuk bibir',
        ),
        ColorZoneDefinition(
          id: 'gigi',
          label: 'Gigi',
          referenceColor: Color(0xFFFFFFFF),
          hint: 'Warna putih untuk gigi bersih',
        ),
      ],
      itemNama: 'Gigi',
      itemEmoji: '🦷',
      totalItemDipohon: 8,
      targetKeranjang1: 4,
      targetKeranjang2: 3,
      itemAssetPath: 'assets/tema/diriku/items/item_mulut.png',
      treeAssetPath: 'assets/tema/diriku/items/item_mulut.png',
      coloringAssetPath: 'assets/tema/diriku/coloring/color_mulut.png',
    ),

    // 8. Baju
    TumbuhanModel(
      id: 'diriku_baju',
      nama: 'Baju',
      category: TumbuhanCategory.pakaian,
      emoji: '👕',
      deskripsi:
          'Baju adalah pakaian yang kita kenakan setiap hari untuk melindungi tubuh dan agar penampilan kita rapi dan sopan.',
      karakteristik: [
        'Baju melindungi tubuh kita dari panas dan dingin.',
        'Ada baju seragam untuk sekolah.',
        'Baju harus dicuci agar bersih dan harum.',
        'Kita bisa pilih baju warna favorit kita!',
      ],
      audioSpeech:
          'Ini adalah Baju! Kita pakai baju setiap hari agar tubuh kita terlindungi. Ada baju seragam merah putih untuk sekolah. Baju yang bersih membuat kita nyaman seharian!',
      kataTracing: 'BAJU',
      colorZones: [
        ColorZoneDefinition(
          id: 'badan_baju',
          label: 'Badan Baju',
          referenceColor: Color(0xFF1E88E5),
          hint: 'Warna biru untuk badan baju',
        ),
        ColorZoneDefinition(
          id: 'kerah',
          label: 'Kerah Baju',
          referenceColor: Color(0xFF43A047),
          hint: 'Warna hijau untuk kerah baju',
        ),
      ],
      itemNama: 'Baju',
      itemEmoji: '👕',
      totalItemDipohon: 8,
      targetKeranjang1: 3,
      targetKeranjang2: 4,
      itemAssetPath: 'assets/tema/diriku/items/item_baju.png',
      treeAssetPath: 'assets/tema/diriku/items/item_baju.png',
      coloringAssetPath: 'assets/tema/diriku/coloring/color_baju.png',
    ),
  ];

  static TumbuhanModel getById(String id) {
    return listDiriku.firstWhere(
      (item) => item.id == id,
      orElse: () => listDiriku.first,
    );
  }
}
