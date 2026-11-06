// Data model untuk modul Membaca
// Dataset: Huruf A-Z + 10 kata dasar beserta ilustrasi emoji

class HurufModel {
  final String huruf;
  final String hurufKecil;
  final String contohKata;
  final String emoji;
  final String? assetPath;
  final String audio; // placeholder

  const HurufModel({
    required this.huruf,
    required this.hurufKecil,
    required this.contohKata,
    required this.emoji,
    this.assetPath,
    required this.audio,
  });
}

class KataModel {
  final String kata;
  final List<String> sukuKata;
  final String emoji;
  final String? assetPath;

  const KataModel({
    required this.kata,
    required this.sukuKata,
    required this.emoji,
    this.assetPath,
  });
}

class KalimatModel {
  final String kalimatUtuh;
  final List<String> potonganKata;
  final String emoji;
  final String? assetPath;

  const KalimatModel({
    required this.kalimatUtuh,
    required this.potonganKata,
    required this.emoji,
    this.assetPath,
  });
}
class MembacaData {
  MembacaData._();

  static const List<HurufModel> hurufAZ = [
    HurufModel(huruf: 'A', hurufKecil: 'a', contohKata: 'Apel', emoji: '🍎', assetPath: 'assets/tema/tumbuhan/items/item_apel.png', audio: ''),
    HurufModel(huruf: 'B', hurufKecil: 'b', contohKata: 'Buku', emoji: '📚', assetPath: 'assets/tema/lingkungan/items/item_buku.png', audio: ''),
    HurufModel(huruf: 'C', hurufKecil: 'c', contohKata: 'Ceria', emoji: '😄', audio: ''),
    HurufModel(huruf: 'D', hurufKecil: 'd', contohKata: 'Dadu', emoji: '🎲', audio: ''),
    HurufModel(huruf: 'E', hurufKecil: 'e', contohKata: 'Elang', emoji: '🦅', audio: ''),
    HurufModel(huruf: 'F', hurufKecil: 'f', contohKata: 'Foto', emoji: '📷', audio: ''),
    HurufModel(huruf: 'G', hurufKecil: 'g', contohKata: 'Gitar', emoji: '🎸', audio: ''),
    HurufModel(huruf: 'H', hurufKecil: 'h', contohKata: 'Hujan', emoji: '🌧️', audio: ''),
    HurufModel(huruf: 'I', hurufKecil: 'i', contohKata: 'Ikan', emoji: '🐟', assetPath: 'assets/tema/binatang/items/item_ikan.png', audio: ''),
    HurufModel(huruf: 'J', hurufKecil: 'j', contohKata: 'Jeruk', emoji: '🍊', assetPath: 'assets/tema/tumbuhan/items/item_jeruk.png', audio: ''),
    HurufModel(huruf: 'K', hurufKecil: 'k', contohKata: 'Kupu', emoji: '🦋', assetPath: 'assets/tema/binatang/items/item_kupu.png', audio: ''),
    HurufModel(huruf: 'L', hurufKecil: 'l', contohKata: 'Lampu', emoji: '💡', audio: ''),
    HurufModel(huruf: 'M', hurufKecil: 'm', contohKata: 'Meja', emoji: '🪑', assetPath: 'assets/tema/lingkungan/items/item_meja.png', audio: ''),
    HurufModel(huruf: 'N', hurufKecil: 'n', contohKata: 'Nasi', emoji: '🍚', audio: ''),
    HurufModel(huruf: 'O', hurufKecil: 'o', contohKata: 'Obat', emoji: '💊', audio: ''),
    HurufModel(huruf: 'P', hurufKecil: 'p', contohKata: 'Pensil', emoji: '✏️', assetPath: 'assets/tema/lingkungan/items/item_pensil.png', audio: ''),
    HurufModel(huruf: 'Q', hurufKecil: 'q', contohKata: 'Quran', emoji: '📖', audio: ''),
    HurufModel(huruf: 'R', hurufKecil: 'r', contohKata: 'Rumah', emoji: '🏠', assetPath: 'assets/tema/lingkungan/items/item_rumah.png', audio: ''),
    HurufModel(huruf: 'S', hurufKecil: 's', contohKata: 'Sekolah', emoji: '🏫', audio: ''),
    HurufModel(huruf: 'T', hurufKecil: 't', contohKata: 'Topi', emoji: '🎩', assetPath: 'assets/images/item_topi.png', audio: ''),
    HurufModel(huruf: 'U', hurufKecil: 'u', contohKata: 'Udara', emoji: '💨', audio: ''),
    HurufModel(huruf: 'V', hurufKecil: 'v', contohKata: 'Vila', emoji: '🏡', audio: ''),
    HurufModel(huruf: 'W', hurufKecil: 'w', contohKata: 'Wortel', emoji: '🥕', audio: ''),
    HurufModel(huruf: 'X', hurufKecil: 'x', contohKata: 'Xylofon', emoji: '🎵', audio: ''),
    HurufModel(huruf: 'Y', hurufKecil: 'y', contohKata: 'Yogurt', emoji: '🥛', audio: ''),
    HurufModel(huruf: 'Z', hurufKecil: 'z', contohKata: 'Zebra', emoji: '🦓', audio: ''),
  ];

