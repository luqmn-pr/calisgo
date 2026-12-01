import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_sizes.dart';
import '../../../../shared/widgets/playful_ui_kit.dart';
import '../../../siswa/presentation/widgets/dialog_pilih_siswa.dart';
import 'tema_step_shared_ui.dart';

/// Konfigurasi penempatan layer gambar murni di atas boneka 3D (760x960).
class BodySpritePlacement {
  final String assetPath;
  final double relCX;
  final double relCY;
  final double relW;
  final double relH;
  final bool flipX;
  final bool behindBase;

  const BodySpritePlacement({
    required this.assetPath,
    required this.relCX,
    required this.relCY,
    required this.relW,
    required this.relH,
    this.flipX = false,
    this.behindBase = false,
  });
}

/// Konfigurasi area target sentuh/drop saat bagian belum terpasang.
class BodyDropHotspot {
  final double relCX;
  final double relCY;
  final double relW;
  final double relH;

  const BodyDropHotspot({
    required this.relCX,
    required this.relCY,
    required this.relW,
    required this.relH,
  });
}

/// Definisi lengkap tiap bagian tubuh/pakaian pada puzzle boneka 3D.
class BodyPartDef {
  final String id;
  final String nama;
  final String trayAssetPath;
  final String hint;
  final String funFact;
  final List<BodySpritePlacement> placements;
  final List<BodyDropHotspot> hotspots;

  const BodyPartDef({
    required this.id,
    required this.nama,
    required this.trayAssetPath,
    required this.hint,
    required this.funFact,
    required this.placements,
    required this.hotspots,
  });
}

/// Dataset definisi 8 bagian puzzle anatomi boneka 3D.
class BodyPuzzleConfig {
  BodyPuzzleConfig._();

  static const double dollAspectRatio = 760.0 / 960.0;

