import 'dart:math';
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Callback dipanggil setiap kali isi keranjang berubah.
/// [basket1] = jumlah buah di keranjang kiri (Biru)
/// [basket2] = jumlah buah di keranjang kanan (Hijau)
typedef BasketCountCallback = void Function(int basket1, int basket2);

/// ===========================================================================
/// PetikBuahGame — Flame game untuk Step 4 (Berhitung) di Tema Tumbuhan
///
/// Layout landscape:
///   [Pohon + Buah di Dedaunan (kiri 52%)] | [Keranjang Biru (22%)] [Keranjang Hijau (22%)]
///
/// Mekanik:
///   - Buah di-spawn presisi di kanopi dedaunan hijau (bebas dari batang & tanah)
///   - Drag buah → lepas di atas keranjang → buah masuk keranjang
///   - Drag buah keluar keranjang → buah kembali ke pohon
///   - Snap-back jika dijatuhkan di luar area valid
///   - Count real-time dilaporkan via [onBasketChanged]
/// ===========================================================================
class PetikBuahGame extends FlameGame with DragCallbacks {
  final String itemEmoji;
  final int totalBuah;
  final String sourceEmoji;
  final String sourceLabel;
  final Color basketBlueColor;
  final Color basketGreenColor;
  final BasketCountCallback onBasketChanged;
  final int targetBlue;
  final int targetGreen;

  /// Path asset PNG untuk item/buah (opsional, fallback emoji jika null)
  final String? itemAssetPath;

  /// Path asset PNG untuk pohon/sumber (opsional, fallback emoji jika null)
  final String? treeAssetPath;

  PetikBuahGame({
    required this.itemEmoji,
    required this.totalBuah,
    required this.onBasketChanged,
    this.targetBlue = 0,
    this.targetGreen = 0,
    this.sourceEmoji = '🌳',
    this.sourceLabel = 'Pohon (Seret buahnya!)',
    this.basketBlueColor = const Color(0xFF1E88E5),
    this.basketGreenColor = const Color(0xFF43A047),
    this.itemAssetPath,
    this.treeAssetPath,
  });

  /// 16 slot dedaunan terverifikasi untuk Pohon Mangga / Apel / Jeruk (pohon.png)
  /// Koordinat normalisasi (u, v): u = 0..1 (kiri-kanan) dan v = 0..1 (atas-bawah)
  /// 100% terverifikasi di rumpun daun hijau, bebas dari batang pohon & tanah.
  static final List<Vector2> _pohonLeafSlots = [
    Vector2(0.172, 0.313), // Kiri tengah
    Vector2(0.898, 0.453), // Kanan bawah rimbun
    Vector2(0.594, 0.078), // Atas kanan puncak
    Vector2(0.523, 0.453), // Tengah bawah daun
    Vector2(0.336, 0.102), // Atas kiri puncak
    Vector2(0.805, 0.219), // Kanan atas
    Vector2(0.453, 0.266), // Tengah daun
    Vector2(0.313, 0.453), // Kiri bawah daun
    Vector2(0.711, 0.406), // Kanan tengah-bawah
    Vector2(0.078, 0.453), // Kiri terluar rimbun
    Vector2(0.617, 0.242), // Kanan tengah
    Vector2(0.313, 0.242), // Kiri tengah
    Vector2(0.477, 0.125), // Puncak tengah
    Vector2(0.852, 0.336), // Kanan rimbun
    Vector2(0.688, 0.148), // Kanan atas
    Vector2(0.547, 0.336), // Tengah rimbun
  ];

  /// 16 slot dedaunan terverifikasi untuk Pohon Pisang (pohon_pisang.png)
  /// Mengikuti lengkungan pelepah daun pisang dan tandan buah di bagian atas.
  static final List<Vector2> _pisangLeafSlots = [
    Vector2(0.242, 0.289), // Pelepah kiri tengah
    Vector2(0.898, 0.102), // Ujung daun kanan atas
    Vector2(0.664, 0.430), // Daun kanan bawah
    Vector2(0.594, 0.148), // Pelepah kanan atas
    Vector2(0.898, 0.359), // Daun kanan tengah
    Vector2(0.359, 0.078), // Ujung daun kiri atas
    Vector2(0.430, 0.406), // Tandan tengah bawah
    Vector2(0.758, 0.242), // Daun kanan
    Vector2(0.078, 0.359), // Daun kiri bawah
    Vector2(0.406, 0.242), // Pusat pelepah
    Vector2(0.266, 0.453), // Daun kiri rimbun
    Vector2(0.195, 0.078), // Ujung daun kiri atas
    Vector2(0.734, 0.078), // Ujung daun kanan atas
    Vector2(0.570, 0.313), // Pusat pelepah kanan
    Vector2(0.805, 0.453), // Daun kanan bawah
    Vector2(0.125, 0.242), // Daun kiri tengah
  ];

