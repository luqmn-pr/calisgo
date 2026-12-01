import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_sizes.dart';
import '../../../../shared/widgets/playful_ui_kit.dart';
import '../../data/lingkungan_data.dart';
import '../../data/tumbuhan_model.dart';
import 'tema_step_shared_ui.dart';

/// Render sprite barang 3D koperasi dengan fallback ikon vektor.
class KoperasiItemImage extends StatelessWidget {
  final TumbuhanModel plant;
  final double fallbackSize;

  const KoperasiItemImage({
    super.key,
    required this.plant,
    this.fallbackSize = 32,
  });

  @override
  Widget build(BuildContext context) {
    if (plant.itemAssetPath != null && plant.itemAssetPath!.isNotEmpty) {
      return Image.asset(
        plant.itemAssetPath!,
        cacheWidth: 180,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => Center(
          child: Icon(
            Icons.category_rounded,
            size: fallbackSize,
            color: AppColors.berhitungColor,
          ),
        ),
      );
    }
    return Center(
      child: Icon(
        Icons.category_rounded,
        size: fallbackSize,
        color: AppColors.berhitungColor,
      ),
    );
  }
}

/// Etalase Koperasi Sekolah (Sisi Kiri) berisi 6 benda kelas yang bisa di-drag.
class KoperasiShelfView extends StatelessWidget {
  final TumbuhanModel targetPlant;
  final String? wrongFeedback;
  final VoidCallback onDragStarted;

  const KoperasiShelfView({
    super.key,
    required this.targetPlant,
    required this.wrongFeedback,
    required this.onDragStarted,
  });

