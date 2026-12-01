# CLAUDE.md — Panduan Arsitektur & Aturan Pengembangan Calisgo

Dokumen ini berisi panduan teknis lengkap mengenai arsitektur, standar kode, tata kelola aset, dan mekanisme inti game **Calisgo** (Aplikasi Edukasi Calistung & Tematik Interaktif untuk Anak TK / PAUD). 
**Wajib dibaca oleh Claude Code / Developer sebelum melakukan modifikasi kode.**

---

## 1. Ikhtisar Proyek & Spesifikasi Platform

- **Nama Aplikasi:** Calisgo (`ProjectTK`)
- **Target Pengguna:** Anak TK (Taman Kanak-kanak) / PAUD & Guru TK (Smartboard Kelas).
- **Target Device Baseline:** Samsung Galaxy S25 FE (Landscape: `975 x 450` logical dp, physical `2340 x 1080` px).
- **Orientasi Layar:** Wajib **Landscape Locked** (`DeviceOrientation.landscapeLeft`, `landscapeRight`) dengan mode `SystemUiMode.immersiveSticky`.
- **SDK & Framework:** Flutter (Dart SDK `^3.11.1`).
- **Dependencies Utama:**
  - `flutter_riverpod: ^2.6.1` (State Management)
  - `go_router: ^14.8.1` (Declarative Routing)
  - `flutter_animate: ^4.5.2` (Mikro-interaksi & Efek Visual)
  - `google_fonts: ^6.2.1` (`Fredoka` & `Nunito`)
  - `audioplayers: ^6.1.0` & `sound_generator.dart` (BGM & SFX Generator)
  - `flutter_tts: ^4.2.5` (Text-to-Speech Bahasa Indonesia `id-ID`)
  - `confetti: ^0.8.0` (Efek Selebrasi Penyelesaian)
  - `shared_preferences: ^2.3.4` (Penyimpanan Skor, Siswa, & Pengaturan Audio)

---

## 2. Struktur Folder & Organisasi Kode (`lib/`)

Proyek ini menerapkan **Feature-First Architecture** yang bersih dan modular:

```
lib/
├── core/                         # Utilitas global dan infrastruktur aplikasi
│   ├── audio/                    # AudioService, SoundGenerator, TTS & AudioProvider
│   ├── database/                 # Layer penyimpanan lokal / SharedPreferences wrapper
│   ├── router/                   # Konfigurasi rute GoRouter (app_router.dart)
│   ├── theme/                    # AppTheme, AppColors, AppTypography
│   └── utils/                    # AppSizes & Extension ContextSize (context.sw, context.sh, context.fs)
├── features/                     # Modul fitur fungsional
│   ├── splash/                   # Layar Splash (auto-navigate ke /landing)
│   ├── landing/                  # Halaman Utama (Play button, BGM toggle, Exit)
│   ├── mode_select/              # Pemilihan 3 Mode Utama (Tematik, Calistung, Kompetisi)
│   ├── siswa/                    # Model Siswa, Profil/Buku Bintang, Dialog Switch Siswa
│   │   ├── data/                 # SiswaModel & dummy seed 10 siswa
│   │   ├── domain/               # SiswaProvider (StateNotifier) & persistensi bintang
│   │   └── presentation/         # ProfilSiswaScreen & DialogPilihSiswa
│   ├── tema/                     # Mode Tematik TK (4 Tema Kurikulum PAUD)
│   │   ├── data/                 # Data model (Tumbuhan, Binatang, Diriku, Lingkungan)
│   │   ├── domain/               # TumbuhanProvider & session step management
│   │   └── presentation/         # TemaSelectScreen, JourneyScreen, & Widget 4 Langkah
│   ├── membaca/                  # Calistung Murni: Huruf A-Z, Susun Kata, Kalimat
│   ├── menulis/                  # Calistung Murni: Tracing Huruf A-Z mandiri
│   ├── berhitung/                # Calistung Murni: Drag & Drop Berhitung & Penjumlahan
│   ├── competitive/              # Mode Kompetisi 2 Pemain (Tim Biru vs Tim Merah)
│   └── leaderboard/              # Riwayat Skor & Pemenang Pertarungan Smartboard
├── shared/                       # Komponen UI bersama lintas modul
│   └── widgets/                  # PlayfulButton, CelebrationOverlay, SettingsDialog
├── app.dart                      # Root MaterialApp.router setup
└── main.dart                     # Entry point, orientation lock, ProviderScope overrides
```

Setiap fitur dalam `features/<feature_name>/` dipisahkan menjadi 3 layer:
1. `data/`: Model data (`*model.dart`), dataset statis (`*data.dart`), atau local storage.
2. `domain/`: StateNotifier (`*provider.dart`), state class, dan business logic.
3. `presentation/`: Screen utama (`*screen.dart`) dan folder `widgets/` untuk sub-komponen layar.

---

## 3. State Management (`flutter_riverpod`)

