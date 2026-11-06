import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/splash/presentation/splash_screen.dart';
import '../../features/landing/presentation/landing_screen.dart';
import '../../features/mode_select/presentation/mode_select_screen.dart';
import '../../features/tema/data/tema_data_repository.dart';
import '../../features/tema/presentation/tema_select_screen.dart';
import '../../features/tema/presentation/tema_item_select_screen.dart';
import '../../features/tema/presentation/tumbuhan_select_screen.dart';
import '../../features/tema/presentation/tumbuhan_journey_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/membaca/presentation/membaca_screen.dart';
import '../../features/menulis/presentation/menulis_screen.dart';
import '../../features/berhitung/presentation/berhitung_screen.dart';
import '../../features/competitive/presentation/competitive_screen.dart';
import '../../features/leaderboard/presentation/leaderboard_screen.dart';
import '../../features/siswa/presentation/profil_siswa_screen.dart';

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    // App dimulai dari Splash Screen
    initialLocation: '/splash',
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Route not found: ${state.uri}'),
      ),
    ),
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/landing',
        name: 'landing',
        builder: (context, state) => const LandingScreen(),
      ),
      GoRoute(
        path: '/mode-select',
        name: 'mode-select',
        builder: (context, state) => const ModeSelectScreen(),
      ),
      GoRoute(
        path: '/profil-siswa',
        name: 'profil-siswa',
        builder: (context, state) => const ProfilSiswaScreen(),
      ),
      // ─── TEMA PEMBELAJARAN ──────────────────────────────────────────
      GoRoute(
        path: '/tema',
        name: 'tema',
        builder: (context, state) => const TemaSelectScreen(),
      ),
      GoRoute(
        path: '/tema/diriku',
        name: 'tema-diriku',
        builder: (context, state) =>
            const TemaItemSelectScreen(temaType: TemaType.diriku),
      ),
      GoRoute(
        path: '/tema/lingkunganku',
        name: 'tema-lingkunganku',
        builder: (context, state) =>
            const TemaItemSelectScreen(temaType: TemaType.lingkunganku),
      ),
      GoRoute(
        path: '/tema/binatang',
        name: 'tema-binatang',
        builder: (context, state) =>
            const TemaItemSelectScreen(temaType: TemaType.binatang),
      ),
      GoRoute(
        path: '/tema/tumbuhan',
        name: 'tema-tumbuhan',
        builder: (context, state) => const TumbuhanSelectScreen(),
      ),
      GoRoute(
        path: '/tema/journey/:id',
        name: 'tema-journey',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'mangga';
          return TumbuhanJourneyScreen(plantId: id);
        },
      ),
      GoRoute(
        path: '/tema/tumbuhan/:id',
        name: 'tema-tumbuhan-journey',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'mangga';
          return TumbuhanJourneyScreen(plantId: id);
        },
      ),

      // ─── CALISTUNG MURNI ───────────────────────────────────────────
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/membaca',
        name: 'membaca',
        builder: (context, state) => const MembacaScreen(),
      ),
      GoRoute(
        path: '/menulis',
        name: 'menulis',
        builder: (context, state) => const MenulisScreen(),
      ),
      GoRoute(
        path: '/berhitung',
        name: 'berhitung',
        builder: (context, state) => const BerhitungScreen(),
      ),
      GoRoute(
        path: '/competitive',
        name: 'competitive',
        builder: (context, state) => const CompetitiveScreen(),
      ),
      GoRoute(
        path: '/leaderboard',
        name: 'leaderboard',
        builder: (context, state) => const LeaderboardScreen(),
      ),
    ],
  );
}
