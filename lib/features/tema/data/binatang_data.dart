import 'package:flutter/material.dart';
import 'tumbuhan_model.dart';

/// Data untuk Tema Binatang (6 Satwa Pilihan: Darat, Air, dan Udara)
class BinatangData {
  BinatangData._();

  static const List<TumbuhanModel> listBinatang = [
    // ─── SATWA DARAT ──────────────────────────────────────────
    // 1. Kucing
    TumbuhanModel(
      id: 'binatang_kucing',
      nama: 'Kucing',
      category: TumbuhanCategory.darat,
      emoji: '🐱',
      deskripsi:
          'Kucing adalah hewan peliharaan berbulu halus yang lucu dan suka mendengkur saat dielus.',
      karakteristik: [
        'Memiliki kumis panjang di pipinya.',
        'Suka mengeong: Meoong!',
        'Sangat lincah dan suka bermain bola benang.',
        'Mempunyai cakar tajam tapi lembut saat dielus.',
      ],
      audioSpeech:
          'Halo teman-teman! Ini adalah Kucing. Kucing bersuara meoong dan suka makan ikan. Bulunya sangat halus dan menggemaskan!',
      kataTracing: 'KUCING',
      colorZones: [
        ColorZoneDefinition(
          id: 'bulu',
          label: 'Bulu Kucing',
          referenceColor: Color(0xFFFF9800), // Oranye
          hint: 'Warna oranye ceria untuk bulu kucing',
        ),
        ColorZoneDefinition(
          id: 'mata',
          label: 'Mata Kucing',
          referenceColor: Color(0xFF4CAF50), // Hijau
          hint: 'Warna hijau untuk mata kucing',
        ),
      ],
      itemNama: 'Anak Kucing',
      itemEmoji: '🐱',
      totalItemDipohon: 8,
      targetKeranjang1: 3,
      targetKeranjang2: 4,
      itemAssetPath: 'assets/tema/binatang/items/item_kucing.png',
      treeAssetPath: 'assets/tema/binatang/habitats/cat_playground.png',
      coloringAssetPath: 'assets/tema/binatang/coloring/color_kucing.png',
    ),

    // 2. Gajah
    TumbuhanModel(
      id: 'binatang_gajah',
      nama: 'Gajah',
      category: TumbuhanCategory.darat,
      emoji: '🐘',
      deskripsi:
          'Gajah adalah hewan darat terbesar dengan belalai panjang dan telinga yang sangat lebar.',
      karakteristik: [
        'Memiliki belalai panjang untuk mengambil makanan.',
        'Telinganya sangat lebar seperti kipas.',
        'Tubuhnya sangat besar dan kuat.',
        'Suka mandi menyemprotkan air dengan belalainya!',
      ],
      audioSpeech:
          'Ini adalah Gajah! Gajah punya belalai yang sangat panjang dan telinga lebar. Tubuh gajah sangat besar dan suka makan rumput segar!',
      kataTracing: 'GAJAH',
      colorZones: [
        ColorZoneDefinition(
          id: 'badan',
          label: 'Badan Gajah',
          referenceColor: Color(0xFF78909C), // Abu-abu
          hint: 'Warna abu-abu untuk badan gajah',
        ),
        ColorZoneDefinition(
          id: 'gading',
          label: 'Gading Gajah',
          referenceColor: Color(0xFFFFF9C4), // Putih gading
          hint: 'Warna putih gading',
        ),
      ],
      itemNama: 'Gajah',
      itemEmoji: '🐘',
      totalItemDipohon: 6,
      targetKeranjang1: 2,
      targetKeranjang2: 3,
      itemAssetPath: 'assets/tema/binatang/items/item_gajah.png',
      treeAssetPath: 'assets/tema/binatang/habitats/habitat_gajah.png',
      coloringAssetPath: 'assets/tema/binatang/coloring/color_gajah.png',
    ),

    // 3. Kelinci
    TumbuhanModel(
      id: 'binatang_kelinci',
      nama: 'Kelinci',
      category: TumbuhanCategory.darat,
      emoji: '🐰',
      deskripsi:
          'Kelinci adalah hewan bertelinga panjang yang suka melompat-lompat dan memakan wortel.',
      karakteristik: [
        'Telinganya panjang dan tegak ke atas.',
        'Berjalan dengan cara melompat lincah.',
        'Makanan favoritnya adalah wortel segar.',
        'Memiliki ekor bulat kecil seperti pom-pom!',
      ],
      audioSpeech:
          'Ini adalah Kelinci yang lucu! Kelinci suka melompat-lompat riang dan makan wortel oranye. Telinganya panjang sekali!',
      kataTracing: 'KELINCI',
      colorZones: [
        ColorZoneDefinition(
          id: 'badan',
          label: 'Bulu Kelinci',
          referenceColor: Color(0xFFECEFF1), // Putih bersih
          hint: 'Warna putih salju untuk kelinci',
        ),
        ColorZoneDefinition(
          id: 'telinga_dalam',
          label: 'Telinga Bagian Dalam',
          referenceColor: Color(0xFFF48FB1), // Pink
          hint: 'Warna merah muda lembut untuk telinga kelinci',
        ),
      ],
      itemNama: 'Kelinci',
      itemEmoji: '🐰',
      totalItemDipohon: 8,
      targetKeranjang1: 4,
      targetKeranjang2: 3,
      itemAssetPath: 'assets/tema/binatang/items/item_kelinci.png',
      treeAssetPath: 'assets/tema/binatang/habitats/habitat_kelinci.png',
      coloringAssetPath: 'assets/tema/binatang/coloring/color_kelinci.png',
    ),

    // ─── SATWA AIR ──────────────────────────────────────────
    // 4. Ikan
    TumbuhanModel(
      id: 'binatang_ikan',
      nama: 'Ikan',
      category: TumbuhanCategory.air,
      emoji: '🐟',
      deskripsi:
          'Ikan hidup di dalam air dan berenang dengan lincah menggunakan sirip serta ekornya.',
      karakteristik: [
        'Bernapas di dalam air menggunakan insang.',
        'Berenang cepat menggunakan sirip dan ekor.',
        'Tubuhnya tertutup sisik yang berkilau indah.',
        'Ada ikan air tawar dan ikan air laut!',
      ],
      audioSpeech:
          'Ini adalah Ikan! Ikan tinggal di air dan pandai sekali berenang menggunakan sirip dan ekornya. Jangan lupa rawat ikan dengan memberi makan teratur!',
      kataTracing: 'IKAN',
      colorZones: [
        ColorZoneDefinition(
          id: 'badan',
          label: 'Badan Ikan',
          referenceColor: Color(0xFF29B6F6), // Biru laut
          hint: 'Warna biru laut untuk badan ikan',
        ),
        ColorZoneDefinition(
          id: 'sirip',
          label: 'Sirip & Ekor',
          referenceColor: Color(0xFFFF9800), // Oranye
          hint: 'Warna oranye terang untuk sirip ikan',
        ),
      ],
      itemNama: 'Ikan',
      itemEmoji: '🐟',
      totalItemDipohon: 10,
      targetKeranjang1: 4,
      targetKeranjang2: 5,
      itemAssetPath: 'assets/tema/binatang/items/item_ikan.png',
      treeAssetPath: 'assets/tema/binatang/habitats/habitat_ikan.png',
      coloringAssetPath: 'assets/tema/binatang/coloring/color_ikan.png',
    ),

    // ─── SATWA UDARA ──────────────────────────────────────────
    // 5. Burung
    TumbuhanModel(
      id: 'binatang_burung',
      nama: 'Burung',
      category: TumbuhanCategory.udara,
      emoji: '🐦',
      deskripsi:
          'Burung dapat terbang tinggi di angkasa dengan sayapnya yang indah serta berkicau merdu di pagi hari.',
      karakteristik: [
        'Memiliki sepasang sayap berbulu indah untuk terbang.',
        'Mempunyai paruh untuk mematuk biji-bijian.',
        'Suka berkicau merdu: Cuit-cuit!',
        'Membuat sarang di dahan pepohonan yang tinggi.',
      ],
      audioSpeech:
          'Ini adalah Burung! Burung terbang bebas di langit biru dengan sayapnya dan berkicau merdu menyambut pagi cerah!',
      kataTracing: 'BURUNG',
      colorZones: [
        ColorZoneDefinition(
          id: 'sayap',
          label: 'Sayap Burung',
          referenceColor: Color(0xFF42A5F5), // Biru langit
          hint: 'Warna biru langit untuk sayap burung',
        ),
        ColorZoneDefinition(
          id: 'paruh',
          label: 'Paruh Burung',
          referenceColor: Color(0xFFFFB300), // Kuning
          hint: 'Warna kuning untuk paruh burung',
        ),
      ],
      itemNama: 'Burung',
      itemEmoji: '🐦',
      totalItemDipohon: 8,
      targetKeranjang1: 4,
      targetKeranjang2: 3,
      itemAssetPath: 'assets/tema/binatang/items/item_burung.png',
      treeAssetPath: 'assets/tema/binatang/habitats/habitat_burung.png',
      coloringAssetPath: 'assets/tema/binatang/coloring/color_burung.png',
    ),

    // 6. Bebek
    TumbuhanModel(
      id: 'binatang_bebek',
      nama: 'Bebek',
      category: TumbuhanCategory.darat,
      emoji: '🦆',
      deskripsi:
          'Bebek memiliki paruh pipih dan kaki berselaput sehingga mahir berjalan di darat sekaligus berenang di danau.',
      karakteristik: [
        'Memiliki suara khas: Kwek-kwek!',
        'Kakinya berselaput memudahkan berenang.',
        'Paruhnya pipih untuk mencari makanan di air.',
        'Bulu bebek dilapisi minyak alami agar tidak basah.',
      ],
      audioSpeech:
          'Ini adalah Bebek! Bebek bersuara kwek-kwek dan sangat pintar berenang di kolam menggunakan kaki selaputnya!',
      kataTracing: 'BEBEK',
      colorZones: [
        ColorZoneDefinition(
          id: 'badan',
          label: 'Bulu Bebek',
          referenceColor: Color(0xFFFFD54F), // Kuning bebek
          hint: 'Warna kuning ceria untuk bulu bebek',
        ),
        ColorZoneDefinition(
          id: 'paruh_kaki',
          label: 'Paruh dan Kaki',
          referenceColor: Color(0xFFFF9800), // Oranye
          hint: 'Warna oranye untuk paruh dan kaki bebek',
        ),
      ],
      itemNama: 'Bebek',
      itemEmoji: '🦆',
      totalItemDipohon: 8,
      targetKeranjang1: 4,
      targetKeranjang2: 4,
      itemAssetPath: 'assets/tema/binatang/items/item_bebek.png',
      treeAssetPath: 'assets/tema/binatang/habitats/habitat_bebek.png',
      coloringAssetPath: 'assets/tema/binatang/coloring/color_bebek.png',
    ),
  ];

  static TumbuhanModel getById(String id) {
    return listBinatang.firstWhere(
      (item) => item.id == id,
      orElse: () => listBinatang.first,
    );
  }
}
