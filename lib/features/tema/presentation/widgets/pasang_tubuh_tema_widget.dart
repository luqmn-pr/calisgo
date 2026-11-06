import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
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
import '../../../siswa/presentation/widgets/dialog_pilih_siswa.dart';
import 'playful_ui_kit.dart';

/// Data model untuk bagian tubuh yang akan dipasang ke manekin anak
class _BodyPartDef {
  final String id;
  final String nama;
  final String emoji;
  final String assetPath;
  final String hint;
  final String funFact;
  final double relX; // 0.0 - 1.0 relatif terhadap lebar manekin
  final double relY; // 0.0 - 1.0 relatif terhadap tinggi manekin

  const _BodyPartDef({
    required this.id,
    required this.nama,
    required this.emoji,
    required this.assetPath,
    required this.hint,
    required this.funFact,
    required this.relX,
    required this.relY,
  });
}

/// ===========================================================================
/// PasangTubuhTemaWidget — Aktivitas Anatomi Tubuh Khusus Tema "Diriku Sendiri"
///
/// Menggantikan permainan petik buah dengan puzzle menempatkan anggota tubuh
/// ke siluet badan manusia secara interaktif (Drag & Drop + Tap to Place).
/// ===========================================================================
class PasangTubuhTemaWidget extends ConsumerStatefulWidget {
  final TumbuhanModel plant;

  const PasangTubuhTemaWidget({super.key, required this.plant});

  @override
  ConsumerState<PasangTubuhTemaWidget> createState() =>
      _PasangTubuhTemaWidgetState();
}

class _PasangTubuhTemaWidgetState extends ConsumerState<PasangTubuhTemaWidget> {
  late ConfettiController _confettiCtrl;

  // Daftar 7 anggota tubuh utama untuk anak TK
  static const List<_BodyPartDef> _allParts = [
    _BodyPartDef(
      id: 'rambut',
      nama: 'Rambut',
      emoji: '💇',
      assetPath: 'assets/tema/diriku/items/item_rambut.png',
      hint: 'Atas Kepala',
      funFact: 'Rambut tumbuh di atas kepala untuk melindungi kepala kita!',
      relX: 0.50,
      relY: 0.08,
    ),
    _BodyPartDef(
      id: 'mata',
      nama: 'Mata',
      emoji: '👁️',
      assetPath: 'assets/tema/diriku/items/item_mata.png',
      hint: 'Wajah Atas',
      funFact: 'Dua mata yang indah untuk melihat warna-warni dan bentuk benda!',
      relX: 0.50,
      relY: 0.20,
    ),
    _BodyPartDef(
      id: 'telinga',
      nama: 'Telinga',
      emoji: '👂',
      assetPath: 'assets/tema/diriku/items/item_telinga.png',
      hint: 'Samping Kepala',
      funFact: 'Telinga di kanan dan kiri untuk mendengar suara merdu musik!',
      relX: 0.82,
      relY: 0.22,
    ),
    _BodyPartDef(
      id: 'hidung',
      nama: 'Hidung',
      emoji: '👃',
      assetPath: 'assets/tema/diriku/items/item_hidung.png',
      hint: 'Tengah Wajah',
      funFact: 'Hidung ada di tengah wajah untuk mencium wangi bunga segar!',
      relX: 0.50,
      relY: 0.28,
    ),
    _BodyPartDef(
      id: 'mulut',
      nama: 'Mulut',
      emoji: '👄',
      assetPath: 'assets/tema/diriku/items/item_mulut.png',
      hint: 'Bawah Wajah',
      funFact: 'Mulut untuk berbicara dengan sopan, makan buah, dan tersenyum!',
      relX: 0.50,
      relY: 0.36,
    ),
    _BodyPartDef(
      id: 'tangan',
      nama: 'Tangan',
      emoji: '🖐️',
      assetPath: 'assets/tema/diriku/items/item_tangan.png',
      hint: 'Ujung Lengan',
      funFact: 'Tangan dengan sepuluh jari untuk memegang pensil dan bertepuk tangan!',
      relX: 0.16,
      relY: 0.56,
    ),
    _BodyPartDef(
      id: 'kaki',
      nama: 'Kaki',
      emoji: '🦶',
      assetPath: 'assets/tema/diriku/items/item_kaki.png',
      hint: 'Bagian Bawah',
      funFact: 'Kaki kuat untuk berdiri tegak, berjalan, melompat, dan berlari!',
      relX: 0.50,
      relY: 0.88,
    ),
  ];

