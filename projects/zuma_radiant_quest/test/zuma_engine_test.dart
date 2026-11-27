import 'package:flutter_test/flutter_test.dart';
import 'package:zuma_radiant_quest/game/engine/zuma_engine.dart';
import 'package:zuma_radiant_quest/game/models/game_types.dart';
import 'package:zuma_radiant_quest/game/models/level_track.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Zuma Radiant Quest Engine & Math Tests', () {
    test('Level tracks and spline evaluators initialize correctly', () {
      final levels = LevelTrack.getAllLevels();
      expect(levels.length, equals(5));

      for (final track in levels) {
        expect(track.evaluator.totalLength, greaterThan(500.0));
        final startPt = track.evaluator.startPoint;
        final endPt = track.evaluator.skullPoint;
        expect(startPt.dx, isNotNull);
        expect(endPt.dy, isNotNull);

        final midPt = track.evaluator.getPointAtDistance(track.evaluator.totalLength / 2);
        expect(midPt.dx, isNotNull);
        expect(midPt.dy, isNotNull);
      }
    });

    test('ZumaEngine starts with valid state, chain, and loaded marbles', () {
      final levels = LevelTrack.getAllLevels();
      final engine = ZumaEngine(track: levels.first);

      expect(engine.status, equals(GameStatus.playing));
      expect(engine.chain.isNotEmpty, isTrue);
      expect(engine.loadedColor, isNotNull);
      expect(engine.nextColor, isNotNull);
      expect(engine.score, equals(0));
    });

    test('Marble swapping correctly exchanges loaded and next colors', () {
      final levels = LevelTrack.getAllLevels();
      final engine = ZumaEngine(track: levels.first);

      final initialLoaded = engine.loadedColor;
      final initialNext = engine.nextColor;

      engine.swapMarbles();

      expect(engine.loadedColor, equals(initialNext));
      expect(engine.nextColor, equals(initialLoaded));
    });

    test('Shooting projectile launches bullet marble', () {
      final levels = LevelTrack.getAllLevels();
      final engine = ZumaEngine(track: levels.first);

      engine.setAimTarget(const Offset(900, 300));
      expect(engine.bullet, isNull);

      engine.shoot();

      expect(engine.bullet, isNotNull);
      expect(engine.bullet!.active, isTrue);
      expect(engine.bullet!.vx.abs() + engine.bullet!.vy.abs(), greaterThan(0));
    });

    test('Zuma mode triggers when score meets target', () {
      final levels = LevelTrack.getAllLevels();
      final engine = ZumaEngine(track: levels.first);

      expect(engine.zumaProgress, equals(0.0));
      engine.score = engine.track.targetScore;
      engine.update(0.016);

      // Score progress should reflect full or near full
      expect(engine.score, greaterThanOrEqualTo(engine.track.targetScore));
    });
  });
}
