import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/utils/app_sizes.dart';
import '../../../../shared/widgets/playful_ui_kit.dart';
import '../../data/tumbuhan_model.dart';
import 'tema_step_shared_ui.dart';

/// Konfigurasi koordinat perca satwa di masing-masing habitat 3D.
class AnimalHabitatConfig {
  AnimalHabitatConfig._();

  /// Rasio lebar/tinggi alami aset habitat untuk pemetaan persis terhadap `BoxFit.contain`.
  static double? getHabitatAspectRatio(String plantId) {
    switch (plantId) {
      case 'binatang_kucing':
      case 'binatang_gajah':
      case 'binatang_ikan':
      case 'binatang_burung':
      case 'binatang_bebek':
        return 840.0 / 630.0;
      case 'binatang_kelinci':
        return 1043.0 / 832.0;
      default:
        return null;
    }
  }

  static List<Offset> getPerchPositions(String plantId) {
    switch (plantId) {
      case 'binatang_kucing':
        // Koordinat [dx, dy] relatif ke rect BoxFit.contain (4:3) cat_playground.png
        // dengan dy sebagai garis dudukan kaki kucing pada masing-masing bantal.
        return const [
          Offset(0.235, 0.250),
          Offset(0.762, 0.250),
          Offset(0.132, 0.542),
          Offset(0.500, 0.498),
          Offset(0.858, 0.542),
          Offset(0.168, 0.835),
          Offset(0.500, 0.850),
          Offset(0.832, 0.835),
        ];
      case 'binatang_kelinci':
        // Koordinat [dx, dy] relatif ke rect BoxFit.contain (1043:832) habitat_kelinci.png
        // agar ke-8 kelinci tetap menapak di atas dek, kebun wortel, jembatan, dan taman.
        return const [
          Offset(0.265, 0.425),
          Offset(0.485, 0.415),
          Offset(0.765, 0.355),
          Offset(0.165, 0.650),
          Offset(0.540, 0.640),
          Offset(0.825, 0.580),
          Offset(0.360, 0.785),
          Offset(0.725, 0.805),
        ];
      case 'binatang_gajah':
        // Koordinat [dx, dy] relatif ke rect BoxFit.contain (4:3) habitat_gajah.png
        // agar ke-6 anak gajah berdiri rapi di area daratan savana di sekitar kolam.
        return const [
          Offset(0.180, 0.530),
          Offset(0.500, 0.420),
          Offset(0.815, 0.500),
          Offset(0.265, 0.805),
          Offset(0.525, 0.825),
          Offset(0.790, 0.775),
        ];
      case 'binatang_ikan':
        // Koordinat [dx, dy] relatif ke rect BoxFit.contain (4:3) habitat_ikan.png
        // agar ke-10 ikan berenang merata di area air akuarium tanpa tumpang tindih.
        return const [
          Offset(0.240, 0.295),
          Offset(0.500, 0.290),
          Offset(0.760, 0.295),
          Offset(0.190, 0.505),
          Offset(0.395, 0.500),
          Offset(0.605, 0.500),
          Offset(0.810, 0.505),
          Offset(0.290, 0.715),
          Offset(0.500, 0.710),
          Offset(0.710, 0.715),
        ];
      case 'binatang_burung':
        // Koordinat [dx, dy] relatif ke rect BoxFit.contain (4:3) habitat_burung.png
        // (3 di dahan/tajuk pohon, 2 di tunggul kayu, dan 3 di hamparan rumput bawah).
        return const [
          Offset(0.320, 0.310),
          Offset(0.505, 0.210),
          Offset(0.690, 0.355),
          Offset(0.255, 0.652),
          Offset(0.745, 0.654),
          Offset(0.220, 0.865),
          Offset(0.480, 0.840),
          Offset(0.735, 0.870),
        ];
      case 'binatang_bebek':
        // Koordinat [dx, dy] relatif ke rect BoxFit.contain (4:3) habitat_bebek.png
        // (1 di dermaga kayu, 4 berenang di kolam besar, dan 3 di tepian rumput).
        return const [
          Offset(0.245, 0.545),
          Offset(0.455, 0.425),
          Offset(0.665, 0.420),
          Offset(0.440, 0.655),
          Offset(0.670, 0.635),
          Offset(0.215, 0.815),
          Offset(0.495, 0.875),
          Offset(0.785, 0.852),
        ];
      default:
        return const [
          Offset(0.50, 0.20),
          Offset(0.30, 0.40),
          Offset(0.70, 0.40),
          Offset(0.25, 0.60),
          Offset(0.75, 0.60),
          Offset(0.35, 0.75),
          Offset(0.65, 0.75),
          Offset(0.50, 0.85),
        ];
    }
  }
}

