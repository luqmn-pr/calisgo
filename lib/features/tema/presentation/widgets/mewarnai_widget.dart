import 'dart:ui' as ui;
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import 'coloring_region_helper.dart';
import 'mewarnai_painter.dart';
import '../../../../shared/widgets/playful_ui_kit.dart';

/// ===========================================================================
/// MewarnaiWidget — Step 4: Mewarnai Bebas Seperti Menulis (Digital Coloring)
///
/// Fitur Mewarnai Interaktif Ramah Anak TK:
/// 1. Goresan Kuas Bebas (Freehand): Anak bisa menggoreskan jari/stylus bebas
///    di atas kanvas layaknya buku gambar fisik.
/// 2. Palet Warna Ceria: 12 pilihan warna cerah + pilihan warna referensi objek.
/// 3. Mode Kuas & Penghapus: Kuas warna 🖌️ dan Penghapus 🧼.
/// 4. Pilihan Ukuran Kuas Kustom (Slider): 4px - 64px dengan pratinjau langsung.
/// 5. Batal Goresan (Undo) & Bersihkan Kanvas (Clear All).
/// 6. Lapisan Garis Tepi (Line Art): Garis tepi kartun objek tetap tajam di atas
///    warna, sehingga gambar anak selalu tampak rapi dan indah!
/// ===========================================================================
class MewarnaiWidget extends ConsumerStatefulWidget {
  final TumbuhanModel plant;

  const MewarnaiWidget({super.key, required this.plant});

  /// In-memory LRU cache decoded ui.Image (maks 4 item terakhir) agar tidak
  /// membebani RAM Smartboard namun tetap instan tanpa flicker saat dibuka.
  static const int _maxCacheEntries = 4;
  static final Map<String, ui.Image> _coloringImageCache = {};
  static final Map<String, ColoringRegionHelper> _regionHelperCache = {};

  static void _storeInCache(
    String assetPath,
    ui.Image image,
    ColoringRegionHelper? helper,
  ) {
    // Re-insert di akhir agar urutan LRU terbaru berada di belakang
    _coloringImageCache.remove(assetPath);
    _coloringImageCache[assetPath] = image;
    if (helper != null) {
      _regionHelperCache.remove(assetPath);
      _regionHelperCache[assetPath] = helper;
    }

    while (_coloringImageCache.length > _maxCacheEntries) {
      final oldestKey = _coloringImageCache.keys.first;
      final oldImage = _coloringImageCache.remove(oldestKey);
      final oldHelper = _regionHelperCache.remove(oldestKey);
      oldHelper?.dispose();
      oldImage?.dispose();
    }
  }

  static void _touchCache(String assetPath) {
    final img = _coloringImageCache.remove(assetPath);
    if (img != null) {
      _coloringImageCache[assetPath] = img;
    }
    final helper = _regionHelperCache.remove(assetPath);
    if (helper != null) {
      _regionHelperCache[assetPath] = helper;
    }
  }

