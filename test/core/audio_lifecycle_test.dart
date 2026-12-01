import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:calisgo/app.dart';
import 'package:calisgo/core/audio/audio_provider.dart';
import 'package:calisgo/core/audio/audio_service.dart';
import 'package:calisgo/core/audio/sound_generator.dart';
import 'package:calisgo/core/audio/tts_provider.dart';
import 'package:calisgo/core/audio/tts_service.dart';
import 'package:calisgo/features/landing/presentation/landing_screen.dart';

class _FakeAudioPlayer implements AudioPlayer {
  int playCount = 0;
  int pauseCount = 0;
  int resumeCount = 0;
  int stopCount = 0;
  int releaseCount = 0;
  int disposeCount = 0;

  @override
  Future<void> play(
    Source source, {
    double? volume,
    double? balance,
    AudioContext? ctx,
    Duration? position,
    PlayerMode? mode,
  }) async {
    playCount++;
  }

  @override
  Future<void> pause() async {
    pauseCount++;
  }

  @override
  Future<void> resume() async {
    resumeCount++;
  }

  @override
  Future<void> stop() async {
    stopCount++;
  }

  @override
  Future<void> release() async {
    releaseCount++;
  }

  @override
  Future<void> dispose() async {
    disposeCount++;
  }

  @override
  Future<void> setReleaseMode(ReleaseMode releaseMode) async {}

  @override
  Future<void> setVolume(double volume) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _RecordingAudioService implements AudioService {
  int pauseCount = 0;
  int foregroundCount = 0;
  int stopAllCount = 0;
  int startBgmCount = 0;
  bool markForegroundCalled = false;

  @override
  Future<void> playSound(SoundType type) async {}

  @override
  Future<void> startBgm() async {
    startBgmCount++;
  }

  @override
  Future<void> stopBgm() async {}

  @override
  Future<void> pauseForBackground() async {
    pauseCount++;
  }

  @override
  Future<void> handleAppForeground() async {
    foregroundCount++;
  }

  @override
  void markForegroundActive() {
    markForegroundCalled = true;
  }

  @override
  Future<void> stopAll() async {
    stopAllCount++;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _RecordingTtsService implements TtsService {
  final List<bool> backgroundStates = [];
  int stopCount = 0;

  @override
  void setBackground(bool inBackground) {
    backgroundStates.add(inBackground);
  }

  @override
  Future<void> speak(String text) async {}

  @override
  Future<void> stop() async {
    stopCount++;
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Audio & App Lifecycle Tests', () {
    test('AudioService menjeda BGM saat background, resume saat foreground, dan stopAll saat keluar', () async {
      final createdPlayers = <_FakeAudioPlayer>[];
      final service = AudioService(
        initPlatformContext: false,
        playerFactory: () {
          final p = _FakeAudioPlayer();
          createdPlayers.add(p);
          return p;
        },
      );

      await service.startBgm();
      await service.playSound(SoundType.tap);
      expect(createdPlayers.length, 2);
      final bgmPlayer = createdPlayers[0];
      final sfxPlayer = createdPlayers[1];
      expect(service.isBgmPlaying, isTrue);
      expect(bgmPlayer.playCount, 1);

      // Masuk ke latar belakang: BGM harus pause, SFX harus stop
      await service.pauseForBackground();
      expect(service.isInBackground, isTrue);
      expect(service.isBgmPlaying, isFalse);
      expect(bgmPlayer.pauseCount, 1);
      expect(sfxPlayer.stopCount, 2); // 1 sebelum play, 1 saat pauseForBackground

      // Audio baru selama di background harus diabaikan
      await service.playSound(SoundType.pop);
      expect(createdPlayers.length, 2);

      // Kembali ke foreground: BGM resume
      await service.handleAppForeground();
      expect(service.isInBackground, isFalse);
      expect(service.isBgmPlaying, isTrue);
      expect(bgmPlayer.resumeCount, 1);

      // Keluar penuh: stopAll menghentikan & me-release semua player
      await service.stopAll();
      expect(service.isBgmPlaying, isFalse);
      expect(bgmPlayer.stopCount, greaterThanOrEqualTo(1));
      expect(bgmPlayer.releaseCount, 1);
      expect(bgmPlayer.disposeCount, 1);
      expect(sfxPlayer.disposeCount, 1);
    });

    test('Pemanggilan startBgm bersamaan tetap hanya menghasilkan 1 player tanpa bocor', () async {
      final createdPlayers = <_FakeAudioPlayer>[];
      final service = AudioService(
        initPlatformContext: false,
        playerFactory: () {
          final p = _FakeAudioPlayer();
          createdPlayers.add(p);
          return p;
        },
      );

      // Simulasi race startup: applySettings + multiple startBgm sekaligus
      service.applySettings(
        isMuted: false,
        volume: 0.7,
        sfxEnabled: true,
        bgmEnabled: true,
        startBgmIfNeeded: false,
      );
      await Future.wait([
        service.startBgm(),
        service.startBgm(),
        service.startBgm(),
      ]);

      expect(createdPlayers.length, 1);
      expect(createdPlayers.single.playCount, 1);
      expect(service.isBgmPlaying, isTrue);

      // Langsung pauseForBackground + stopAll memastikan 100% player mati
      await service.pauseForBackground();
      expect(createdPlayers.single.pauseCount, 1);
      await service.stopAll();
      expect(createdPlayers.single.disposeCount, 1);
    });

    testWidgets('CalisgoApp menjeda audio saat background dan menghentikannya saat detached',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final prefs = await SharedPreferences.getInstance();
      final audio = _RecordingAudioService();
      final tts = _RecordingTtsService();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            optionalSharedPreferencesProvider.overrideWithValue(prefs),
            audioServiceProvider.overrideWithValue(audio),
            ttsServiceProvider.overrideWithValue(tts),
          ],
          child: const CalisgoApp(),
        ),
      );
      await tester.pump();
      expect(audio.markForegroundCalled, isTrue);

      // Masuk latar belakang (Home / Recents / layar mati)
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      expect(audio.pauseCount, 1);
      expect(tts.backgroundStates.last, isTrue);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      expect(audio.pauseCount, 2);

      // Kembali ke aplikasi
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      expect(audio.foregroundCount, 1);
      expect(tts.backgroundStates.last, isFalse);

      // Aplikasi dikeluarkan / detached
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.detached);
      expect(audio.stopAllCount, 1);
      expect(tts.backgroundStates.last, isTrue);

      // Habiskan seluruh timer SplashScreen + animasi flutter_animate sebelum dispose
      await tester.pump(const Duration(seconds: 3));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('Tombol Ya, Keluar di LandingScreen menghentikan semua audio dan TTS',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final prefs = await SharedPreferences.getInstance();
      final audio = _RecordingAudioService();
      final tts = _RecordingTtsService();
      bool systemPopCalled = false;

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'SystemNavigator.pop') {
          systemPopCalled = true;
        }
        return null;
      });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            optionalSharedPreferencesProvider.overrideWithValue(prefs),
            audioServiceProvider.overrideWithValue(audio),
            ttsServiceProvider.overrideWithValue(tts),
          ],
          child: const MaterialApp(home: LandingScreen()),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Ya, Keluar'), findsOneWidget);

      await tester.tap(find.text('Ya, Keluar'));
      await tester.pump(const Duration(milliseconds: 200));

      expect(audio.stopAllCount, 1);
      expect(tts.stopCount, 1);
      expect(systemPopCalled, isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });
  });
}
