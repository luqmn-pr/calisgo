import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../../../../core/audio/audio_service.dart';
import '../../../../core/audio/sound_generator.dart';
import '../../../../core/audio/tts_service.dart';

/// Callback status penyusunan huruf:
/// [isComplete]: apakah seluruh slot sudah terisi balok
/// [isCorrect]: apakah urutan balok sesuai dengan kata target
typedef HurufArrangementCallback = void Function(bool isComplete, bool isCorrect);

/// ===========================================================================
/// SusunHurufDragGame — Flame Game Drag & Drop Balok Huruf untuk Modul Tematik
///
/// Mekanik sama dengan membaca di Calisgo Pure:
/// - Anak menyeret (drag) balok huruf 3D dari baki bawah ke slot target di atas.
/// - Snap halus ke dalam slot jika dilepas di area slot.
/// - Balok kembali ke baki (snap home) jika dilepas di luar slot.
/// - Balok yang sudah terpasang bisa ditarik kembali keluar slot.
/// - Suara TTS alfabet saat balok diangkat & dipasang.
/// ===========================================================================
class SusunHurufDragGame extends FlameGame with DragCallbacks {
  final List<String> correctSequence;
  final List<String> availableLetters;
  final AudioService audioService;
  final TtsService ttsService;
  final HurufArrangementCallback onArrangementChanged;

  SusunHurufDragGame({
    required this.correctSequence,
    required this.availableLetters,
    required this.audioService,
    required this.ttsService,
    required this.onArrangementChanged,
  });

  final List<_DragLetterBlock> _blocks = [];
  final List<_LetterDropSlot> _slots = [];
  _DragLetterBlock? _dragging;

  // Warna ceria balok mainan anak
  static const List<Color> _blockColors = [
    Color(0xFFFF9800), // Orange
    Color(0xFF4CAF50), // Hijau Daun
    Color(0xFF03A9F4), // Biru Langit
    Color(0xFFAB47BC), // Ungu
    Color(0xFFFF5722), // Merah Bata
    Color(0xFF009688), // Toska
    Color(0xFFE91E63), // Pink Ceria
    Color(0xFFFFB300), // Kuning Mangga
  ];

  @override
  Color backgroundColor() => const Color(0x00000000);

  @override
  Future<void> onLoad() async {
    final count = correctSequence.length;

    // Hitung ukuran balok yang proporsional dengan lebar & tinggi canvas
    final maxBlockW = (size.x * 0.86 / count) - 8.0;
    final maxBlockH = size.y * 0.35;
    final blockSize = min(maxBlockW, maxBlockH).clamp(46.0, 72.0);
    final spacing = (size.x * 0.02).clamp(8.0, 16.0);

    final totalW = (blockSize * count) + (spacing * (count - 1));
    final startX = (size.x - totalW) / 2;

    // Posisi Y
    final slotY = (size.y * 0.20).clamp(16.0, 48.0);
    final trayY = (size.y * 0.62).clamp(size.y * 0.54, size.y * 0.68);

    // 1. Label Panduan Area Target
    add(TextComponent(
      text: 'Kotak Target (Lepaskan balok di sini):',
      textRenderer: TextPaint(
        style: const TextStyle(
          fontFamily: 'Nunito',
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: Color(0xFF78909C),
        ),
      ),
      anchor: Anchor.bottomCenter,
      position: Vector2(size.x / 2, slotY - 6),
    ));

    // 2. Buat Slot Target di Atas
    for (int i = 0; i < count; i++) {
      final pos = Vector2(startX + i * (blockSize + spacing), slotY);
      final slot = _LetterDropSlot(
        index: i,
        size: Vector2.all(blockSize),
        position: pos,
      );
      _slots.add(slot);
      add(slot);
    }

    // 3. Garis Pembatas Lembut di Tengah Canvas
    final midY = (slotY + blockSize + trayY) / 2;
    add(_DividerLineComponent(
      startX: size.x * 0.08,
      endX: size.x * 0.92,
      y: midY,
    ));

    // 4. Label Panduan Baki Balok
    add(TextComponent(
      text: 'Baki Huruf (Sentuh & seret ke atas):',
      textRenderer: TextPaint(
        style: const TextStyle(
          fontFamily: 'Nunito',
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: Color(0xFF78909C),
        ),
      ),
      anchor: Anchor.bottomCenter,
      position: Vector2(size.x / 2, trayY - 6),
    ));

    // 5. Buat Balok Huruf Mainan di Bawah
    for (int i = 0; i < availableLetters.length; i++) {
      final pos = Vector2(startX + i * (blockSize + spacing), trayY);
      final block = _DragLetterBlock(
        id: i,
        letter: availableLetters[i],
        color: _blockColors[i % _blockColors.length],
        size: Vector2.all(blockSize),
        initialPosition: pos,
      );
      _blocks.add(block);
      add(block);
    }
  }