  /// 12 slot buah terverifikasi untuk Pohon Kelapa (pohon_kelapa.png)
  /// Mengelilingi pucuk mahkota pohon kelapa di bawah pelepah daun.
  static final List<Vector2> _kelapaLeafSlots = [
    Vector2(0.40, 0.28),
    Vector2(0.54, 0.27),
    Vector2(0.35, 0.33),
    Vector2(0.59, 0.32),
    Vector2(0.44, 0.36),
    Vector2(0.50, 0.37),
    Vector2(0.38, 0.42),
    Vector2(0.56, 0.42),
    Vector2(0.47, 0.44),
    Vector2(0.45, 0.31),
    Vector2(0.52, 0.33),
    Vector2(0.42, 0.38),
  ];

  /// 12 slot buah terverifikasi untuk Pohon Pepaya (pohon_pepaya.png)
  /// Menempel lebat pada bagian atas batang pepaya di bawah daun menjari.
  static final List<Vector2> _pepayaLeafSlots = [
    Vector2(0.43, 0.36),
    Vector2(0.56, 0.35),
    Vector2(0.49, 0.38),
    Vector2(0.42, 0.42),
    Vector2(0.57, 0.41),
    Vector2(0.47, 0.45),
    Vector2(0.53, 0.46),
    Vector2(0.43, 0.50),
    Vector2(0.56, 0.51),
    Vector2(0.48, 0.53),
    Vector2(0.45, 0.39),
    Vector2(0.54, 0.43),
  ];

  late _DropBasket _basketBlue;
  late _DropBasket _basketGreen;
  late _TreeArea _treeArea;

  final List<_FruitItem> _fruits = [];
  _FruitItem? _dragging;

  final Random _rng = Random();

  // Counters ditrack di game level agar konsisten
  int _countBlue = 0;
  int _countGreen = 0;

  @override
  Color backgroundColor() => const Color(0x00000000);

