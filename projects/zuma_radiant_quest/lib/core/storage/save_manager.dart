import 'dart:convert';
import '../../game/models/shop_and_quests.dart';
import 'save_stub.dart' if (dart.library.io) 'save_io.dart';

class SaveManager {
  SaveManager._();
  static final SaveManager instance = SaveManager._();

  late final StorageBackend _backend;
  bool _initialized = false;

  int unlockedLevel = 1;
  int coins = 250; // Welcome starter coins for player!
  final Map<int, int> highScores = {
    1: 0, 2: 0, 3: 0, 4: 0, 5: 0,
    6: 0, 7: 0, 8: 0, 9: 0, 10: 0,
  };
  final Map<int, int> levelStars = {
    1: 0, 2: 0, 3: 0, 4: 0, 5: 0,
    6: 0, 7: 0, 8: 0, 9: 0, 10: 0,
  };

  bool sfxEnabled = true;
  bool bgmEnabled = true;

  // Customization & Shop
  ShooterSkin selectedShooter = ShooterSkin.frog;
  final Set<String> unlockedShooters = {'frog'};

  TempleTheme selectedTheme = TempleTheme.mayanSlate;
  final Set<String> unlockedThemes = {'mayanSlate'};

  MusicTheme selectedMusic = MusicTheme.tribal;
  final Set<String> unlockedMusics = {'tribal'};

  // Quests & Metrics
  final Map<String, int> questMetrics = {};
  final Set<String> claimedQuests = {};
  int _lastDailyDay = -1;
  int _lastWeeklyWeek = -1;
  int _lastMonthlyMonth = -1;

  Future<void> init() async {
    if (_initialized) return;
    _backend = getStorageBackend();
    await load();
    _checkQuestPeriods();
    _initialized = true;
  }

  void _checkQuestPeriods() {
    final now = DateTime.now();
    final int today = now.year * 1000 + now.month * 100 + now.day;
    final int currentWeek = (now.millisecondsSinceEpoch ~/ (1000 * 60 * 60 * 24 * 7));
    final int currentMonth = now.year * 100 + now.month;

    bool needsSave = false;

    if (_lastDailyDay != today) {
      _lastDailyDay = today;
      questMetrics.removeWhere((k, v) => k.startsWith('d_'));
      claimedQuests.removeWhere((id) => id.startsWith('d_'));
      needsSave = true;
    }

    if (_lastWeeklyWeek != currentWeek) {
      _lastWeeklyWeek = currentWeek;
      questMetrics.removeWhere((k, v) => k.startsWith('w_'));
      claimedQuests.removeWhere((id) => id.startsWith('w_'));
      needsSave = true;
    }

    if (_lastMonthlyMonth != currentMonth) {
      _lastMonthlyMonth = currentMonth;
      questMetrics.removeWhere((k, v) => k.startsWith('m_'));
      claimedQuests.removeWhere((id) => id.startsWith('m_'));
      needsSave = true;
    }

    if (needsSave) {
      save();
    }
  }