  @override
  Widget build(BuildContext context) {
    final allItems = LingkunganData.listLingkungan;
    final topShelfItems = allItems.take(3).toList();
    final bottomShelfItems = allItems.skip(3).take(3).toList();

    return GameCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0xFFFFF9C4),
                const Color(0xFFFFF3E0).withValues(alpha: 0.9),
                const Color(0xFFFFE082).withValues(alpha: 0.8),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildStoreAwning(context),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: context.sw(10),
                  vertical: context.sh(4),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: wrongFeedback != null
                      ? Container(
                          key: const ValueKey('wrong_feedback'),
                          padding: EdgeInsets.symmetric(
                            horizontal: context.sw(10),
                            vertical: context.sh(3),
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFEBEE),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFFE53935),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFE53935)
                                    .withValues(alpha: 0.15),
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.info_rounded,
                                size: 14,
                                color: Color(0xFFD32F2F),
                              ),
                              SizedBox(width: context.sw(4)),
                              Flexible(
                                child: Text(
                                  wrongFeedback!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.nunito(
                                    fontSize: context.fs(11),
                                    fontWeight: FontWeight.w900,
                                    color: const Color(0xFFD32F2F),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : Container(
                          key: const ValueKey('normal_hint'),
                          padding: EdgeInsets.symmetric(
                            horizontal: context.sw(10),
                            vertical: context.sh(3),
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFFFFB300),
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.touch_app_rounded,
                                size: 14,
                                color: Color(0xFFE65100),
                              ),
                              SizedBox(width: context.sw(4)),
                              Flexible(
                                child: Text(
                                  'Pilih & Seret ${targetPlant.itemNama} ke Kantong Belanja!',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.nunito(
                                    fontSize: context.fs(11),
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFFE65100),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.sw(10),
                    vertical: context.sh(2),
                  ),
                  child: Column(
                    children: [
                      Expanded(child: _buildShelfRow(context, topShelfItems)),
                      _buildWoodenShelfPlank(context),
                      SizedBox(height: context.sh(4)),
                      Expanded(child: _buildShelfRow(context, bottomShelfItems)),
                      _buildWoodenShelfPlank(context),
                      SizedBox(height: context.sh(4)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShelfRow(BuildContext context, List<TumbuhanModel> items) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: items
          .map(
            (item) => Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: context.sw(4)),
                child: _buildDraggableShelfItem(context, item),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildDraggableShelfItem(BuildContext context, TumbuhanModel item) {
    return Draggable<TumbuhanModel>(
      data: item,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      onDragStarted: onDragStarted,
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
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 14,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: KoperasiItemImage(plant: item),
          ),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.45,
        child: _buildShelfItemDisplay(context, item),
      ),
      child: _buildShelfItemDisplay(context, item),
    );
  }

  Widget _buildShelfItemDisplay(BuildContext context, TumbuhanModel item) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final maxDim = math.min(
                constraints.maxWidth * 0.85,
                constraints.maxHeight * 0.88,
              );
              final spriteSize = maxDim.clamp(48.0, 96.0);

              return Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Container(
                    width: spriteSize * 0.85,
                    height: context.sh(10),
                    margin: EdgeInsets.only(bottom: context.sh(1)),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(
                        Radius.elliptical(spriteSize * 0.85, context.sh(10)),
                      ),
                      gradient: RadialGradient(
                        colors: [
                          Colors.black.withValues(alpha: 0.20),
                          Colors.black.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(bottom: context.sh(3)),
                    child: SizedBox(
                      width: spriteSize,
                      height: spriteSize,
                      child: KoperasiItemImage(plant: item),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        SizedBox(height: context.sh(3)),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.sw(8),
            vertical: context.sh(2),
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: Colors.black.withValues(alpha: 0.14),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 3,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Text(
            item.nama,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.nunito(
              fontSize: context.fs(10.5),
              fontWeight: FontWeight.w900,
              color: AppColors.textDark,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWoodenShelfPlank(BuildContext context) {
    return Container(
      height: context.sh(9),
      margin: EdgeInsets.symmetric(horizontal: context.sw(2)),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF8D6E63),
            Color(0xFF6D4C41),
            Color(0xFF4E342E),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );
  }

  Widget _buildStoreAwning(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFE53935),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: List.generate(10, (index) {
              return Expanded(
                child: Container(
                  height: context.sh(14),
                  color: index % 2 == 0
                      ? const Color(0xFFE53935)
                      : Colors.white,
                ),
              );
            }),
          ),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: context.sh(3)),
            color: const Color(0xFFC62828),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.storefront_rounded,
                  color: Colors.white,
                  size: 15,
                ),
                SizedBox(width: context.sw(5)),
                Text(
                  'Etalase Koperasi Sekolah',
                  style: GoogleFonts.nunito(
                    fontSize: context.fs(11),
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Target Wadah Belanja (Kantong Belanja 3D Biru / Hijau).
class ShoppingBagTarget extends StatelessWidget {
  final TumbuhanModel targetPlant;
  final int bagIndex;
  final String title;
  final Color colorTheme;
  final Color bgContainerColor;
  final Color borderColor;
  final String assetBagPath;
  final String assetFrontRimPath;
  final int currentCount;
  final int targetCount;
  final VoidCallback onDropped;
  final ValueChanged<TumbuhanModel> onWrongDropped;
  final VoidCallback onRemoveOne;

  const ShoppingBagTarget({
    super.key,
    required this.targetPlant,
    required this.bagIndex,
    required this.title,
    required this.colorTheme,
    required this.bgContainerColor,
    required this.borderColor,
    required this.assetBagPath,
    required this.assetFrontRimPath,
    required this.currentCount,
    required this.targetCount,
    required this.onDropped,
    required this.onWrongDropped,
    required this.onRemoveOne,
  });

  static const List<List<_BagItemPlacement>> _layouts = [
    [_BagItemPlacement(0.0, 0.0, -0.04)],
    [
      _BagItemPlacement(-0.30, 0.02, -0.12),
      _BagItemPlacement(0.30, 0.02, 0.12),
    ],
    [
      _BagItemPlacement(-0.38, 0.04, -0.16),
      _BagItemPlacement(0.0, -0.04, 0.02),
      _BagItemPlacement(0.38, 0.04, 0.16),
    ],
    [
      _BagItemPlacement(-0.35, -0.06, -0.14),
      _BagItemPlacement(0.35, -0.06, 0.14),
      _BagItemPlacement(-0.16, 0.06, -0.04),
      _BagItemPlacement(0.16, 0.06, 0.04),
    ],
    [
      _BagItemPlacement(-0.40, -0.06, -0.18),
      _BagItemPlacement(0.0, -0.08, 0.0),
      _BagItemPlacement(0.40, -0.06, 0.18),
      _BagItemPlacement(-0.20, 0.06, -0.08),
      _BagItemPlacement(0.20, 0.06, 0.08),
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final isTargetReached = currentCount == targetCount;

    return DragTarget<TumbuhanModel>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (details) {
        final droppedItem = details.data;
        if (droppedItem.id == targetPlant.id) {
          onDropped();
        } else {
          onWrongDropped(droppedItem);
        }
      },
      builder: (context, candidateData, rejectedData) {
        final isHovered = candidateData.isNotEmpty;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: isHovered
                ? colorTheme.withValues(alpha: 0.12)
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
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: context.sw(10),
                  vertical: context.sh(6),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.sw(12),
                        vertical: context.sh(4),
                      ),
                      decoration: BoxDecoration(
                        color: colorTheme,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        title,
                        style: GoogleFonts.nunito(
                          fontSize: context.fs(12),
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final cw = constraints.maxWidth;
                    final ch = constraints.maxHeight;
                    final bagSize = math.min(cw * 0.95, ch * 0.92);

                    return GestureDetector(
                      onTap: currentCount > 0 ? onRemoveOne : null,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: bagSize,
                            height: bagSize,
                            child: Image.asset(
                              assetBagPath,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) => Icon(
                                Icons.shopping_bag_rounded,
                                size: bagSize * 0.6,
                                color: colorTheme,
                              ),
                            ),
                          ),
                          if (currentCount > 0)
                            ..._buildItemsInsideBag(cw, ch, bagSize),
                          IgnorePointer(
                            child: SizedBox(
                              width: bagSize,
                              height: bagSize,
                              child: Image.asset(
                                assetFrontRimPath,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) =>
                                    const SizedBox.shrink(),
                              ),
                            ),
                          ),
                          Positioned(
                            top: (ch * 0.50) + (bagSize * 0.10),
                            child: TemaTargetCountBadge(
                              currentCount: currentCount,
                              targetCount: targetCount,
                              colorTheme: colorTheme,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: EdgeInsets.only(bottom: context.sh(6)),
                child: Text(
                  isHovered
                      ? 'Lepaskan di sini!'
                      : (currentCount > 0
                          ? 'Ketuk kantong untuk kurangi'
                          : 'Tarik ${targetPlant.itemNama} ke sini'),
                  style: GoogleFonts.nunito(
                    fontSize: context.fs(10),
                    fontWeight: FontWeight.w700,
                    color: isHovered ? colorTheme : AppColors.textMedium,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildItemsInsideBag(double cw, double ch, double bagSize) {
    final mouthCenterY = (ch * 0.50) - (bagSize * 0.12);
    final mouthCenterX = cw * 0.50;
    final itemSize = bagSize * 0.28;
    final layoutIndex = math.min(currentCount - 1, _layouts.length - 1);
    final activeLayout = _layouts[layoutIndex];

    return List.generate(math.min(currentCount, activeLayout.length), (i) {
      final placement = activeLayout[i];
      final posX = mouthCenterX +
          (placement.normX * (bagSize * 0.38)) -
          (itemSize * 0.5);
      final posY = mouthCenterY +
          (placement.normY * (bagSize * 0.22)) -
          (itemSize * 0.5);

      return Positioned(
        left: posX,
        top: posY,
        child: Transform.rotate(
          angle: placement.angleRad,
          child: SizedBox(
            width: itemSize,
            height: itemSize,
            child: KoperasiItemImage(plant: targetPlant),
          ),
        ),
      );
    });
  }
}

class _BagItemPlacement {
  final double normX;
  final double normY;
  final double angleRad;

  const _BagItemPlacement(this.normX, this.normY, this.angleRad);
}
