import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/utils/app_sizes.dart';
import '../../data/tumbuhan_model.dart';

/// Item balok huruf mainan 3D dengan palet warna ceria.
class LetterTileItem {
  final int id;
  final String letter;
  final Color color;
  final Color shadowColor;
  final Color borderColor;

  const LetterTileItem({
    required this.id,
    required this.letter,
    required this.color,
    required this.shadowColor,
    required this.borderColor,
  });

  static const List<Map<String, Color>> blockPalettes = [
    {
      'color': Color(0xFFFF7043),
      'shadow': Color(0xFFD84315),
      'border': Color(0xFFFFAB91),
    },
    {
      'color': Color(0xFF43A047),
      'shadow': Color(0xFF1B5E20),
      'border': Color(0xFFA5D6A7),
    },
    {
      'color': Color(0xFF1E88E5),
      'shadow': Color(0xFF0D47A1),
      'border': Color(0xFF90CAF9),
    },
    {
      'color': Color(0xFF8E24AA),
      'shadow': Color(0xFF4A148C),
      'border': Color(0xFFCE93D8),
    },
    {
      'color': Color(0xFFFB8C00),
      'shadow': Color(0xFFE65100),
      'border': Color(0xFFFFCC80),
    },
    {
      'color': Color(0xFF00897B),
      'shadow': Color(0xFF004D40),
      'border': Color(0xFF80CBC4),
    },
    {
      'color': Color(0xFFE91E63),
      'shadow': Color(0xFF880E4F),
      'border': Color(0xFFF48FB1),
    },
    {
      'color': Color(0xFF3949AB),
      'shadow': Color(0xFF1A237E),
      'border': Color(0xFF9FA8DA),
    },
  ];
}

/// Maskot 3D Objek Tematik pada podium bundar.
class SusunKataMascotPodium extends StatelessWidget {
  final TumbuhanModel plant;

  const SusunKataMascotPodium({super.key, required this.plant});

  @override
  Widget build(BuildContext context) {
    final asset = (plant.category == TumbuhanCategory.pohon &&
            plant.treeAssetPath != null)
        ? plant.treeAssetPath!
        : (plant.itemAssetPath ?? plant.treeAssetPath);

    return LayoutBuilder(
      builder: (context, constraints) {
        final desired = context.sw(95);
        final diameter = constraints.hasBoundedHeight
            ? math.min(desired, constraints.maxHeight).clamp(52.0, desired)
            : desired;

        return Container(
          width: diameter,
          height: diameter,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(
              colors: [Color(0xFFFFFFFF), Color(0xFFFFF8E1)],
              radius: 0.85,
            ),
            border: Border.all(color: const Color(0xFFFFD54F), width: 3.0),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFFD54F).withValues(alpha: 0.35),
                blurRadius: 0,
                offset: const Offset(0, 3.5),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Center(
            child: asset != null
                ? Image.asset(
                    asset,
                    width: diameter * 0.74,
                    height: diameter * 0.74,
                    cacheWidth: 200,
                    fit: BoxFit.contain,
                    errorBuilder: (ctx, err, stack) => Icon(
                      Icons.category_rounded,
                      size: diameter * 0.46,
                      color: const Color(0xFFE65100),
                    ),
                  )
                : Icon(
                    Icons.category_rounded,
                    size: diameter * 0.46,
                    color: const Color(0xFFE65100),
                  ),
          ),
        ).animate().scale(curve: Curves.elasticOut);
      },
    );
  }
}

/// Balok huruf mainan 3D chunky.
class LetterToyBlockWidget extends StatelessWidget {
  final LetterTileItem item;
  final double size;
  final bool hasElevation;

