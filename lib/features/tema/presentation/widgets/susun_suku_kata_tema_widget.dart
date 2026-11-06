import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:flame/game.dart';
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
import 'susun_huruf_drag_game.dart';

/// ===========================================================================
/// SusunSukuKataTemaWidget — Fitur 1 Tematik: Menyusun Balok Huruf Drag & Drop
///
/// Menggunakan Flame Engine (sama dengan mekanik game membaca di Calisgo Pure):
/// - Anak menyeret (drag) balok huruf alfabet dari baki bawah ke slot target di atas.
/// - Snap otomatis saat balok dilepas tepat di atas slot.
/// - Poin bintang hanya diberikan jika seluruh urutan huruf tersusun dengan benar.
/// ===========================================================================
class SusunSukuKataTemaWidget extends ConsumerStatefulWidget {
  final TumbuhanModel plant;

  const SusunSukuKataTemaWidget({super.key, required this.plant});

  @override
  ConsumerState<SusunSukuKataTemaWidget> createState() =>
      _SusunSukuKataTemaWidgetState();
}

class _SusunSukuKataTemaWidgetState
    extends ConsumerState<SusunSukuKataTemaWidget> {
  late List<String> _targetLetters;
  late List<String> _shuffledLetters;
  late SusunHurufDragGame _game;
  late ConfettiController _confettiCtrl;

  bool _isSuccess = false;
  bool _isWrong = false;

  @override
  void initState() {
    super.initState();
    _confettiCtrl = ConfettiController(duration: const Duration(seconds: 3));
    _initGame();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _speakIntro();
    });
  }

  @override
  void didUpdateWidget(SusunSukuKataTemaWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.plant.id != widget.plant.id) {
      _initGame();
    }
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    super.dispose();
  }

  void _initGame() {
    final word = widget.plant.kataTracing.toUpperCase().replaceAll(' ', '');
    _targetLetters = word.split('');

    final rng = Random();
    final letters = List<String>.from(_targetLetters);
    letters.shuffle(rng);
    if (letters.length > 1 && letters.join('') == _targetLetters.join('')) {
      letters.insert(0, letters.removeLast());
    }
    _shuffledLetters = letters;

    _game = SusunHurufDragGame(
      correctSequence: _targetLetters,
      availableLetters: _shuffledLetters,
      audioService: ref.read(audioServiceProvider),
      ttsService: ref.read(ttsServiceProvider),
      onArrangementChanged: _onArrangementChanged,
    );

    _isSuccess = false;
    _isWrong = false;
  }

  void _speakIntro() {
    final lettersSpaced = _targetLetters.join(', ');
    ref.read(ttsServiceProvider).speak(
          'Ayo seret balok huruf untuk kata ${widget.plant.kataTracing}: $lettersSpaced!',
        );
  }

  void _onArrangementChanged(bool isComplete, bool isCorrect) {
    if (!mounted) return;

    if (!isComplete) {
      if (_isSuccess || _isWrong) {
        setState(() {
          _isSuccess = false;
          _isWrong = false;
        });
      }
      return;
    }

    if (isCorrect) {
      ref.read(audioServiceProvider).playSound(SoundType.correct);
      _confettiCtrl.play();
      setState(() {
        _isSuccess = true;
        _isWrong = false;
      });

      // Beri +1 bintang untuk siswa aktif jika bukan mode guru
      ref.read(siswaProvider.notifier).beriBintang(widget.plant.id, bintang: 1);

      final activeSiswa = ref.read(siswaProvider).activeSiswa;
      final targetWord = _targetLetters.join('');
      final speechText = activeSiswa != null
          ? 'Hebat sekali ${activeSiswa.nama}! Kamu menyusun kata $targetWord dengan benar dan mendapat satu bintang!'
          : 'Hebat sekali! Kata $targetWord!';
      ref.read(ttsServiceProvider).speak(speechText);
    } else {
      ref.read(audioServiceProvider).playSound(SoundType.incorrect);
      setState(() {
        _isWrong = true;
        _isSuccess = false;
      });
      ref.read(ttsServiceProvider).speak('Susunan hurufnya belum pas, coba seret dan tukar lagi ya!');
    }
  }

  /// Reset semua balok kembali ke baki bawah
  void _resetGame() {
    ref.read(audioServiceProvider).playSound(SoundType.tap);
    _game.resetAll();
    setState(() {
      _isSuccess = false;
      _isWrong = false;
    });
    ref.read(ttsServiceProvider).speak('Yuk coba susun lagi dari awal!');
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ─── 1. Panel Kiri: Panggung Objek & Pengenalan Suara (30%) ───
              Expanded(
                flex: 30,
                child: GameCard(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.sw(14),
                    vertical: context.sh(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Lingkaran Podium Objek
                      Container(
                        width: context.sw(110),
                        height: context.sw(110),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFF1F8E9),
                          border: Border.all(
                            color: const Color(0xFFA5D6A7),
                            width: 4.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF4CAF50).withValues(alpha: 0.25),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: plant.treeAssetPath != null
                              ? Image.asset(
                                  plant.treeAssetPath!,
                                  width: context.sw(84),
                                  height: context.sw(84),
                                  fit: BoxFit.contain,
                                  errorBuilder: (ctx, err, stack) => Text(
                                    plant.emoji,
                                    style: TextStyle(fontSize: context.sw(60)),
                                  ),
                                )
                              : Text(
                                  plant.emoji,
                                  style: TextStyle(fontSize: context.sw(60)),
                                ),
                        ),
                      ).animate().scale(curve: Curves.elasticOut),

                      SizedBox(height: context.sh(10)),

                      // Nama Objek
                      Text(
                        plant.nama,
                        style: GoogleFonts.nunito(
                          fontSize: context.fs(20),
                          fontWeight: FontWeight.w900,
                          color: AppColors.textDark,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      SizedBox(height: context.sh(4)),

                      // Tag Kategori Ramah Anak
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.sw(10),
                          vertical: context.sh(3),
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFC8E6C9),
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          '🌱 ${plant.category.label}',
                          style: GoogleFonts.nunito(
                            fontSize: context.fs(11),
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF2E7D32),
                          ),
                        ),
                      ),

                      SizedBox(height: context.sh(12)),

                      // Tombol Suara TTS 3D Tactile
                      Tactile3DButton(
                        onPressed: _speakIntro,
                        label: 'Dengarkan Suara 🔊',
                        primaryColor: const Color(0xFF0288D1),
                        shadowColor: const Color(0xFF01579B),
                        padding: EdgeInsets.symmetric(
                          horizontal: context.sw(14),
                          vertical: context.sh(8),
                        ),
                        borderRadius: 14,
                        depth: 3.5,
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(width: context.sw(12)),

              // ─── 2. Panel Kanan: Papan Flame Game Drag & Drop (70%) ─────────
              Expanded(
                flex: 70,
                child: GameCard(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.sw(14),
                    vertical: context.sh(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Baris Header Instruksi & Tombol Reset
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Color(0xFFFFF3E0),
                              shape: BoxShape.circle,
                            ),
                            child: const Text('🧩', style: TextStyle(fontSize: 18)),
                          ),
                          SizedBox(width: context.sw(8)),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: GoogleFonts.nunito(
                                  fontSize: context.fs(14),
                                  color: AppColors.textDark,
                                  fontWeight: FontWeight.w700,
                                ),
                                children: [
                                  const TextSpan(text: 'Susun balok huruf untuk kata: '),
                                  TextSpan(
                                    text: plant.kataTracing.toUpperCase(),
                                    style: const TextStyle(
                                      color: Color(0xFFE65100),
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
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
                            padding: EdgeInsets.symmetric(
                              horizontal: context.sw(10),
                              vertical: context.sh(6),
                            ),
                            borderRadius: 12,
                            depth: 3.0,
                          ),
                        ],
                      ),

                      SizedBox(height: context.sh(6)),

                      // Area Flame Game Canvas Drag & Drop
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9FAFB),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: _isSuccess
                                    ? const Color(0xFF4CAF50)
                                    : (_isWrong
                                        ? const Color(0xFFEF5350)
                                        : Colors.black.withValues(alpha: 0.08)),
                                width: 2.0,
                              ),
                            ),
                            child: GameWidget(game: _game),
                          ),
                        ),
                      ),

                      // Footer Bar saat Sukses atau Salah
                      if (_isSuccess) ...[
                        SizedBox(height: context.sh(8)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Badge Bintang Siswa
                            Flexible(
                              child: Builder(
                                builder: (ctx) {
                                  final activeSiswa =
                                      ref.watch(siswaProvider).activeSiswa;
                                  if (activeSiswa != null) {
                                    return Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: context.sw(10),
                                        vertical: context.sh(5),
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
                                            style: TextStyle(
                                              fontSize: context.fs(16),
                                            ),
                                          ),
                                          SizedBox(width: context.sw(6)),
                                          Flexible(
                                            child: Text(
                                              '+1 Bintang untuk !',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.nunito(
                                                fontSize: context.fs(11),
                                                fontWeight: FontWeight.w900,
                                                color: const Color(0xFFE65100),
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: context.sw(5)),
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: context.sw(5),
                                              vertical: context.sh(2),
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFFB300),
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            child: Text(
                                              '⭐ ',
                                              style: GoogleFonts.nunito(
                                                fontSize: context.fs(10),
                                                fontWeight: FontWeight.w900,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  } else {
                                    return Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: context.sw(10),
                                        vertical: context.sh(5),
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEDE7F6),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Text(
                                        'Mode Guru (Demonstrasi)',
                                        style: GoogleFonts.nunito(
                                          fontSize: context.fs(11),
                                          fontWeight: FontWeight.w800,
                                          color: const Color(0xFF5E35B1),
                                        ),
                                      ),
                                    );
                                  }
                                },
                              ),
                            ),

                            SizedBox(width: context.sw(8)),

                            // Aksi: Ganti Siswa & Lanjut Menulis Katanya
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () => DialogPilihSiswa.show(context),
                                  icon: const Icon(Icons.people_alt_rounded, size: 16),
                                  label: Text(
                                    'Ganti Siswa',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.nunito(
                                      fontSize: context.fs(11),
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
                                      horizontal: context.sw(10),
                                      vertical: context.sh(7),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                ),
                                SizedBox(width: context.sw(8)),
                                Tactile3DButton(
                                  onPressed: () {
                                    ref.read(tumbuhanProvider.notifier).nextStep();
                                  },
                                  label: 'Lanjut Menulis ✏️ ➡️',
                                  primaryColor: const Color(0xFF4CAF50),
                                  shadowColor: const Color(0xFF2E7D32),
                                  fontSize: context.fs(12),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: context.sw(12),
                                    vertical: context.sh(7),
                                  ),
                                  borderRadius: 16,
                                  depth: 3.5,
                                ).animate().scale(curve: Curves.elasticOut),
                              ],
                            ),
                          ],
                        ),
                      ] else if (_isWrong) ...[
                        SizedBox(height: context.sh(6)),
                        Center(
                          child: Text(
                            '❌ Susunan huruf belum tepat, seret dan tukar posisi balok ya!',
                            style: GoogleFonts.nunito(
                              fontSize: context.fs(11),
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFFC62828),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // Confetti Overlay saat susunan berhasil
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiCtrl,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [
              Colors.green,
              Colors.orange,
              Colors.blue,
              Colors.yellow,
              Colors.purple,
              Colors.pink,
            ],
          ),
        ),
      ],
    );
  }
}
