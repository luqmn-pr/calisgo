import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/audio/tts_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_sizes.dart';
import '../../data/tumbuhan_model.dart';
import '../../domain/tumbuhan_provider.dart';

class PengenalanWidget extends ConsumerStatefulWidget {
  final TumbuhanModel plant;

  const PengenalanWidget({super.key, required this.plant});

  @override
  ConsumerState<PengenalanWidget> createState() => _PengenalanWidgetState();
}

class _PengenalanWidgetState extends ConsumerState<PengenalanWidget> {
  @override
  void initState() {
    super.initState();
    // Auto speak intro when opening
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(ttsServiceProvider).speak(widget.plant.audioSpeech);
    });
  }

  @override
  Widget build(BuildContext context) {
    final plant = widget.plant;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.sw(16),
        vertical: context.sh(8),
      ),
      child: Row(
        children: [
          // Left Panel: Big Plant Avatar + TTS replay button + speech bubble
          Expanded(
            flex: 4,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.sw(14),
                vertical: context.sh(14),
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Plant Emoji Display
                  Container(
                    width: context.sw(105),
                    height: context.sw(105),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFF1F8E9),
                      border: Border.all(
                        color: const Color(0xFFA5D6A7),
                        width: 4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF4CAF50).withValues(alpha: 0.2),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: plant.treeAssetPath != null
                          ? Image.asset(
                              plant.treeAssetPath!,
                              width: context.sw(80),
                              height: context.sw(80),
                              fit: BoxFit.contain,
                              errorBuilder: (ctx, err, stack) => Text(
                                plant.emoji,
                                style: TextStyle(fontSize: context.sw(62)),
                              ),
                            )
                          : Text(
                              plant.emoji,
                              style: TextStyle(fontSize: context.sw(62)),
                            ),
                    ),
                  ).animate().scale(curve: Curves.elasticOut),

                  SizedBox(height: context.sh(10)),

                  // Plant Name
                  Text(
                    plant.nama,
                    style: GoogleFonts.nunito(
                      fontSize: context.fs(22),
                      fontWeight: FontWeight.w900,
                      color: AppColors.textDark,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  SizedBox(height: context.sh(4)),

                  // Category tag
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.sw(12),
                      vertical: context.sh(4),
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      'Jenis: ${plant.category.label}',
                      style: GoogleFonts.nunito(
                        fontSize: context.fs(12),
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF2E7D32),
                      ),
                    ),
                  ),

                  SizedBox(height: context.sh(12)),

                  // Listen Voice Button (TTS)
                  ElevatedButton.icon(
                    onPressed: () {
                      ref.read(ttsServiceProvider).speak(plant.audioSpeech);
                    },
                    icon: const Icon(Icons.volume_up_rounded, size: 20),
                    label: Text(
                      'Dengarkan Suara',
                      style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w800,
                        fontSize: context.fs(12),
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF29B6F6),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: context.sw(14),
                        vertical: context.sh(8),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(width: context.sw(16)),

          // Right Panel: Characteristics List + Next Step Action
          Expanded(
            flex: 6,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.sw(18),
                vertical: context.sh(14),
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Row(
                    children: [
                      Text(
                        '📝 Ciri-Ciri & Karakteristik',
                        style: GoogleFonts.nunito(
                          fontSize: context.fs(17),
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFF2E7D32),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Ketuk untuk dengar',
                        style: GoogleFonts.nunito(
                          fontSize: context.fs(11),
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMedium,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: context.sh(8)),

                  // List of Characteristics
                  Expanded(
                    child: ListView.separated(
                      itemCount: plant.karakteristik.length,
                      separatorBuilder: (_, index) =>
                          SizedBox(height: context.sh(6)),
                      itemBuilder: (context, i) {
                        final item = plant.karakteristik[i];
                        return GestureDetector(
                          onTap: () {
                            ref.read(ttsServiceProvider).speak(item);
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: context.sw(12),
                              vertical: context.sh(8),
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9FBE7),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0xFFE6EE9C),
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: context.sw(28),
                                  height: context.sw(28),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: const Color(0xFFDCE775),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${i + 1}',
                                      style: GoogleFonts.nunito(
                                        fontSize: context.fs(12),
                                        fontWeight: FontWeight.w900,
                                        color: const Color(0xFF33691E),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: context.sw(10)),
                                Expanded(
                                  child: Text(
                                    item,
                                    style: GoogleFonts.nunito(
                                      fontSize: context.fs(13),
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.volume_up_outlined,
                                  size: context.sw(16),
                                  color: const Color(0xFF689F38),
                                ),
                              ],
                            ),
                          ),
                        )
                            .animate(delay: Duration(milliseconds: 100 * i))
                            .fadeIn()
                            .slideX(begin: 0.1, end: 0);
                      },
                    ),
                  ),

                  SizedBox(height: context.sh(8)),

                  // Next Step Button
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ref.read(tumbuhanProvider.notifier).nextStep();
                      },
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text(
                        'Lanjut Menulis Nama ➡️',
                        style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w900,
                          fontSize: context.fs(14),
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF50),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: context.sw(22),
                          vertical: context.sh(12),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