/// Gambar satwa 3D dengan fallback ikon vektor.
class AnimalSpriteImage extends StatelessWidget {
  final TumbuhanModel plant;
  final double fallbackSize;

  const AnimalSpriteImage({
    super.key,
    required this.plant,
    this.fallbackSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    if (plant.itemAssetPath != null && plant.itemAssetPath!.isNotEmpty) {
      return Image.asset(
        plant.itemAssetPath!,
        cacheWidth: 160,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => Center(
          child: Icon(
            Icons.pets_rounded,
            size: fallbackSize,
            color: const Color(0xFFE65100),
          ),
        ),
      );
    }
    return Center(
      child: Icon(
        Icons.pets_rounded,
        size: fallbackSize,
        color: const Color(0xFFE65100),
      ),
    );
  }
}

/// Panel kiri: panggung habitat dengan perca posisi satwa yang dapat di-drag.
class AnimalPlaygroundArea extends StatelessWidget {
  final TumbuhanModel plant;
  final List<int> animalLocations;
  final VoidCallback onDragStart;

  const AnimalPlaygroundArea({
    super.key,
    required this.plant,
    required this.animalLocations,
    required this.onDragStart,
  });

  @override
  Widget build(BuildContext context) {
    return GameCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFFFF9C4),
                Color(0xFFE8F5E9),
                Color(0xFFC8E6C9),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Arena Bermain
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.sw(12),
                  vertical: context.sh(6),
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  border: const Border(
                    bottom: BorderSide(color: Color(0xFFFFD54F), width: 2),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFF3E0),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.pets_rounded,
                        size: 15,
                        color: Color(0xFFE65100),
                      ),
                    ),
                    SizedBox(width: context.sw(6)),
                    Text(
                      'Habitat ${plant.nama}',
                      style: GoogleFonts.nunito(
                        fontSize: context.fs(12),
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFFE65100),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.sw(8),
                        vertical: context.sh(2),
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3E0),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.pan_tool_alt_rounded,
                            size: 12,
                            color: Color(0xFFE65100),
                          ),
                          SizedBox(width: context.sw(4)),
                          Text(
                            'Seret hewannya!',
                            style: GoogleFonts.nunito(
                              fontSize: context.fs(10),
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFFE65100),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Panggung Habitat Satwa
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final pw = constraints.maxWidth;
                    final ph = constraints.maxHeight;
                    final imgAspect =
                        AnimalHabitatConfig.getHabitatAspectRatio(plant.id);
                    const playgroundPad = 10.0;
                    double drawLeft = 0.0;
                    double drawTop = 0.0;
                    double drawW = pw;
                    double drawH = ph;
                    double kSize = (pw * 0.16).clamp(42.0, 56.0);
                    double anchorYFraction = 0.50;

                    if (imgAspect != null) {
                      final availW = math.max(1.0, pw - playgroundPad * 2);
                      final availH = math.max(1.0, ph - playgroundPad * 2);
                      if (availW / availH >= imgAspect) {
                        drawH = availH;
                        drawW = drawH * imgAspect;
                      } else {
                        drawW = availW;
                        drawH = drawW / imgAspect;
                      }
                      drawLeft = playgroundPad + (availW - drawW) / 2.0;
                      drawTop = playgroundPad + (availH - drawH) / 2.0;
                      (kSize, anchorYFraction) = switch (plant.id) {
                        'binatang_ikan' => (
                            (drawH * 0.185).clamp(36.0, 62.0),
                            0.50,
                          ),
                        'binatang_burung' || 'binatang_bebek' => (
                            (drawH * 0.205).clamp(38.0, 72.0),
                            0.86,
                          ),
                        _ => ((drawH * 0.22).clamp(40.0, 74.0), 0.86),
                      };
                    }

                    final perchPositions =
                        AnimalHabitatConfig.getPerchPositions(plant.id);

                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: Padding(
                            padding: const EdgeInsets.all(playgroundPad),
                            child: Image.asset(
                              plant.treeAssetPath ??
                                  'assets/tema/binatang/habitats/cat_playground.png',
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Center(
                                child: Icon(
                                  Icons.pets_rounded,
                                  size: 60,
                                  color: Color(0xFFE65100),
                                ),
                              ),
                            ),
                          ),
                        ),
                        for (int i = 0; i < plant.totalItemDipohon; i++) ...[
                          Positioned(
                            left: drawLeft +
                                perchPositions[i % perchPositions.length].dx *
                                    drawW -
                                kSize / 2,
                            top: drawTop +
                                perchPositions[i % perchPositions.length].dy *
                                    drawH -
                                kSize * anchorYFraction,
                            child: SizedBox(
                              width: kSize,
                              height: kSize,
                              child: animalLocations[i] == 0
                                  ? Draggable<int>(
                                      data: i,
                                      dragAnchorStrategy:
                                          pointerDragAnchorStrategy,
                                      onDragStarted: onDragStart,
                                      feedback: Material(
                                        color: Colors.transparent,
                                        child: Transform.scale(
                                          scale: 1.25,
                                          child: SizedBox(
                                            width: kSize,
                                            height: kSize,
                                            child: _AnimalWithShadow(
                                              plant: plant,
                                              size: kSize,
                                              shadowAlpha: 0.35,
                                            ),
                                          ),
                                        ),
                                      ),
                                      childWhenDragging: Opacity(
                                        opacity: 0.25,
                                        child: SizedBox(
                                          width: kSize,
                                          height: kSize,
                                          child: AnimalSpriteImage(plant: plant),
                                        ),
                                      ),
                                      child: _AnimalWithShadow(
                                        plant: plant,
                                        size: kSize,
                                        shadowAlpha: 0.25,
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimalWithShadow extends StatelessWidget {
  final TumbuhanModel plant;
  final double size;
  final double shadowAlpha;

  const _AnimalWithShadow({
    required this.plant,
    required this.size,
    required this.shadowAlpha,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        if (plant.id != 'binatang_ikan')
          Positioned(
            bottom: 2,
            child: Container(
              width: size * 0.68,
              height: size * 0.18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: shadowAlpha),
              ),
            ),
          ),
        AnimalSpriteImage(plant: plant),
      ],
    );
  }
}

/// Target Wadah: Kandang / Akuarium 3D untuk menerima drop satwa.
class AnimalCageTarget extends StatelessWidget {
  final TumbuhanModel plant;
  final int cageIndex;
  final String title;
  final Color colorTheme;
  final Color bgContainerColor;
  final Color borderColor;
  final String assetCagePath;
  final String? assetCageFrontPath;
  final List<int> animalLocations;
  final int currentCount;
  final int targetCount;
  final ValueChanged<int> onDropped;
  final ValueChanged<int> onReturnToPlayground;

  const AnimalCageTarget({
    super.key,
    required this.plant,
    required this.cageIndex,
    required this.title,
    required this.colorTheme,
    required this.bgContainerColor,
    required this.borderColor,
    required this.assetCagePath,
    this.assetCageFrontPath,
    required this.animalLocations,
    required this.currentCount,
    required this.targetCount,
    required this.onDropped,
    required this.onReturnToPlayground,
  });

  @override
  Widget build(BuildContext context) {
    final isTargetReached = currentCount == targetCount;
    final isOverTarget = currentCount > targetCount;

    return DragTarget<int>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (details) => onDropped(details.data),
      builder: (context, candidateData, rejectedData) {
        final isHovered = candidateData.isNotEmpty;
        final innerRadius = isHovered ? 19.0 : 20.0;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: isHovered
                ? colorTheme.withValues(alpha: 0.15)
                : bgContainerColor,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isHovered
                  ? colorTheme
                  : isTargetReached
                      ? const Color(0xFF2E7D32)
                      : borderColor,
              width: isHovered ? 3.0 : 2.0,
            ),
            boxShadow: [
              BoxShadow(
                color: (isHovered ? colorTheme : borderColor)
                    .withValues(alpha: 0.25),
                blurRadius: isHovered ? 12 : 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(innerRadius),
            child: Column(
              children: [
                // Header Kandang
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.sw(10),
                    vertical: context.sh(6),
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(innerRadius),
                      topRight: Radius.circular(innerRadius),
                    ),
                  ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      plant.id == 'binatang_ikan'
                          ? Icons.water_rounded
                          : Icons.home_rounded,
                      size: 16,
                      color: colorTheme,
                    ),
                    SizedBox(width: context.sw(6)),
                    Text(
                      title,
                      style: GoogleFonts.nunito(
                        fontSize: context.fs(12.5),
                        fontWeight: FontWeight.w900,
                        color: colorTheme,
                      ),
                    ),
                  ],
                ),
              ),

              // Area Tengah: Kandang 3D & satwa di dalamnya
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final cw = constraints.maxWidth;
                    final ch = constraints.maxHeight;
                    final pad = context.sw(8);
                    final cageSize = math.min(cw - (pad * 2), ch - (pad * 2));

                    final centerDoorX = cw * 0.50;
                    final centerDoorY = (ch * 0.50) + (cageSize * 0.08);
                    final doorW = cageSize * 0.42;
                    final doorH = cageSize * 0.28;
                    final animalSize = (doorW * 0.40).clamp(38.0, 52.0);

                    final insideIndices = <int>[];
                    for (int i = 0; i < animalLocations.length; i++) {
                      if (animalLocations[i] == cageIndex) {
                        insideIndices.add(i);
                      }
                    }

                    final offsets = _slotOffsetsForCount(
                      insideIndices.length,
                      doorW,
                      doorH,
                    );

                    return Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: Padding(
                            padding: EdgeInsets.all(pad),
                            child: Image.asset(
                              assetCagePath,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                                  Center(
                                child: Icon(
                                  Icons.pets_rounded,
                                  size: 60,
                                  color: colorTheme.withValues(alpha: 0.4),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (insideIndices.isEmpty)
                          Positioned(
                            left: centerDoorX - doorW * 0.45,
                            top: centerDoorY - doorH * 0.35,
                            width: doorW * 0.9,
                            height: doorH * 0.7,
                            child: Center(
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: context.sw(8),
                                  vertical: context.sh(3),
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.25),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'Tarik ${plant.itemNama.toLowerCase()} ke sini',
                                  style: GoogleFonts.nunito(
                                    fontSize: context.fs(9.5),
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white.withValues(alpha: 0.8),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        for (int k = 0; k < insideIndices.length; k++)
                          Positioned(
                            left: centerDoorX +
                                offsets[k % offsets.length].dx -
                                animalSize / 2,
                            top: centerDoorY +
                                offsets[k % offsets.length].dy -
                                animalSize / 2,
                            width: animalSize,
                            height: animalSize,
                            child: GestureDetector(
                              onTap: () =>
                                  onReturnToPlayground(insideIndices[k]),
                              child: Tooltip(
                                message: 'Ketuk untuk kembali ke habitat',
                                child: _AnimalWithShadow(
                                  plant: plant,
                                  size: animalSize,
                                  shadowAlpha: 0.35,
                                ),
                              ),
                            ),
                          ),
                        Positioned.fill(
                          child: IgnorePointer(
                            child: Padding(
                              padding: EdgeInsets.all(pad),
                              child: Image.asset(
                                assetCageFrontPath ??
                                    (cageIndex == 1
                                        ? 'assets/tema/binatang/cages/cage_blue_front.png'
                                        : 'assets/tema/binatang/cages/cage_green_front.png'),
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) =>
                                    const SizedBox.shrink(),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: centerDoorY - (doorH * 0.50) - context.sh(26),
                          child: TemaTargetCountBadge(
                            currentCount: currentCount,
                            targetCount: targetCount,
                            colorTheme: colorTheme,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              // Footer Keterangan Kandang
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: context.sw(8),
                  vertical: context.sh(4),
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(innerRadius),
                    bottomRight: Radius.circular(innerRadius),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (isTargetReached) ...[
                      const Icon(
                        Icons.check_circle_rounded,
                        size: 13,
                        color: Color(0xFF2E7D32),
                      ),
                      const SizedBox(width: 4),
                    ],
                    Flexible(
                      child: Text(
                        isTargetReached
                            ? 'Jumlah tepat!'
                            : (currentCount < targetCount
                                ? 'Perlu ${targetCount - currentCount} lagi'
                                : 'Kelebihan ${currentCount - targetCount} (Ketuk untuk lepas)'),
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.nunito(
                          fontSize: context.fs(10.5),
                          fontWeight: FontWeight.w800,
                          color: isTargetReached
                              ? const Color(0xFF2E7D32)
                              : (isOverTarget
                                  ? const Color(0xFFEF5350)
                                  : colorTheme),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Offset> _slotOffsetsForCount(int n, double doorW, double doorH) {
    if (n <= 1) return [Offset(0, doorH * 0.06)];
    if (n == 2) {
      return [
        Offset(-doorW * 0.20, doorH * 0.06),
        Offset(doorW * 0.20, doorH * 0.06),
      ];
    }
    if (n == 3) {
      return [
        Offset(-doorW * 0.26, doorH * 0.06),
        Offset(0, doorH * 0.06),
        Offset(doorW * 0.26, doorH * 0.06),
      ];
    }
    if (n == 4) {
      return [
        Offset(-doorW * 0.16, -doorH * 0.16),
        Offset(doorW * 0.16, -doorH * 0.16),
        Offset(-doorW * 0.20, doorH * 0.10),
        Offset(doorW * 0.20, doorH * 0.10),
      ];
    }
    return [
      Offset(-doorW * 0.18, -doorH * 0.16),
      Offset(doorW * 0.18, -doorH * 0.16),
      Offset(-doorW * 0.26, doorH * 0.10),
      Offset(0, doorH * 0.10),
      Offset(doorW * 0.26, doorH * 0.10),
    ];
  }
}
