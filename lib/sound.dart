import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tiny sound-effect manager for WAFA Games.
///
/// Uses a small pool of players so overlapping effects (e.g. shooting +
/// explosion) can play together. All failures are swallowed so the game
/// never crashes because of audio.
class SoundFx {
  SoundFx._();

  static final SoundFx instance = SoundFx._();

  static const int _poolSize = 4;
  final List<AudioPlayer> _pool = <AudioPlayer>[];
  int _next = 0;
  bool _ready = false;
  bool enabled = true;
  DateTime _lastShoot = DateTime.fromMillisecondsSinceEpoch(0);

  Future<void> init() async {
    if (_ready) return;
    _ready = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      enabled = prefs.getBool('sound_enabled') ?? true;
      for (int i = 0; i < _poolSize; i++) {
        _pool.add(AudioPlayer());
      }
    } catch (_) {
      // Audio unavailable (e.g. in tests) — stay silent.
      _pool.clear();
    }
  }

  Future<void> setEnabled(bool value) async {
    enabled = value;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('sound_enabled', value);
    } catch (_) {}
  }

  void play(String name) {
    if (!enabled || _pool.isEmpty) return;
    if (name == 'shoot') {
      final now = DateTime.now();
      if (now.difference(_lastShoot).inMilliseconds < 110) return;
      _lastShoot = now;
    }
    final player = _pool[_next];
    _next = (_next + 1) % _poolSize;
    () async {
      try {
        await player.stop();
        await player.play(AssetSource('sounds/$name.wav'));
      } catch (_) {}
    }();
  }
}