  const LetterToyBlockWidget({
    super.key,
    required this.item,
    required this.size,
    required this.hasElevation,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: item.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: item.borderColor, width: 2.2),
        boxShadow: hasElevation
            ? [
                BoxShadow(
                  color: item.shadowColor,
                  blurRadius: 0,
                  offset: const Offset(0, 4.0),
                ),
                BoxShadow(
                  color: item.color.withValues(alpha: 0.35),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 3,
            left: 5,
            right: 5,
            child: Container(
              height: size * 0.28,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          Text(
            item.letter,
            style: GoogleFonts.fredoka(
              fontSize: size * 0.55,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              shadows: [
                Shadow(
                  color: item.shadowColor,
                  blurRadius: 2,
                  offset: const Offset(0, 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Baris slot target puzzle huruf.
class SusunKataTargetSlotsRow extends StatelessWidget {
  final int targetLength;
  final List<LetterTileItem?> placedSlots;
  final void Function(LetterTileItem item, int slotIdx) onDropBlock;
  final ValueChanged<int> onReturnBlock;

  const SusunKataTargetSlotsRow({
    super.key,
    required this.targetLength,
    required this.placedSlots,
    required this.onDropBlock,
    required this.onReturnBlock,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW =
            (constraints.maxWidth - (targetLength - 1) * 12.0) / targetLength;
        final maxH = constraints.hasBoundedHeight
            ? math.max(32.0, constraints.maxHeight - 8.0)
            : 72.0;
        final slotSize = math.min(maxW, maxH).clamp(32.0, 72.0);

        return Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(targetLength, (slotIdx) {
            final placedItem = placedSlots[slotIdx];

            return Padding(
              padding: EdgeInsets.symmetric(horizontal: context.sw(4)),
              child: DragTarget<LetterTileItem>(
                onWillAcceptWithDetails: (_) => true,
                onAcceptWithDetails: (details) =>
                    onDropBlock(details.data, slotIdx),
                builder: (context, candidateData, rejectedData) {
                  final isHovered = candidateData.isNotEmpty;

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: slotSize,
                    height: slotSize,
                    decoration: BoxDecoration(
                      color: isHovered
                          ? const Color(0xFFFFF9C4)
                          : (placedItem != null
                              ? placedItem.color
                              : const Color(0xFFFFF8E1)),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isHovered
                            ? const Color(0xFFFF9800)
                            : (placedItem != null
                                ? placedItem.borderColor
                                : const Color(0xFFFFD54F)),
                        width: isHovered ? 3.0 : 2.2,
                      ),
                      boxShadow: placedItem != null
                          ? [
                              BoxShadow(
                                color: placedItem.shadowColor,
                                blurRadius: 0,
                                offset: const Offset(0, 4.0),
                              ),
                              BoxShadow(
                                color: placedItem.color.withValues(alpha: 0.35),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : [
                              BoxShadow(
                                color: const Color(0xFFFFE082)
                                    .withValues(alpha: 0.4),
                                blurRadius: 2,
                                offset: const Offset(0, 2),
                              ),
                            ],
                    ),
                    child: placedItem != null
                        ? GestureDetector(
                            onTap: () => onReturnBlock(slotIdx),
                            child: LetterToyBlockWidget(
                              item: placedItem,
                              size: slotSize,
                              hasElevation: false,
                            ),
                          )
                        : Center(
                            child: Icon(
                              Icons.circle_outlined,
                              size: 14,
                              color: const Color(0xFFFFB300)
                                  .withValues(alpha: 0.5),
                            ),
                          ),
                  );
                },
              ),
            );
          }),
        ),
        );
      },
    );
  }
}

/// Baki balok kayu 3D berisi daftar huruf acak yang bisa di-drag.
class SusunKataWoodenTray extends StatelessWidget {
  final int targetLength;
  final List<LetterTileItem> availableItems;
  final ValueChanged<String> onSpeakLetter;

  const SusunKataWoodenTray({
    super.key,
    required this.targetLength,
    required this.availableItems,
    required this.onSpeakLetter,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFF8E1),
            Color(0xFFFFECB3),
            Color(0xFFFFE082),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFFB300), width: 2.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFB300).withValues(alpha: 0.25),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: context.sw(14),
              vertical: context.sh(4),
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF8D6E63).withValues(alpha: 0.12),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.pan_tool_alt_rounded,
                  size: 15,
                  color: Color(0xFF6D4C41),
                ),
                SizedBox(width: context.sw(6)),
                Text(
                  'Baki Balok Huruf: Sentuh & seret balok ke kotak target di atas!',
                  style: GoogleFonts.nunito(
                    fontSize: context.fs(11),
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF5D4037),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final maxW = (constraints.maxWidth -
                        (targetLength - 1) * 12.0) /
                    targetLength;
                final maxH = constraints.hasBoundedHeight
                    ? math.max(32.0, constraints.maxHeight - 8.0)
                    : 72.0;
                final blockSize = math.min(maxW, maxH).clamp(32.0, 72.0);

                return Center(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: context.sw(8)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: availableItems.map((item) {
                          return Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: context.sw(5)),
                            child: Draggable<LetterTileItem>(
                              data: item,
                              dragAnchorStrategy: pointerDragAnchorStrategy,
                              onDragStarted: () => onSpeakLetter(item.letter),
                              feedback: Material(
                                color: Colors.transparent,
                                child: Transform.scale(
                                  scale: 1.22,
                                  child: LetterToyBlockWidget(
                                    item: item,
                                    size: blockSize,
                                    hasElevation: true,
                                  ),
                                ),
                              ),
                              childWhenDragging: Opacity(
                                opacity: 0.3,
                                child: LetterToyBlockWidget(
                                  item: item,
                                  size: blockSize,
                                  hasElevation: false,
                                ),
                              ),
                              child: LetterToyBlockWidget(
                                item: item,
                                size: blockSize,
                                hasElevation: true,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            height: context.sh(12),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(18),
              ),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF8D6E63),
                  Color(0xFF6D4C41),
                  Color(0xFF4E342E),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
