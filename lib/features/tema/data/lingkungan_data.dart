import 'package:flutter/material.dart';
import 'tumbuhan_model.dart';

/// Data untuk Tema Lingkunganku
/// Konten: 6 Benda di Lingkungan Kelas Sekolah TK
class LingkunganData {
  LingkunganData._();

  static const List<TumbuhanModel> listLingkungan = [
    // 1. Meja
    TumbuhanModel(
      id: 'lingkungan_meja',
      nama: 'Meja',
      category: TumbuhanCategory.sekolah,
      emoji: '🪑',
      deskripsi:
          'Meja belajar di dalam kelas digunakan untuk meletakkan buku, menggambar, dan menulis bersama guru dan teman-teman.',
      karakteristik: [
        'Meja kelas terbuat dari kayu yang kokoh.',
        'Digunakan untuk meletakkan buku dan alat tulis.',
        'Ada laci di bawah meja untuk menyimpan buku.',
        'Meja harus selalu dijaga kebersihannya dan rapi!',
      ],
      audioSpeech:
          'Ini adalah Meja Belajar! Meja berada di dalam ruang kelasmu. Kita menggunakan meja untuk meletakkan buku, menulis huruf, dan menggambar. Rapikan mejamu setelah belajar ya!',
      sukuKata: ['ME', 'JA'],
      kataTracing: 'MEJA',
      colorZones: [
        ColorZoneDefinition(
          id: 'permukaan',
          label: 'Permukaan Meja',
          referenceColor: Color(0xFF8D6E63),
          hint: 'Warna coklat kayu untuk permukaan meja',
        ),
        ColorZoneDefinition(
          id: 'laci_meja',
          label: 'Laci Meja',
          referenceColor: Color(0xFFA1887F),
          hint: 'Warna coklat muda untuk laci meja',
        ),
        ColorZoneDefinition(
          id: 'kaki_meja',
          label: 'Kaki Meja',
          referenceColor: Color(0xFF5D4037),
          hint: 'Warna coklat gelap untuk kaki meja',
        ),
      ],
      itemNama: 'Meja',
      itemEmoji: '🪑',
      totalItemDipohon: 8,
      targetKeranjang1: 3,
      targetKeranjang2: 4,
      itemAssetPath: 'assets/tema/lingkungan/items/item_meja.png',
      treeAssetPath: 'assets/tema/lingkungan/items/item_meja.png',
      coloringAssetPath: 'assets/tema/lingkungan/coloring/color_meja.png',
    ),

    // 2. Kursi
    TumbuhanModel(
      id: 'lingkungan_kursi',
      nama: 'Kursi',
      category: TumbuhanCategory.sekolah,
      emoji: '🪑',
      deskripsi:
          'Kursi kelas adalah tempat duduk anak saat belajar dan mendengarkan penjelasan guru di depan kelas.',
      karakteristik: [
        'Kursi kelas memiliki empat kaki yang seimbang.',
        'Memiliki sandaran punggung yang nyaman.',
        'Kursi kelas berwarna cerah dan menyenangkan.',
        'Duduklah dengan tertib dan sopan di kelas!',
      ],
      audioSpeech:
          'Ini adalah Kursi Kelas! Kita duduk di kursi saat belajar di kelas. Kursi memiliki sandaran punggung agar kita nyaman. Duduklah dengan tegak dan tertib ya!',
      sukuKata: ['KUR', 'SI'],
      kataTracing: 'KURSI',
      colorZones: [
        ColorZoneDefinition(
          id: 'dudukan',
          label: 'Dudukan Kursi',
          referenceColor: Color(0xFF1E88E5),
          hint: 'Warna biru untuk dudukan kursi',
        ),
        ColorZoneDefinition(
          id: 'rangka',
          label: 'Rangka Kursi',
          referenceColor: Color(0xFF795548),
          hint: 'Warna coklat untuk rangka dan kaki kursi',
        ),
      ],
      itemNama: 'Kursi',
      itemEmoji: '🪑',
      totalItemDipohon: 8,
      targetKeranjang1: 4,
      targetKeranjang2: 3,
      itemAssetPath: 'assets/tema/lingkungan/items/item_kursi.png',
      treeAssetPath: 'assets/tema/lingkungan/items/item_kursi.png',
      coloringAssetPath: 'assets/tema/lingkungan/coloring/color_kursi.png',
    ),

    // 3. Tas
    TumbuhanModel(
      id: 'lingkungan_tas',
      nama: 'Tas',
      category: TumbuhanCategory.sekolah,
      emoji: '🎒',
      deskripsi:
          'Tas ransel sekolah digunakan untuk membawa buku, kotak pensil, dan botol minum ke kelas setiap hari.',
      karakteristik: [
        'Tas ransel digendong di punggung dengan dua tali.',
        'Ada kantong depan beresleting untuk alat tulis.',
        'Ada kantong samping untuk tempat botol minum.',
        'Rapikan tas sekolahmu sebelum tidur malam!',
      ],
      audioSpeech:
          'Ini adalah Tas Ransel Sekolah! Tas kita bawa setiap hari ke sekolah untuk menyimpan buku dan pensil. Rawat tasmu dengan baik agar selalu siap untuk belajar besok!',
      sukuKata: ['TAS'],
      kataTracing: 'TAS',
      colorZones: [
        ColorZoneDefinition(
          id: 'badan_tas',
          label: 'Badan Tas',
          referenceColor: Color(0xFFE53935),
          hint: 'Warna merah cerah untuk badan tas',
        ),
        ColorZoneDefinition(
          id: 'kantong_depan',
          label: 'Kantong Depan',
          referenceColor: Color(0xFFFFB300),
          hint: 'Warna kuning cerah untuk kantong tas',
        ),
      ],
      itemNama: 'Tas',
      itemEmoji: '🎒',
      totalItemDipohon: 6,
      targetKeranjang1: 2,
      targetKeranjang2: 3,
      itemAssetPath: 'assets/tema/lingkungan/items/item_tas.png',
      treeAssetPath: 'assets/tema/lingkungan/items/item_tas.png',
      coloringAssetPath: 'assets/tema/lingkungan/coloring/color_tas.png',
    ),

    // 4. Buku
    TumbuhanModel(
      id: 'lingkungan_buku',
      nama: 'Buku',
      category: TumbuhanCategory.sekolah,
      emoji: '📚',
      deskripsi:
          'Buku adalah jendela ilmu di kelas kita. Ada buku cerita, buku gambar, dan buku menulis yang seru.',
      karakteristik: [
        'Buku memiliki sampul dan lembaran halaman.',
        'Di dalam buku ada tulisan, huruf, angka, dan gambar.',
        'Buka halaman buku dengan lembut agar tidak robek.',
        'Membaca buku setiap hari membuat kita pintar!',
      ],
      audioSpeech:
          'Ini adalah Buku! Buku adalah teman terbaik kita saat belajar di kelas. Di dalam buku tersimpan banyak cerita seru dan pengetahuan baru. Ayo gemar membaca!',
      sukuKata: ['BU', 'KU'],
      kataTracing: 'BUKU',
      colorZones: [
        ColorZoneDefinition(
          id: 'cover',
          label: 'Sampul Buku',
          referenceColor: Color(0xFF1E88E5),
          hint: 'Warna biru cerah untuk sampul buku',
        ),
        ColorZoneDefinition(
          id: 'emblem',
          label: 'Bintang Sampul',
          referenceColor: Color(0xFFFFB300),
          hint: 'Warna emas untuk lencana bintang',
        ),
        ColorZoneDefinition(
          id: 'halaman',
          label: 'Halaman Buku',
          referenceColor: Color(0xFFFFFDE7),
          hint: 'Warna krem putih untuk halaman buku',
        ),
        ColorZoneDefinition(
          id: 'pita',
          label: 'Pita Pembatas',
          referenceColor: Color(0xFFE53935),
          hint: 'Warna merah untuk pita pembatas buku',
        ),
      ],
      itemNama: 'Buku',
      itemEmoji: '📚',
      totalItemDipohon: 8,
      targetKeranjang1: 4,
      targetKeranjang2: 3,
      itemAssetPath: 'assets/tema/lingkungan/items/item_buku.png',
      treeAssetPath: 'assets/tema/lingkungan/items/item_buku.png',
      coloringAssetPath: 'assets/tema/lingkungan/coloring/color_buku.png',
    ),

    // 5. Pensil
    TumbuhanModel(
      id: 'lingkungan_pensil',
      nama: 'Pensil',
      category: TumbuhanCategory.sekolah,
      emoji: '✏️',
      deskripsi:
          'Pensil adalah alat tulis utama di kelas untuk belajar menulis huruf, angka, dan menggambar di buku.',
      karakteristik: [
        'Pensil berbentuk panjang dengan ujung runcing.',
        'Ada penghapus di ujung atas untuk memperbaiki tulisan.',
        'Goresan pensil menghasilkan tulisan hitam yang jelas.',
        'Raut pensil secara hati-hati agar tidak patah!',
      ],
      audioSpeech:
          'Ini adalah Pensil! Dengan pensil, kita bisa belajar menulis namamu, membuat huruf, angka, dan gambar indah. Jika ada tulisan yang salah, kita bisa menghapusnya!',
      sukuKata: ['PEN', 'SIL'],
      kataTracing: 'PENSIL',
      colorZones: [
        ColorZoneDefinition(
          id: 'badan_pensil',
          label: 'Badan Pensil',
          referenceColor: Color(0xFFFFB300),
          hint: 'Warna kuning untuk badan pensil',
        ),
        ColorZoneDefinition(
          id: 'penghapus',
          label: 'Penghapus Pensil',
          referenceColor: Color(0xFFEC407A),
          hint: 'Warna merah muda untuk karet penghapus',
        ),
        ColorZoneDefinition(
          id: 'ujung_pensil',
          label: 'Ujung Pensil',
          referenceColor: Color(0xFF212121),
          hint: 'Warna hitam untuk mata pensil',
        ),
      ],
      itemNama: 'Pensil',
      itemEmoji: '✏️',
      totalItemDipohon: 8,
      targetKeranjang1: 4,
      targetKeranjang2: 3,
      itemAssetPath: 'assets/tema/lingkungan/items/item_pensil.png',
      treeAssetPath: 'assets/tema/lingkungan/items/item_pensil.png',
      coloringAssetPath: 'assets/tema/lingkungan/coloring/color_pensil.png',
    ),

    // 6. Papan Tulis
    TumbuhanModel(
      id: 'lingkungan_papan_tulis',
      nama: 'Papan Tulis',
      category: TumbuhanCategory.sekolah,
      emoji: '📋',
      deskripsi:
          'Papan tulis berada di depan ruang kelas tempat guru menulis pelajaran, huruf, dan angka untuk semua murid.',
      karakteristik: [
        'Papan tulis berdiri di bagian depan kelas.',
        'Guru menulis huruf dan angka di papan tulis.',
        'Ada rak tempat kapur, spidol, dan penghapus di bawahnya.',
        'Papan tulis selalu dibersihkan setelah selesai belajar!',
      ],
      audioSpeech:
          'Ini adalah Papan Tulis! Papan tulis berada di depan kelas kita. Guru memakainya untuk menulis huruf, angka, dan materi pelajaran seru. Perhatikan tulisan di papan tulis dengan seksama ya!',
      sukuKata: ['PA', 'PAN', 'TU', 'LIS'],
      kataTracing: 'PAPAN TULIS',
      colorZones: [
        ColorZoneDefinition(
          id: 'bingkai_kayu',
          label: 'Bingkai Kayu',
          referenceColor: Color(0xFF8D6E63),
          hint: 'Warna coklat kayu untuk bingkai papan tulis',
        ),
        ColorZoneDefinition(
          id: 'papan_hijau',
          label: 'Papan Tulis',
          referenceColor: Color(0xFF2E7D32),
          hint: 'Warna hijau tua untuk papan tulis',
        ),
        ColorZoneDefinition(
          id: 'rak_kapur',
          label: 'Rak & Kapur',
          referenceColor: Color(0xFFFFB300),
          hint: 'Warna cerah untuk rak kapur dan penghapus',
        ),
        ColorZoneDefinition(
          id: 'kaki_penyangga',
          label: 'Kaki Penyangga',
          referenceColor: Color(0xFF6D4C41),
          hint: 'Warna coklat tua untuk kaki penyangga kayu',
        ),
      ],
      itemNama: 'Papan Tulis',
      itemEmoji: '📋',
      totalItemDipohon: 6,
      targetKeranjang1: 3,
      targetKeranjang2: 3,
      itemAssetPath: 'assets/tema/lingkungan/items/item_papan_tulis.png',
      treeAssetPath: 'assets/tema/lingkungan/items/item_papan_tulis.png',
      coloringAssetPath: 'assets/tema/lingkungan/coloring/color_papan_tulis.png',
    ),
  ];

  static TumbuhanModel getById(String id) {
    return listLingkungan.firstWhere(
      (item) => item.id == id,
      orElse: () => listLingkungan.first,
    );
  }
}
