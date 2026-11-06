import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/audio/audio_provider.dart';
import '../../../../core/audio/sound_generator.dart';
import '../../../../core/audio/tts_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_sizes.dart';
import '../../data/tumbuhan_model.dart';
import '../../domain/tumbuhan_provider.dart';
import '../../../siswa/domain/siswa_provider.dart';
import 'mewarnai_painter.dart';
import 'playful_ui_kit.dart';

/// ===========================================================================
/// MewarnaiWidget — Step 4: Mewarnai Bebas Seperti Menulis (Digital Coloring)
///
/// Fitur Mewarnai Interaktif Ramah Anak TK:
/// 1. Goresan Kuas Bebas (Freehand): Anak bisa menggoreskan jari/stylus bebas
///    di atas kanvas layaknya buku gambar fisik.
/// 2. Palet Warna Ceria: 12 pilihan warna cerah + pilihan warna referensi objek.
/// 3. Mode Kuas & Penghapus: Kuas warna 🖌️ dan Penghapus 🧼.
/// 4. Pilihan Ukuran Kuas: Kecil (14px), Sedang (24px), Besar (38px).
/// 5. Batal Goresan (Undo) & Bersihkan Kanvas (Clear All).
/// 6. Lapisan Garis Tepi (Line Art): Garis tepi kartun objek tetap tajam di atas
///    warna, sehingga gambar anak selalu tampak rapi dan indah!
/// ===========================================================================
class MewarnaiWidget extends ConsumerStatefulWidget {
  final TumbuhanModel plant;

  const MewarnaiWidget({super.key, required this.plant});

  @override
  ConsumerState<MewarnaiWidget> createState() => _MewarnaiWidgetState();
}

class _MewarnaiWidgetState extends ConsumerState<MewarnaiWidget> {
  // 12 Palet Warna Ceria Ramah Anak
  static const List<Color> _palette = [
    Color(0xFFE53935), // Merah Ceria
    Color(0xFFFF9800), // Oranye
    Color(0xFFFFEB3B), // Kuning Cerah
    Color(0xFF4CAF50), // Hijau Muda
    Color(0xFF2E7D32), // Hijau Tua
    Color(0xFF03A9F4), // Biru Langit
    Color(0xFF1565C0), // Biru Tua
    Color(0xFF8E24AA), // Ungu
    Color(0xFFF06292), // Pink Lucu
    Color(0xFF795548), // Cokelat
    Color(0xFFFAFAFA), // Putih Bersih
    Color(0xFF37474F), // Hitam / Gelap
  ];

  // State Goresan Mewarnai
  final List<ColoringStroke> _strokes = [];
  List<Offset> _currentStrokePoints = [];

  // Alat Aktif
  Color _selectedColor = const Color(0xFF4CAF50);
  double _brushWidth = 24.0;
  bool _isEraser = false;

  late ConfettiController _confettiCtrl;

