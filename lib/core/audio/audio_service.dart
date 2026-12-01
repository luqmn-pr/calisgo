import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'sound_generator.dart';

/// Service untuk memanage semua audio playback dalam game.
///
/// Menggunakan satu [AudioPlayer] per tipe SFX (lazy-created)
/// dan satu [AudioPlayer] khusus untuk background music (loop).
class AudioService {
  final AudioPlayer Function() _playerFactory;
  final Map<SoundType, AudioPlayer> _sfxPlayers = {};
  final Set<AudioPlayer> _trackedBgmPlayers = {};
  AudioPlayer? _bgmPlayer;
  Future<void> _bgmQueue = Future.value();
  int _bgmEpoch = 0;

  double _volume = 0.7;
  bool _isMuted = false;
  bool _sfxEnabled = true;
  bool _bgmEnabled = true;
  bool _bgmPlaying = false;
  bool _bgmDesired = false;
  bool _bgmPausedByLifecycle = false;
  bool _isInBackground = false;

  AudioService({
    AudioPlayer Function()? playerFactory,
    bool initPlatformContext = true,
  }) : _playerFactory = playerFactory ?? AudioPlayer.new {
    if (initPlatformContext) {
      _initAudioContext();
    }
  }

  Future<void> _enqueueBgm(Future<void> Function() task) {
    final next = _bgmQueue.then((_) => task()).catchError((_) {});
    _bgmQueue = next;
    return next;
  }

  Future<void> _initAudioContext() async {
    try {
      await AudioPlayer.global.setAudioContext(AudioContextConfig(
        respectSilence: true,
        focus: AudioContextConfigFocus.mixWithOthers,
      ).build());
    } catch (e) {
      debugPrint('AudioService._initAudioContext warning: $e');
    }
  }

  // ── SFX Playback ─────────────────────────────────────────────

  /// Mainkan efek suara [type]. Jika tipe = bgm, mulai background music.
  Future<void> playSound(SoundType type) async {
    if (_isMuted || _isInBackground) return;

    if (type == SoundType.bgm) {
      await startBgm();
      return;
    }

    if (!_sfxEnabled) return;

    try {
      final player = _sfxPlayers.putIfAbsent(type, _playerFactory);
      final bytes = SoundGenerator.getSound(type);
      await player.setVolume(_volume);
      if (_isMuted || _isInBackground) return;
      await player.stop();
      await player.play(BytesSource(bytes));
    } catch (_) {
      // Abaikan error audio — game tetap jalan tanpa suara
    }
  }

  // ── BGM ──────────────────────────────────────────────────────

  /// Mulai background music (loop). Aman dipanggil berkali-kali secara bersamaan.
  Future<void> startBgm() {
    if (_isMuted || !_bgmEnabled) return Future.value();
    _bgmDesired = true;
    if (_bgmPlaying || _isInBackground) return Future.value();

    final epoch = ++_bgmEpoch;
    return _enqueueBgm(() => _startBgmLocked(epoch));
  }

  Future<void> _startBgmLocked(int epoch) async {
    if (epoch != _bgmEpoch || _isInBackground || _isMuted || !_bgmEnabled || _bgmPlaying) {
      return;
    }

    try {
      await _disposeAllBgmPlayers();

      if (epoch != _bgmEpoch || _isInBackground || _isMuted || !_bgmEnabled) {
        return;
      }

      final player = _playerFactory();
      _trackedBgmPlayers.add(player);
      _bgmPlayer = player;
      await player.setReleaseMode(ReleaseMode.loop);
      await player.setVolume(_volume * 0.3);

      if (epoch != _bgmEpoch || _isInBackground || _isMuted || !_bgmEnabled) {
        await _safeDisposePlayer(player);
        _trackedBgmPlayers.remove(player);
        if (identical(_bgmPlayer, player)) _bgmPlayer = null;
        return;
      }

      try {
        // Coba mainkan musik latar seamless (.ogg) dari assets terlebih dahulu
        await player.play(AssetSource('audio/backsound.ogg'));
      } catch (e) {
        // Fallback ke generator sintetis bila asset gagal dimuat
        final bytes = SoundGenerator.getSound(SoundType.bgm);
        await player.play(BytesSource(bytes));
      }

      if (epoch != _bgmEpoch || _isMuted || !_bgmEnabled) {
        await _safeDisposePlayer(player);
        _trackedBgmPlayers.remove(player);
        if (identical(_bgmPlayer, player)) _bgmPlayer = null;
        _bgmPlaying = false;
        return;
      }

      if (_isInBackground) {
        await player.pause();
        _bgmPlaying = false;
        _bgmPausedByLifecycle = true;
        return;
      }

      _bgmPlaying = true;
      _bgmPausedByLifecycle = false;
    } catch (_) {
      // Abaikan — bisa jadi platform tidak support
    }
  }

