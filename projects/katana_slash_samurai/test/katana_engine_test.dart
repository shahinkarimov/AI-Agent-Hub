import 'package:flutter_test/flutter_test.dart';
import 'package:katana_slash_samurai/core/audio/wav_synthesizer.dart';
import 'package:katana_slash_samurai/core/storage/save_manager.dart';
import 'package:katana_slash_samurai/game/engine/katana_engine.dart';
import 'package:katana_slash_samurai/game/models/fruit_entity.dart';
import 'package:katana_slash_samurai/game/models/game_types.dart';
import 'package:katana_slash_samurai/game/models/shop_and_quests.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Katana Slash - Models & Configs', () {
    test('All fruit configs are defined with valid properties', () {
      expect(FruitConfig.all.length, equals(12));
      for (final type in FruitType.values) {
        final cfg = FruitConfig.all[type];
        expect(cfg, isNotNull);
        expect(cfg!.radius, greaterThan(0));
        expect(cfg.nameAz.isNotEmpty, isTrue);
      }
    });

    test('Blade configs and Dojo configs are properly configured', () {
      expect(BladeConfig.all.length, equals(5));
      expect(DojoConfig.all.length, equals(5));
      expect(BladeConfig.all[BladeSkin.classicSteel]!.price, equals(0));
      expect(DojoConfig.all[DojoTheme.classicWood]!.price, equals(0));
    });

    test('Shop and quests data has daily, weekly, and monthly quests', () {
      final daily = ShopAndQuestsData.quests.where((q) => q.period == QuestPeriod.daily);
      final weekly = ShopAndQuestsData.quests.where((q) => q.period == QuestPeriod.weekly);
      final monthly = ShopAndQuestsData.quests.where((q) => q.period == QuestPeriod.monthly);

      expect(daily.length, greaterThanOrEqualTo(3));
      expect(weekly.length, greaterThanOrEqualTo(3));
      expect(monthly.length, greaterThanOrEqualTo(3));
    });
  });

  group('Katana Slash - Slicing Physics Math', () {
    test('Line-to-circle intersection accurately detects slice', () {
      final fruit = Fruit(
        id: 1,
        type: FruitType.watermelon,
        position: const Offset(200, 200),
        velocity: const Offset(0, -100),
        radius: 40.0,
      );

      // 1. Line cutting straight through center
      final bool directCut = fruit.checkBladeSlice(const Offset(100, 200), const Offset(300, 200));
      expect(directCut, isTrue);

      // 2. Line far away
      final bool missedCut = fruit.checkBladeSlice(const Offset(100, 300), const Offset(300, 300));
      expect(missedCut, isFalse);

      // 3. Diagonal slice grazing fruit edge
      final bool grazeCut = fruit.checkBladeSlice(const Offset(170, 170), const Offset(230, 230));
      expect(grazeCut, isTrue);
    });

    test('HalfFruit physics splits with opposite rotational directions', () {
      final half1 = HalfFruit(
        type: FruitType.orange,
        position: const Offset(100, 100),
        velocity: const Offset(50, -150),
        sliceAngle: 0.5,
        isLeftHalf: true,
        radius: 35.0,
        rotation: 0.0,
        rotationSpeed: -5.0,
      );

      final half2 = HalfFruit(
        type: FruitType.orange,
        position: const Offset(100, 100),
        velocity: const Offset(-50, -150),
        sliceAngle: 0.5,
        isLeftHalf: false,
        radius: 35.0,
        rotation: 0.0,
        rotationSpeed: 5.0,
      );

      half1.update(0.1, 800.0, 1.0);
      half2.update(0.1, 800.0, 1.0);

      expect(half1.rotation, lessThan(0.0));
      expect(half2.rotation, greaterThan(0.0));
      expect(half1.position.dy, greaterThan(100 - 15));
    });
  });

  group('Katana Slash - Engine & Game Modes', () {
    test('Classic mode starts with 3 lives and triggers game over on bomb slice', () {
      final engine = KatanaEngine(mode: GameMode.classic);
      expect(engine.lives, equals(3));
      expect(engine.isGameOver, isFalse);

      final bomb = Fruit(
        id: 99,
        type: FruitType.bomb,
        position: const Offset(150, 150),
        velocity: const Offset(0, 0),
        radius: 35.0,
      );
      engine.fruits.add(bomb);

      // Slice the bomb
      engine.onPointerDown(const Offset(100, 150));
      engine.onPointerMove(const Offset(200, 150));
      engine.onPointerUp();

      expect(engine.isGameOver, isTrue);
    });

    test('Zen mode starts with 90s, no lives lost on miss', () {
      final engine = KatanaEngine(mode: GameMode.zen);
      expect(engine.timeRemaining, equals(90.0));

      final fruit = Fruit(
        id: 10,
        type: FruitType.kiwi,
        position: const Offset(100, 700), // offscreen below
        velocity: const Offset(0, 100),
        radius: 30.0,
      );
      engine.fruits.add(fruit);

      engine.update(0.1);
      // Zen mode should NOT lose lives on drop
      expect(engine.isGameOver, isFalse);
    });

    test('Arcade mode activates Freeze and Frenzy buffs on banana cuts', () {
      final engine = KatanaEngine(mode: GameMode.arcade);
      expect(engine.timeRemaining, equals(60.0));

      final freezeBanana = Fruit(
        id: 55,
        type: FruitType.freezeBanana,
        position: const Offset(100, 100),
        velocity: const Offset(0, 0),
        radius: 40.0,
      );
      engine.fruits.add(freezeBanana);

      engine.onPointerDown(const Offset(50, 100));
      engine.onPointerMove(const Offset(150, 100));
      engine.onPointerUp();

      expect(engine.freezeTimer, greaterThan(0));
      expect(engine.isFrozen, isTrue);
      expect(engine.timeDilation, lessThan(1.0));
    });

    test('Combo detection awards extra bonus points for >= 3 cuts in single stroke', () {
      final engine = KatanaEngine(mode: GameMode.zen);
      final f1 = Fruit(id: 1, type: FruitType.orange, position: const Offset(100, 200), velocity: Offset.zero, radius: 30);
      final f2 = Fruit(id: 2, type: FruitType.kiwi, position: const Offset(150, 200), velocity: Offset.zero, radius: 30);
      final f3 = Fruit(id: 3, type: FruitType.strawberry, position: const Offset(200, 200), velocity: Offset.zero, radius: 30);

      engine.fruits.addAll([f1, f2, f3]);

      engine.onPointerDown(const Offset(50, 200));
      engine.onPointerMove(const Offset(250, 200));
      engine.onPointerUp();

      expect(engine.fruitsSlicedTotal, equals(3));
      // Base points + Combo bonus (3 * 10 = 30)
      expect(engine.score, greaterThanOrEqualTo(30));
    });
  });

  group('Katana Slash - Audio & Save', () {
    test('WAV Synthesizer generates valid RIFF PCM WAV headers', () {
      final slashWav = WavSynthesizer.generateSlash();
      final splatWav = WavSynthesizer.generateSplat();
      final comboWav = WavSynthesizer.generateCombo();
      final musicWav = WavSynthesizer.generateMusicTheme(1);

      expect(slashWav.length, greaterThan(44));
      expect(splatWav.length, greaterThan(44));
      expect(comboWav.length, greaterThan(44));
      expect(musicWav.length, greaterThan(44));

      // Check 'RIFF' header
      expect(String.fromCharCodes(slashWav.sublist(0, 4)), equals('RIFF'));
      expect(String.fromCharCodes(slashWav.sublist(8, 12)), equals('WAVE'));
    });

    test('SaveManager manages coins, unlocking blades, and quest rewards', () async {
      final save = SaveManager.instance;
      await save.init();

      save.coins = 500;
      save.addCoins(200);
      expect(save.coins, equals(700));

      final bool spent = save.spendCoins(300);
      expect(spent, isTrue);
      expect(save.coins, equals(400));

      save.recordFruitCut(50);
      expect(save.getQuestProgress('d_slice_50'), greaterThanOrEqualTo(50));
    });
  });
}