  // Kata dengan suku kata untuk latihan menyusun
  static const List<KataModel> kataLatihan = [
    KataModel(kata: 'MAMA', sukuKata: ['MA', 'MA'], emoji: '👩', assetPath: 'assets/images/char_girl.png'),
    KataModel(kata: 'PAPA', sukuKata: ['PA', 'PA'], emoji: '👨', assetPath: 'assets/images/char_boy.png'),
    KataModel(kata: 'BOLA', sukuKata: ['BO', 'LA'], emoji: '⚽', assetPath: 'assets/images/item_bola.png'),
    KataModel(kata: 'SAPI', sukuKata: ['SA', 'PI'], emoji: '🐄', assetPath: 'assets/images/item_sapi.png'),
    KataModel(kata: 'BUKU', sukuKata: ['BU', 'KU'], emoji: '📚', assetPath: 'assets/tema/lingkungan/items/item_buku.png'),
    KataModel(kata: 'MATA', sukuKata: ['MA', 'TA'], emoji: '👁️', assetPath: 'assets/tema/diriku/items/item_mata.png'),
    KataModel(kata: 'KAKI', sukuKata: ['KA', 'KI'], emoji: '🦵', assetPath: 'assets/tema/diriku/items/item_kaki.png'),
    KataModel(kata: 'MEJA', sukuKata: ['ME', 'JA'], emoji: '🪑', assetPath: 'assets/tema/lingkungan/items/item_meja.png'),
    KataModel(kata: 'TOPI', sukuKata: ['TO', 'PI'], emoji: '🎩', assetPath: 'assets/images/item_topi.png'),
    KataModel(kata: 'ROTI', sukuKata: ['RO', 'TI'], emoji: '🍞', assetPath: 'assets/images/item_roti.png'),
    KataModel(kata: 'SUSU', sukuKata: ['SU', 'SU'], emoji: '🥛', assetPath: 'assets/images/item_susu.png'),
    KataModel(kata: 'KUDA', sukuKata: ['KU', 'DA'], emoji: '🐴', assetPath: 'assets/images/item_kuda.png'),
  ];

  // Kalimat dengan kata terpisah untuk latihan menyusun gaya Duolingo
  static const List<KalimatModel> kalimatLatihan = [
    KalimatModel(kalimatUtuh: 'SAYA SUKA APEL', potonganKata: ['SAYA', 'SUKA', 'APEL'], emoji: '🍎', assetPath: 'assets/tema/tumbuhan/items/item_apel.png'),
    KalimatModel(kalimatUtuh: 'BUKU ITU BARU', potonganKata: ['BUKU', 'ITU', 'BARU'], emoji: '📚', assetPath: 'assets/tema/lingkungan/items/item_buku.png'),
    KalimatModel(kalimatUtuh: 'MAMA BELI ROTI', potonganKata: ['MAMA', 'BELI', 'ROTI'], emoji: '🍞', assetPath: 'assets/images/item_roti.png'),
    KalimatModel(kalimatUtuh: 'SAPI ITU BESAR', potonganKata: ['SAPI', 'ITU', 'BESAR'], emoji: '🐄', assetPath: 'assets/images/item_sapi.png'),
    KalimatModel(kalimatUtuh: 'ADIK MINUM SUSU', potonganKata: ['ADIK', 'MINUM', 'SUSU'], emoji: '🥛', assetPath: 'assets/images/item_susu.png'),
  ];
}
