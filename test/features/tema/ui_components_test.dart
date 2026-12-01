import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:calisgo/core/audio/audio_provider.dart';
import 'package:calisgo/core/audio/audio_service.dart';
import 'package:calisgo/core/audio/sound_generator.dart';
import 'package:calisgo/core/audio/tts_provider.dart';
import 'package:calisgo/core/audio/tts_service.dart';
import 'package:calisgo/features/landing/presentation/landing_screen.dart';
import 'package:calisgo/features/leaderboard/presentation/leaderboard_screen.dart';
import 'package:calisgo/features/menulis/presentation/menulis_screen.dart';
import 'package:calisgo/features/tema/data/binatang_data.dart';
import 'package:calisgo/features/tema/data/diriku_data.dart';
import 'package:calisgo/features/tema/data/tumbuhan_data.dart';
import 'package:calisgo/features/tema/presentation/widgets/kandang_hewan_parts.dart';
import 'package:calisgo/features/tema/presentation/widgets/menulis_tema_widget.dart';
import 'package:calisgo/features/tema/presentation/widgets/pasang_tubuh_tema_widget.dart';
import 'package:calisgo/features/tema/presentation/widgets/susun_suku_kata_tema_widget.dart';
import 'package:calisgo/features/tema/presentation/widgets/tema_step_shared_ui.dart';
import 'package:calisgo/shared/widgets/score_badge.dart';
import 'package:calisgo/shared/widgets/settings_dialog.dart';

class _NoOpAudioService implements AudioService {
  @override
  Future<void> playSound(SoundType type) async {}

  @override
  Future<void> startBgm() async {}

  @override
  Future<void> stopBgm() async {}

  @override
  Future<void> pauseForBackground() async {}

  @override
  Future<void> handleAppForeground() async {}

  @override
  void markForegroundActive() {}

  @override
  Future<void> stopAll() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _NoOpTtsService implements TtsService {
  @override
  void setBackground(bool inBackground) {}

  @override
  Future<void> speak(String text) async {}

  @override
  Future<void> stop() async {}
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Refactored UI & Responsive Widget Tests', () {
    testWidgets('ScoreBadge & TemaTargetCountBadge render angka dengan benar', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Row(
              children: [
                ScoreBadge(score: 45, color: Colors.blue),
                TemaTargetCountBadge(
                  currentCount: 3,
                  targetCount: 3,
                  colorTheme: Colors.green,
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('45'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text(' / 3'), findsOneWidget);
    });

    testWidgets('MenulisScreen, LeaderboardScreen, SettingsDialog render tanpa overflow', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          key: const ValueKey('menulis_scope'),
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            optionalSharedPreferencesProvider.overrideWithValue(prefs),
            audioServiceProvider.overrideWithValue(_NoOpAudioService()),
            ttsServiceProvider.overrideWithValue(_NoOpTtsService()),
          ],
          child: const MaterialApp(home: MenulisScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Menulis'), findsOneWidget);

      await tester.pumpWidget(
        const ProviderScope(
          key: ValueKey('leaderboard_scope'),
          child: MaterialApp(home: LeaderboardScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Riwayat Pertarungan'), findsOneWidget);

      await tester.pumpWidget(
        ProviderScope(
          key: const ValueKey('settings_scope'),
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            optionalSharedPreferencesProvider.overrideWithValue(prefs),
            audioServiceProvider.overrideWithValue(_NoOpAudioService()),
          ],
          child: const MaterialApp(home: Scaffold(body: SettingsDialog())),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pengaturan'), findsOneWidget);
    });

    testWidgets('Widget Tematik termodularisasi render aman tanpa error', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final plant = TumbuhanData.listTumbuhan.first;
      final diriku = DirikuData.listDiriku.first;

      for (final widget in [
        SusunSukuKataTemaWidget(plant: plant),
        MenulisTemaWidget(plant: plant),
        PasangTubuhTemaWidget(plant: diriku),
      ]) {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              audioServiceProvider.overrideWithValue(_NoOpAudioService()),
              ttsServiceProvider.overrideWithValue(_NoOpTtsService()),
            ],
            child: MaterialApp(home: Scaffold(body: widget)),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('LandingScreen menampilkan subtitle lengkap termasuk Mewarnai tanpa overflow', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            optionalSharedPreferencesProvider.overrideWithValue(prefs),
            audioServiceProvider.overrideWithValue(_NoOpAudioService()),
          ],
          child: const MaterialApp(home: LandingScreen()),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(
        find.text('Membaca \u2022 Menulis \u2022 Berhitung \u2022 Mewarnai'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('AnimalCageTarget meng-clip footer Jumlah tepat di dalam card membulat', (tester) async {
      final gajah = BinatangData.listBinatang.firstWhere((e) => e.id == 'binatang_gajah');
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 240,
                height: 300,
                child: AnimalCageTarget(
                  plant: gajah,
                  cageIndex: 1,
                  title: 'Kandang Biru',
                  colorTheme: const Color(0xFF1976D2),
                  bgContainerColor: const Color(0xFFE3F2FD),
                  borderColor: const Color(0xFF90CAF9),
                  assetCagePath: 'assets/tema/binatang/cages/cage_blue_back.png',
                  animalLocations: const [1, 1, 2, 2, 2],
                  currentCount: 2,
                  targetCount: 2,
                  onDropped: (_) {},
                  onReturnToPlayground: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Jumlah tepat!'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AnimalCageTarget),
          matching: find.byType(ClipRRect),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('SusunSukuKataTemaWidget bebas overflow saat kata selesai pada layar kompak 914x411',
        (tester) async {
      tester.view.physicalSize = const Size(914, 411);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final prefs = await SharedPreferences.getInstance();
      final mata = DirikuData.listDiriku.firstWhere((e) => e.id == 'diriku_mata');

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            optionalSharedPreferencesProvider.overrideWithValue(prefs),
            audioServiceProvider.overrideWithValue(_NoOpAudioService()),
            ttsServiceProvider.overrideWithValue(_NoOpTtsService()),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  const SizedBox(height: 58), // Simulasi header TumbuhanJourneyScreen
                  Expanded(child: SusunSukuKataTemaWidget(plant: mata)),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      final dragTargets = find.byWidgetPredicate((w) => w is DragTarget);
      const word = 'MATA';
      for (int i = 0; i < word.length; i++) {
        final letterFinder = find
            .descendant(
              of: find.byWidgetPredicate((w) => w is Draggable),
              matching: find.text(word[i]),
            )
            .first;
        final gesture = await tester.startGesture(tester.getCenter(letterFinder));
        await tester.pump(const Duration(milliseconds: 50));
        await gesture.moveTo(tester.getCenter(dragTargets.at(i)));
        await tester.pump(const Duration(milliseconds: 50));
        await gesture.up();
        await tester.pump(const Duration(milliseconds: 200));
      }

      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Hore! Kata tersusun sempurna!'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });
  });
}