  /// Hentikan background music sepenuhnya.
  Future<void> stopBgm() {
    _bgmEpoch++;
    _bgmPlaying = false;
    _bgmDesired = false;
    _bgmPausedByLifecycle = false;
    _bgmPlayer = null;
    for (final p in _trackedBgmPlayers.toList()) {
      p.pause().catchError((_) {});
      p.stop().catchError((_) {});
    }
    return _enqueueBgm(_disposeAllBgmPlayers);
  }

  /// Jeda seluruh audio segera ketika aplikasi berpindah ke latar belakang/ditutup.
  Future<void> pauseForBackground() {
    _bgmEpoch++;
    final wasPlaying = _bgmPlaying;
    _isInBackground = true;
    _bgmPlaying = false;
    if (wasPlaying) {
      _bgmDesired = true;
      _bgmPausedByLifecycle = true;
    }

    final pausedBgm = _trackedBgmPlayers.toSet();
    final immediateFutures = <Future<void>>[
      for (final p in pausedBgm) p.pause().catchError((_) {}),
      for (final p in _sfxPlayers.values.toList()) p.stop().catchError((_) {}),
    ];

    return _enqueueBgm(() async {
      final lateFutures = <Future<void>>[
        for (final p in _trackedBgmPlayers)
          if (!pausedBgm.contains(p)) p.pause().catchError((_) {}),
      ];
      final all = [...immediateFutures, ...lateFutures];
      if (all.isNotEmpty) {
        await Future.wait(all);
      }
    });
  }

  /// Kembalikan BGM bila aplikasi kembali ke foreground dan musik latar aktif.
  Future<void> handleAppForeground() {
    _isInBackground = false;
    if (!_bgmDesired || _isMuted || !_bgmEnabled || _bgmPlaying) {
      return Future.value();
    }

    final epoch = ++_bgmEpoch;
    return _enqueueBgm(() async {
      if (epoch != _bgmEpoch ||
          _isInBackground ||
          !_bgmDesired ||
          _isMuted ||
          !_bgmEnabled ||
          _bgmPlaying) {
        return;
      }

      final bgmPlayer = _bgmPlayer;
      if (bgmPlayer != null &&
          _bgmPausedByLifecycle &&
          _trackedBgmPlayers.contains(bgmPlayer)) {
        try {
          await bgmPlayer.resume();
          if (epoch != _bgmEpoch ||
              _isInBackground ||
              _isMuted ||
              !_bgmEnabled) {
            await bgmPlayer.pause();
            return;
          }
          _bgmPlaying = true;
          _bgmPausedByLifecycle = false;
          return;
        } catch (e) {
          debugPrint('AudioService.handleAppForeground resume warning: $e');
        }
      }

      await _startBgmLocked(epoch);
    });
  }

  /// Reset flag latar belakang saat root app baru terpasang (mis. launch ulang).
  void markForegroundActive() {
    _isInBackground = false;
  }