- Menggunakan **Riverpod 2.x** dengan pola `StateNotifierProvider` dan immutable state (`copyWith`).
- **Aturan Widget Riverpod:**
  - Gunakan `ConsumerWidget` untuk stateless UI yang membaca state (`WidgetRef ref`).
  - Gunakan `ConsumerStatefulWidget` & `ConsumerState<T>` jika widget membutuhkan lifecycle controller (`AnimationController`, `TextEditingController`, `ConfettiController`).
  - Baca state dengan `ref.watch(provider)` di dalam method `build()`.
  - Panggil event / aksi bisnis dengan `ref.read(provider.notifier).methodName()`.
- **Daftar Provider Kunci:**
  - `siswaProvider` (`lib/features/siswa/domain/siswa_provider.dart`): Mengelola pemain aktif (`activeSiswa`), daftar 10 siswa kelas, koleksi bintang, dan lencana materi.
  - `tumbuhanProvider` (`lib/features/tema/domain/tumbuhan_provider.dart`): Mengontrol sesi belajar tematik langkah 1-5 (`TumbuhanStep`).
  - `audioServiceProvider` (`lib/core/audio/audio_provider.dart`): Singleton pengatur audio SFX dan musik latar.
  - `ttsProvider` (`lib/core/audio/tts_provider.dart`): Text-To-Speech berbahasa Indonesia untuk mendiktekan huruf, kata, dan panduan arah tracing.

---

## 4. Navigasi & Rute (`go_router`)