  @override
  Future<void> onLoad() async {
    // -------------------------------------------------- Load PNG assets jika ada
    images.prefix = '';

    ui.Image? loadedItemImage;
    ui.Image? loadedTreeImage;
    ui.Image? loadedBasketBlue;
    ui.Image? loadedBasketGreen;

    if (itemAssetPath != null) {
      try {
        final data = await rootBundle.load(itemAssetPath!);
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        final frame = await codec.getNextFrame();
        loadedItemImage = frame.image;
      } catch (_) {
        // Gagal load → tetap pakai emoji (graceful degradation)
      }
    }

    if (treeAssetPath != null) {
      try {
        final data = await rootBundle.load(treeAssetPath!);
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        final frame = await codec.getNextFrame();
        loadedTreeImage = frame.image;
      } catch (_) {
        // Gagal load → tetap pakai emoji (graceful degradation)
      }
    }

    try {
      final bBlue = await rootBundle.load('assets/tema/tumbuhan/baskets/basket_blue.png');
      final cBlue = await ui.instantiateImageCodec(bBlue.buffer.asUint8List());
      loadedBasketBlue = (await cBlue.getNextFrame()).image;
    } catch (e) {
      debugPrint('PetikBuahGame blue basket fallback: $e');
    }

    try {
      final bGreen = await rootBundle.load('assets/tema/tumbuhan/baskets/basket_green.png');
      final cGreen = await ui.instantiateImageCodec(bGreen.buffer.asUint8List());
      loadedBasketGreen = (await cGreen.getNextFrame()).image;
    } catch (e) {
      debugPrint('PetikBuahGame green basket fallback: $e');
    }

    // -------------------------------------------------- Layout
    final w = size.x;
    final h = size.y;

    const treeRatio = 0.52; // 52% untuk area pohon
    const basketW = 0.22;   // 22% per keranjang
    const gap = 0.02;       // 2% gap

    final treeAreaW = w * treeRatio;
    final treeAreaH = h;

    final treeSide = min(treeAreaW * 0.90, treeAreaH * 0.84);
    final treePosition = Vector2(treeAreaW / 2, treeAreaH - 14.0);

    final basketAreaW = w * basketW;
    final basketAreaH = h * 0.85;
    final basketY = (h - basketAreaH) / 2;

    final blueX = treeAreaW + w * gap;
    final greenX = blueX + basketAreaW + w * gap;

    // -------------------------------------------------- Tree / Source Area
    _treeArea = _TreeArea(
      size: Vector2(treeAreaW, treeAreaH),
      position: Vector2.zero(),
      sourceEmoji: sourceEmoji,
      sourceLabel: sourceLabel,
      treeImage: loadedTreeImage,
      treeSide: treeSide,
      treePosition: treePosition,
    );
    add(_treeArea);

    // -------------------------------------------------- Baskets
    _basketBlue = _DropBasket(
      size: Vector2(basketAreaW, basketAreaH),
      position: Vector2(blueX, basketY),
      label: 'Keranjang\nBiru',
      color: basketBlueColor,
      emoji: '🧺',
      basketImage: loadedBasketBlue,
      targetCount: targetBlue,
    );
    add(_basketBlue);

    _basketGreen = _DropBasket(
      size: Vector2(basketAreaW, basketAreaH),
      position: Vector2(greenX, basketY),
      label: 'Keranjang\nHijau',
      color: basketGreenColor,
      emoji: '🧺',
      basketImage: loadedBasketGreen,
      targetCount: targetGreen,
    );
    add(_basketGreen);

    // -------------------------------------------------- Fruits on Foliage
    final treeCenterX = treePosition.x;
    final treeBottomY = treePosition.y;
    final treeLeftX = treeCenterX - treeSide / 2;
    final treeTopY = treeBottomY - treeSide;

    // Ukuran buah proporsional dengan dimensi pohon
    final itemSize = (treeSide * 0.12).clamp(38.0, 52.0);

    final bool isPisang =
        treeAssetPath != null && treeAssetPath!.contains('pisang');
    final bool isKelapa =
        treeAssetPath != null && treeAssetPath!.contains('kelapa');
    final bool isPepaya =
        treeAssetPath != null && treeAssetPath!.contains('pepaya');
    final List<Vector2> baseSlots = isKelapa
        ? _kelapaLeafSlots
        : isPepaya
            ? _pepayaLeafSlots
            : isPisang
                ? _pisangLeafSlots
                : _pohonLeafSlots;

    // Acak urutan slot agar setiap ronde posisi buah bervariasi
    final availableSlots = List<Vector2>.from(baseSlots)..shuffle(_rng);

    for (int i = 0; i < totalBuah; i++) {
      final slot = availableSlots[i % availableSlots.length];

      // Jitter sangat halus (±3 pixel) agar tetap organik tanpa keluar dari rumpun daun
      final jitterX = (_rng.nextDouble() - 0.5) * 6.0;
      final jitterY = (_rng.nextDouble() - 0.5) * 6.0;

      final fruitCenterX = treeLeftX + slot.x * treeSide + jitterX;
      final fruitCenterY = treeTopY + slot.y * treeSide + jitterY;

      final homePosition = Vector2(
        fruitCenterX - itemSize / 2,
        fruitCenterY - itemSize / 2,
      );

      final fruit = _FruitItem(
        emoji: itemEmoji,
        itemSize: itemSize,
        homePosition: homePosition,
        itemImage: loadedItemImage,
      );
      _fruits.add(fruit);
      add(fruit);
    }
  }

  // ------------------------------------------------------------------ Drag

