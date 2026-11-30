import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/audio/sound_manager.dart';
import '../../core/storage/save_manager.dart';
import '../models/fruit_entity.dart';
import '../models/game_types.dart';

class KatanaEngine extends ChangeNotifier {
  final GameMode mode;
  Size screenSize = const Size(800, 600);

  int score = 0;
  int lives = 3;
  double timeRemaining = 90.0;
  bool isGameOver = false;
  bool isPaused = false;
  int fruitsSlicedTotal = 0;
  int maxComboThisGame = 0;

  // Active Arcade Buffs
  double freezeTimer = 0.0;
  double frenzyTimer = 0.0;
  double doubleTimer = 0.0;

  // Entities
  final List<Fruit> fruits = [];
  final List<HalfFruit> halfFruits = [];
  final List<JuiceSplashParticle> particles = [];
  final List<JuiceStain> stains = [];
  final List<BladePoint> bladeTrail = [];
  final List<FloatingScore> floatingScores = [];

  // Spawner and Wave Management
  double _spawnTimer = 0.0;
  double _nextSpawnInterval = 1.8;
  int _fruitIdCounter = 0;
  final math.Random _rng = math.Random();

  // Current Stroke Combo Tracking
  int _currentStrokeSlices = 0;
  Offset? _lastTouchPos;
  double animationTime = 0.0;

  KatanaEngine({required this.mode}) {
    if (mode == GameMode.zen) {
      timeRemaining = 90.0;
      lives = 1;
    } else if (mode == GameMode.arcade) {
      timeRemaining = 60.0;
      lives = 1;
    } else {
      // Classic
      lives = 3;
      timeRemaining = 0.0;
    }
  }

  bool get isFrozen => freezeTimer > 0;
  bool get isFrenzy => frenzyTimer > 0;
  bool get isDouble => doubleTimer > 0;
  double get timeDilation => isFrozen ? 0.35 : 1.0;

  void updateScreenSize(Size size) {
    if (size.width > 0 && size.height > 0) {
      screenSize = size;
    }
  }

  void update(double dt) {
    if (isGameOver || isPaused) return;

    animationTime += dt;

    // 1. Timers
    if (mode == GameMode.zen || mode == GameMode.arcade) {
      timeRemaining -= dt;
      if (timeRemaining <= 0) {
        timeRemaining = 0;
        _triggerGameOver();
        return;
      }
    }

    if (freezeTimer > 0) {
      freezeTimer -= dt;
      if (freezeTimer <= 0) freezeTimer = 0;
    }

    if (frenzyTimer > 0) {
      frenzyTimer -= dt;
      if (frenzyTimer <= 0) frenzyTimer = 0;
    }

    if (doubleTimer > 0) {
      doubleTimer -= dt;
      if (doubleTimer <= 0) doubleTimer = 0;
    }

    // 2. Fruit Spawning
    _spawnTimer += dt;
    final double currentInterval = isFrenzy ? 0.45 : _nextSpawnInterval;
    if (_spawnTimer >= currentInterval) {
      _spawnTimer = 0.0;
      _nextSpawnInterval = 1.4 + _rng.nextDouble() * 1.0;
      _spawnWave();
    }

    // 3. Update Whole Fruits
    const double gravity = 880.0;
    for (int i = fruits.length - 1; i >= 0; i--) {
      final f = fruits[i];
      f.update(dt, gravity, timeDilation);

      // Check if dropped offscreen
      if (f.position.dy > screenSize.height + 70 && f.velocity.dy > 0) {
        if (!f.isBomb && mode == GameMode.classic) {
          // Missed fruit in Classic mode loses a life!
          lives--;
          SoundManager.instance.playSfx('gameover');
          floatingScores.add(FloatingScore(
            position: Offset(f.position.dx.clamp(40.0, screenSize.width - 40.0), screenSize.height - 60),
            text: 'QAÇDI! ✗',
            color: const Color(0xFFFF1744),
            fontSize: 22.0,
          ));

          if (lives <= 0) {
            lives = 0;
            _triggerGameOver();
          }
        }
        fruits.removeAt(i);
      }
    }

    // 4. Update Half Fruits
    for (int i = halfFruits.length - 1; i >= 0; i--) {
      final half = halfFruits[i];
      half.update(dt, gravity, timeDilation);
      if (half.isDead) {
        halfFruits.removeAt(i);
      }
    }

    // 5. Update Particles
    for (int i = particles.length - 1; i >= 0; i--) {
      final p = particles[i];
      p.update(dt, gravity);
      if (p.isDead) {
        particles.removeAt(i);
      }
    }

    // 6. Update Wall Stains
    for (int i = stains.length - 1; i >= 0; i--) {
      final s = stains[i];
      s.update(dt);
      if (s.isDead) {
        stains.removeAt(i);
      }
    }

    // 7. Update Floating Scores
    for (int i = floatingScores.length - 1; i >= 0; i--) {
      final score = floatingScores[i];
      score.update(dt);
      if (score.isDead) {
        floatingScores.removeAt(i);
      }
    }

    // 8. Clean old blade trail points
    final now = DateTime.now();
    bladeTrail.removeWhere((p) => now.difference(p.timestamp).inMilliseconds > 250);

    notifyListeners();
  }

