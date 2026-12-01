import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/audio/audio_provider.dart';
import 'core/audio/tts_provider.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

class CalisgoApp extends ConsumerStatefulWidget {
  const CalisgoApp({super.key});

  @override
  ConsumerState<CalisgoApp> createState() => _CalisgoAppState();
}

class _CalisgoAppState extends ConsumerState<CalisgoApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle == null || lifecycle == AppLifecycleState.resumed) {
      ref.read(audioServiceProvider).markForegroundActive();
      ref.read(ttsServiceProvider).setBackground(false);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        ref.read(ttsServiceProvider).setBackground(false);
        ref.read(audioServiceProvider).handleAppForeground();
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        ref.read(audioServiceProvider).pauseForBackground();
        ref.read(ttsServiceProvider).setBackground(true);
      case AppLifecycleState.detached:
        ref.read(audioServiceProvider).stopAll();
        ref.read(ttsServiceProvider).setBackground(true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'ProjectTK — Calisgo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: AppRouter.router,
    );
  }
}