  @override
  bool onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    final pos = event.canvasPosition;
    // Iterasi terbalik agar item paling atas (priority tinggi) diprioritaskan
    for (final fruit in _fruits.reversed) {
      if (fruit.containsPoint(pos)) {
        // Angkat dari keranjang jika sedang di keranjang
        if (fruit.currentBasket == _BasketOwner.blue) {
          _countBlue = (_countBlue - 1).clamp(0, totalBuah);
          fruit.currentBasket = _BasketOwner.none;
          _basketBlue.updateCount(_countBlue);
          _notify();
        } else if (fruit.currentBasket == _BasketOwner.green) {
          _countGreen = (_countGreen - 1).clamp(0, totalBuah);
          fruit.currentBasket = _BasketOwner.none;
          _basketGreen.updateCount(_countGreen);
          _notify();
        }
        _dragging = fruit;
        fruit.onPickUp();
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
    _dragging = null;
    return true;
  }

  void _handleDrop(_FruitItem fruit) {
    final center = fruit.position + Vector2.all(fruit.itemSize / 2);

    final inBlue = _basketBlue.containsCenter(center);
    final inGreen = _basketGreen.containsCenter(center);

    if (inBlue) {
      // Masuk keranjang biru
      fruit.currentBasket = _BasketOwner.blue;
      _countBlue++;
      fruit.snapIntoBasket(_basketBlue, _rng);
      fruit.onRelease(inBasket: true);
      _basketBlue.updateCount(_countBlue);
      _notify();
    } else if (inGreen) {
      // Masuk keranjang hijau
      fruit.currentBasket = _BasketOwner.green;
      _countGreen++;
      fruit.snapIntoBasket(_basketGreen, _rng);
      fruit.onRelease(inBasket: true);
      _basketGreen.updateCount(_countGreen);
      _notify();
    } else {
      // Snap-back ke posisi awal di kanopi pohon
      fruit.currentBasket = _BasketOwner.none;
      fruit.snapHome();
      fruit.onRelease(inBasket: false);
    }
  }

  void _notify() {
    onBasketChanged(_countBlue, _countGreen);
  }

  /// Reset semua buah ke pohon (dipakai external jika perlu retry)
  void resetAll() {
    for (final fruit in _fruits) {
      fruit.snapHome();
      fruit.currentBasket = _BasketOwner.none;
      fruit.onRelease(inBasket: false);
    }
    _countBlue = 0;
    _countGreen = 0;
    _basketBlue.updateCount(0);
    _basketGreen.updateCount(0);
    _notify();
  }
}

// ============================================================================
// Internal Enum
// ============================================================================
enum _BasketOwner { none, blue, green }

// ============================================================================
// _TreeArea — Dekorasi visual area pohon (background indicator)
// ============================================================================
class _TreeArea extends PositionComponent {
  final String sourceEmoji;
  final String sourceLabel;
  final ui.Image? treeImage;
  final double treeSide;
  final Vector2 treePosition;

  _TreeArea({
    required super.size,
    required super.position,
    required this.sourceEmoji,
    required this.sourceLabel,
    this.treeImage,
    required this.treeSide,
    required this.treePosition,
  });

  late RectangleComponent _bg;
  late RectangleComponent _groundBar;

  @override
  Future<void> onLoad() async {
    // Latar area pohon/habitat: hijau transparan
    _bg = RectangleComponent(
      size: size,
      paint: Paint()..color = const Color(0x1A4CAF50),
    );
    add(_bg);

    // Ground bar di bawah
    _groundBar = RectangleComponent(
      size: Vector2(size.x, 12),
      position: Vector2(0, size.y - 12),
      paint: Paint()..color = const Color(0xFF8D6E63),
    );
    add(_groundBar);

    // Label instruksi di atas
    add(TextComponent(
      text: sourceLabel,
      textRenderer: TextPaint(
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: Color(0xFF2E7D32),
        ),
      ),
      anchor: Anchor.topCenter,
      position: Vector2(size.x / 2, 10),
    ));

    // Tampilkan PNG pohon jika ada, fallback ke emoji besar
    if (treeImage != null) {
      final sprite = Sprite(treeImage!);
      add(SpriteComponent(
        sprite: sprite,
        size: Vector2.all(treeSide),
        anchor: Anchor.bottomCenter,
        position: treePosition,
      ));
    } else {
      // Emoji besar sebagai visual background (fallback)
      add(TextComponent(
        text: sourceEmoji,
        textRenderer: TextPaint(
          style: TextStyle(fontSize: min(size.x, size.y) * 0.40),
        ),
        anchor: Anchor.bottomCenter,
        position: treePosition,
      ));
    }
  }
}