  void _spawnWave() {
    int waveCount = 1 + _rng.nextInt(3);
    if (isFrenzy) {
      waveCount = 2 + _rng.nextInt(3);
    }

    for (int i = 0; i < waveCount; i++) {
      _spawnSingleFruit();
    }
  }

  void _spawnSingleFruit() {
    final FruitType type = _pickRandomFruitType();
    final cfg = FruitConfig.all[type]!;

    final double startX = screenSize.width * (0.15 + 0.7 * _rng.nextDouble());
    final double startY = screenSize.height + 40;

    // Velocity directed upwards and towards center
    final double targetX = screenSize.width * (0.3 + 0.4 * _rng.nextDouble());
    final double timeToApex = 1.1 + _rng.nextDouble() * 0.4;
    final double vx = (targetX - startX) / timeToApex;
    final double vy = -(760.0 + _rng.nextDouble() * 220.0);

    final double rotSpeed = (_rng.nextDouble() * 6.0 - 3.0);

    final fruit = Fruit(
      id: _fruitIdCounter++,
      type: type,
      position: Offset(startX, startY),
      velocity: Offset(vx, vy),
      radius: cfg.radius,
      rotationSpeed: rotSpeed,
    );

    fruits.add(fruit);
  }

  FruitType _pickRandomFruitType() {
    final double roll = _rng.nextDouble();

    // Bombs check
    if (mode == GameMode.classic && roll < 0.16) {
      return FruitType.bomb;
    }
    if (mode == GameMode.arcade && roll < 0.14) {
      return FruitType.bomb;
    }

    // Arcade Special Bananas
    if (mode == GameMode.arcade && roll > 0.85) {
      final double bananaRoll = _rng.nextDouble();
      if (bananaRoll < 0.33) {
        return FruitType.freezeBanana;
      } else if (bananaRoll < 0.66) {
        return FruitType.frenzyBanana;
      } else {
        return FruitType.doubleBanana;
      }
    }

    // Standard Colorful Fruits
    const standard = [
      FruitType.watermelon,
      FruitType.orange,
      FruitType.strawberry,
      FruitType.kiwi,
      FruitType.pineapple,
      FruitType.coconut,
      FruitType.dragonFruit,
      FruitType.starfruit,
    ];
    return standard[_rng.nextInt(standard.length)];
  }

  // ==========================================
  // KATANA SWIPE GESTURES
  // ==========================================
  void onPointerDown(Offset pos) {
    if (isGameOver || isPaused) return;
    _currentStrokeSlices = 0;
    _lastTouchPos = pos;
    bladeTrail.add(BladePoint(pos, DateTime.now()));
    SoundManager.instance.playSfx('slash');
  }