  /// Preload aset mewarnai secara asinkron di background sebelum anak masuk ke Step 4
  static Future<void> preloadImage(String? assetPath) async {
    if (assetPath == null || assetPath.isEmpty) return;
    if (_coloringImageCache.containsKey(assetPath)) {
      _touchCache(assetPath);
      return;
    }
    try {
      final byteData = await rootBundle.load(assetPath);
      final codec =
          await ui.instantiateImageCodec(byteData.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      final img = frame.image;

      final helper = await ColoringRegionHelper.fromImage(img);
      _storeInCache(assetPath, img, helper);
    } catch (e) {
      debugPrint('Error preloading coloring image ($assetPath): $e');
    }
  }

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

  // Rentang ukuran kuas / penghapus kustom via slider
  static const double _minBrushWidth = 4.0;
  static const double _maxBrushWidth = 64.0;

  // Alat Aktif
  Color _selectedColor = const Color(0xFF4CAF50);
  double _brushWidth = 24.0;
  bool _isEraser = false;

  late ConfettiController _confettiCtrl;
  ui.Image? _coloringImage;
  ColoringRegionHelper? _regionHelper;
  int? _activeRegionId;
  Offset? _lastDownPos;

  @override
  void initState() {
    super.initState();
    _confettiCtrl = ConfettiController(duration: const Duration(seconds: 4));

    // Pilih warna default dari referensi objek jika ada
    if (widget.plant.colorZones.isNotEmpty) {
      _selectedColor = widget.plant.colorZones.first.referenceColor;
    }

    final assetPath = widget.plant.coloringAssetPath;
    if (assetPath != null && MewarnaiWidget._coloringImageCache.containsKey(assetPath)) {
      MewarnaiWidget._touchCache(assetPath);
      // Ambil langsung dari memori tanpa jeda render
      _coloringImage = MewarnaiWidget._coloringImageCache[assetPath];
      _regionHelper = MewarnaiWidget._regionHelperCache[assetPath];
    } else {
      _loadColoringImage();
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(ttsServiceProvider).speak(
            'Ayo warnai ${widget.plant.nama} bebas sesuai kreasimu!',
          );
    });
  }