  @override
  bool onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    final touchPos = event.canvasPosition;

    for (final block in _blocks.reversed) {
      if (block.containsPoint(touchPos)) {
        _dragging = block;
        block.onPickUp();

        // Audio & TTS saat balok disentuh & diangkat
        audioService.playSound(SoundType.pop);
        ttsService.speak(block.letter);

        // Jika balok sebelumnya ada di slot, lepaskan slot tersebut
        if (block.currentSlot != null) {
          block.currentSlot!.filledBlock = null;
          block.currentSlot = null;
          _evaluateArrangement();
        }
        return true;
      }
    }
    return false;
  }

  @override
  bool onDragUpdate(DragUpdateEvent event) {
    super.onDragUpdate(event);
    if (_dragging == null) return false;
    _dragging!.position += event.localDelta;
    return true;
  }

  @override
  bool onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    if (_dragging == null) return false;

    _handleDrop(_dragging!);
    _dragging!.onRelease();
    _dragging = null;
    return true;
  }

  void _handleDrop(_DragLetterBlock block) {
    final blockCenter = block.position + block.size / 2;
    _LetterDropSlot? targetSlot;

    // Cari slot yang bersinggungan dengan titik tengah balok
    for (final slot in _slots) {
      final slotRect = slot.toRect();
      if (slotRect.contains(blockCenter.toOffset())) {
        targetSlot = slot;
        break;
      }
    }

    if (targetSlot != null) {
      // Jika slot sudah ada balok lain, kembalikan balok lama ke baki
      if (targetSlot.filledBlock != null && targetSlot.filledBlock != block) {
        targetSlot.filledBlock!.snapToHome();
        targetSlot.filledBlock!.currentSlot = null;
      }

      // Pasang balok ke dalam slot
      block.snapTo(targetSlot.position);
      block.currentSlot = targetSlot;
      targetSlot.filledBlock = block;

      // Suara snap pasang balok
      audioService.playSound(SoundType.tap);

      _evaluateArrangement();
    } else {
      // Jika dilepas di luar slot, balok kembali ke posisi baki awal
      block.snapToHome();
      _evaluateArrangement();
    }
  }

  void _evaluateArrangement() {
    bool isComplete = true;
    final currentLetters = <String>[];

    for (final slot in _slots) {
      if (slot.filledBlock == null) {
        isComplete = false;
        break;
      }
      currentLetters.add(slot.filledBlock!.letter);
    }

    if (!isComplete) {
      onArrangementChanged(false, false);
      return;
    }

    // Cek apakah urutan balok tepat sesuai target
    bool isCorrect = true;
    for (int i = 0; i < correctSequence.length; i++) {
      if (currentLetters[i] != correctSequence[i]) {
        isCorrect = false;
        break;
      }
    }

    onArrangementChanged(true, isCorrect);
  }

  /// Reset semua balok kembali ke posisi awal di baki bawah
  void resetAll() {
    for (final block in _blocks) {
      block.snapToHome();
      block.currentSlot = null;
    }
    for (final slot in _slots) {
      slot.filledBlock = null;
    }
    _evaluateArrangement();
  }
}

// ============================================================================
// _DividerLineComponent — Garis pemisah halus antara slot atas & baki bawah
// ============================================================================
class _DividerLineComponent extends Component {
  final double startX;
  final double endX;
  final double y;

  _DividerLineComponent({
    required this.startX,
    required this.endX,
    required this.y,
  });

