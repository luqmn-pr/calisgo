class SiswaModel {
  final String id;
  final String nama;
  final String avatar; // Emoji kartun ceria
  final int colorValue; // Warna tema kartu avatar (ARGB)
  final int totalBintang;
  final List<String> completedItems; // ID materi yang sudah diselesaikan
  final Map<String, int> starsPerItem; // ID materi -> jumlah bintang

  const SiswaModel({
    required this.id,
    required this.nama,
    required this.avatar,
    required this.colorValue,
    this.totalBintang = 0,
    this.completedItems = const [],
    this.starsPerItem = const {},
  });

  SiswaModel copyWith({
    String? id,
    String? nama,
    String? avatar,
    int? colorValue,
    int? totalBintang,
    List<String>? completedItems,
    Map<String, int>? starsPerItem,
  }) {
    return SiswaModel(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      avatar: avatar ?? this.avatar,
      colorValue: colorValue ?? this.colorValue,
      totalBintang: totalBintang ?? this.totalBintang,
      completedItems: completedItems ?? this.completedItems,
      starsPerItem: starsPerItem ?? this.starsPerItem,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'avatar': avatar,
      'colorValue': colorValue,
      'totalBintang': totalBintang,
      'completedItems': completedItems,
      'starsPerItem': starsPerItem,
    };
  }

  factory SiswaModel.fromJson(Map<String, dynamic> json) {
    return SiswaModel(
      id: json['id'] as String,
      nama: json['nama'] as String,
      avatar: json['avatar'] as String? ?? '🧒',
      colorValue: json['colorValue'] as int? ?? 0xFF42A5F5,
      totalBintang: json['totalBintang'] as int? ?? 0,
      completedItems: (json['completedItems'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      starsPerItem: (json['starsPerItem'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, v as int),
          ) ??
          const {},
    );
  }

  /// 10 Siswa bawaan awal untuk kelas TK
  static const List<SiswaModel> defaultStudents = [
    SiswaModel(
      id: 'siswa_1',
      nama: 'Budi Pratama',
      avatar: '👦',
      colorValue: 0xFF42A5F5, // Blue
    ),
    SiswaModel(
      id: 'siswa_2',
      nama: 'Siti Rahma',
      avatar: '👧',
      colorValue: 0xFFEC407A, // Pink
    ),
    SiswaModel(
      id: 'siswa_3',
      nama: 'Ahmad Fauzi',
      avatar: '🦁',
      colorValue: 0xFFFFA726, // Orange
    ),
    SiswaModel(
      id: 'siswa_4',
      nama: 'Ayu Lestari',
      avatar: '🐰',
      colorValue: 0xFFAB47BC, // Purple
    ),
    SiswaModel(
      id: 'siswa_5',
      nama: 'Rizky Ramadhan',
      avatar: '🐯',
      colorValue: 0xFFFF7043, // Coral
    ),
    SiswaModel(
      id: 'siswa_6',
      nama: 'Putri Amanda',
      avatar: '🦄',
      colorValue: 0xFF26A69A, // Teal
    ),
    SiswaModel(
      id: 'siswa_7',
      nama: 'Dimas Wahyu',
      avatar: '🐼',
      colorValue: 0xFF78909C, // Slate
    ),
    SiswaModel(
      id: 'siswa_8',
      nama: 'Nabila Cantika',
      avatar: '🦊',
      colorValue: 0xFFFFCA28, // Amber
    ),
    SiswaModel(
      id: 'siswa_9',
      nama: 'Fajar Alamsyah',
      avatar: '🐨',
      colorValue: 0xFF66BB6A, // Green
    ),
    SiswaModel(
      id: 'siswa_10',
      nama: 'Zahra Salsabila',
      avatar: '🌟',
      colorValue: 0xFF29B6F6, // Light Blue
    ),
  ];
}