// ============================================================================
// _DropBasket — Zona drop keranjang dengan counter display
// ============================================================================
class _DropBasket extends PositionComponent {
  final String label;
  final Color color;
  final String emoji;
  final ui.Image? basketImage;
  final int targetCount;

  late TextComponent _labelText;
  late TextComponent _emojiText;
  late _BasketBadgeComponent _badge;
  bool _isFlashing = false;

  _DropBasket({
    required super.size,
    required super.position,
    required this.label,
    required this.color,
    required this.emoji,
    this.basketImage,
    required this.targetCount,
  });

  void updateCount(int count) {
    _badge.updateCount(count);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final rect = size.toRect();
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(22));

    // 1. Bayangan 3D Bawah
    final shadowRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 4, size.x, size.y),
      const Radius.circular(22),
    );
    canvas.drawRRect(
      shadowRRect,
      Paint()..color = color.withValues(alpha: 0.35),
    );

    // 2. Latar Belakang Kartu Keranjang Lembut
    canvas.drawRRect(
      rrect,
      Paint()..color = _isFlashing ? color.withValues(alpha: 0.28) : color.withValues(alpha: 0.12),
    );

    // 3. Border 3D Halus
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2,
    );
  }

  @override
  Future<void> onLoad() async {
    // Asset keranjang PNG jika tersedia, fallback ke emoji
    final double basketWidth;
    final double basketHeight;
    if (basketImage != null) {
      basketWidth = min(size.x * 0.88, 110.0);
      basketHeight = basketWidth * (basketImage!.height / basketImage!.width);
      add(SpriteComponent(
        sprite: Sprite(basketImage!),
        size: Vector2(basketWidth, basketHeight),
        anchor: Anchor.bottomCenter,
        position: Vector2(size.x / 2, size.y - 12),
      ));
    } else {
      basketWidth = size.x * 0.75;
      basketHeight = 80.0;
      _emojiText = TextComponent(
        text: emoji,
        textRenderer: TextPaint(
          style: const TextStyle(fontSize: 56),
        ),
        anchor: Anchor.bottomCenter,
        position: Vector2(size.x / 2, size.y - 8),
      );
      add(_emojiText);
    }

    // Lencana Indikator Angka 3D Menempel Pas di Tengah Badan Keranjang
    final badgeWidth = min(size.x * 0.78, 88.0);
    const badgeHeight = 30.0;
    final badgeY = size.y - 12 - (basketHeight * 0.38);
    _badge = _BasketBadgeComponent(
      position: Vector2(size.x / 2, badgeY),
      size: Vector2(badgeWidth, badgeHeight),
      color: color,
      targetCount: targetCount,
    );
    add(_badge);

    // Label nama keranjang di atas
    _labelText = TextComponent(
      text: label,
      textRenderer: TextPaint(
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
      anchor: Anchor.topCenter,
      position: Vector2(size.x / 2, 10),
    );
    add(_labelText);
  }

  /// Cek apakah titik [center] ada di dalam area basket
  bool containsCenter(Vector2 center) {
    return center.x >= position.x &&
        center.x <= position.x + size.x &&
        center.y >= position.y &&
        center.y <= position.y + size.y;
  }

  /// Flash efek saat buah masuk (visual feedback)
  void flash() {
    _isFlashing = true;
    Future.delayed(const Duration(milliseconds: 200), () {
      _isFlashing = false;
    });
  }
}

// ============================================================================
// _BasketBadgeComponent — Lencana Indikator Angka 3D Menempel di Keranjang
// ============================================================================
class _BasketBadgeComponent extends PositionComponent {
  final Color color;
  final int targetCount;
  int currentCount = 0;

  _BasketBadgeComponent({
    required super.position,
    required super.size,
    required this.color,
    required this.targetCount,
  }) : super(
          anchor: Anchor.center,
          priority: 30, // Di atas keranjang dan buah yang masuk
        );