  static const List<BodyPartDef> allParts = [
    BodyPartDef(
      id: 'rambut',
      nama: 'Rambut',
      trayAssetPath: 'assets/tema/diriku/items/item_rambut.png',
      hint: 'bagian atas kepala',
      funFact: 'Rambut tumbuh di atas kepala untuk melindungi kepala kita!',
      placements: [
        BodySpritePlacement(
          assetPath: 'assets/tema/diriku/items/item_rambut.png',
          relCX: 0.5006,
          relCY: 0.1580,
          relW: 0.6475,
          relH: 0.4318,
        ),
      ],
      hotspots: [
        BodyDropHotspot(relCX: 0.500, relCY: 0.108, relW: 0.36, relH: 0.080),
      ],
    ),
    BodyPartDef(
      id: 'mata',
      nama: 'Mata',
      trayAssetPath: 'assets/tema/diriku/items/item_mata.png',
      hint: 'wajah bagian atas',
      funFact: 'Dua mata yang indah untuk melihat warna-warni di sekitar kita!',
      placements: [
        BodySpritePlacement(
          assetPath: 'assets/tema/diriku/items/item_mata.png',
          relCX: 0.5007,
          relCY: 0.2525,
          relW: 0.3329,
          relH: 0.2824,
        ),
      ],
      hotspots: [
        BodyDropHotspot(relCX: 0.500, relCY: 0.246, relW: 0.28, relH: 0.068),
      ],
    ),
    BodyPartDef(
      id: 'telinga',
      nama: 'Telinga',
      trayAssetPath: 'assets/tema/diriku/items/item_telinga.png',
      hint: 'samping kiri dan kanan kepala',
      funFact: 'Telinga di kiri dan kanan untuk mendengar suara merdu!',
      placements: [
        BodySpritePlacement(
          assetPath: 'assets/tema/diriku/items/item_telinga.png',
          relCX: 0.258,
          relCY: 0.2796,
          relW: 0.3234,
          relH: 0.2200,
          flipX: true,
          behindBase: true,
        ),
        BodySpritePlacement(
          assetPath: 'assets/tema/diriku/items/item_telinga.png',
          relCX: 0.742,
          relCY: 0.2796,
          relW: 0.3234,
          relH: 0.2200,
          behindBase: true,
        ),
      ],
      hotspots: [
        BodyDropHotspot(relCX: 0.228, relCY: 0.280, relW: 0.095, relH: 0.085),
        BodyDropHotspot(relCX: 0.772, relCY: 0.280, relW: 0.095, relH: 0.085),
      ],
    ),
    BodyPartDef(
      id: 'hidung',
      nama: 'Hidung',
      trayAssetPath: 'assets/tema/diriku/items/item_hidung.png',
      hint: 'bagian tengah wajah',
      funFact: 'Hidung ada di tengah wajah untuk mencium wangi bunga segar!',
      placements: [
        BodySpritePlacement(
          assetPath: 'assets/tema/diriku/puzzle/part_hidung_puzzle.png',
          relCX: 0.5002,
          relCY: 0.3120,
          relW: 0.2246,
          relH: 0.1576,
        ),
      ],
      hotspots: [
        BodyDropHotspot(relCX: 0.500, relCY: 0.312, relW: 0.095, relH: 0.052),
      ],
    ),
    BodyPartDef(
      id: 'mulut',
      nama: 'Mulut',
      trayAssetPath: 'assets/tema/diriku/items/item_mulut.png',
      hint: 'wajah bagian bawah',
      funFact: 'Mulut untuk berbicara sopan, makan buah, dan tersenyum ceria!',
      placements: [
        BodySpritePlacement(
          assetPath: 'assets/tema/diriku/items/item_mulut.png',
          relCX: 0.5002,
          relCY: 0.3787,
          relW: 0.1720,
          relH: 0.1364,
        ),
      ],
      hotspots: [
        BodyDropHotspot(relCX: 0.500, relCY: 0.382, relW: 0.17, relH: 0.056),
      ],
    ),
    BodyPartDef(
      id: 'baju',
      nama: 'Baju',
      trayAssetPath: 'assets/tema/diriku/items/item_baju.png',
      hint: 'bagian badan atau dada',
      funFact: 'Baju seragam biru melindungi tubuh kita agar selalu rapi!',
      placements: [
        BodySpritePlacement(
          assetPath: 'assets/tema/diriku/items/item_baju.png',
          relCX: 0.5015,
          relCY: 0.5505,
          relW: 0.7445,
          relH: 0.5243,
        ),
      ],
      hotspots: [
        BodyDropHotspot(relCX: 0.500, relCY: 0.550, relW: 0.28, relH: 0.145),
      ],
    ),
    BodyPartDef(
      id: 'tangan',
      nama: 'Tangan',
      trayAssetPath: 'assets/tema/diriku/items/item_tangan.png',
      hint: 'ujung lengan kiri dan kanan',
      funFact: 'Dua tangan dengan sepuluh jari untuk memegang dan menggambar!',
      placements: [
        BodySpritePlacement(
          assetPath: 'assets/tema/diriku/puzzle/part_hand_left.png',
          relCX: 0.2092,
          relCY: 0.5677,
          relW: 0.1026,
          relH: 0.0688,
        ),
        BodySpritePlacement(
          assetPath: 'assets/tema/diriku/puzzle/part_hand_right.png',
          relCX: 0.7908,
          relCY: 0.5677,
          relW: 0.1026,
          relH: 0.0688,
        ),
      ],
      hotspots: [
        BodyDropHotspot(relCX: 0.195, relCY: 0.568, relW: 0.13, relH: 0.095),
        BodyDropHotspot(relCX: 0.805, relCY: 0.568, relW: 0.13, relH: 0.095),
      ],
    ),
    BodyPartDef(
      id: 'kaki',
      nama: 'Kaki',
      trayAssetPath: 'assets/tema/diriku/items/item_kaki.png',
      hint: 'bagian paling bawah tungkai',
      funFact: 'Kaki kuat dengan sepuluh jari kaki untuk berjalan dan berlari!',
      placements: [
        BodySpritePlacement(
          assetPath: 'assets/tema/diriku/puzzle/part_kaki_puzzle.png',
          relCX: 0.5000,
          relCY: 0.8682,
          relW: 0.2368,
          relH: 0.0948,
        ),
      ],
      hotspots: [
        BodyDropHotspot(relCX: 0.500, relCY: 0.868, relW: 0.28, relH: 0.105),
      ],
    ),
  ];
}