  void onPointerMove(Offset pos) {
    if (isGameOver || isPaused) return;

    bladeTrail.add(BladePoint(pos, DateTime.now()));

    if (_lastTouchPos != null) {
      _checkSliceSegment(_lastTouchPos!, pos);
    }
    _lastTouchPos = pos;
  }

  void onPointerUp() {
    if (isGameOver || isPaused) return;

    // Check if stroke resulted in a Combo (>= 3 fruits in single slash!)
    if (_currentStrokeSlices >= 3) {
      final int comboBonus = _currentStrokeSlices * 10;
      score += comboBonus;
      SaveManager.instance.recordCombo(_currentStrokeSlices);

      if (_currentStrokeSlices > maxComboThisGame) {
        maxComboThisGame = _currentStrokeSlices;
      }

      SoundManager.instance.playSfx('combo');

      if (_lastTouchPos != null) {
        floatingScores.add(FloatingScore(
          position: _lastTouchPos!,
          text: 'KOMBO x$_currentStrokeSlices! +$comboBonus',
          color: const Color(0xFFFFD600),
          fontSize: 32.0,
        ));
      }
    }

    _currentStrokeSlices = 0;
    _lastTouchPos = null;
  }

  void _checkSliceSegment(Offset p1, Offset p2) {
    final double sliceAngle = math.atan2(p2.dy - p1.dy, p2.dx - p1.dx);

    for (int i = fruits.length - 1; i >= 0; i--) {
      final fruit = fruits[i];
      if (fruit.checkBladeSlice(p1, p2)) {
        fruit.isSliced = true;
        fruits.removeAt(i);
        _handleFruitSliced(fruit, sliceAngle);
      }
    }
  }

  void _handleFruitSliced(Fruit fruit, double sliceAngle) {
    final cfg = fruit.config;

    // If Bomb is sliced!
    if (fruit.isBomb) {
      SoundManager.instance.playSfx('bomb_explode');
      _createJuiceBurst(fruit.position, const Color(0xFFFF3D00), count: 35);

      if (mode == GameMode.classic) {
        // Boom! Instant game over in Classic
        _triggerGameOver();
      } else {
        // Arcade mode: -10 points penalty
        score = math.max(0, score - 10);
        floatingScores.add(FloatingScore(
          position: fruit.position,
          text: 'BOMBA! -10',
          color: const Color(0xFFFF3D00),
          fontSize: 30.0,
        ));
      }
      return;
    }

    // Normal or Special Fruit Cut!
    _currentStrokeSlices++;
    fruitsSlicedTotal++;
    SaveManager.instance.recordFruitCut(1);

    // Audio SFX
    SoundManager.instance.playSfx('splat');

    // Calculate Points
    int pts = cfg.points;
    if (isDouble) pts *= 2;
    score += pts;

    // Floating Score Label
    floatingScores.add(FloatingScore(
      position: fruit.position,
      text: '+$pts',
      color: cfg.juiceColor,
      fontSize: 26.0,
    ));

    // Special Banana Buff Triggers
    if (fruit.type == FruitType.freezeBanana) {
      freezeTimer = 5.0;
      SoundManager.instance.playSfx('freeze');
      floatingScores.add(FloatingScore(
        position: fruit.position - const Offset(0, 35),
        text: 'BUZ DONDU! ❄',
        color: const Color(0xFF00E5FF),
        fontSize: 30.0,
      ));
    } else if (fruit.type == FruitType.frenzyBanana) {
      frenzyTimer = 5.0;
      SoundManager.instance.playSfx('frenzy');
      floatingScores.add(FloatingScore(
        position: fruit.position - const Offset(0, 35),
        text: 'FRENZİ FIRTINASI! 🔥',
        color: const Color(0xFFFF3D00),
        fontSize: 30.0,
      ));
    } else if (fruit.type == FruitType.doubleBanana) {
      doubleTimer = 6.0;
      SoundManager.instance.playSfx('double');
      floatingScores.add(FloatingScore(
        position: fruit.position - const Offset(0, 35),
        text: '2X İKİQAT XAL! ⚡',
        color: const Color(0xFFFFD600),
        fontSize: 30.0,
      ));
    }

    // Create 2 Half Fruits with impulse perpendicular to slice
    final double normalX = -math.sin(sliceAngle);
    final double normalY = math.cos(sliceAngle);
    const double impulse = 220.0;

    // Half 1 (Positive normal)
    halfFruits.add(HalfFruit(
      type: fruit.type,
      position: fruit.position,
      velocity: fruit.velocity + Offset(normalX * impulse, normalY * impulse),
      sliceAngle: sliceAngle,
      isLeftHalf: true,
      radius: fruit.radius,
      rotation: fruit.rotation,
      rotationSpeed: -4.5 - _rng.nextDouble() * 3.0,
    ));

    // Half 2 (Negative normal)
    halfFruits.add(HalfFruit(
      type: fruit.type,
      position: fruit.position,
      velocity: fruit.velocity - Offset(normalX * impulse, normalY * impulse),
      sliceAngle: sliceAngle,
      isLeftHalf: false,
      radius: fruit.radius,
      rotation: fruit.rotation,
      rotationSpeed: 4.5 + _rng.nextDouble() * 3.0,
    ));

    // Create Juice Burst Particles
    _createJuiceBurst(fruit.position, cfg.juiceColor, count: 20);

    // Stamp a Juice Stain on wall
    _addJuiceStain(fruit.position, cfg.juiceColor);
  }