  /// Hentikan & bersihkan seluruh audio (BGM + SFX), dipakai saat keluar penuh.
  Future<void> stopAll() {
    _bgmEpoch++;
    _isInBackground = true;
    _bgmPlaying = false;
    _bgmDesired = false;
    _bgmPausedByLifecycle = false;
    _bgmPlayer = null;

    for (final p in _trackedBgmPlayers.toList()) {
      p.pause().catchError((_) {});
      p.stop().catchError((_) {});
    }
    final sfxSnapshot = _sfxPlayers.values.toList();
    _sfxPlayers.clear();
    for (final p in sfxSnapshot) {
      p.stop().catchError((_) {});
    }

    return _enqueueBgm(() async {
      await _disposeAllBgmPlayers();
      if (sfxSnapshot.isNotEmpty) {
        await Future.wait(sfxSnapshot.map(_safeDisposePlayer));
      }
    });
  }

  Future<void> _disposeAllBgmPlayers() async {
    _bgmPlayer = null;
    final players = _trackedBgmPlayers.toList();
    _trackedBgmPlayers.clear();
    if (players.isNotEmpty) {
      await Future.wait(players.map(_safeDisposePlayer));
    }
  }

  Future<void> _safeDisposePlayer(AudioPlayer? player) async {
    if (player == null) return;
    try {
      await player.pause();
    } catch (_) {}
    try {
      await player.stop();
    } catch (_) {}
    try {
      await player.release();
    } catch (_) {}
    try {
      await player.dispose();
    } catch (_) {}
  }

  // ── Settings ─────────────────────────────────────────────────

  void applySettings({
    required bool isMuted,
    required double volume,
    required bool sfxEnabled,
    required bool bgmEnabled,
    bool startBgmIfNeeded = true,
  }) {
    _isMuted = isMuted;
    _volume = volume.clamp(0.0, 1.0);
    _sfxEnabled = sfxEnabled;
    _bgmEnabled = bgmEnabled;

    try {
      _bgmPlayer?.setVolume(_volume * 0.3);
      if (_isMuted || !_bgmEnabled) {
        stopBgm();
      } else if (startBgmIfNeeded && !_isInBackground) {
        startBgm();
      }
    } catch (e) {
      debugPrint('AudioService.applySettings warning: $e');
    }
  }

  void setVolume(double volume) {
    _volume = volume.clamp(0.0, 1.0);
    try {
      _bgmPlayer?.setVolume(_volume * 0.3);
    } catch (e) {
      debugPrint('AudioService.setVolume warning: $e');
    }
  }

  void setMuted(bool muted) {
    _isMuted = muted;
    try {
      if (muted) {
        stopBgm();
      } else if (_bgmEnabled && !_isInBackground) {
        startBgm();
      }
    } catch (e) {
      debugPrint('AudioService.setMuted warning: $e');
    }
  }

  void setSfxEnabled(bool enabled) {
    _sfxEnabled = enabled;
  }

  void setBgmEnabled(bool enabled) {
    _bgmEnabled = enabled;
    try {
      if (!enabled) {
        stopBgm();
      } else if (!_isMuted && !_isInBackground) {
        startBgm();
      }
    } catch (e) {
      debugPrint('AudioService.setBgmEnabled warning: $e');
    }
  }

  // ── Getters ──────────────────────────────────────────────────

  bool get isMuted => _isMuted;
  bool get sfxEnabled => _sfxEnabled;
  bool get bgmEnabled => _bgmEnabled;
  double get volume => _volume;
  bool get isInBackground => _isInBackground;
  bool get isBgmPlaying => _bgmPlaying;

  // ── Dispose ──────────────────────────────────────────────────

  void dispose() {
    _bgmEpoch++;
    _isInBackground = true;
    for (final player in _sfxPlayers.values) {
      player.stop();
      player.dispose();
    }
    _sfxPlayers.clear();
    for (final player in _trackedBgmPlayers.toList()) {
      player.pause();
      player.stop();
      player.dispose();
    }
    _trackedBgmPlayers.clear();
    _bgmPlayer = null;
    _bgmPlaying = false;
    _bgmDesired = false;
    _bgmPausedByLifecycle = false;
  }
}
