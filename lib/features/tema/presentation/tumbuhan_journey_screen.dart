import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_sizes.dart';
import '../data/tema_data_repository.dart';
import '../data/tumbuhan_model.dart';
import '../domain/tumbuhan_provider.dart';
import '../../siswa/domain/siswa_provider.dart';
import '../../siswa/presentation/widgets/dialog_pilih_siswa.dart';
import 'widgets/berhitung_tema_widget.dart';
import 'widgets/menulis_tema_widget.dart';
import 'widgets/mewarnai_widget.dart';
import 'widgets/pasang_tubuh_tema_widget.dart';
import 'widgets/playful_ui_kit.dart';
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
                          horizontal: context.sw(10),
                          vertical: context.sh(5),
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
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _plant.emoji,
                              style: TextStyle(fontSize: context.fs(18)),
                            ),
                            SizedBox(width: context.sw(5)),
                            Flexible(
                              child: Text(
                                _plant.nama,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.nunito(
                                  fontSize: context.fs(15),
                                  fontWeight: FontWeight.w900,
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
                              horizontal: context.sw(8),
                              vertical: context.sh(4),
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF8E1),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: const Color(0xFFFFB300),
                                width: 2.0,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFFB300)
                                      .withValues(alpha: 0.25),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  activeSiswa != null
                                      ? activeSiswa.avatar
                                      : '👩',
                                  style: TextStyle(fontSize: context.fs(15)),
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
                    _buildStepTracker(currentStep),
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

  Widget _buildStepTracker(TumbuhanStep currentStep) {
    const steps = [
      TumbuhanStep.susunKata,
      TumbuhanStep.menulis,
      TumbuhanStep.berhitung,
      TumbuhanStep.mewarnai,
    ];

    final temaType = TemaDataRepository.getTemaTypeByItemId(_plant.id);
    final isCompact = context.screenWidth < 880;

    String getStepLabel(TumbuhanStep s) {
      if (s == TumbuhanStep.berhitung && temaType == TemaType.diriku) {
        return isCompact ? 'Tubuh' : 'Pasang Tubuh';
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

    String getStepIcon(TumbuhanStep s) {
      if (s == TumbuhanStep.berhitung && temaType == TemaType.diriku) {
        return '🧍';
      }
      return s.icon;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.sw(isCompact ? 4 : 6),
        vertical: context.sh(3),
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
        mainAxisSize: MainAxisSize.min,
        children: steps.map((s) {
          final isDone = currentStep.stepNumber > s.stepNumber ||
              currentStep == TumbuhanStep.selesai;
          final isCurrent = currentStep == s;
          // Hanya tampilkan teks label jika step sedang aktif ATAU layar sangat lebar
          final showLabel = isCurrent || context.screenWidth >= 980;

          return GestureDetector(
            onTap: () {
              // Can only navigate backwards to steps already reached
              if (isDone || isCurrent) {
                ref.read(tumbuhanProvider.notifier).goToStep(s);
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: EdgeInsets.symmetric(
                horizontal: context.sw(isCompact ? 2 : 3),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: context.sw(showLabel ? (isCompact ? 6 : 8) : 5),
                vertical: context.sh(4),
              ),
              decoration: BoxDecoration(
                color: isCurrent
                    ? const Color(0xFF2E7D32)
                    : isDone
                        ? const Color(0xFFE8F5E9)
                        : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: isDone
                    ? Border.all(color: const Color(0xFF81C784), width: 1.5)
                    : null,
                boxShadow: isCurrent
                    ? [
                        BoxShadow(
                          color: const Color(0xFF2E7D32)
                              .withValues(alpha: 0.35),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isDone ? '✅' : getStepIcon(s),
                    style: TextStyle(fontSize: context.fs(12)),
                  ),
                  if (showLabel) ...[
                    SizedBox(width: context.sw(4)),
                    Text(
                      getStepLabel(s),
                      style: GoogleFonts.nunito(
                        fontSize: context.fs(11),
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
        return BerhitungTemaWidget(plant: _plant);
      case TumbuhanStep.mewarnai:
        return MewarnaiWidget(plant: _plant);
      case TumbuhanStep.selesai:
        return SelesaiTemaWidget(plant: _plant);
    }
  }
}
