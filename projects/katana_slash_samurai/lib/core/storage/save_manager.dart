import 'dart:convert';
import '../../game/models/game_types.dart';
import '../../game/models/shop_and_quests.dart';
import 'save_stub.dart' if (dart.library.io) 'save_io.dart';

class SaveManager {
  SaveManager._();
  static final SaveManager instance = SaveManager._();

  late final StorageBackend _backend;
  bool _initialized = false;

  int coins = 250; // Starter coins for new samurai
  final Map<GameMode, int> highScores = {
    GameMode.classic: 0,
    GameMode.zen: 0,
    GameMode.arcade: 0,
  };

  bool sfxEnabled = true;
  bool bgmEnabled = true;

  // Customization & Shop
  BladeSkin selectedBlade = BladeSkin.classicSteel;
  final Set<String> unlockedBlades = {'classicSteel'};

  DojoTheme selectedDojo = DojoTheme.classicWood;
  final Set<String> unlockedDojos = {'classicWood'};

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
      final raw = await _backend.readString('katana_player_profile');
      if (raw != null && raw.isNotEmpty) {
        final Map<String, dynamic> data = jsonDecode(raw) as Map<String, dynamic>;
        coins = (data['coins'] as num?)?.toInt() ?? 250;
        sfxEnabled = data['sfxEnabled'] as bool? ?? true;
        bgmEnabled = data['bgmEnabled'] as bool? ?? true;

        _lastDailyDay = (data['lastDailyDay'] as num?)?.toInt() ?? -1;
        _lastWeeklyWeek = (data['lastWeeklyWeek'] as num?)?.toInt() ?? -1;
        _lastMonthlyMonth = (data['lastMonthlyMonth'] as num?)?.toInt() ?? -1;

        // Customization
        final sBlade = data['selectedBlade'] as String?;
        if (sBlade != null) {
          selectedBlade = BladeSkin.values.firstWhere(
            (e) => e.name == sBlade,
            orElse: () => BladeSkin.classicSteel,
          );
        }

        final sDojo = data['selectedDojo'] as String?;
        if (sDojo != null) {
          selectedDojo = DojoTheme.values.firstWhere(
            (e) => e.name == sDojo,
            orElse: () => DojoTheme.classicWood,
          );
        }

        if (data['unlockedBlades'] is List) {
          unlockedBlades.addAll(List<String>.from(data['unlockedBlades'] as List));
        }
        if (data['unlockedDojos'] is List) {
          unlockedDojos.addAll(List<String>.from(data['unlockedDojos'] as List));
        }

        if (data['highScores'] is Map) {
          final map = data['highScores'] as Map;
          map.forEach((k, v) {
            final mode = GameMode.values.firstWhere(
              (e) => e.name == k.toString(),
              orElse: () => GameMode.classic,
            );
            final val = int.tryParse(v.toString());
            if (val != null) {
              highScores[mode] = val;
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
      final Map<String, dynamic> data = {
        'coins': coins,
        'sfxEnabled': sfxEnabled,
        'bgmEnabled': bgmEnabled,
        'selectedBlade': selectedBlade.name,
        'selectedDojo': selectedDojo.name,
        'unlockedBlades': unlockedBlades.toList(),
        'unlockedDojos': unlockedDojos.toList(),
        'highScores': highScores.map((k, v) => MapEntry(k.name, v)),
        'questMetrics': questMetrics,
        'claimedQuests': claimedQuests.toList(),
        'lastDailyDay': _lastDailyDay,
        'lastWeeklyWeek': _lastWeeklyWeek,
        'lastMonthlyMonth': _lastMonthlyMonth,
      };
      await _backend.writeString('katana_player_profile', jsonEncode(data));
    } catch (_) {}
  }

  void addCoins(int amount) {
    if (amount <= 0) return;
    coins += amount;
    save();
  }

  bool spendCoins(int amount) {
    if (amount <= 0 || coins < amount) return false;
    coins -= amount;
    save();
    return true;
  }

  bool unlockBlade(BladeSkin skin) {
    final cfg = BladeConfig.all[skin]!;
    if (unlockedBlades.contains(skin.name)) return true;
    if (spendCoins(cfg.price)) {
      unlockedBlades.add(skin.name);
      selectedBlade = skin;
      save();
      return true;
    }
    return false;
  }

  void selectBlade(BladeSkin skin) {
    if (unlockedBlades.contains(skin.name)) {
      selectedBlade = skin;
      save();
    }
  }

  bool unlockDojo(DojoTheme theme) {
    final cfg = DojoConfig.all[theme]!;
    if (unlockedDojos.contains(theme.name)) return true;
    if (spendCoins(cfg.price)) {
      unlockedDojos.add(theme.name);
      selectedDojo = theme;
      save();
      return true;
    }
    return false;
  }

  void selectDojo(DojoTheme theme) {
    if (unlockedDojos.contains(theme.name)) {
      selectedDojo = theme;
      save();
    }
  }

  void recordScore(GameMode mode, int score) {
    final current = highScores[mode] ?? 0;
    if (score > current) {
      highScores[mode] = score;
    }
    // Update score based quests
    if (mode == GameMode.zen && score >= 100) {
      incrementQuestMetric('d_zen_100', 1);
    }
    if (mode == GameMode.arcade && score >= 250) {
      incrementQuestMetric('w_arcade_250', 1);
    }
    if (mode == GameMode.classic && score >= 150) {
      incrementQuestMetric('w_classic_150', 1);
    }
    if (score >= 400) {
      incrementQuestMetric('m_master_score', 1);
    }
    save();
  }

  void recordFruitCut(int count) {
    incrementQuestMetric('d_slice_50', count);
    incrementQuestMetric('w_slice_500', count);
    incrementQuestMetric('m_slice_2000', count);
    save();
  }

  void recordCombo(int comboCount) {
    if (comboCount >= 3) {
      incrementQuestMetric('d_combo_5', 1);
      incrementQuestMetric('m_combo_50', 1);
      save();
    }
  }

  void incrementQuestMetric(String questId, int amount) {
    _checkQuestPeriods();
    final current = questMetrics[questId] ?? 0;
    questMetrics[questId] = current + amount;
  }

  int getQuestProgress(String questId) {
    _checkQuestPeriods();
    return questMetrics[questId] ?? 0;
  }

  bool isQuestClaimed(String questId) {
    return claimedQuests.contains(questId);
  }

  bool claimQuest(QuestItem quest) {
    _checkQuestPeriods();
    if (isQuestClaimed(quest.id)) return false;
    final progress = getQuestProgress(quest.id);
    if (progress >= quest.targetValue) {
      claimedQuests.add(quest.id);
      coins += quest.rewardCoins;
      save();
      return true;
    }
    return false;
  }
}
