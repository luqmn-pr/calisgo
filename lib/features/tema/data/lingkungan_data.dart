import 'package:flutter/material.dart';
import 'tumbuhan_model.dart';

/// Data untuk Tema Lingkunganku
/// Konten: benda-benda di rumah dan sekolah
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
          'Meja adalah perabot yang digunakan untuk meletakkan buku, makanan, atau benda lainnya. Meja ada di rumah dan di kelas.',
      karakteristik: [
        'Meja biasanya terbuat dari kayu atau plastik.',
        'Meja sekolah digunakan untuk belajar menulis.',
        'Meja makan digunakan saat makan bersama keluarga.',
        'Meja harus dibersihkan setelah digunakan!',
      ],
      audioSpeech:
          'Ini adalah Meja! Meja ada di rumah dan di sekolahmu. Kita memakai meja untuk meletakkan buku saat belajar, dan meja makan untuk makan bersama keluarga. Jaga meja agar tetap bersih ya!',
      kataTracing: 'MEJA',
      colorZones: [
        ColorZoneDefinition(
          id: 'permukaan',
          label: 'Permukaan Meja',
          referenceColor: Color(0xFF8D6E63),
          hint: 'Warna coklat kayu untuk permukaan meja',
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
    ),

    // 2. Kursi
    TumbuhanModel(
      id: 'lingkungan_kursi',
      nama: 'Kursi',
      category: TumbuhanCategory.sekolah,
      emoji: '🪑',
      deskripsi:
          'Kursi adalah tempat duduk yang ada di rumah, sekolah, dan kantor. Kursi memiliki sandaran untuk punggung kita.',
      karakteristik: [
        'Kursi biasanya punya empat kaki.',
        'Ada sandaran di belakang untuk menopang punggung.',
        'Kursi sekolah berwarna merah atau biru.',
        'Duduk yang baik membuat punggung tidak sakit!',
      ],
      audioSpeech:
          'Ini adalah Kursi! Kita duduk di kursi saat belajar di kelas dan saat makan di rumah. Kursi punya empat kaki dan sandaran punggung. Duduklah dengan tegak dan benar ya!',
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
          hint: 'Warna coklat untuk rangka/kaki kursi',
        ),
      ],
      itemNama: 'Kursi',
      itemEmoji: '🪑',
      totalItemDipohon: 8,
      targetKeranjang1: 4,
      targetKeranjang2: 3,
    itemAssetPath: 'assets/tema/lingkungan/items/item_kursi.png',
      treeAssetPath: 'assets/tema/lingkungan/items/item_kursi.png',
    ),

    // 3. Tas
    TumbuhanModel(
      id: 'lingkungan_tas',
      nama: 'Tas',
      category: TumbuhanCategory.sekolah,
      emoji: '🎒',
      deskripsi:
          'Tas sekolah digunakan untuk membawa buku, pensil, dan bekal ke sekolah setiap hari.',
      karakteristik: [
        'Tas sekolah biasanya ditaruh di punggung.',
        'Di dalam tas ada buku, pensil, dan bekal.',
        'Tas harus dirapikan setelah pulang sekolah.',
        'Pilih tas yang tidak terlalu berat ya!',
      ],
      audioSpeech:
          'Ini adalah Tas! Tas sekolah kita pakai setiap hari untuk membawa buku dan alat tulis. Tas ditaruh di punggung agar mudah dibawa. Rapikan tasmu setiap malam agar siap untuk besok!',
      kataTracing: 'TAS',
      colorZones: [
        ColorZoneDefinition(
          id: 'badan_tas',
          label: 'Badan Tas',
          referenceColor: Color(0xFFAB47BC),
          hint: 'Warna ungu untuk badan tas',
        ),
        ColorZoneDefinition(
          id: 'tali',
          label: 'Tali Tas',
          referenceColor: Color(0xFF7B1FA2),
          hint: 'Warna ungu gelap untuk tali tas',
        ),
      ],
      itemNama: 'Tas',
      itemEmoji: '🎒',
      totalItemDipohon: 6,
      targetKeranjang1: 2,
      targetKeranjang2: 3,
    itemAssetPath: 'assets/tema/lingkungan/items/item_tas.png',
      treeAssetPath: 'assets/tema/lingkungan/items/item_tas.png',
    ),

    // 4. Buku
    TumbuhanModel(
      id: 'lingkungan_buku',
      nama: 'Buku',
      category: TumbuhanCategory.sekolah,
      emoji: '📚',
      deskripsi:
          'Buku adalah teman belajar kita. Di dalam buku ada banyak ilmu, cerita, dan gambar yang menarik.',
      karakteristik: [
        'Buku punya banyak halaman berisi tulisan.',
        'Ada buku pelajaran, buku cerita, dan buku gambar.',
        'Jaga buku agar tidak robek atau kotor.',
        'Membaca buku membuat kita semakin pintar!',
      ],
      audioSpeech:
          'Ini adalah Buku! Buku adalah teman terbaik kita untuk belajar. Di dalam buku ada banyak cerita seru dan ilmu bermanfaat. Rajin membaca membuat kita semakin pintar!',
      kataTracing: 'BUKU',
      colorZones: [
        ColorZoneDefinition(
          id: 'cover',
          label: 'Sampul Buku',
          referenceColor: Color(0xFFFFB300),
          hint: 'Warna kuning cerah untuk sampul buku',
        ),
        ColorZoneDefinition(
          id: 'halaman',
          label: 'Halaman Buku',
          referenceColor: Color(0xFFFFFDE7),
          hint: 'Warna krem untuk halaman buku',
        ),
      ],
      itemNama: 'Buku',
      itemEmoji: '📚',
      totalItemDipohon: 10,
      targetKeranjang1: 4,
      targetKeranjang2: 5,
    itemAssetPath: 'assets/tema/lingkungan/items/item_buku.png',
      treeAssetPath: 'assets/tema/lingkungan/items/item_buku.png',
    ),

    // 5. Rumah
    TumbuhanModel(
      id: 'lingkungan_rumah',
      nama: 'Rumah',
      category: TumbuhanCategory.rumah,
      emoji: '🏠',
      deskripsi:
          'Rumah adalah tempat tinggal keluarga kita. Di rumah kita beristirahat, makan, belajar, dan berkumpul bersama.',
      karakteristik: [
        'Rumah punya atap, dinding, jendela, dan pintu.',
        'Di dalam rumah ada kamar tidur, dapur, dan ruang tamu.',
        'Rumah harus dijaga kebersihannya.',
        'Rumah adalah tempat paling nyaman untuk kita!',
      ],
      audioSpeech:
          'Ini adalah Rumah! Rumah adalah tempat kita tinggal bersama keluarga. Di rumah ada banyak ruangan seperti kamar tidur, dapur, dan ruang tamu. Jaga rumahmu agar selalu bersih dan rapi!',
      kataTracing: 'RUMAH',
      colorZones: [
        ColorZoneDefinition(
          id: 'atap',
          label: 'Atap Rumah',
          referenceColor: Color(0xFFE53935),
          hint: 'Warna merah untuk atap rumah',
        ),
        ColorZoneDefinition(
          id: 'dinding',
          label: 'Dinding Rumah',
          referenceColor: Color(0xFFFFF9C4),
          hint: 'Warna kuning muda untuk dinding rumah',
        ),
        ColorZoneDefinition(
          id: 'pintu',
          label: 'Pintu',
          referenceColor: Color(0xFF795548),
          hint: 'Warna coklat untuk pintu rumah',
        ),
      ],
      itemNama: 'Rumah',
      itemEmoji: '🏠',
      totalItemDipohon: 6,
      targetKeranjang1: 2,
      targetKeranjang2: 3,
    itemAssetPath: 'assets/tema/lingkungan/items/item_rumah.png',
      treeAssetPath: 'assets/tema/lingkungan/items/item_rumah.png',
    ),

    // 6. Sapu
    TumbuhanModel(
      id: 'lingkungan_sapu',
      nama: 'Sapu',
      category: TumbuhanCategory.rumah,
      emoji: '🧹',
      deskripsi:
          'Sapu digunakan untuk membersihkan lantai dari debu dan sampah. Menyapu adalah salah satu cara menjaga kebersihan rumah.',
      karakteristik: [
        'Sapu punya tangkai panjang dan bulu-bulu di bawah.',
        'Digunakan untuk menyapu lantai.',
        'Setelah menyapu sampah dibuang ke tempat sampah.',
        'Menyapu rumah adalah tugas yang menyenangkan!',
      ],
      audioSpeech:
          'Ini adalah Sapu! Sapu dipakai untuk menyapu lantai agar bersih dari debu dan sampah. Kita bisa membantu orang tua dengan menyapu rumah. Sampah yang tersapu dibuang ke tempat sampah ya!',
      kataTracing: 'SAPU',
      colorZones: [
        ColorZoneDefinition(
          id: 'tangkai',
          label: 'Tangkai Sapu',
          referenceColor: Color(0xFF795548),
          hint: 'Warna coklat kayu untuk tangkai sapu',
        ),
        ColorZoneDefinition(
          id: 'bulu',
          label: 'Bulu Sapu',
          referenceColor: Color(0xFFFFB300),
          hint: 'Warna kuning untuk bulu sapu',
        ),
      ],
      itemNama: 'Sapu',
      itemEmoji: '🧹',
      totalItemDipohon: 8,
      targetKeranjang1: 3,
      targetKeranjang2: 4,
    itemAssetPath: 'assets/tema/lingkungan/items/item_sapu.png',
      treeAssetPath: 'assets/tema/lingkungan/items/item_sapu.png',
    ),

    // 7. Pensil
    TumbuhanModel(
      id: 'lingkungan_pensil',
      nama: 'Pensil',
      category: TumbuhanCategory.sekolah,
      emoji: '✏️',
      deskripsi:
          'Pensil digunakan untuk menulis dan menggambar. Pensil adalah alat tulis terpenting bagi pelajar.',
      karakteristik: [
        'Pensil biasanya berbentuk silinder panjang.',
        'Ujung pensil yang runcing digunakan untuk menulis.',
        'Pensil bisa dihapus jika salah menulis.',
        'Serut pensil agar ujungnya selalu runcing!',
      ],
      audioSpeech:
          'Ini adalah Pensil! Pensil adalah alat tulis penting untuk kita belajar. Dengan pensil kita bisa menulis huruf, angka, dan menggambar. Jika salah menulis, bisa dihapus dengan penghapus!',
      kataTracing: 'PENSIL',
      colorZones: [
        ColorZoneDefinition(
          id: 'badan_pensil',
          label: 'Badan Pensil',
          referenceColor: Color(0xFFFFB300),
          hint: 'Warna kuning untuk badan pensil',
        ),
        ColorZoneDefinition(
          id: 'ujung',
          label: 'Ujung Pensil',
          referenceColor: Color(0xFF212121),
          hint: 'Warna hitam untuk ujung pensil',
        ),
      ],
      itemNama: 'Pensil',
      itemEmoji: '✏️',
      totalItemDipohon: 10,
      targetKeranjang1: 5,
      targetKeranjang2: 4,
    itemAssetPath: 'assets/tema/lingkungan/items/item_pensil.png',
      treeAssetPath: 'assets/tema/lingkungan/items/item_pensil.png',
    ),

    // 8. Lampu
    TumbuhanModel(
      id: 'lingkungan_lampu',
      nama: 'Lampu',
      category: TumbuhanCategory.rumah,
      emoji: '💡',
      deskripsi:
          'Lampu menerangi ruangan kita di malam hari. Tanpa lampu kita tidak bisa melihat dengan jelas saat gelap.',
      karakteristik: [
        'Lampu menghasilkan cahaya saat dinyalakan.',
        'Matikan lampu saat tidak dipakai untuk hemat listrik.',
        'Ada lampu di setiap ruangan di rumah.',
        'Lampu LED hemat listrik dan tahan lama!',
      ],
      audioSpeech:
          'Ini adalah Lampu! Lampu menerangi ruangan kita agar tidak gelap. Lampu dinyalakan saat malam hari atau saat ruangan gelap. Jangan lupa matikan lampu saat pergi ya, agar hemat listrik!',
      kataTracing: 'LAMPU',
      colorZones: [
        ColorZoneDefinition(
          id: 'bola_lampu',
          label: 'Bola Lampu',
          referenceColor: Color(0xFFFFEE58),
          hint: 'Warna kuning cerah untuk bola lampu menyala',
        ),
        ColorZoneDefinition(
          id: 'dudukan',
          label: 'Dudukan Lampu',
          referenceColor: Color(0xFF9E9E9E),
          hint: 'Warna abu-abu untuk dudukan lampu',
        ),
      ],
      itemNama: 'Lampu',
      itemEmoji: '💡',
      totalItemDipohon: 8,
      targetKeranjang1: 3,
      targetKeranjang2: 4,
    itemAssetPath: 'assets/tema/lingkungan/items/item_lampu.png',
      treeAssetPath: 'assets/tema/lingkungan/items/item_lampu.png',
    ),
  ];

  static TumbuhanModel getById(String id) {
    return listLingkungan.firstWhere(
      (item) => item.id == id,
      orElse: () => listLingkungan.first,
    );
  }
}