  // Set ID bagian tubuh yang sudah berhasil ditempatkan
  final Set<String> _placedParts = {};

  // Bagian yang sedang dipilih via tap (untuk alternatif drag & drop)
  String? _selectedPartId;

  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    _confettiCtrl = ConfettiController(duration: const Duration(seconds: 3));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _speakInstruction();
    });
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    super.dispose();
  }

  void _speakInstruction() {
    ref.read(ttsServiceProvider).speak(
          'Ayo tempatkan anggota tubuh ke posisinya yang benar pada badan manusia!',
        );
  }

  void _resetGame() {
    setState(() {
      _placedParts.clear();
      _selectedPartId = null;
      _isSuccess = false;
    });
    ref.read(audioServiceProvider).playSound(SoundType.tap);
    ref.read(ttsServiceProvider).speak('Ayo pasang kembali anggota tubuhnya!');
  }

  void _placePart(String partId) {
    if (_placedParts.contains(partId)) return;

    final part = _allParts.firstWhere((p) => p.id == partId);
    setState(() {
      _placedParts.add(partId);
      _selectedPartId = null;
    });

    ref.read(audioServiceProvider).playSound(SoundType.pop);
    ref.read(ttsServiceProvider).speak('Bagus! ${part.nama}. ${part.funFact}');

    // Cek apakah semua 7 bagian sudah terpasang lengkap
    if (_placedParts.length == _allParts.length) {
      _onAllPartsCompleted();
    }
  }

  void _onAllPartsCompleted() {
    setState(() {
      _isSuccess = true;
    });

    _confettiCtrl.play();
    ref.read(audioServiceProvider).playSound(SoundType.celebration);

    final activeSiswa = ref.read(siswaProvider).activeSiswa;
    ref.read(siswaProvider.notifier).beriBintang(widget.plant.id, bintang: 1);

    final congratText = activeSiswa != null
        ? 'Hore! Hebat sekali ${activeSiswa.nama}! Seluruh anggota tubuh manusia sudah lengkap dan terpasang dengan benar!'
        : 'Hore! Hebat sekali! Seluruh anggota tubuh manusia sudah lengkap dan terpasang dengan benar!';
    ref.read(ttsServiceProvider).speak(congratText);
  }

  @override
  Widget build(BuildContext context) {
    final remainingCount = _allParts.length - _placedParts.length;

    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.sw(14),
            vertical: context.sh(6),
          ),
          child: Column(
            children: [
              // ── Top Bar: Instruksi & Tombol Reset ───────────────────
              _buildTopInstructionBar(context, remainingCount),

              SizedBox(height: context.sh(8)),

              // ── Main Content: 2 Kolom (Siluet Badan + Baki Bagian) ──
              Expanded(
                child: Row(
                  children: [
                    // Kolom Kiri: Papan Manekin Badan Manusia
                    Expanded(
                      flex: 62,
                      child: GameCard(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.sw(12),
                          vertical: context.sh(8),
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return _buildBodyMannequin(
                              context,
                              constraints.maxWidth,
                              constraints.maxHeight,
                            );
                          },
                        ),
                      ),
                    ),

                    SizedBox(width: context.sw(12)),

                    // Kolom Kanan: Baki Pilihan Anggota Tubuh (Draggable Tray)
                    Expanded(
                      flex: 38,
                      child: _buildPartsTray(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ── Confetti Burst ──────────────────────────────────────────
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiCtrl,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [
              Colors.green,
              Colors.blue,
              Colors.orange,
              Colors.yellow,
              Colors.purple,
              Colors.pink,
            ],
          ),
        ),

        // ── Success Dialog Overlay (Melanjutkan ke Step 4: Mewarnai) ─
        if (_isSuccess) _buildSuccessDialogOverlay(context),
      ],
    );
  }

  // ── Top Instruction Bar ────────────────────────────────────────────
  Widget _buildTopInstructionBar(BuildContext context, int remainingCount) {
    return Row(
      children: [
        // Kotak Instruksi
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: context.sw(12),
              vertical: context.sh(6),
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Colors.black.withValues(alpha: 0.08),
                width: 2.0,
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
              children: [
                GestureDetector(
                  onTap: _speakInstruction,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Color(0xFFE8F5E9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.volume_up_rounded,
                      size: 20,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                ),
                SizedBox(width: context.sw(10)),
                Flexible(
                  child: RichText(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    text: TextSpan(
                      style: GoogleFonts.nunito(
                        fontSize: context.fs(13),
                        color: AppColors.textDark,
                        fontWeight: FontWeight.w700,
                      ),
                      children: [
                        const TextSpan(text: '👉 Seret '),
                        TextSpan(
                          text: 'Anggota Tubuh ',
                          style: TextStyle(
                            color: const Color(0xFF1565C0),
                            fontWeight: FontWeight.w900,
                            fontSize: context.fs(13.5),
                          ),
                        ),
                        const TextSpan(
                          text: 'dari baki kanan ke posisinya pada badan!',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        SizedBox(width: context.sw(10)),

        // Tombol Reset 3D
        Tactile3DButton(
          onPressed: _resetGame,
          label: 'Ulangi',
          icon: const Icon(
            Icons.refresh_rounded,
            color: Colors.white,
            size: 16,
          ),
          primaryColor: const Color(0xFFFF9800),
          shadowColor: const Color(0xFFE65100),
          fontSize: context.fs(12),
          padding: EdgeInsets.symmetric(
            horizontal: context.sw(12),
            vertical: context.sh(7),
          ),
          borderRadius: 14,
          depth: 3.5,
        ),
      ],
    );
  }

  // ── Siluet Badan Manusia + Target Drop Zones ───────────────────────
  Widget _buildBodyMannequin(
    BuildContext context,
    double cardW,
    double cardH,
  ) {
    // Area proporsi manekin di tengah kartu
    final mannequinW = cardW.clamp(240.0, 360.0);
    final mannequinH = cardH;

    return Center(
      child: SizedBox(
        width: mannequinW,
        height: mannequinH,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // 1. Gambar siluet badan kartun ramah anak
            Positioned.fill(
              child: CustomPaint(
                painter: _HumanSilhouettePainter(),
              ),
            ),

            // 2. Drop Target Zones untuk setiap anggota tubuh
            ..._allParts.map((part) {
              final isPlaced = _placedParts.contains(part.id);
              final isStarTarget =
                  widget.plant.id == 'diriku_${part.id}' ||
                  (widget.plant.id == 'diriku_baju' && part.id == 'badan');

              // Posisi absolut piksel di dalam kotak manekin
              final targetX = part.relX * mannequinW;
              final targetY = part.relY * mannequinH;

              return Positioned(
                left: targetX - context.sw(28),
                top: targetY - context.sh(24),
                child: DragTarget<String>(
                  onWillAcceptWithDetails: (details) => details.data == part.id,
                  onAcceptWithDetails: (details) {
                    _placePart(details.data);
                  },
                  builder: (context, candidateData, rejectedData) {
                    final isHovering = candidateData.isNotEmpty;

                    return GestureDetector(
                      onTap: () {
                        // Jika ada bagian di baki yang sedang dipilih via tap
                        if (_selectedPartId != null) {
                          if (_selectedPartId == part.id) {
                            _placePart(part.id);
                          } else {
                            ref.read(audioServiceProvider).playSound(SoundType.incorrect);
                            ref.read(ttsServiceProvider).speak(
                                  'Bukan di sini ya. Ini tempat untuk ${part.nama}!',
                                );
                          }
                        } else if (isPlaced) {
                          // Tap bagian yang sudah terpasang untuk mendengarkan kembali
                          ref.read(audioServiceProvider).playSound(SoundType.pop);
                          ref.read(ttsServiceProvider).speak(part.funFact);
                        }
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: context.sw(isPlaced ? 56 : (isHovering ? 62 : 54)),
                        height: context.sh(isPlaced ? 48 : (isHovering ? 54 : 46)),
                        decoration: BoxDecoration(
                          color: isPlaced
                              ? const Color(0xFFE8F5E9)
                              : isHovering
                                  ? const Color(0xFFC8E6C9)
                                  : Colors.white.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isPlaced
                                ? const Color(0xFF4CAF50)
                                : isHovering
                                    ? const Color(0xFF2E7D32)
                                    : (isStarTarget
                                        ? const Color(0xFFFFB300)
                                        : const Color(0xFF90A4AE)),
                            width: isHovering || isStarTarget ? 2.5 : 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: isPlaced
                                  ? const Color(0xFF4CAF50).withValues(alpha: 0.3)
                                  : (isHovering
                                      ? const Color(0xFF2E7D32).withValues(alpha: 0.4)
                                      : Colors.black.withValues(alpha: 0.08)),
                              blurRadius: isHovering ? 8 : 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Center(
                          child: isPlaced
                              ? Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Image.asset(
                                      part.assetPath,
                                      width: context.sw(28),
                                      height: context.sw(28),
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, __, ___) => Text(
                                        part.emoji,
                                        style: TextStyle(fontSize: context.fs(18)),
                                      ),
                                    ),
                                    Text(
                                      '✓ ${part.nama}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.nunito(
                                        fontSize: context.fs(9),
                                        fontWeight: FontWeight.w900,
                                        color: const Color(0xFF2E7D32),
                                      ),
                                    ),
                                  ],
                                ).animate().scale(curve: Curves.elasticOut)
                              : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Opacity(
                                      opacity: 0.65,
                                      child: Image.asset(
                                        part.assetPath,
                                        width: context.sw(22),
                                        height: context.sw(22),
                                        fit: BoxFit.contain,
                                        errorBuilder: (_, __, ___) => Text(
                                          part.emoji,
                                          style: TextStyle(
                                            fontSize: context.fs(14),
                                            color: Colors.black45,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Text(
                                      part.nama,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.nunito(
                                        fontSize: context.fs(8.5),
                                        fontWeight: FontWeight.w800,
                                        color: isStarTarget
                                            ? const Color(0xFFE65100)
                                            : AppColors.textMedium,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  // ── Baki Pilihan Anggota Tubuh (Draggable Tray) ─────────────────────
  Widget _buildPartsTray(BuildContext context) {
    return GameCard(
      padding: EdgeInsets.symmetric(
        horizontal: context.sw(10),
        vertical: context.sh(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Baki
          Row(
            children: [
              Text('🧩', style: TextStyle(fontSize: context.fs(16))),
              SizedBox(width: context.sw(6)),
              Flexible(
                child: Text(
                  'Baki Anggota Tubuh',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.nunito(
                    fontSize: context.fs(13),
                    fontWeight: FontWeight.w900,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.sw(8),
                  vertical: context.sh(2),
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFF81C784),
                    width: 1.2,
                  ),
                ),
                child: Text(
                  '${_placedParts.length}/${_allParts.length}',
                  style: GoogleFonts.nunito(
                    fontSize: context.fs(11),
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF2E7D32),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: context.sh(6)),

          // List / Grid Item Bagian Tubuh
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Wrap(
                spacing: context.sw(6),
                runSpacing: context.sh(6),
                children: _allParts.map((part) {
                  final isPlaced = _placedParts.contains(part.id);
                  final isSelected = _selectedPartId == part.id;
                  final isStarTarget = widget.plant.id == 'diriku_${part.id}';

                  return Opacity(
                    opacity: isPlaced ? 0.45 : 1.0,
                    child: Draggable<String>(
                      data: part.id,
                      maxSimultaneousDrags: isPlaced ? 0 : 1,
                      feedback: Material(
                        color: Colors.transparent,
                        child: _buildPartChip(
                          context,
                          part,
                          isDragging: true,
                          isStar: isStarTarget,
                        ),
                      ),
                      childWhenDragging: Opacity(
                        opacity: 0.25,
                        child: _buildPartChip(
                          context,
                          part,
                          isStar: isStarTarget,
                        ),
                      ),
                      child: GestureDetector(
                        onTap: isPlaced
                            ? null
                            : () {
                                setState(() {
                                  _selectedPartId =
                                      isSelected ? null : part.id;
                                });
                                ref.read(audioServiceProvider).playSound(SoundType.pop);
                                ref.read(ttsServiceProvider).speak(
                                      '${part.nama}. Pasang di ${part.hint}!',
                                    );
                              },
                        child: _buildPartChip(
                          context,
                          part,
                          isSelected: isSelected,
                          isPlaced: isPlaced,
                          isStar: isStarTarget,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPartChip(
    BuildContext context,
    _BodyPartDef part, {
    bool isDragging = false,
    bool isSelected = false,
    bool isPlaced = false,
    bool isStar = false,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.sw(10),
        vertical: context.sh(7),
      ),
      decoration: BoxDecoration(
        color: isPlaced
            ? const Color(0xFFF5F5F5)
            : isSelected
                ? const Color(0xFFFFF8E1)
                : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPlaced
              ? Colors.grey.shade300
              : isSelected
                  ? const Color(0xFFFF9800)
                  : (isStar
                      ? const Color(0xFFFFB300)
                      : Colors.black.withValues(alpha: 0.12)),
          width: isSelected || isStar ? 2.5 : 1.5,
        ),
        boxShadow: [
          if (!isPlaced)
            BoxShadow(
              color: isSelected
                  ? const Color(0xFFFF9800).withValues(alpha: 0.3)
                  : Colors.black.withValues(alpha: 0.08),
              blurRadius: isDragging ? 10 : 4,
              offset: Offset(0, isDragging ? 4 : 2),
            ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            part.assetPath,
            width: context.sw(24),
            height: context.sw(24),
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => Text(
              part.emoji,
              style: TextStyle(fontSize: context.fs(18)),
            ),
          ),
          SizedBox(width: context.sw(6)),
          Text(
            part.nama,
            style: GoogleFonts.nunito(
              fontSize: context.fs(12),
              fontWeight: FontWeight.w900,
              color: isPlaced
                  ? Colors.grey
                  : (isStar
                      ? const Color(0xFFE65100)
                      : AppColors.textDark),
            ),
          ),
          if (isPlaced) ...[
            SizedBox(width: context.sw(4)),
            const Icon(
              Icons.check_circle_rounded,
              color: Color(0xFF4CAF50),
              size: 14,
            ),
          ],
        ],
      ),
    );
  }

  // ── Success Dialog Overlay ─────────────────────────────────────────
  Widget _buildSuccessDialogOverlay(BuildContext context) {
    final activeSiswa = ref.watch(siswaProvider).activeSiswa;
    final headline = activeSiswa != null
        ? 'ANATOMI LENGKAP, ${activeSiswa.nama.toUpperCase()}! 🧍'
        : 'ANATOMI TUBUH LENGKAP! 🧍';

    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.65),
        child: Center(
          child: Container(
            width: (context.screenWidth * 0.70).clamp(340.0, 520.0),
            constraints: BoxConstraints(
              maxWidth: context.screenWidth * 0.92,
              maxHeight: context.screenHeight * 0.92,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: context.sw(18),
              vertical: context.sh(14),
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 16,
                ),
              ],
            ),
            child: SingleChildScrollView(
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text('🌟', style: TextStyle(fontSize: context.fs(44))),
                    SizedBox(height: context.sh(4)),
                    Text(
                      headline,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(
                        fontSize: context.fs(18),
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF2E7D32),
                      ),
                    ),
                    SizedBox(height: context.sh(4)),
                    Text(
                      'Kamu berhasil menyusun seluruh anggota tubuh manusia pada posisi yang benar!',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(
                        fontSize: context.fs(12),
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: context.sh(10)),

                    // Status checklist / Bintang
                    if (activeSiswa != null)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.sw(12),
                          vertical: context.sh(6),
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8E1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFFFFB300),
                            width: 2,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              activeSiswa.avatar,
                              style: TextStyle(fontSize: context.fs(18)),
                            ),
                            SizedBox(width: context.sw(6)),
                            Flexible(
                              child: Text(
                                '+1 Bintang untuk ${activeSiswa.nama}!',
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                                style: GoogleFonts.nunito(
                                  fontSize: context.fs(12),
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFFE65100),
                                ),
                              ),
                            ),
                            SizedBox(width: context.sw(6)),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: context.sw(6),
                                vertical: context.sh(2),
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFB300),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '⭐ ${activeSiswa.totalBintang}',
                                style: GoogleFonts.nunito(
                                  fontSize: context.fs(10),
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    SizedBox(height: context.sh(14)),

                    // Barisan Tombol Aksi
                    Row(
                      children: [
                        Flexible(
                          flex: 4,
                          child: OutlinedButton.icon(
                            onPressed: () => DialogPilihSiswa.show(context),
                            icon: const Icon(Icons.people_alt_rounded, size: 15),
                            label: Text(
                              'Ganti',
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              style: GoogleFonts.nunito(
                                fontSize: context.fs(11.5),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFE65100),
                              side: const BorderSide(
                                color: Color(0xFFFFB300),
                                width: 1.5,
                              ),
                              padding: EdgeInsets.symmetric(
                                vertical: context.sh(8),
                                horizontal: context.sw(6),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: context.sw(8)),
                        Flexible(
                          flex: 6,
                          child: Tactile3DButton(
                            onPressed: () {
                              ref.read(tumbuhanProvider.notifier).nextStep();
                            },
                            icon: const Icon(
                              Icons.brush_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                            label: 'Lanjut Mewarnai 🎨',
                            primaryColor: const Color(0xFF4CAF50),
                            shadowColor: const Color(0xFF2E7D32),
                            fontSize: context.fs(11.5),
                            padding: EdgeInsets.symmetric(
                              vertical: context.sh(8),
                              horizontal: context.sw(8),
                            ),
                            borderRadius: 14,
                            depth: 3.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ).animate().scale(curve: Curves.elasticOut),
        ),
      ),
    );
  }
}

/// ===========================================================================
/// _HumanSilhouettePainter — Lukisan Vektor Karakter Anak Ceria Ramah Anak
///
/// Menggambar siluet anatomis anak yang bersih, proporsional, dan estetik
/// tanpa bergantung pada aset raster/PNG berat sehingga tajam di smartboard 4K.
/// ===========================================================================
class _HumanSilhouettePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final centerX = w * 0.5;

    final skinPaint = Paint()
      ..color = const Color(0xFFFFDCB1)
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = const Color(0xFF8D6E63).withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final shirtPaint = Paint()
      ..color = const Color(0xFF81D4FA)
      ..style = PaintingStyle.fill;

    final pantsPaint = Paint()
      ..color = const Color(0xFF1E88E5)
      ..style = PaintingStyle.fill;

    final shoesPaint = Paint()
      ..color = const Color(0xFFE53935)
      ..style = PaintingStyle.fill;

    // 1. Bayangan Pijakan di Bawah Kaki
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.08)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centerX, h * 0.95),
        width: w * 0.65,
        height: h * 0.06,
      ),
      shadowPaint,
    );

    // 2. Kaki Kiri & Kanan (Celana & Tungkai)
    // Tungkai Kiri
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(centerX - w * 0.16, h * 0.70, w * 0.10, h * 0.18),
        const Radius.circular(8),
      ),
      skinPaint,
    );
    // Tungkai Kanan
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(centerX + w * 0.06, h * 0.70, w * 0.10, h * 0.18),
        const Radius.circular(8),
      ),
      skinPaint,
    );

    // Sepatu Kiri & Kanan
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(centerX - w * 0.20, h * 0.86, w * 0.15, h * 0.06),
        const Radius.circular(10),
      ),
      shoesPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(centerX + w * 0.05, h * 0.86, w * 0.15, h * 0.06),
        const Radius.circular(10),
      ),
      shoesPaint,
    );

    // Celana Pendek Ceria
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(centerX - w * 0.22, h * 0.58, w * 0.44, h * 0.15),
        const Radius.circular(12),
      ),
      pantsPaint,
    );

    // 3. Lengan Kiri & Kanan
    // Lengan Kiri
    final armPathLeft = Path()
      ..moveTo(centerX - w * 0.20, h * 0.43)
      ..lineTo(centerX - w * 0.38, h * 0.54)
      ..lineTo(centerX - w * 0.35, h * 0.59)
      ..lineTo(centerX - w * 0.18, h * 0.48)
      ..close();
    canvas.drawPath(armPathLeft, skinPaint);
    canvas.drawPath(armPathLeft, strokePaint);

    // Lengan Kanan
    final armPathRight = Path()
      ..moveTo(centerX + w * 0.20, h * 0.43)
      ..lineTo(centerX + w * 0.38, h * 0.54)
      ..lineTo(centerX + w * 0.35, h * 0.59)
      ..lineTo(centerX + w * 0.18, h * 0.48)
      ..close();
    canvas.drawPath(armPathRight, skinPaint);
    canvas.drawPath(armPathRight, strokePaint);

    // 4. Badan / Kaos Ceria
    final torsoRect = Rect.fromLTWH(centerX - w * 0.24, h * 0.40, w * 0.48, h * 0.22);
    canvas.drawRRect(
      RRect.fromRectAndRadius(torsoRect, const Radius.circular(16)),
      shirtPaint,
    );

    // Kerah Baju Putih
    final collarPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(centerX, h * 0.40), w * 0.07, collarPaint);

    // 5. Leher
    canvas.drawRect(
      Rect.fromLTWH(centerX - w * 0.06, h * 0.34, w * 0.12, h * 0.08),
      skinPaint,
    );

    // 6. Kepala / Wajah Manis
    final headRect = Rect.fromCenter(
      center: Offset(centerX, h * 0.23),
      width: w * 0.46,
      height: h * 0.28,
    );
    canvas.drawOval(headRect, skinPaint);
    canvas.drawOval(headRect, strokePaint);

    // Pipi Merona Lembut (Blush)
    final blushPaint = Paint()
      ..color = const Color(0xFFFF8A80).withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(centerX - w * 0.14, h * 0.25), w * 0.04, blushPaint);
    canvas.drawCircle(Offset(centerX + w * 0.14, h * 0.25), w * 0.04, blushPaint);

    // 7. Garis Panduan Halus Anggota Tubuh (Silhouette Guidelines)
    final guidePaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    // Garis senyum lembut di wajah
    final smilePath = Path()
      ..moveTo(centerX - w * 0.07, h * 0.31)
      ..quadraticBezierTo(centerX, h * 0.34, centerX + w * 0.07, h * 0.31);
    canvas.drawPath(smilePath, guidePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