Navigasi terpusat di [`lib/core/router/app_router.dart`](file:///c:/Users/iniem/StudioProjects/calisgo/lib/core/router/app_router.dart). Selalu gunakan rute bertipe string atau name:

| Rute | Layar | Fungsi |
|---|---|---|
| `/splash` | `SplashScreen` | Tampilan pembuka & pemuatan awal |
| `/landing` | `LandingScreen` | Tombol Play utama & musik |
| `/mode-select` | `ModeSelectScreen` | Pemilihan 3 mode utama (3 medali mengambang) |
| `/profil-siswa`| `ProfilSiswaScreen` | Buku prestasi kelas & ganti siswa |
| `/tema` | `TemaSelectScreen` | Pemilihan 4 Tema TK |
| `/tema/diriku` | `TemaItemSelectScreen` | 8 item tema Diriku Sendiri |
| `/tema/lingkunganku` | `TemaItemSelectScreen` | 8 item tema Lingkunganku |
| `/tema/binatang` | `TemaItemSelectScreen` | 10 satwa tema Binatang |
| `/tema/tumbuhan` | `TumbuhanSelectScreen` | 4 pohon tema Tumbuhan |
| `/tema/journey/:id` | `TumbuhanJourneyScreen`| Petualangan 4 langkah per item |
| `/` | `HomeScreen` | Pilihan Calistung Murni (Membaca, Menulis, Berhitung) |
| `/membaca` | `MembacaScreen` | Modul Flashcard Huruf, Kata, & Kalimat |
| `/menulis` | `MenulisScreen` | Modul Tracing Huruf A-Z Mandiri |
| `/berhitung` | `BerhitungScreen` | Modul Menghitung & Penjumlahan Interaktif |
| `/competitive` | `CompetitiveScreen` | Adu cepat 2 tim dalam 1 layar (Smartboard) |
| `/leaderboard` | `LeaderboardScreen` | Riwayat kemenangan tim |

---

## 5. Standar UI, Tipografi & Desain Responsif

### 5.1. Sistem Ukuran Responsif (Wajib!)
Dilarang keras memakai ukuran pixel statis besar (misal `width: 300`) tanpa skala, karena akan overflow di layar yang berbeda rasio. Gunakan extension dari [`app_sizes.dart`](file:///c:/Users/iniem/StudioProjects/calisgo/lib/core/utils/app_sizes.dart):
- `context.sw(double designPx)`: Skala lebar horizontal (baseline 975 dp).
- `context.sh(double designPx)`: Skala tinggi vertikal (baseline 450 dp).
- `context.fs(double fontSize)`: Skala ukuran font dengan clamp pelindung (0.7x – 1.3x).

### 5.2. Palet Warna Terpadu (`AppColors`)
- **Biru (`#1E88E5`)**: Modul Membaca & Tim Biru Kompetisi.
- **Hijau (`#43A047`)**: Modul Menulis & Tombol Benar/Selesai.
- **Oranye (`#FB8C00`)**: Modul Berhitung & Tema Lingkungan.
- **Ungu (`#8E24AA`)**: Modul Kreatif / Mewarnai & Aksen Tematik.
- **Merah (`#E53935`)**: Modul Kompetisi, Tim Merah, & Tombol Batal/Keluar.
- **Krem Netral (`#FFFDF7`)**: Latar belakang utama ramah mata anak.

### 5.3. Standar Tipografi (`AppTypography`)
- `GoogleFonts.fredoka()`: Wajib untuk semua judul layar, nama tema, dan judul kartu besar (membulat, tebal, ramah anak).
- `GoogleFonts.nunito()`: Wajib untuk instruksi, deskripsi, potongan suku kata, dan teks tombol (keterbacaan tinggi).

### 5.4. ATURAN KERAS: Nol Emoji untuk Aset Game
**DILARANG menggunakan emote teks sistem (misal `Text('🦁')`, `Text('📖')`, `Text('✔️')`) sebagai grafis game, ikon kartu, atau indikator status.**
- Gunakan aset PNG 3D resmi di folder `assets/images/`, `assets/tema/`, atau `assets/game/`.
- Gunakan ikon material resmi (misal `Icon(Icons.check_circle_rounded, color: AppColors.correct)`) untuk feedback benar/salah.
- Teks deskriptif atau label tetap boleh memiliki teks normal tanpa emoji mentah.

### 5.5. Aturan Gesture & Sentuhan pada Android
Untuk mencegah hilangnya event tap saat animasi scale (`onTapCancel`):
- Selalu letakkan `GestureDetector(behavior: HitTestBehavior.opaque, onTap: ...)` di kontainer luar yang stabil.
- Jangan meletakkan callback navigasi hanya di `onTapUp` jika kontainer mengalami penyusutan skala (`Transform.scale`). Gunakan `onTap`.

### 5.6. Batas Ukuran File Aset (Maksimal 200 KB per Item)
- **Ukuran Maksimum**: Setiap file aset tunggal (gambar PNG, JPG, maupun audio MP3) **DILARANG MELEBIHI 200 KB** (maks. ~195 KB).
- **Penanganan Aset Berukuran Besar**: Jika aset berukuran lebih dari 200 KB, lakukan kompresi/optimasi (gunakan quantize 256 colors RGBA dengan `FASTOCTREE` untuk mempertahankan transparansi dan ketajaman tanpa degradasi visual), atau hapus file yang tidak terpakai.
- Dilarang menyimpan file mentah/scrap pengujian yang tidak terpakai di folder `assets/`.

---

## 6. Mekanisme Inti Game & Pedagogi TK

### 6.1. Alur 4 Langkah Tematik (`TumbuhanStep`)
Setiap materi dalam tema dipelajari dengan 4 tahapan berurutan:
1. **Langkah 1 (`SusunSukuKataTemaWidget`)**: Menyusun balok huruf/suku kata secara drag & drop untuk membentuk nama objek.
2. **Langkah 2 (`MenulisTemaWidget`)**: Menebalkan huruf kata satu per satu dengan panduan urutan garis (*stroke order*).
3. **Langkah 3 (`BerhitungTemaWidget` / `PasangTubuhTemaWidget`)**:
   - Khusus tema Tumbuhan, Binatang, & Lingkungan: Memetik/mengelompokkan item ke 2 keranjang berhitung.
   - Khusus tema Diriku Sendiri: Puzzle memasang 7 organ tubuh ke manekin siluet anak TK.
4. **Langkah 4 (`MewarnaiWidget`)**: Mewarnai ilustrasi objek secara interaktif (pilihan tap-to-fill zone atau kanvas goresan kuas bebas).
5. **Langkah 5 (`SelesaiTemaWidget`)**: Layar evaluasi, selebrasi konfeti, dan pemberian bintang prestasi ke profil siswa aktif.

### 6.2. Mesin Tracing Menulis (Pedagogis Anti-Scribble)
- **Urutan Stroke Wajib**: Misal Huruf A wajib stroke 1 (kiri ↙️), stroke 2 (kanan ↘️), stroke 3 (tengah ➡️).
- **Titik Pandu**: Dimulai dari titik hijau 🟢 bernomor, melewati checkpoint kuning 🟡, dan berakhir di titik merah 🔴.
- **Anti-Wandering & Anti-Scribble**: Coretan acak di luar jalur huruf atau memotong kompas otomatis ditolak/dihapus.

### 6.3. Audio & Text-to-Speech (TTS)
- **Sound Effect (SFX)**: Dibangkitkan secara prosedural oleh `SoundGenerator` (sintesis byte WAV instan untuk `click`, `pop`, `correct`, `wrong`, `star`, `complete`, `victory`). Tidak membutuhkan file audio eksternal untuk SFX.
- **Background Music (BGM)**: File loop berada di `assets/audio/backsound.mp3`.
- **Pengucapan Suara**: `TtsService` memvalidasi ketersediaan suara Bahasa Indonesia (`id-ID`) untuk melafalkan huruf, suku kata, dan membacakan arahan guru.

---

## 7. Perintah Pengujian & Jaminan Mutu (Hemat Token)

Untuk menghemat konteks token, JANGAN jalankan test atau analyze seluruh project pada setiap perubahan kecil:
- Jalankan analisis hanya pada file yang dimodifikasi: `flutter analyze lib/features/<modul>/<file>.dart`
- Jalankan unit test hanya pada modul terkait: `flutter test test/<file_test>.dart`
- Hanya jalankan `flutter test` dan `flutter analyze` secara penuh jika diminta secara eksplisit oleh user di akhir sesi fitur.

## 8. Tips Khusus Lingkungan Windows & PowerShell

- Jangan menjalankan perintah inline PowerShell yang mengandung tanda petik ganda bersarang atau kurung siku (`[]`), karena PowerShell sering memotong string dan menimbulkan syntax error.
- Jika perlu mengeksekusi skrip manipulasi teks/file, buat file skrip Python sementara di folder `scratch/` lalu jalankan dengan `python path/to/script.py`.