  @override
  void render(Canvas canvas) {
    final paint = Paint()
      ..color = const Color(0xFFCFD8DC).withValues(alpha: 0.6)
      ..strokeWidth = 1.5;
    canvas.drawLine(Offset(startX, y), Offset(endX, y), paint);
  }
}

// ============================================================================
// _LetterDropSlot — Komponen Kotak Slot Nampan Target di Atas
// ============================================================================
class _LetterDropSlot extends PositionComponent {
  final int index;
  _DragLetterBlock? filledBlock;

  _LetterDropSlot({
    required this.index,
    required super.size,
    required super.position,
  });

  @override
  void render(Canvas canvas) {
    final rect = size.toRect();
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(16));

    // Latar nampan cekung (cream abu halus)
    final bgPaint = Paint()
      ..color = const Color(0xFFECEFF1)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(rrect, bgPaint);

    // Border halus
    final borderPaint = Paint()
      ..color = const Color(0xFFB0BEC5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    canvas.drawRRect(rrect, borderPaint);

    // Titik pusat pemanis saat slot kosong
    if (filledBlock == null) {
      final dotPaint = Paint()
        ..color = const Color(0xFFCFD8DC)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(size.x / 2, size.y / 2), 4.5, dotPaint);
    }
  }
}

// ============================================================================
// _DragLetterBlock — Balok Huruf Mainan 3D yang Bisa Diseret (Draggable)
// ============================================================================
class _DragLetterBlock extends PositionComponent {
  final int id;
  final String letter;
  final Color color;
  final Vector2 homePosition;
  _LetterDropSlot? currentSlot;

  bool _isPickedUp = false;

  _DragLetterBlock({
    required this.id,
    required this.letter,
    required this.color,
    required super.size,
    required Vector2 initialPosition,
  })  : homePosition = initialPosition.clone(),
        super(position: initialPosition);

  void onPickUp() {
    priority = 100;
    _isPickedUp = true;
    scale = Vector2.all(1.12);
  }

  void onRelease() {
    priority = 0;
    _isPickedUp = false;
    scale = Vector2.all(1.0);
  }

  void snapTo(Vector2 targetPos) {
    position.setFrom(targetPos);
  }

  void snapToHome() {
    position.setFrom(homePosition);
  }

  @override
  void render(Canvas canvas) {
    const depth = 4.0;
    final w = size.x;
    final h = size.y;

    final shadowColor = HSLColor.fromColor(color)
        .withLightness((HSLColor.fromColor(color).lightness - 0.22).clamp(0.0, 1.0))
        .toColor();

    final highlightColor = HSLColor.fromColor(color)
        .withLightness((HSLColor.fromColor(color).lightness + 0.16).clamp(0.0, 1.0))
        .toColor();

    // 1. Bayangan 3D Bawah
    if (!_isPickedUp) {
      final shadowRRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(0, depth, w, h),
        const Radius.circular(16),
      );
      canvas.drawRRect(shadowRRect, Paint()..color = shadowColor);
    } else {
      // Bayangan melayang saat diangkat
      final hoverShadow = RRect.fromRectAndRadius(
        Rect.fromLTWH(0, depth * 2, w, h),
        const Radius.circular(16),
      );
      canvas.drawRRect(
        hoverShadow,
        Paint()..color = Colors.black.withValues(alpha: 0.20),
      );
    }

    // 2. Muka Utama Balok Huruf
    final faceRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, w, h),
      const Radius.circular(16),
    );
    canvas.drawRRect(faceRRect, Paint()..color = color);

    // 3. Highlight Border Atas
    final borderPaint = Paint()
      ..color = highlightColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawRRect(faceRRect, borderPaint);

    // 4. Huruf Besar Bold di Tengah
    final textSpan = TextSpan(
      text: letter,
      style: TextStyle(
        fontFamily: 'Nunito',
        fontSize: h * 0.52,
        fontWeight: FontWeight.w900,
        color: Colors.white,
        shadows: [
          Shadow(
            color: Colors.black.withValues(alpha: 0.25),
            offset: const Offset(0, 1.5),
            blurRadius: 1.0,
          ),
        ],
      ),
    );

    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();

    final textX = (w - textPainter.width) / 2;
    final textY = (h - textPainter.height) / 2 - 1.0;
    textPainter.paint(canvas, Offset(textX, textY));
  }
}