  void _createJuiceBurst(Offset pos, Color color, {int count = 20}) {
    for (int i = 0; i < count; i++) {
      final double ang = _rng.nextDouble() * math.pi * 2;
      final double spd = 120.0 + _rng.nextDouble() * 260.0;
      particles.add(JuiceSplashParticle(
        position: pos,
        velocity: Offset(math.cos(ang) * spd, math.sin(ang) * spd),
        color: color,
        size: 2.5 + _rng.nextDouble() * 4.5,
        maxLife: 0.35 + _rng.nextDouble() * 0.3,
      ));
    }
  }

  void _addJuiceStain(Offset pos, Color color) {
    if (stains.length > 12) {
      stains.removeAt(0); // keep max 12 stains for fluid performance
    }
    final List<Offset> drips = [];
    for (int i = 0; i < 3; i++) {
      drips.add(Offset(
        (_rng.nextDouble() * 20 - 10),
        (_rng.nextDouble() * 15 + 5),
      ));
    }
    stains.add(JuiceStain(
      position: pos,
      color: color,
      radius: 22.0 + _rng.nextDouble() * 20.0,
      dripOffsets: drips,
    ));
  }

  void _triggerGameOver() {
    if (isGameOver) return;
    isGameOver = true;

    // Record score & earn coins
    SaveManager.instance.recordScore(mode, score);
    final int earnedCoins = math.max(10, (score * 0.25).round());
    SaveManager.instance.addCoins(earnedCoins);

    SoundManager.instance.playSfx(score > 50 ? 'win' : 'gameover');
    notifyListeners();
  }

  void restart() {
    score = 0;
    isGameOver = false;
    isPaused = false;
    fruitsSlicedTotal = 0;
    maxComboThisGame = 0;
    freezeTimer = 0.0;
    frenzyTimer = 0.0;
    doubleTimer = 0.0;

    fruits.clear();
    halfFruits.clear();
    particles.clear();
    stains.clear();
    bladeTrail.clear();
    floatingScores.clear();

    if (mode == GameMode.zen) {
      timeRemaining = 90.0;
      lives = 1;
    } else if (mode == GameMode.arcade) {
      timeRemaining = 60.0;
      lives = 1;
    } else {
      lives = 3;
      timeRemaining = 0.0;
    }

    notifyListeners();
  }

  void togglePause() {
    isPaused = !isPaused;
    notifyListeners();
  }
}
