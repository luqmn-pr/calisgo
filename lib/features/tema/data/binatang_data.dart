import 'package:flutter/material.dart';
import 'tumbuhan_model.dart';

/// Data untuk Tema Binatang (Ragam Satwa Darat, Air, dan Udara)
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
      treeAssetPath: 'assets/tema/binatang/items/item_kucing.png',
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
      treeAssetPath: 'assets/tema/binatang/items/item_gajah.png',
    ),

    // 3. Singa
    TumbuhanModel(
      id: 'binatang_singa',
      nama: 'Singa',
      category: TumbuhanCategory.darat,
      emoji: '🦁',
      deskripsi:
          'Singa dikenal sebagai raja hutan yang gagah dengan surai lebat di sekitar kepalanya.',
      karakteristik: [
        'Memiliki auman yang sangat keras: Roaaar!',
        'Singa jantan memiliki surai rambut yang lebat.',
        'Hidup berkelompok di padang sabana.',
        'Sangat tangguh, kuat, dan pemberani.',
      ],
      audioSpeech:
          'Ini adalah Singa sang raja hutan! Singa punya surai yang gagah dan auman yang kuat. Singa adalah satwa darat yang sangat tangguh!',
      kataTracing: 'SINGA',
      colorZones: [
        ColorZoneDefinition(
          id: 'badan',
          label: 'Tubuh Singa',
          referenceColor: Color(0xFFFFB300), // Kuning keemasan
          hint: 'Warna kuning keemasan untuk tubuh singa',
        ),
        ColorZoneDefinition(
          id: 'surai',
          label: 'Surai Singa',
          referenceColor: Color(0xFF8D6E63), // Coklat surai
          hint: 'Warna coklat untuk surai singa yang gagah',
        ),
      ],
      itemNama: 'Singa',
      itemEmoji: '🦁',
      totalItemDipohon: 8,
      targetKeranjang1: 3,
      targetKeranjang2: 4,
      itemAssetPath: 'assets/tema/binatang/items/item_singa.png',
      treeAssetPath: 'assets/tema/binatang/items/item_singa.png',
    ),

    // 4. Kelinci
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
      treeAssetPath: 'assets/tema/binatang/items/item_kelinci.png',
    ),

    // ─── SATWA AIR ──────────────────────────────────────────
    // 5. Ikan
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
      treeAssetPath: 'assets/tema/binatang/items/item_ikan.png',
    ),

    // 6. Lumba-lumba
    TumbuhanModel(
      id: 'binatang_lumba',
      nama: 'Lumba-lumba',
      category: TumbuhanCategory.air,
      emoji: '🐬',
      deskripsi:
          'Lumba-lumba adalah hewan laut yang sangat ramah, cerdas, dan suka melompat di atas ombak.',
      karakteristik: [
        'Mamalia laut yang sangat cerdas.',
        'Suka melompat tinggi di atas permukaan air laut.',
        'Sangat ramah kepada manusia.',
        'Berkomunikasi dengan suara siulan yang unik!',
      ],
      audioSpeech:
          'Ini adalah Lumba-lumba yang ramah! Lumba-lumba tinggal di laut biru yang luas dan suka melompat tinggi dengan gembira!',
      kataTracing: 'LUMBA',
      colorZones: [
        ColorZoneDefinition(
          id: 'punggung',
          label: 'Punggung Lumba-lumba',
          referenceColor: Color(0xFF0288D1), // Biru laut dalam
          hint: 'Warna biru tua untuk punggung lumba-lumba',
        ),
        ColorZoneDefinition(
          id: 'perut',
          label: 'Perut Lumba-lumba',
          referenceColor: Color(0xFFE1F5FE), // Biru pucat
          hint: 'Warna biru sangat muda untuk bagian perut',
        ),
      ],
      itemNama: 'Lumba-lumba',
      itemEmoji: '🐬',
      totalItemDipohon: 6,
      targetKeranjang1: 3,
      targetKeranjang2: 2,
      itemAssetPath: 'assets/tema/binatang/items/item_lumba.png',
      treeAssetPath: 'assets/tema/binatang/items/item_lumba.png',
    ),

    // 7. Kepiting
    TumbuhanModel(
      id: 'binatang_kepiting',
      nama: 'Kepiting',
      category: TumbuhanCategory.air,
      emoji: '🦀',
      deskripsi:
          'Kepiting memiliki cangkang keras dan dua capit yang kuat, sering berjalan menyamping di pantai.',
      karakteristik: [
        'Memiliki dua capit besar di tangannya.',
        'Berjalan menyamping di atas pasir pantai.',
        'Memiliki cangkang keras untuk perlindungan diri.',
        'Bisa hidup di tepi pantai dan dasar laut.',
      ],
      audioSpeech:
          'Ini adalah Kepiting! Kepiting punya dua capit yang kuat dan berjalan menyamping di tepi pantai berpasir!',
      kataTracing: 'KEPITING',
      colorZones: [
        ColorZoneDefinition(
          id: 'cangkang',
          label: 'Cangkang Kepiting',
          referenceColor: Color(0xFFE53935), // Merah terang
          hint: 'Warna merah terang untuk cangkang kepiting',
        ),
        ColorZoneDefinition(
          id: 'capit',
          label: 'Capit Kepiting',
          referenceColor: Color(0xFFFF5722), // Oranye kemerahan
          hint: 'Warna oranye kemerahan untuk capit',
        ),
      ],
      itemNama: 'Kepiting',
      itemEmoji: '🦀',
      totalItemDipohon: 8,
      targetKeranjang1: 3,
      targetKeranjang2: 4,
      itemAssetPath: 'assets/tema/binatang/items/item_kepiting.png',
      treeAssetPath: 'assets/tema/binatang/items/item_kepiting.png',
    ),

    // ─── SATWA UDARA ──────────────────────────────────────────
    // 8. Burung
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
      treeAssetPath: 'assets/tema/binatang/items/item_burung.png',
    ),

    // 9. Kupu-kupu
    TumbuhanModel(
      id: 'binatang_kupu',
      nama: 'Kupu-kupu',
      category: TumbuhanCategory.udara,
      emoji: '🦋',
      deskripsi:
          'Kupu-kupu adalah serangga bersayap warna-warni yang gemar mengisap nektar manis dari bunga.',
      karakteristik: [
        'Sayapnya bermotif indah dan berwarna-warni.',
        'Terbang anggun dari satu bunga ke bunga lain.',
        'Metamorfosis dari ulat yang berubah jadi kepompong.',
        'Sangat menyukai madu nektar bunga.',
      ],
      audioSpeech:
          'Ini adalah Kupu-kupu! Sayap kupu-kupu bermotif cantik warna-warni dan suka hinggap di atas bunga harum di taman!',
      kataTracing: 'KUPU',
      colorZones: [
        ColorZoneDefinition(
          id: 'sayap_atas',
          label: 'Sayap Atas',
          referenceColor: Color(0xFFAB47BC), // Ungu
          hint: 'Warna ungu untuk sayap atas kupu-kupu',
        ),
        ColorZoneDefinition(
          id: 'sayap_bawah',
          label: 'Sayap Bawah',
          referenceColor: Color(0xFFFF4081), // Pink cerah
          hint: 'Warna merah muda cerah untuk sayap bawah',
        ),
      ],
      itemNama: 'Kupu-kupu',
      itemEmoji: '🦋',
      totalItemDipohon: 10,
      targetKeranjang1: 5,
      targetKeranjang2: 4,
      itemAssetPath: 'assets/tema/binatang/items/item_kupu.png',
      treeAssetPath: 'assets/tema/binatang/items/item_kupu.png',
    ),

    // 10. Bebek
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
      treeAssetPath: 'assets/tema/binatang/items/item_bebek.png',
    ),
  ];

  static TumbuhanModel getById(String id) {
    return listBinatang.firstWhere(
      (item) => item.id == id,
      orElse: () => listBinatang.first,
    );
  }
}
