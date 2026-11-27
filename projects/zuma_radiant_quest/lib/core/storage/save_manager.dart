import 'dart:convert';
import 'save_stub.dart' if (dart.library.io) 'save_io.dart';

class SaveManager {
  SaveManager._();
  static final SaveManager instance = SaveManager._();

  late final StorageBackend _backend;
  bool _initialized = false;

  int unlockedLevel = 1;
  int coins = 0;
  final Map<int, int> highScores = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
  final Map<int, int> levelStars = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
  bool sfxEnabled = true;
  bool bgmEnabled = true;

  Future<void> init() async {
    if (_initialized) return;
    _backend = getStorageBackend();
    await load();
    _initialized = true;
  }

  Future<void> load() async {
    try {
      final raw = await _backend.readString('zuma_player_profile');
      if (raw != null && raw.isNotEmpty) {
        final Map<String, dynamic> data = jsonDecode(raw) as Map<String, dynamic>;
        unlockedLevel = (data['unlockedLevel'] as num?)?.toInt() ?? 1;
        coins = (data['coins'] as num?)?.toInt() ?? 0;
        sfxEnabled = data['sfxEnabled'] as bool? ?? true;
        bgmEnabled = data['bgmEnabled'] as bool? ?? true;

        if (data['highScores'] is Map) {
          final map = data['highScores'] as Map;
          map.forEach((k, v) {
            final key = int.tryParse(k.toString());
            final val = int.tryParse(v.toString());
            if (key != null && val != null) {
              highScores[key] = val;
            }
          });
        }

        if (data['levelStars'] is Map) {
          final map = data['levelStars'] as Map;
          map.forEach((k, v) {
            final key = int.tryParse(k.toString());
            final val = int.tryParse(v.toString());
            if (key != null && val != null) {
              levelStars[key] = val;
            }
          });
        }
      }
    } catch (_) {}
  }

  Future<void> save() async {
    try {
      final data = {
        'unlockedLevel': unlockedLevel,
        'coins': coins,
        'sfxEnabled': sfxEnabled,
        'bgmEnabled': bgmEnabled,
        'highScores': highScores.map((k, v) => MapEntry(k.toString(), v)),
        'levelStars': levelStars.map((k, v) => MapEntry(k.toString(), v)),
      };
      await _backend.writeString('zuma_player_profile', jsonEncode(data));
    } catch (_) {}
  }

  Future<void> recordLevelComplete(int levelIndex, int score, int coinsEarned) async {
    coins += coinsEarned;
    final currentHigh = highScores[levelIndex] ?? 0;
    if (score > currentHigh) {
      highScores[levelIndex] = score;
    }

    // Star calculation
    int stars = 1;
    if (score >= 10000) {
      stars = 3;
    } else if (score >= 5000) {
      stars = 2;
    }
    if ((levelStars[levelIndex] ?? 0) < stars) {
      levelStars[levelIndex] = stars;
    }

    if (levelIndex < 5 && unlockedLevel <= levelIndex) {
      unlockedLevel = levelIndex + 1;
    }
    await save();
  }

  void toggleSfx() {
    sfxEnabled = !sfxEnabled;
    save();
  }

  void toggleBgm() {
    bgmEnabled = !bgmEnabled;
    save();
  }
}