/// Boneka 3D Chibi Assembly Area dengan zona drop anatomi.
class BodyMannequinCanvas extends StatelessWidget {
  final String plantId;
  final Set<String> placedParts;
  final String? selectedPartId;
  final ValueChanged<String> onPlacePart;
  final void Function(String draggedId, BodyPartDef expected) onWrongPlacement;
  final ValueChanged<BodyPartDef> onTapPlacedPart;
  final ValueChanged<BodyPartDef> onTapEmptyHotspot;

  const BodyMannequinCanvas({
    super.key,
    required this.plantId,
    required this.placedParts,
    required this.selectedPartId,
    required this.onPlacePart,
    required this.onWrongPlacement,
    required this.onTapPlacedPart,
    required this.onTapEmptyHotspot,
  });

  @override
  Widget build(BuildContext context) {
    return GameCard(
      padding: EdgeInsets.symmetric(
        horizontal: context.sw(10),
        vertical: context.sh(6),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFFBF0),
              Color(0xFFFFF3E0),
            ],
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cardW = constraints.maxWidth;
            final cardH = constraints.maxHeight;
            double dh = cardH * 0.96;
            double dw = dh * BodyPuzzleConfig.dollAspectRatio;
            if (dw > cardW * 0.96) {
              dw = cardW * 0.96;
              dh = dw / BodyPuzzleConfig.dollAspectRatio;
            }

            final behindBaseWidgets = <Widget>[];
            final inFrontOfBaseWidgets = <Widget>[];
            final targetHotspotWidgets = <Widget>[];

            for (final part in BodyPuzzleConfig.allParts) {
              final isPlaced = placedParts.contains(part.id);
              final isStarTarget = plantId == 'diriku_${part.id}';

              if (isPlaced) {
                for (final pl in part.placements) {
                  final w = pl.relW * dw;
                  final h = pl.relH * dh;
                  final left = (pl.relCX * dw) - (w * 0.5);
                  final top = (pl.relCY * dh) - (h * 0.5);

                  Widget sprite = Image.asset(
                    pl.assetPath,
                    fit: BoxFit.fill,
                  );
                  if (pl.flipX) {
                    sprite = Transform.flip(flipX: true, child: sprite);
                  }

                  final positioned = Positioned(
                    left: left,
                    top: top,
                    width: w,
                    height: h,
                    child: GestureDetector(
                      onTap: () => onTapPlacedPart(part),
                      child: sprite.animate().scale(
                            begin: const Offset(0.75, 0.75),
                            end: const Offset(1.0, 1.0),
                            duration: 280.ms,
                            curve: Curves.elasticOut,
                          ),
                    ),
                  );

                  if (pl.behindBase) {
                    behindBaseWidgets.add(positioned);
                  } else {
                    inFrontOfBaseWidgets.add(positioned);
                  }
                }
              } else {
                for (final spot in part.hotspots) {
                  final sw = spot.relW * dw;
                  final sh = spot.relH * dh;
                  final left = (spot.relCX * dw) - (sw * 0.5);
                  final top = (spot.relCY * dh) - (sh * 0.5);

                  targetHotspotWidgets.add(
                    Positioned(
                      left: left,
                      top: top,
                      width: sw,
                      height: sh,
                      child: DragTarget<String>(
                        onWillAcceptWithDetails: (_) => true,
                        onAcceptWithDetails: (details) {
                          if (details.data == part.id) {
                            onPlacePart(part.id);
                          } else {
                            onWrongPlacement(details.data, part);
                          }
                        },
                        builder: (context, candidateData, rejectedData) {
                          final isHoveredCorrect = candidateData.isNotEmpty &&
                              candidateData.first == part.id;
                          final isHoveredAny = candidateData.isNotEmpty;
                          final isSelectedThis = selectedPartId == part.id;
                          final isHighlighted =
                              isHoveredCorrect || isSelectedThis || isHoveredAny;

                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              if (selectedPartId != null) {
                                if (selectedPartId == part.id) {
                                  onPlacePart(part.id);
                                } else {
                                  onWrongPlacement(selectedPartId!, part);
                                }
                              } else {
                                onTapEmptyHotspot(part);
                              }
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              decoration: BoxDecoration(
                                color: isHoveredCorrect
                                    ? const Color(0xFF4CAF50)
                                        .withValues(alpha: 0.25)
                                    : isHoveredAny
                                        ? const Color(0xFFFF9800)
                                            .withValues(alpha: 0.20)
                                        : isSelectedThis
                                            ? const Color(0xFFFFB300)
                                                .withValues(alpha: 0.22)
                                            : Colors.white
                                                .withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(sh * 0.5),
                              ),
                              child: CustomPaint(
                                painter: DashedSpotPainter(
                                  color: isHoveredCorrect
                                      ? const Color(0xFF2E7D32)
                                      : isSelectedThis
                                          ? const Color(0xFFE65100)
                                          : isStarTarget
                                              ? const Color(0xFFFF9800)
                                              : const Color(0xFF8D6E63)
                                                  .withValues(alpha: 0.48),
                                  strokeWidth: isHighlighted ? 2.6 : 1.7,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                }
              }
            }

            return Center(
              child: SizedBox(
                width: dw,
                height: dh,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ...behindBaseWidgets,
                    Positioned.fill(
                      child: IgnorePointer(
                        child: Image.asset(
                          'assets/tema/diriku/puzzle/body_base.png',
                          fit: BoxFit.fill,
                        ),
                      ),
                    ),
                    ...inFrontOfBaseWidgets,
                    ...targetHotspotWidgets,
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Baki pilihan 8 anggota tubuh & pakaian (4 baris x 2 kolom).
class BodyPartsTray extends StatelessWidget {
  final String plantId;
  final Set<String> placedParts;
  final String? selectedPartId;
  final ValueChanged<BodyPartDef> onTapPart;

  const BodyPartsTray({
    super.key,
    required this.plantId,
    required this.placedParts,
    required this.selectedPartId,
    required this.onTapPart,
  });

  @override
  Widget build(BuildContext context) {
    const parts = BodyPuzzleConfig.allParts;
    return GameCard(
      padding: EdgeInsets.symmetric(
        horizontal: context.sw(10),
        vertical: context.sh(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.accessibility_new_rounded,
                size: context.fs(17),
                color: const Color(0xFFE65100),
              ),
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
                    width: 1.4,
                  ),
                ),
                child: Text(
                  '${placedParts.length} / ${parts.length}',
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
          Expanded(
            child: Column(
              children: List.generate(4, (rowIndex) {
                final leftPart = parts[rowIndex * 2];
                final rightPart = parts[rowIndex * 2 + 1];
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: rowIndex < 3 ? context.sh(6) : 0,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _buildDraggableTrayItem(context, leftPart),
                        ),
                        SizedBox(width: context.sw(8)),
                        Expanded(
                          child: _buildDraggableTrayItem(context, rightPart),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDraggableTrayItem(BuildContext context, BodyPartDef part) {
    final isPlaced = placedParts.contains(part.id);
    final isSelected = selectedPartId == part.id;
    final isStarTarget = plantId == 'diriku_${part.id}';

    return Opacity(
      opacity: isPlaced ? 0.45 : 1.0,
      child: Draggable<String>(
        data: part.id,
        dragAnchorStrategy: pointerDragAnchorStrategy,
        maxSimultaneousDrags: isPlaced ? 0 : 1,
        feedback: Material(
          color: Colors.transparent,
          child: Transform.scale(
            scale: 1.25,
            child: Container(
              width: context.sw(68),
              height: context.sw(68),
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.22),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Image.asset(
                part.trayAssetPath,
                cacheWidth: 180,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        childWhenDragging: Opacity(
          opacity: 0.25,
          child: _buildPartTile(
            context,
            part,
            isSelected: isSelected,
            isPlaced: isPlaced,
            isStar: isStarTarget,
          ),
        ),
        child: GestureDetector(
          onTap: isPlaced ? null : () => onTapPart(part),
          child: _buildPartTile(
            context,
            part,
            isSelected: isSelected,
            isPlaced: isPlaced,
            isStar: isStarTarget,
          ),
        ),
      ),
    );
  }

  Widget _buildPartTile(
    BuildContext context,
    BodyPartDef part, {
    bool isSelected = false,
    bool isPlaced = false,
    bool isStar = false,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      padding: EdgeInsets.symmetric(
        horizontal: context.sw(8),
        vertical: context.sh(4),
      ),
      decoration: BoxDecoration(
        color: isPlaced
            ? const Color(0xFFF1F8E9)
            : isSelected
                ? const Color(0xFFFFF8E1)
                : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPlaced
              ? const Color(0xFF81C784)
              : isSelected
                  ? const Color(0xFFFF9800)
                  : (isStar
                      ? const Color(0xFFFFB300)
                      : Colors.black.withValues(alpha: 0.12)),
          width: isSelected || isStar ? 2.4 : 1.5,
        ),
        boxShadow: [
          if (!isPlaced)
            BoxShadow(
              color: isSelected
                  ? const Color(0xFFFF9800).withValues(alpha: 0.28)
                  : Colors.black.withValues(alpha: 0.07),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Image.asset(
                part.trayAssetPath,
                cacheWidth: 160,
                fit: BoxFit.contain,
              ),
            ),
          ),
          SizedBox(width: context.sw(6)),
          Expanded(
            flex: 6,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    part.nama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.nunito(
                      fontSize: context.fs(12),
                      fontWeight: FontWeight.w900,
                      color: isPlaced
                          ? const Color(0xFF2E7D32)
                          : (isStar
                              ? const Color(0xFFE65100)
                              : AppColors.textDark),
                    ),
                  ),
                ),
                if (isPlaced)
                  const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF4CAF50),
                    size: 16,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Overlay dialog perayaan saat puzzle tubuh lengkap.
class BodyPuzzleSuccessOverlay extends StatelessWidget {
  final String? activeStudentName;
  final VoidCallback onNextStep;

  const BodyPuzzleSuccessOverlay({
    super.key,
    required this.activeStudentName,
    required this.onNextStep,
  });

  @override
  Widget build(BuildContext context) {
    final headline = activeStudentName != null
        ? 'ANATOMI LENGKAP, ${activeStudentName!.toUpperCase()}!'
        : 'ANATOMI TUBUH LENGKAP!';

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
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFF8E1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.military_tech_rounded,
                        size: context.fs(44),
                        color: const Color(0xFFFFB300),
                      ),
                    ),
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
                      'Kamu berhasil memasang seluruh anggota tubuh dan baju pada posisi yang tepat!',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(
                        fontSize: context.fs(12),
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: context.sh(10)),
                    if (activeStudentName != null)
                      const TemaSiswaRewardPill(),
                    SizedBox(height: context.sh(14)),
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
                            onPressed: onNextStep,
                            icon: const Icon(
                              Icons.brush_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                            label: 'Lanjut Mewarnai',
                            suffixIcon: const Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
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

/// CustomPainter untuk menggambar garis putus-putus pada zona target kosong.
class DashedSpotPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  const DashedSpotPainter({
    required this.color,
    this.strokeWidth = 1.8,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(math.min(size.width, size.height) * 0.5),
    );
    final path = Path()..addRRect(rrect);

    const dashLen = 6.0;
    const gapLen = 4.5;
    for (final metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final next = math.min(distance + dashLen, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashLen + gapLen;
      }
    }
  }

  @override
  bool shouldRepaint(covariant DashedSpotPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}
