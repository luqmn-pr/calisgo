import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/audio/audio_provider.dart';
import '../../../core/audio/sound_generator.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_sizes.dart';
import '../data/tema_data_repository.dart';
import '../data/tumbuhan_model.dart';
import '../domain/tumbuhan_provider.dart';
import '../../siswa/domain/siswa_provider.dart';
import '../../siswa/presentation/widgets/dialog_pilih_siswa.dart';
import 'widgets/belanja_tema_widget.dart';
import 'widgets/berhitung_tema_widget.dart';
import 'widgets/kandang_hewan_widget.dart';
import 'widgets/menulis_tema_widget.dart';
import 'widgets/mewarnai_widget.dart';
import 'widgets/pasang_tubuh_tema_widget.dart';
import '../../../shared/widgets/playful_ui_kit.dart';
import 'widgets/selesai_tema_widget.dart';
import 'widgets/susun_suku_kata_tema_widget.dart';

class TumbuhanJourneyScreen extends ConsumerStatefulWidget {
  final String plantId;

  const TumbuhanJourneyScreen({super.key, required this.plantId});

  @override
  ConsumerState<TumbuhanJourneyScreen> createState() =>
      _TumbuhanJourneyScreenState();
}

class _TumbuhanJourneyScreenState
    extends ConsumerState<TumbuhanJourneyScreen> {
  late TumbuhanModel _plant;

  @override
  void initState() {
    super.initState();
    _plant = TemaDataRepository.getItemById(widget.plantId);
    // Preload aset gambar mewarnai di background agar saat anak tiba di Step 4,
    // gambar outline sudah langsung ter-decode di memori (zero lag & zero flicker)
    MewarnaiWidget.preloadImage(_plant.coloringAssetPath);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(tumbuhanProvider.notifier).startTumbuhan(_plant.id);
      // Sebelum mulai materi tematik, selalu tampilkan popup pemilihan siswa
      // agar guru/kelas memilih anak mana yang maju ke papan pintar
      if (mounted) {
        DialogPilihSiswa.show(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final sessionState = ref.watch(tumbuhanProvider);
    final currentStep = sessionState.step;
    final temaType = TemaDataRepository.getTemaTypeByItemId(_plant.id);

    return Scaffold(
      body: PlayfulBackgroundScenery(
        skyColors: temaType.headerBgColors,
        child: SafeArea(
          child: Column(
            children: [
              // Top Header with Back button + Plant Title + Student Badge + 4-Step Tracker
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: context.sw(14),
                  vertical: context.sh(6),
                ),
                child: Row(
                  children: [
                    // Tactile 3D Back Button
                    Tactile3DButton(
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/tema/${temaType.id}');
                        }
                      },
                      label: '',
                      icon: Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                        size: context.sw(18),
                      ),
                      primaryColor: const Color(0xFFEF5350),
                      shadowColor: const Color(0xFFC62828),
                      padding: EdgeInsets.all(context.sw(8)),
                      borderRadius: 14,
                      depth: 3.5,
                    ),

                    SizedBox(width: context.sw(10)),

                    // Plant Title Pill
                    Flexible(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.sw(12),
                          vertical: context.sh(5),
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFFFFE082),
                            width: 2.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFFD54F).withValues(alpha: 0.35),
                              blurRadius: 0,
                              offset: const Offset(0, 3.5),
                            ),
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_plant.itemAssetPath != null)
                              Image.asset(
                                _plant.itemAssetPath!,
                                width: context.fs(22),
                                height: context.fs(22),
                                cacheWidth: 96,
                                fit: BoxFit.contain,
                              )
                            else
                              Icon(
                                Icons.category_rounded,
                                size: context.fs(20),
                                color: const Color(0xFF2E7D32),
                              ),
                            SizedBox(width: context.sw(6)),
                            Flexible(
                              child: Text(
                                _plant.nama,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.fredoka(
                                  fontSize: context.fs(16),
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(width: context.sw(8)),

                    // Active Student Pill (Bisa disentuh untuk ganti siswa)
                    Builder(
                      builder: (ctx) {
                        final activeSiswa =
                            ref.watch(siswaProvider).activeSiswa;
                        return GestureDetector(
                          onTap: () => DialogPilihSiswa.show(context),
                          child: Container(
                            constraints: BoxConstraints(
                              maxWidth: context.sw(180),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: context.sw(10),
                              vertical: context.sh(5),
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF8E1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFFFFB300),
                                width: 2.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFFB300)
                                      .withValues(alpha: 0.35),
                                  blurRadius: 0,
                                  offset: const Offset(0, 3.5),
                                ),
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.06),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(0xFFFFF3E0),
                                  ),
                                  child: Icon(
                                    Icons.face_rounded,
                                    size: context.fs(15),
                                    color: const Color(0xFFE65100),
                                  ),
                                ),
                                SizedBox(width: context.sw(4)),
                                Flexible(
                                  child: Text(
                                    activeSiswa != null
                                        ? activeSiswa.nama
                                        : 'Mode Guru',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.nunito(
                                      fontSize: context.fs(11),
                                      fontWeight: FontWeight.w900,
                                      color: const Color(0xFFE65100),
                                    ),
                                  ),
                                ),
                                if (activeSiswa != null) ...[
                                  SizedBox(width: context.sw(4)),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: context.sw(5),
                                      vertical: context.sh(2),
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFB300),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.star_rounded,
                                          size: 11,
                                          color: Colors.white,
                                        ),
                                        SizedBox(width: context.sw(2)),
                                        Text(
                                          '${activeSiswa.totalBintang}',
                                          style: GoogleFonts.nunito(
                                            fontSize: context.fs(10),
                                            fontWeight: FontWeight.w900,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                SizedBox(width: context.sw(2)),
                                const Icon(
                                  Icons.arrow_drop_down_rounded,
                                  size: 16,
                                  color: Color(0xFFE65100),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                    SizedBox(width: context.sw(8)),

                    // 4 Step Stepper Indicator
                    _buildStepTracker(currentStep, sessionState),
                  ],
                ),
              ),

              // Main Step Content
              Expanded(
                child: _buildCurrentStepView(currentStep),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepTracker(
      TumbuhanStep currentStep, TumbuhanSessionState sessionState) {
    const steps = [
      TumbuhanStep.susunKata,
      TumbuhanStep.menulis,
      TumbuhanStep.berhitung,
      TumbuhanStep.mewarnai,
    ];

    final temaType = TemaDataRepository.getTemaTypeByItemId(_plant.id);
    final isCompact = context.screenWidth < 880;

    String getStepLabel(TumbuhanStep s) {
      if (s == TumbuhanStep.berhitung) {
        if (temaType == TemaType.diriku) {
          return isCompact ? 'Tubuh' : 'Pasang Tubuh';
        }
        if (temaType == TemaType.lingkunganku) {
          return isCompact ? 'Belanja' : 'Belanja Toko';
        }
        if (temaType == TemaType.binatang) {
          return isCompact ? 'Kandang' : 'Kandang Hewan';
        }
      }
      if (isCompact) {
        switch (s) {
          case TumbuhanStep.susunKata:
            return 'Susun';
          case TumbuhanStep.menulis:
            return 'Tulis';
          case TumbuhanStep.berhitung:
            return 'Hitung';
          case TumbuhanStep.mewarnai:
            return 'Warna';
          case TumbuhanStep.selesai:
            return 'Selesai';
        }
      }
      return s.title;
    }

    IconData getStepIconData(TumbuhanStep s) {
      switch (s) {
        case TumbuhanStep.susunKata:
          return Icons.sort_by_alpha_rounded;
        case TumbuhanStep.menulis:
          return Icons.edit_rounded;
        case TumbuhanStep.berhitung:
          if (temaType == TemaType.diriku) {
            return Icons.accessibility_new_rounded;
          }
          if (temaType == TemaType.lingkunganku) {
            return Icons.storefront_rounded;
          }
          if (temaType == TemaType.binatang) {
            return Icons.pets_rounded;
          }
          return Icons.calculate_rounded;
        case TumbuhanStep.mewarnai:
          return Icons.palette_rounded;
        case TumbuhanStep.selesai:
          return Icons.star_rounded;
      }
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.sw(isCompact ? 5 : 8),
        vertical: context.sh(4),
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFFFE082),
          width: 2.2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFD54F).withValues(alpha: 0.35),
            blurRadius: 0,
            offset: const Offset(0, 3.5),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: steps.map((s) {
          final isDone = sessionState.completedSteps.contains(s);
          final isCurrent = currentStep == s;
          final showLabel = isCurrent || context.screenWidth >= 980;

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              ref.read(audioServiceProvider).playSound(SoundType.tap);
              ref.read(tumbuhanProvider.notifier).goToStep(s);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: EdgeInsets.symmetric(
                horizontal: context.sw(isCompact ? 2 : 3),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: context.sw(showLabel ? (isCompact ? 8 : 10) : 6),
                vertical: context.sh(5),
              ),
              decoration: BoxDecoration(
                color: isCurrent
                    ? const Color(0xFF2E7D32)
                    : isDone
                        ? const Color(0xFFE8F5E9)
                        : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                border: isDone
                    ? Border.all(color: const Color(0xFF81C784), width: 1.5)
                    : isCurrent
                        ? Border.all(color: const Color(0xFF1B5E20), width: 1.5)
                        : null,
                boxShadow: isCurrent
                    ? [
                        const BoxShadow(
                          color: Color(0xFF1B5E20),
                          blurRadius: 0,
                          offset: Offset(0, 2.5),
                        ),
                        BoxShadow(
                          color: const Color(0xFF2E7D32).withValues(alpha: 0.35),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isDone ? Icons.check_circle_rounded : getStepIconData(s),
                    size: context.fs(14),
                    color: isCurrent
                        ? Colors.white
                        : isDone
                            ? const Color(0xFF2E7D32)
                            : AppColors.textMedium,
                  ),
                  if (showLabel) ...[
                    SizedBox(width: context.sw(5)),
                    Text(
                      getStepLabel(s),
                      style: GoogleFonts.nunito(
                        fontSize: context.fs(11.5),
                        fontWeight: FontWeight.w900,
                        color: isCurrent
                            ? Colors.white
                            : isDone
                                ? const Color(0xFF2E7D32)
                                : AppColors.textMedium,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCurrentStepView(TumbuhanStep step) {
    final temaType = TemaDataRepository.getTemaTypeByItemId(_plant.id);
    switch (step) {
      case TumbuhanStep.susunKata:
        return SusunSukuKataTemaWidget(plant: _plant);
      case TumbuhanStep.menulis:
        return MenulisTemaWidget(plant: _plant);
      case TumbuhanStep.berhitung:
        if (temaType == TemaType.diriku) {
          return PasangTubuhTemaWidget(plant: _plant);
        }
        if (temaType == TemaType.lingkunganku) {
          return BelanjaTemaWidget(plant: _plant);
        }
        if (temaType == TemaType.binatang) {
          return KandangHewanWidget(plant: _plant);
        }
        return BerhitungTemaWidget(plant: _plant);
      case TumbuhanStep.mewarnai:
        return MewarnaiWidget(plant: _plant);
      case TumbuhanStep.selesai:
        return SelesaiTemaWidget(plant: _plant);
    }
  }
}