  @override
  void initState() {
    super.initState();
    _confettiCtrl = ConfettiController(duration: const Duration(seconds: 4));

    // Pilih warna default dari referensi objek jika ada
    if (widget.plant.colorZones.isNotEmpty) {
      _selectedColor = widget.plant.colorZones.first.referenceColor;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(ttsServiceProvider).speak(
            'Ayo warnai ${widget.plant.nama} bebas sesuai kreasimu!',
          );
    });
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    super.dispose();
  }

  void _onSelectColor(Color color) {
    ref.read(audioServiceProvider).playSound(SoundType.pop);
    setState(() {
      _selectedColor = color;
      _isEraser = false; // Otomatis aktifkan mode kuas
    });
  }

  void _undoLastStroke() {
    if (_strokes.isNotEmpty) {
      ref.read(audioServiceProvider).playSound(SoundType.tap);
      setState(() {
        _strokes.removeLast();
      });
    }
  }

  void _clearCanvas() {
    ref.read(audioServiceProvider).playSound(SoundType.tap);
    setState(() {
      _strokes.clear();
      _currentStrokePoints.clear();
    });
    ref.read(ttsServiceProvider).speak('Kanvas bersih kembali, yuk mulai mewarnai lagi!');
  }

  void _finishColoring() {
    if (_strokes.isEmpty) {
      ref.read(audioServiceProvider).playSound(SoundType.incorrect);
      ref.read(ttsServiceProvider).speak(
            'Yuk warnai gambarnya dulu dengan kuas warna-warni!',
          );
      return;
    }

    ref.read(audioServiceProvider).playSound(SoundType.celebration);
    _confettiCtrl.play();

    // Berikan +1 bintang untuk siswa aktif jika bukan mode guru
    ref.read(siswaProvider.notifier).beriBintang(widget.plant.id, bintang: 1);

    final activeSiswa = ref.read(siswaProvider).activeSiswa;
    final speechMsg = activeSiswa != null
        ? 'Hebat sekali ${activeSiswa.nama}! Kreasimu sangat indah dan kamu mendapatkan satu bintang!'
        : 'Hebat sekali! Kreasimu sangat indah!';
    ref.read(ttsServiceProvider).speak(speechMsg);

    // Beralih ke tahap selesai & tampilkan SelesaiTemaWidget
    ref.read(tumbuhanProvider.notifier).finishTumbuhan();
  }

  @override
  Widget build(BuildContext context) {
    final plant = widget.plant;

    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.sw(14),
            vertical: context.sh(6),
          ),
          child: Row(
            children: [
              // ─── 1. Left Panel: Contoh Warna & Info Objek ─────────────────
              Expanded(
                flex: 28,
                child: GameCard(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.sw(12),
                    vertical: context.sh(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('🎨', style: TextStyle(fontSize: context.fs(18))),
                          SizedBox(width: context.sw(6)),
                          Expanded(
                            child: Text(
                              'Contoh Warna',
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.nunito(
                                fontSize: context.fs(13),
                                fontWeight: FontWeight.w900,
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: context.sh(6)),

                      // Plant Preview Podium
                      Center(
                        child: Container(
                          width: context.sw(68),
                          height: context.sw(68),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F8E9),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: const Color(0xFFA5D6A7),
                              width: 2.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              plant.emoji,
                              style: TextStyle(fontSize: context.sw(40)),
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: context.sh(6)),

                      // Reference Colors List (Bisa di-tap langsung untuk pilih warna)
                      Expanded(
                        child: ListView(
                          children: plant.colorZones.map((zone) {
                            final isCurSelected =
                                !_isEraser && _selectedColor == zone.referenceColor;
                            return GestureDetector(
                              onTap: () => _onSelectColor(zone.referenceColor),
                              child: Container(
                                margin: EdgeInsets.only(bottom: context.sh(5)),
                                padding: EdgeInsets.symmetric(
                                  horizontal: context.sw(8),
                                  vertical: context.sh(4),
                                ),
                                decoration: BoxDecoration(
                                  color: isCurSelected
                                      ? const Color(0xFFE8F5E9)
                                      : const Color(0xFFFAFAFA),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isCurSelected
                                        ? const Color(0xFF4CAF50)
                                        : Colors.black12,
                                    width: isCurSelected ? 2 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: context.sw(16),
                                      height: context.sw(16),
                                      decoration: BoxDecoration(
                                        color: zone.referenceColor,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: context.sw(8)),
                                    Expanded(
                                      child: Text(
                                        zone.label,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.nunito(
                                          fontSize: context.fs(11),
                                          fontWeight: FontWeight.w800,
                                          color: isCurSelected
                                              ? const Color(0xFF2E7D32)
                                              : AppColors.textDark,
                                        ),
                                      ),
                                    ),
                                    if (isCurSelected)
                                      const Icon(
                                        Icons.check_circle_rounded,
                                        size: 14,
                                        color: Color(0xFF4CAF50),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                      // Child Encouragement Tag
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.sw(8),
                          vertical: context.sh(4),
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFFC8E6C9),
                          ),
                        ),
                        child: Text(
                          '✨ Goreskan kuas warnamu bebas seperti buku gambar!',
                          style: GoogleFonts.nunito(
                            fontSize: context.fs(10),
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF2E7D32),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(width: context.sw(12)),

              // ─── 2. Center & Right: Kanvas Mewarnai Bebas + Tools ──────────
              Expanded(
                flex: 72,
                child: Column(
                  children: [
                    // A. Top Toolbar: Mode Kuas / Penghapus / Ukuran / Undo / Clear
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.sw(10),
                        vertical: context.sh(4),
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.black.withValues(alpha: 0.08),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // Tool: Kuas
                          _buildToolButton(
                            icon: Icons.brush_rounded,
                            label: 'Kuas',
                            isActive: !_isEraser,
                            colorBadge: _selectedColor,
                            onTap: () {
                              ref.read(audioServiceProvider).playSound(SoundType.tap);
                              setState(() => _isEraser = false);
                            },
                          ),
                          SizedBox(width: context.sw(6)),

                          // Tool: Penghapus
                          _buildToolButton(
                            icon: Icons.cleaning_services_rounded,
                            label: 'Hapus',
                            isActive: _isEraser,
                            onTap: () {
                              ref.read(audioServiceProvider).playSound(SoundType.tap);
                              setState(() => _isEraser = true);
                            },
                          ),

                          const Spacer(),

                          // Ukuran Kuas Selector
                          Text(
                            'Kuas: ',
                            style: GoogleFonts.nunito(
                              fontSize: context.fs(11),
                              fontWeight: FontWeight.w800,
                              color: AppColors.textMedium,
                            ),
                          ),
                          _buildBrushSizeOption(14.0, 'S'),
                          SizedBox(width: context.sw(4)),
                          _buildBrushSizeOption(24.0, 'M'),
                          SizedBox(width: context.sw(4)),
                          _buildBrushSizeOption(38.0, 'L'),

                          const Spacer(),

                          // Tombol Undo
                          IconButton(
                            onPressed: _strokes.isNotEmpty ? _undoLastStroke : null,
                            icon: const Icon(Icons.undo_rounded, size: 20),
                            tooltip: 'Batalkan Goresan',
                            color: const Color(0xFF1E88E5),
                            disabledColor: Colors.black26,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                          SizedBox(width: context.sw(10)),

                          // Tombol Clear All
                          IconButton(
                            onPressed: _strokes.isNotEmpty ? _clearCanvas : null,
                            icon: const Icon(Icons.refresh_rounded, size: 20),
                            tooltip: 'Bersihkan Kanvas',
                            color: const Color(0xFFE65100),
                            disabledColor: Colors.black26,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: context.sh(6)),

                    // B. Main Freehand Coloring Canvas
                    Expanded(
                      child: GameCard(
                        padding: EdgeInsets.zero,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              return GestureDetector(
                                onPanStart: (details) {
                                  setState(() {
                                    _currentStrokePoints = [details.localPosition];
                                  });
                                  ref.read(audioServiceProvider).playSound(SoundType.pop);
                                },
                                onPanUpdate: (details) {
                                  setState(() {
                                    _currentStrokePoints.add(details.localPosition);
                                  });
                                },
                                onPanEnd: (_) {
                                  setState(() {
                                    if (_currentStrokePoints.isNotEmpty) {
                                      _strokes.add(
                                        ColoringStroke(
                                          points: List.from(_currentStrokePoints),
                                          color: _isEraser ? Colors.white : _selectedColor,
                                          strokeWidth: _brushWidth,
                                          isEraser: _isEraser,
                                        ),
                                      );
                                      _currentStrokePoints.clear();
                                    }
                                  });
                                },
                                child: CustomPaint(
                                  size: Size(
                                    constraints.maxWidth,
                                    constraints.maxHeight,
                                  ),
                                  painter: MewarnaiPainter(
                                    plant: plant,
                                    strokes: _strokes,
                                    currentStroke: _currentStrokePoints,
                                    activeColor: _selectedColor,
                                    activeBrushWidth: _brushWidth,
                                    isEraser: _isEraser,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: context.sh(8)),

                    // C. Bottom: Color Palette Bar + Selesai Mewarnai Button
                    Row(
                      children: [
                        // Color Palette Swatches
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: context.sw(8),
                                vertical: context.sh(4),
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: _palette.map((color) {
                                  final isPicked = !_isEraser && _selectedColor == color;
                                  return GestureDetector(
                                    onTap: () => _onSelectColor(color),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 140),
                                      margin: EdgeInsets.symmetric(
                                        horizontal: context.sw(4),
                                      ),
                                      width: context.sw(isPicked ? 30 : 22),
                                      height: context.sw(isPicked ? 30 : 22),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: color,
                                        border: Border.all(
                                          color: isPicked
                                              ? Colors.white
                                              : Colors.black12,
                                          width: isPicked ? 3.5 : 1,
                                        ),
                                        boxShadow: [
                                          if (isPicked)
                                            BoxShadow(
                                              color: color.withValues(alpha: 0.65),
                                              blurRadius: 8,
                                              offset: const Offset(0, 2),
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                        ),

                        SizedBox(width: context.sw(10)),

                        // Selesai Mewarnai 3D Button
                        Tactile3DButton(
                          onPressed: _strokes.isNotEmpty ? _finishColoring : null,
                          icon: Icon(
                            _strokes.isNotEmpty
                                ? Icons.stars_rounded
                                : Icons.brush_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                          label: _strokes.isNotEmpty
                              ? 'Selesai Mewarnai! ⭐ 🎉'
                              : 'Mulai Mewarnai 🎨',
                          primaryColor: _strokes.isNotEmpty
                              ? const Color(0xFF4CAF50)
                              : const Color(0xFFCFD8DC),
                          shadowColor: _strokes.isNotEmpty
                              ? const Color(0xFF2E7D32)
                              : const Color(0xFF90A4AE),
                          textColor: _strokes.isNotEmpty
                              ? Colors.white
                              : const Color(0xFF546E7A),
                          fontSize: context.fs(12),
                          padding: EdgeInsets.symmetric(
                            horizontal: context.sw(14),
                            vertical: context.sh(8),
                          ),
                          borderRadius: 16,
                          depth: 3.5,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Confetti Overlay saat perayaan selesai
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiCtrl,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [
              Colors.green,
              Colors.blue,
              Colors.pink,
              Colors.orange,
              Colors.purple,
              Colors.yellow,
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildToolButton({
    required IconData icon,
    required String label,
    required bool isActive,
    Color? colorBadge,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: EdgeInsets.symmetric(
          horizontal: context.sw(10),
          vertical: context.sh(4),
        ),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFE8F5E9) : const Color(0xFFFAFAFA),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? const Color(0xFF4CAF50) : Colors.black12,
            width: isActive ? 2.0 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (colorBadge != null && isActive) ...[
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: colorBadge,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
              ),
              SizedBox(width: context.sw(4)),
            ],
            Icon(
              icon,
              size: 16,
              color: isActive ? const Color(0xFF2E7D32) : AppColors.textMedium,
            ),
            SizedBox(width: context.sw(4)),
            Text(
              label,
              style: GoogleFonts.nunito(
                fontSize: context.fs(11),
                fontWeight: FontWeight.w800,
                color: isActive ? const Color(0xFF2E7D32) : AppColors.textMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrushSizeOption(double size, String label) {
    final isSelected = _brushWidth == size;
    return GestureDetector(
      onTap: () {
        ref.read(audioServiceProvider).playSound(SoundType.tap);
        setState(() => _brushWidth = size);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: context.sw(26),
        height: context.sw(26),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1E88E5) : const Color(0xFFECEFF1),
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? const Color(0xFF1565C0) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.nunito(
              fontSize: context.fs(10),
              fontWeight: FontWeight.w900,
              color: isSelected ? Colors.white : AppColors.textMedium,
            ),
          ),
        ),
      ),
    );
  }
}