  void updateCount(int count) {
    currentCount = count;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final isTargetReached = currentCount == targetCount && targetCount > 0;
    final isOverTarget = currentCount > targetCount && targetCount > 0;

    final bgColor = isTargetReached
        ? const Color(0xFF4CAF50)
        : isOverTarget
            ? const Color(0xFFE53935)
            : Colors.white;

    final borderColor = isTargetReached
        ? const Color(0xFF2E7D32)
        : isOverTarget
            ? const Color(0xFFC62828)
            : color;

    final textColor =
        (isTargetReached || isOverTarget) ? Colors.white : color;

    final rect = size.toRect();
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(size.y / 2));

    // Shadow 3D
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 3, size.x, size.y),
        Radius.circular(size.y / 2),
      ),
      Paint()
        ..color = (isTargetReached ? const Color(0xFF2E7D32) : color)
            .withValues(alpha: 0.35),
    );

    // Background
    canvas.drawRRect(rrect, Paint()..color = bgColor);

    // Border
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // Text: "$currentCount / $targetCount"
    final textSpan = TextSpan(
      children: [
        if (isTargetReached)
          const TextSpan(
            text: '✓ ',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        TextSpan(
          text: '$currentCount',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w900,
            color: textColor,
          ),
        ),
        TextSpan(
          text: targetCount > 0 ? ' / $targetCount' : '',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: (isTargetReached || isOverTarget)
                ? Colors.white.withValues(alpha: 0.88)
                : const Color(0x88000000),
          ),
        ),
      ],
    );

    final tp = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    )..layout();

    tp.paint(
      canvas,
      Offset(
        (size.x - tp.width) / 2,
        (size.y - tp.height) / 2,
      ),
    );
  }
}

// ============================================================================
// _FruitItem — Buah yang bisa didrag
// ============================================================================
class _FruitItem extends PositionComponent {
  final String emoji;
  final double itemSize;
  final Vector2 homePosition;
  final ui.Image? itemImage; // PNG buah jika tersedia

  _BasketOwner currentBasket = _BasketOwner.none;

  late CircleComponent _shadow;

  _FruitItem({
    required this.emoji,
    required this.itemSize,
    required this.homePosition,
    this.itemImage,
  }) : super(
          position: homePosition.clone(),
          size: Vector2.all(itemSize),
        );

  @override
  Future<void> onLoad() async {
    // Bayangan tipis
    _shadow = CircleComponent(
      radius: itemSize / 2 + 3,
      position: Vector2(-3, -3),
      paint: Paint()..color = const Color(0x33000000),
    );
    add(_shadow);

    // Tampilkan PNG buah jika ada, fallback ke emoji
    if (itemImage != null) {
      final sprite = Sprite(itemImage!);
      add(SpriteComponent(
        sprite: sprite,
        size: Vector2.all(itemSize),
        anchor: Anchor.topLeft,
        position: Vector2.zero(),
      ));
    } else {
      // Emoji buah (fallback)
      add(TextComponent(
        text: emoji,
        textRenderer: TextPaint(
          style: TextStyle(fontSize: itemSize * 0.82),
        ),
        anchor: Anchor.center,
        position: Vector2(itemSize / 2, itemSize / 2),
      ));
    }
  }

  @override
  bool containsPoint(Vector2 point) {
    final center = position + Vector2.all(itemSize / 2);
    return (point - center).length <= itemSize / 2 + 10; // +10 touch slop
  }

  /// Angkat buah saat mulai drag
  void onPickUp() {
    priority = 99;
    scale = Vector2.all(1.2);
    _shadow.paint = Paint()..color = const Color(0x55000000);
  }

  /// Lepas setelah drag selesai
  void onRelease({required bool inBasket}) {
    priority = inBasket ? 10 : 0;
    scale = Vector2.all(inBasket ? 0.85 : 1.0);
    _shadow.paint = Paint()..color = const Color(0x33000000);
  }

  /// Posisikan buah secara acak di dalam area basket
  void snapIntoBasket(_DropBasket basket, Random rng) {
    const pad = 8.0;
    final bx = basket.position.x + pad + rng.nextDouble() * (basket.size.x - itemSize - pad * 2);
    final by = basket.position.y + basket.size.y * 0.35 + rng.nextDouble() * (basket.size.y * 0.45 - itemSize);
    position = Vector2(bx, by);
  }

  /// Kembali ke posisi awal di pohon
  void snapHome() {
    position = homePosition.clone();
  }
}
