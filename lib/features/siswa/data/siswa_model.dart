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

  /// Pilihan avatar ceria untuk pembuatan/edit profil murid
  static const List<String> availableAvatars = [
    '👦',
    '👧',
    '🦁',
    '🐰',
    '🐯',
    '🦄',
    '🐼',
    '🦊',
    '🐨',
    '🌟',
    '🐸',
    '🐧',
    '🐱',
    '🐶',
    '🦋',
    '🚀',
  ];

  /// Pilihan warna kartu avatar siswa
  static const List<int> availableColors = [
    0xFF42A5F5, // Blue
    0xFFEC407A, // Pink
    0xFFFFA726, // Orange
    0xFFAB47BC, // Purple
    0xFFFF7043, // Coral
    0xFF26A69A, // Teal
    0xFF78909C, // Slate
    0xFFFFCA28, // Amber
    0xFF66BB6A, // Green
    0xFF29B6F6, // Light Blue
  ];
}