  @override
  void didUpdateWidget(covariant MewarnaiWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.plant.id != widget.plant.id) {
      _strokes.clear();
      _currentStrokePoints.clear();
      _activeRegionId = null;
      final newAsset = widget.plant.coloringAssetPath;
      if (newAsset != null && MewarnaiWidget._coloringImageCache.containsKey(newAsset)) {
        MewarnaiWidget._touchCache(newAsset);
        _coloringImage = MewarnaiWidget._coloringImageCache[newAsset];
        _regionHelper = MewarnaiWidget._regionHelperCache[newAsset];
      } else {
        _coloringImage = null;
        _regionHelper = null;
        _loadColoringImage();
      }
    }
  }

  Future<void> _loadColoringImage() async {
    final assetPath = widget.plant.coloringAssetPath;
    if (assetPath == null || assetPath.isEmpty) return;

    if (MewarnaiWidget._coloringImageCache.containsKey(assetPath)) {
      final img = MewarnaiWidget._coloringImageCache[assetPath];
      ColoringRegionHelper? helper = MewarnaiWidget._regionHelperCache[assetPath];
      if (helper == null && img != null) {
        helper = await ColoringRegionHelper.fromImage(img);
        if (helper != null) {
          MewarnaiWidget._regionHelperCache[assetPath] = helper;
        }
      }
      if (mounted) {
        setState(() {
          _coloringImage = img;
          _regionHelper = helper;
        });
      }
      return;
    }

    try {
      final byteData = await rootBundle.load(assetPath);
      final codec =
          await ui.instantiateImageCodec(byteData.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      final img = frame.image;
      final helper = await ColoringRegionHelper.fromImage(img);
      MewarnaiWidget._storeInCache(assetPath, img, helper);

      if (mounted) {
        setState(() {
          _coloringImage = img;
          _regionHelper = helper;
        });
      }
    } catch (e) {
      debugPrint('Error loading coloring image: $e');
    }
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    // Gambar di-cache secara statis di MewarnaiWidget._coloringImageCache
    // agar pembukaan layar berikutnya instan.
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
      _activeRegionId = null;
    });
    ref.read(ttsServiceProvider).speak('Kanvas bersih kembali, yuk mulai mewarnai lagi!');
  }

  Future<void> _finishColoring() async {
    if (_strokes.isEmpty) {
      ref.read(audioServiceProvider).playSound(SoundType.incorrect);
      ref.read(ttsServiceProvider).speak(
            'Yuk warnai gambarnya dulu dengan kuas warna-warni!',
          );
      return;
    }

    final notifier = ref.read(tumbuhanProvider.notifier);
    await notifier.markStepCompleted(TumbuhanStep.mewarnai);
    final session = ref.read(tumbuhanProvider);

    // Berikan +1 bintang untuk siswa aktif jika bukan mode guru
    ref.read(siswaProvider.notifier).beriBintang(widget.plant.id, bintang: 1);

    if (session.areAllStepsCompleted) {
      ref.read(audioServiceProvider).playSound(SoundType.celebration);
      _confettiCtrl.play();

      final activeSiswa = ref.read(siswaProvider).activeSiswa;
      final speechMsg = activeSiswa != null
          ? 'Hebat sekali ${activeSiswa.nama}! Kreasimu sangat indah dan kamu berhasil menyelesaikan seluruh petualangan!'
          : 'Hebat sekali! Kreasimu sangat indah dan seluruh petualangan selesai!';
      ref.read(ttsServiceProvider).speak(speechMsg);

      await notifier.finishTumbuhan();
    } else {
      ref.read(audioServiceProvider).playSound(SoundType.correct);
      final activeSiswa = ref.read(siswaProvider).activeSiswa;
      final speechMsg = activeSiswa != null
          ? 'Bagus sekali ${activeSiswa.nama}! Kreasimu sangat indah dan tersimpan!'
          : 'Bagus sekali! Kreasimu sangat indah!';
      ref.read(ttsServiceProvider).speak(speechMsg);

      notifier.goToStep(TumbuhanStep.selesai);
    }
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
          child: Column(
            children: [
              // A. Top Toolbar: Mode Kuas / Penghapus / Ukuran / Undo / Clear
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.sw(14),
                  vertical: context.sh(5),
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
                    SizedBox(width: context.sw(8)),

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

                    // Ukuran Kuas / Penghapus Custom Slider
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.sw(12),
                        ),
                        child: _buildBrushSizeSlider(context),
                      ),
                    ),

                    // Tombol Undo
                    IconButton(
                      onPressed: _strokes.isNotEmpty ? _undoLastStroke : null,
                      icon: const Icon(Icons.undo_rounded, size: 22),
                      tooltip: 'Batalkan Goresan',
                      color: const Color(0xFF1E88E5),
                      disabledColor: Colors.black26,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    SizedBox(width: context.sw(14)),

                    // Tombol Clear All
                    IconButton(
                      onPressed: _strokes.isNotEmpty ? _clearCanvas : null,
                      icon: const Icon(Icons.refresh_rounded, size: 22),
                      tooltip: 'Bersihkan Kanvas',
                      color: const Color(0xFFE65100),
                      disabledColor: Colors.black26,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),

              SizedBox(height: context.sh(8)),

              // B. Main Freehand Coloring Canvas (Full Width Pure Canvas)
              Expanded(
                child: GameCard(
                  padding: EdgeInsets.zero,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final canvasSize = Size(
                          constraints.maxWidth,
                          constraints.maxHeight,
                        );
                        final dstRect = MewarnaiPainter.computeDstRect(
                          canvasSize,
                          _coloringImage,
                        );

                        return GestureDetector(
                          onTapDown: (details) {
                            _lastDownPos = details.localPosition;
                          },
                          onTapUp: (details) {
                            final touchPos = _lastDownPos ?? details.localPosition;
                            int? matchedRegion;
                            if (_regionHelper != null) {
                              matchedRegion = _regionHelper!.getRegionAt(
                                touchPos,
                                dstRect,
                              );
                            }

                            // Jika helper aktif & sentuhan di luar objek / background: abaikan
                            if (_regionHelper != null &&
                                (matchedRegion == null || matchedRegion <= 0)) {
                              _lastDownPos = null;
                              return;
                            }

                            setState(() {
                              _strokes.add(
                                ColoringStroke(
                                  points: [touchPos],
                                  color: _isEraser ? Colors.white : _selectedColor,
                                  strokeWidth: _brushWidth,
                                  isEraser: _isEraser,
                                  regionId: matchedRegion,
                                ),
                              );
                              _lastDownPos = null;
                            });
                            ref.read(audioServiceProvider).playSound(SoundType.pop);
                          },
                          onPanDown: (details) {
                            _lastDownPos = details.localPosition;
                          },
                          onPanStart: (details) {
                            final touchPos = _lastDownPos ?? details.localPosition;
                            int? matchedRegion;
                            if (_regionHelper != null) {
                              matchedRegion = _regionHelper!.getRegionAt(
                                touchPos,
                                dstRect,
                              );
                            }

                            // Jika helper aktif & sentuhan di luar objek / background: abaikan
                            if (_regionHelper != null &&
                                (matchedRegion == null || matchedRegion <= 0)) {
                              _activeRegionId = null;
                              _currentStrokePoints = [];
                              _lastDownPos = null;
                              return;
                            }

                            setState(() {
                              _activeRegionId = matchedRegion;
                              _currentStrokePoints = [touchPos, details.localPosition];
                            });
                            ref.read(audioServiceProvider).playSound(SoundType.pop);
                          },
                          onPanUpdate: (details) {
                            if (_regionHelper != null && _activeRegionId == null) {
                              return;
                            }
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
                                    regionId: _activeRegionId,
                                  ),
                                );
                                _currentStrokePoints.clear();
                              }
                              _activeRegionId = null;
                              _lastDownPos = null;
                            });
                          },
                          onPanCancel: () {
                            setState(() {
                              _currentStrokePoints.clear();
                              _activeRegionId = null;
                              _lastDownPos = null;
                            });
                          },
                          child: CustomPaint(
                            size: canvasSize,
                            painter: MewarnaiPainter(
                              plant: plant,
                              strokes: _strokes,
                              currentStroke: _currentStrokePoints,
                              activeColor: _selectedColor,
                              activeBrushWidth: _brushWidth,
                              isEraser: _isEraser,
                              coloringImage: _coloringImage,
                              regionHelper: _regionHelper,
                              activeRegionId: _activeRegionId,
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
                          horizontal: context.sw(10),
                          vertical: context.sh(5),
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
                                  horizontal: context.sw(5),
                                ),
                                width: context.sw(isPicked ? 32 : 24),
                                height: context.sw(isPicked ? 32 : 24),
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

                  SizedBox(width: context.sw(12)),

                  // Selesai Mewarnai 3D Button
                  Tactile3DButton(
                    onPressed: _strokes.isNotEmpty ? _finishColoring : null,
                    icon: Icon(
                      _strokes.isNotEmpty
                          ? Icons.stars_rounded
                          : Icons.brush_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    label: _strokes.isNotEmpty
                        ? 'Selesai Mewarnai!'
                        : 'Mulai Mewarnai',
                    primaryColor: _strokes.isNotEmpty
                        ? const Color(0xFF4CAF50)
                        : const Color(0xFFCFD8DC),
                    shadowColor: _strokes.isNotEmpty
                        ? const Color(0xFF2E7D32)
                        : const Color(0xFF90A4AE),
                    textColor: _strokes.isNotEmpty
                        ? Colors.white
                        : const Color(0xFF546E7A),
                    fontSize: context.fs(13),
                    padding: EdgeInsets.symmetric(
                      horizontal: context.sw(16),
                      vertical: context.sh(9),
                    ),
                    borderRadius: 16,
                    depth: 3.5,
                  ),
                ],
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

  Widget _buildBrushSizeSlider(BuildContext context) {
    final sliderColor =
        _isEraser ? const Color(0xFF546E7A) : const Color(0xFF1E88E5);
    final previewFill = _isEraser ? Colors.white : _selectedColor;
    final needsOutline = _isEraser || previewFill.computeLuminance() > 0.82;

    final wellSize = context.sw(26).clamp(22.0, 30.0);
    final normalized =
        ((_brushWidth - _minBrushWidth) / (_maxBrushWidth - _minBrushWidth))
            .clamp(0.0, 1.0);
    final previewDotSize = 4.0 + normalized * (wellSize - 6.0);

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: context.sw(410)),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.sw(12),
            vertical: context.sh(3),
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F7FA),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.black.withValues(alpha: 0.06),
            ),
          ),
          child: Row(
            children: [
              Text(
                'Ukuran',
                style: GoogleFonts.nunito(
                  fontSize: context.fs(11.5),
                  fontWeight: FontWeight.w800,
                  color: AppColors.textMedium,
                ),
              ),
              SizedBox(width: context.sw(8)),
              // Tombol cepat perkecil ukuran (-4 px)
              _buildStepDot(
                size: context.sw(8).clamp(7.0, 10.0),
                color: sliderColor.withValues(alpha: 0.55),
                tooltip: 'Perkecil kuas',
                onTap: () => _nudgeBrushWidth(-4.0),
              ),
              SizedBox(width: context.sw(2)),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 6,
                    activeTrackColor: sliderColor,
                    inactiveTrackColor: const Color(0xFFDCE4EC),
                    thumbColor: sliderColor,
                    overlayColor: sliderColor.withValues(alpha: 0.16),
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 10,
                      elevation: 2,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 16,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                  ),
                  child: Semantics(
                    label: 'Slider Ukuran Kuas',
                    value: '${_brushWidth.round()} px',
                    child: Slider(
                      key: const ValueKey('brush_size_slider'),
                      value: _brushWidth,
                      min: _minBrushWidth,
                      max: _maxBrushWidth,
                      onChanged: (value) {
                        setState(() => _brushWidth = value);
                      },
                      onChangeEnd: (_) {
                        ref.read(audioServiceProvider).playSound(SoundType.tap);
                      },
                    ),
                  ),
                ),
              ),
              SizedBox(width: context.sw(2)),
              // Tombol cepat perbesar ukuran (+4 px)
              _buildStepDot(
                size: context.sw(16).clamp(13.0, 18.0),
                color: sliderColor.withValues(alpha: 0.8),
                tooltip: 'Perbesar kuas',
                onTap: () => _nudgeBrushWidth(4.0),
              ),
              SizedBox(width: context.sw(8)),
              // Pratinjau proporsional ukuran kuas/penghapus aktif
              Container(
                key: const ValueKey('brush_size_preview'),
                width: wellSize,
                height: wellSize,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.black12),
                ),
                child: Center(
                  child: Container(
                    width: previewDotSize,
                    height: previewDotSize,
                    decoration: BoxDecoration(
                      color: previewFill,
                      shape: BoxShape.circle,
                      border: needsOutline
                          ? Border.all(
                              color: const Color(0xFF607D8B),
                              width: 1.4,
                            )
                          : null,
                    ),
                  ),
                ),
              ),
              SizedBox(width: context.sw(6)),
              // Label angka ukuran dengan lebar tetap agar slider tidak bergeser
              Container(
                key: const ValueKey('brush_size_label'),
                width: context.sw(46).clamp(40.0, 54.0),
                padding: EdgeInsets.symmetric(vertical: context.sh(2)),
                decoration: BoxDecoration(
                  color: sliderColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${_brushWidth.round()} px',
                  maxLines: 1,
                  softWrap: false,
                  style: GoogleFonts.nunito(
                    fontSize: context.fs(11),
                    fontWeight: FontWeight.w900,
                    color: sliderColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepDot({
    required double size,
    required Color color,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }

  void _nudgeBrushWidth(double delta) {
    final next = (_brushWidth + delta).clamp(_minBrushWidth, _maxBrushWidth);
    if (next != _brushWidth) {
      ref.read(audioServiceProvider).playSound(SoundType.tap);
      setState(() => _brushWidth = next);
    }
  }
}