  Future<void> load() async {
    try {
      final raw = await _backend.readString('zuma_player_profile');
      if (raw != null && raw.isNotEmpty) {
        final Map<String, dynamic> data = jsonDecode(raw) as Map<String, dynamic>;
        unlockedLevel = (data['unlockedLevel'] as num?)?.toInt() ?? 1;
        coins = (data['coins'] as num?)?.toInt() ?? 250;
        sfxEnabled = data['sfxEnabled'] as bool? ?? true;
        bgmEnabled = data['bgmEnabled'] as bool? ?? true;

        _lastDailyDay = (data['lastDailyDay'] as num?)?.toInt() ?? -1;
        _lastWeeklyWeek = (data['lastWeeklyWeek'] as num?)?.toInt() ?? -1;
        _lastMonthlyMonth = (data['lastMonthlyMonth'] as num?)?.toInt() ?? -1;

        // Customization
        final sSkin = data['selectedShooter'] as String?;
        if (sSkin != null) {
          selectedShooter = ShooterSkin.values.firstWhere(
            (e) => e.name == sSkin,
            orElse: () => ShooterSkin.frog,
          );
        }

        final sTheme = data['selectedTheme'] as String?;
        if (sTheme != null) {
          selectedTheme = TempleTheme.values.firstWhere(
            (e) => e.name == sTheme,
            orElse: () => TempleTheme.mayanSlate,
          );
        }

        final sMusic = data['selectedMusic'] as String?;
        if (sMusic != null) {
          selectedMusic = MusicTheme.values.firstWhere(
            (e) => e.name == sMusic,
            orElse: () => MusicTheme.tribal,
          );
        }

        if (data['unlockedShooters'] is List) {
          unlockedShooters.addAll(List<String>.from(data['unlockedShooters'] as List));
        }
        if (data['unlockedThemes'] is List) {
          unlockedThemes.addAll(List<String>.from(data['unlockedThemes'] as List));
        }
        if (data['unlockedMusics'] is List) {
          unlockedMusics.addAll(List<String>.from(data['unlockedMusics'] as List));
        }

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

        if (data['questMetrics'] is Map) {
          final map = data['questMetrics'] as Map;
          map.forEach((k, v) {
            final val = int.tryParse(v.toString());
            if (val != null) {
              questMetrics[k.toString()] = val;
            }
          });
        }

        if (data['claimedQuests'] is List) {
          claimedQuests.addAll(List<String>.from(data['claimedQuests'] as List));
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
        'selectedShooter': selectedShooter.name,
        'unlockedShooters': unlockedShooters.toList(),
        'selectedTheme': selectedTheme.name,
        'unlockedThemes': unlockedThemes.toList(),
        'selectedMusic': selectedMusic.name,
        'unlockedMusics': unlockedMusics.toList(),
        'lastDailyDay': _lastDailyDay,
        'lastWeeklyWeek': _lastWeeklyWeek,
        'lastMonthlyMonth': _lastMonthlyMonth,
        'highScores': highScores.map((k, v) => MapEntry(k.toString(), v)),
        'levelStars': levelStars.map((k, v) => MapEntry(k.toString(), v)),
        'questMetrics': questMetrics,
        'claimedQuests': claimedQuests.toList(),
      };
      await _backend.writeString('zuma_player_profile', jsonEncode(data));
    } catch (_) {}
  }

  Future<void> recordLevelComplete(int levelIndex, int score, int coinsEarned) async {
    _checkQuestPeriods();
    coins += coinsEarned;
    final currentHigh = highScores[levelIndex] ?? 0;
    if (score > currentHigh) {
      highScores[levelIndex] = score;
    }

    int stars = 1;
    if (score >= 10000) {
      stars = 3;
    } else if (score >= 5000) {
      stars = 2;
    }
    if ((levelStars[levelIndex] ?? 0) < stars) {
      levelStars[levelIndex] = stars;
    }

    if (levelIndex < 10 && unlockedLevel <= levelIndex) {
      unlockedLevel = levelIndex + 1;
    }

    // Quest metric increments
    incrementMetric('w_levels', 1);
    incrementMetric('m_levels', 1);
    incrementMetric('m_score', score);

    await save();
  }

  void incrementMetric(String keyPrefix, int amount) {
    _checkQuestPeriods();
    for (final period in ['d_', 'w_', 'm_']) {
      final k = '$period${keyPrefix.replaceAll(RegExp(r'^[dwm]_'), '')}';
      questMetrics[k] = (questMetrics[k] ?? 0) + amount;
    }
    save();
  }

  int getMetricForQuest(QuestDef q) {
    _checkQuestPeriods();
    final String pPrefix = q.period == QuestPeriod.daily
        ? 'd_'
        : q.period == QuestPeriod.weekly
            ? 'w_'
            : 'm_';
    final key = '$pPrefix${q.metricKey}';
    return questMetrics[key] ?? 0;
  }

  bool isQuestClaimed(String questId) {
    return claimedQuests.contains(questId);
  }

  bool claimQuest(QuestDef q) {
    if (isQuestClaimed(q.id)) return false;
    final int cur = getMetricForQuest(q);
    if (cur < q.targetCount) return false;

    claimedQuests.add(q.id);
    coins += q.rewardCoins;
    save();
    return true;
  }

  bool buyShooter(ShooterSkin skin) {
    if (unlockedShooters.contains(skin.name)) {
      selectedShooter = skin;
      save();
      return true;
    }
    if (coins >= skin.price) {
      coins -= skin.price;
      unlockedShooters.add(skin.name);
      selectedShooter = skin;
      save();
      return true;
    }
    return false;
  }

  void selectShooter(ShooterSkin skin) {
    if (unlockedShooters.contains(skin.name)) {
      selectedShooter = skin;
      save();
    }
  }

  bool buyTheme(TempleTheme theme) {
    if (unlockedThemes.contains(theme.name)) {
      selectedTheme = theme;
      save();
      return true;
    }
    if (coins >= theme.price) {
      coins -= theme.price;
      unlockedThemes.add(theme.name);
      selectedTheme = theme;
      save();
      return true;
    }
    return false;
  }

  void selectTheme(TempleTheme theme) {
    if (unlockedThemes.contains(theme.name)) {
      selectedTheme = theme;
      save();
    }
  }

  bool buyMusic(MusicTheme music) {
    if (unlockedMusics.contains(music.name)) {
      selectedMusic = music;
      save();
      return true;
    }
    if (coins >= music.price) {
      coins -= music.price;
      unlockedMusics.add(music.name);
      selectedMusic = music;
      save();
      return true;
    }
    return false;
  }

  void selectMusic(MusicTheme music) {
    if (unlockedMusics.contains(music.name)) {
      selectedMusic = music;
      save();
    }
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
