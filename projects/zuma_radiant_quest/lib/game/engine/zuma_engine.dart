import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/audio/sound_manager.dart';
import '../../core/storage/save_manager.dart';
import '../models/game_types.dart';
import '../models/level_track.dart';
import '../models/marble_entity.dart';

class ZumaEngine {
  final LevelTrack track;
  final SoundManager _audio = SoundManager.instance;
  final math.Random _rng = math.Random();

  GameStatus status = GameStatus.ready;

  // Marbles on track, ordered from front (closest to skull, highest distance)
  // to rear (closest to spawn, lowest distance).
  final List<Marble> chain = [];
  int _nextMarbleId = 1;

  // Shooter state
  late MarbleColor loadedColor;
  late MarbleColor nextColor;
  double frogAngle = 0.0;
  BulletMarble? bullet;

  // Stats & Progress
  int score = 0;
  int coinsEarned = 0;
  int comboCount = 0;
  double zumaProgress = 0.0; // 0.0 to 1.0
  bool zumaModeAnnounced = false;

  // Power-up active timers
  double reverseTimer = 0.0;
  double slowTimer = 0.0;
  double accuracyTimer = 0.0;

  // Effects & Collectibles
  final List<Particle> particles = [];
  final List<FloatingText> floatingTexts = [];
  final List<BonusCoin> bonusCoins = [];
  double _coinSpawnTimer = 4.0;

  // Spawning control
  int _marblesRemainingToSpawn = 0;
  double _spawnCooldown = 0.0;
  double _dangerSoundTimer = 0.0;

  // Rollback state tracking
  bool _isRollingBack = false;

  ZumaEngine({required this.track}) {
    init();
  }

  void init() {
    chain.clear();
    particles.clear();
    floatingTexts.clear();
    bonusCoins.clear();
    bullet = null;

    score = 0;
    coinsEarned = 0;
    comboCount = 0;
    zumaProgress = 0.0;
    zumaModeAnnounced = false;

    reverseTimer = 0.0;
    slowTimer = 0.0;
    accuracyTimer = 0.0;
    _isRollingBack = false;

    _marblesRemainingToSpawn = track.initialMarblesCount;
    _spawnCooldown = 0.0;
    _dangerSoundTimer = 0.0;

    for (final spot in track.coinSpots) {
      bonusCoins.add(BonusCoin(position: spot));
    }

    loadedColor = _pickRandomAvailableColor();
    nextColor = _pickRandomAvailableColor();

    // Pre-populate initial chain portion
    _spawnInitialChain();

    status = GameStatus.playing;
  }

  MarbleColor _pickRandomAvailableColor() {
    // If chain has marbles, prioritize colors currently in play
    if (chain.isNotEmpty && _rng.nextDouble() < 0.8) {
      final existingColors = chain.map((m) => m.color).toSet().toList();
      if (existingColors.isNotEmpty) {
        return existingColors[_rng.nextInt(existingColors.length)];
      }
    }
    return track.availableColors[_rng.nextInt(track.availableColors.length)];
  }

  PowerUpType _pickRandomPowerUp() {
    final double roll = _rng.nextDouble();
    if (roll < 0.06) return PowerUpType.bomb;
    if (roll < 0.12) return PowerUpType.reverse;
    if (roll < 0.17) return PowerUpType.slow;
    if (roll < 0.22) return PowerUpType.accuracy;
    return PowerUpType.none;
  }

  void _spawnInitialChain() {
    const double initialSpawnCount = 18;
    double dist = 220.0;

    MarbleColor lastColor = _pickRandomAvailableColor();
    int colorRun = 0;

    for (int i = 0; i < initialSpawnCount; i++) {
      MarbleColor color;
      if (colorRun < 2 && _rng.nextDouble() < 0.55) {
        color = lastColor;
        colorRun++;
      } else {
        color = _pickRandomAvailableColor();
        lastColor = color;
        colorRun = 1;
      }

      final marble = Marble(
        id: _nextMarbleId++,
        distance: dist,
        color: color,
        powerUp: _pickRandomPowerUp(),
      );
      chain.add(marble);
      dist -= ZumaPhysics.chainSpacing;
    }

    _sortChain();
  }

  void _sortChain() {
    // Keep chain sorted descending: front of train first
    chain.sort((a, b) => b.distance.compareTo(a.distance));
  }

  void setAimTarget(Offset target) {
    final Offset diff = target - track.frogPosition;
    frogAngle = math.atan2(diff.dy, diff.dx);
  }

  void swapMarbles() {
    if (status != GameStatus.playing && status != GameStatus.zumaMode) return;
    final temp = loadedColor;
    loadedColor = nextColor;
    nextColor = temp;
    _audio.playSfx('click');
  }

  void shoot() {
    if (status != GameStatus.playing && status != GameStatus.zumaMode) return;
    if (bullet != null && bullet!.active) return; // Only 1 projectile at a time

    final double speed = ZumaPhysics.bulletSpeed;
    final double vx = math.cos(frogAngle) * speed;
    final double vy = math.sin(frogAngle) * speed;

    // Spawn slightly ahead of frog mouth
    final double spawnOffset = 38.0;
    final double startX = track.frogPosition.dx + math.cos(frogAngle) * spawnOffset;
    final double startY = track.frogPosition.dy + math.sin(frogAngle) * spawnOffset;

    bullet = BulletMarble(
      x: startX,
      y: startY,
      vx: vx,
      vy: vy,
      color: loadedColor,
      powerUp: PowerUpType.none,
      active: true,
    );

    _audio.playSfx('shoot');

    // Reload shooter
    loadedColor = nextColor;
    nextColor = _pickRandomAvailableColor();
  }

  void update(double dt) {
    if (status != GameStatus.playing && status != GameStatus.zumaMode) return;

    // 1. Update power-up timers
    if (reverseTimer > 0) reverseTimer = math.max(0.0, reverseTimer - dt);
    if (slowTimer > 0) slowTimer = math.max(0.0, slowTimer - dt);
    if (accuracyTimer > 0) accuracyTimer = math.max(0.0, accuracyTimer - dt);

    // 2. Update bonus coins
    _coinSpawnTimer -= dt;
    if (_coinSpawnTimer <= 0) {
      _coinSpawnTimer = 10.0 + _rng.nextDouble() * 8.0;
      final inactiveCoins = bonusCoins.where((c) => !c.active).toList();
      if (inactiveCoins.isNotEmpty) {
        final coin = inactiveCoins[_rng.nextInt(inactiveCoins.length)];
        coin.active = true;
        coin.timer = 8.5; // active for 8.5 seconds
      }
    }
    for (final c in bonusCoins) {
      c.update(dt);
    }

    // 3. Update bullet projectile
    _updateBullet(dt);

    // 4. Update chain movement & magnetic rollback
    _updateChain(dt);

    // 5. Spawn new marbles at rear if applicable
    _updateSpawner(dt);

    // 6. Update visual effects
    _updateEffects(dt);

    // 7. Check win / loss conditions
    _checkGameConditions(dt);
  }

  void _updateBullet(double dt) {
    if (bullet == null || !bullet!.active) return;

    bullet!.update(dt);

    // Out of bounds check (virtual canvas 1000 x 750)
    if (bullet!.x < -50 || bullet!.x > 1050 || bullet!.y < -50 || bullet!.y > 800) {
      bullet!.active = false;
      bullet = null;
      comboCount = 0; // Missed shot resets combo streak
      return;
    }

    // Check collision with active bonus coins
    final Offset bulletPos = Offset(bullet!.x, bullet!.y);
    for (final coin in bonusCoins) {
      if (coin.active && (coin.position - bulletPos).distance < 32.0) {
        coin.active = false;
        bullet!.active = false;
        bullet = null;
        coinsEarned++;
        score += 500;
        SaveManager.instance.incrementMetric('coins', 1);
        _addScoreProgress(500);
        floatingTexts.add(FloatingText(
          x: coin.position.dx,
          y: coin.position.dy,
          text: '+500 QIZIL',
          color: const Color(0xFFFBBF24),
          scale: 1.25,
        ));
        _spawnParticles(coin.position, const Color(0xFFFBBF24), count: 18);
        _audio.playSfx('coin');
        return;
      }
    }

    // Check collision with chain marbles
    if (chain.isEmpty) return;

    int closestIdx = -1;
    double closestDist = double.infinity;

    for (int i = 0; i < chain.length; i++) {
      if (chain[i].isPopping) continue;
      final Offset mPos = track.evaluator.getPointAtDistance(chain[i].distance);
      final double dist = (mPos - bulletPos).distance;
      if (dist < closestDist) {
        closestDist = dist;
        closestIdx = i;
      }
    }

    if (closestIdx != -1 && closestDist < ZumaPhysics.marbleDiameter) {
      // Impact! Insert bullet into chain
      _handleBulletImpact(closestIdx, bulletPos);
      bullet!.active = false;
      bullet = null;
    }
  }

  void _handleBulletImpact(int targetIdx, Offset hitPos) {
    final Marble hitMarble = chain[targetIdx];
    final Offset hitMarblePos = track.evaluator.getPointAtDistance(hitMarble.distance);
    final double angle = track.evaluator.getAngleAtDistance(hitMarble.distance);
    final Offset tangent = Offset(math.cos(angle), math.sin(angle));

    // Vector from hit marble to bullet
    final Offset diff = hitPos - hitMarblePos;
    final double dot = diff.dx * tangent.dx + diff.dy * tangent.dy;

    // If dot > 0, hit was on front side (towards skull), else behind
    final bool insertAhead = dot > 0;
    final int insertIndex = insertAhead ? targetIdx : targetIdx + 1;
    final double targetDist = insertAhead
        ? hitMarble.distance + ZumaPhysics.chainSpacing * 0.5
        : hitMarble.distance - ZumaPhysics.chainSpacing * 0.5;

    final newMarble = Marble(
      id: _nextMarbleId++,
      distance: targetDist,
      color: bullet!.color,
      powerUp: bullet!.powerUp,
    );

    chain.insert(insertIndex, newMarble);
    _audio.playSfx('click');

    // Push front marbles forward to accommodate inserted marble
    for (int i = 0; i < insertIndex; i++) {
      final double minExpectedDist = chain[i + 1].distance + ZumaPhysics.chainSpacing;
      if (chain[i].distance < minExpectedDist) {
        chain[i].distance = minExpectedDist;
      }
    }

    // Check matches around inserted marble
    _checkMatchesAt(insertIndex);
  }

  void _updateChain(double dt) {
    if (chain.isEmpty) return;

    // Base speed modified by active power-ups
    double moveSpeed = track.baseSpeed;
    if (slowTimer > 0) {
      moveSpeed *= ZumaPhysics.slowSpeedFactor;
    }

    if (reverseTimer > 0) {
      // Entire chain rolls backward towards spawn
      for (final m in chain) {
        m.distance = math.max(0.0, m.distance - ZumaPhysics.reverseSpeed * dt);
        m.rollAngle -= dt * 6.0;
      }
      return;
    }

    // Group chain into contiguous segments separated by gaps > chainSpacing * 1.15
    final List<List<int>> segments = [];
    List<int> currentSeg = [0];

    for (int i = 1; i < chain.length; i++) {
      final double gap = chain[i - 1].distance - chain[i].distance;
      if (gap > ZumaPhysics.chainSpacing * 1.15) {
        segments.add(currentSeg);
        currentSeg = [i];
      } else {
        currentSeg.add(i);
      }
    }
    segments.add(currentSeg);

    // Frontmost segment always rolls forward
    final frontSeg = segments.first;
    for (final idx in frontSeg) {
      chain[idx].distance += moveSpeed * dt;
      chain[idx].rollAngle += dt * 5.0;
    }

    // Handle subsequent segments: check magnetic attraction or push
    _isRollingBack = false;

    for (int s = 1; s < segments.length; s++) {
      final prevSeg = segments[s - 1];
      final thisSeg = segments[s];

      final Marble headRear = chain[prevSeg.last];
      final Marble tailFront = chain[thisSeg.first];

      // Check Magnetic Attraction:
      // If colors match between gap, tail is pulled backward or head pulled backward to reconnect!
      final bool colorsMatch = headRear.color == tailFront.color;

      if (colorsMatch) {
        _isRollingBack = true;
        // Head segment rolls backward at high speed towards tail segment
        final double pullDist = ZumaPhysics.rollbackSpeed * dt;
        for (final idx in prevSeg) {
          chain[idx].distance = math.max(0.0, chain[idx].distance - pullDist);
          chain[idx].rollAngle -= dt * 9.0;
        }

        // Check if collision closed the gap
        final double newGap = headRear.distance - tailFront.distance;
        if (newGap <= ZumaPhysics.chainSpacing) {
          // Snap together
          final double snapBase = tailFront.distance;
          for (int k = 0; k < prevSeg.length; k++) {
            final int rIdx = prevSeg[prevSeg.length - 1 - k];
            chain[rIdx].distance = snapBase + (k + 1) * ZumaPhysics.chainSpacing;
          }

          _audio.playSfx('click');
          _audio.playSfx('rollback');

          // Check cascading combo matches!
          _checkMatchesAt(thisSeg.first);
          break;
        }
      } else {
        // Colors do not match: tail segment rolls forward at normal speed
        for (final idx in thisSeg) {
          chain[idx].distance += moveSpeed * dt;
          chain[idx].rollAngle += dt * 5.0;
        }

        // Prevent tail from passing into head if it catches up
        final double gap = headRear.distance - tailFront.distance;
        if (gap < ZumaPhysics.chainSpacing) {
          final double pushDist = (ZumaPhysics.chainSpacing - gap);
          for (final idx in prevSeg) {
            chain[idx].distance += pushDist;
          }
        }
      }
    }

    // Keep marbles in each segment rigidly spaced
    for (int i = 0; i < chain.length - 1; i++) {
      final double gap = chain[i].distance - chain[i + 1].distance;
      if (gap < ZumaPhysics.chainSpacing) {
        chain[i + 1].distance = chain[i].distance - ZumaPhysics.chainSpacing;
      }
    }
  }

  void _checkMatchesAt(int centerIdx) {
    if (centerIdx < 0 || centerIdx >= chain.length) return;
    final MarbleColor matchColor = chain[centerIdx].color;

    int left = centerIdx;
    while (left > 0 &&
           chain[left - 1].color == matchColor &&
           (chain[left - 1].distance - chain[left].distance) <= ZumaPhysics.chainSpacing * 1.25) {
      left--;
    }

    int right = centerIdx;
    while (right < chain.length - 1 &&
           chain[right + 1].color == matchColor &&
           (chain[right].distance - chain[right + 1].distance) <= ZumaPhysics.chainSpacing * 1.25) {
      right++;
    }

    final int matchCount = right - left + 1;

    if (matchCount >= 3) {
      comboCount++;
      final int basePoints = matchCount * 100;
      final int multiplier = comboCount > 1 ? comboCount : 1;
      final int earnedScore = basePoints * multiplier;

      score += earnedScore;
      _addScoreProgress(earnedScore);
      SaveManager.instance.incrementMetric('pops', matchCount);
      if (comboCount > 1) {
        SaveManager.instance.incrementMetric('combos', 1);
      }

      final Offset burstPos = track.evaluator.getPointAtDistance(chain[centerIdx].distance);

      // Trigger power-ups on any matched marbles
      bool hasBomb = false;
      for (int i = left; i <= right; i++) {
        final pType = chain[i].powerUp;
        if (pType == PowerUpType.bomb) {
          hasBomb = true;
        } else if (pType == PowerUpType.reverse) {
          reverseTimer = 3.5;
        } else if (pType == PowerUpType.slow) {
          slowTimer = 4.5;
        } else if (pType == PowerUpType.accuracy) {
          accuracyTimer = 7.0;
        }
      }

      if (hasBomb) {
        _triggerBombBlast(burstPos);
      }

      // Visual particles & floating text
      _spawnParticles(burstPos, matchColor.primaryColor, count: 24);
      final String comboLabel = comboCount > 1 ? 'COMBO x$comboCount! +$earnedScore' : '+$earnedScore';
      floatingTexts.add(FloatingText(
        x: burstPos.dx,
        y: burstPos.dy,
        text: comboLabel,
        color: matchColor.glowColor,
        scale: comboCount > 1 ? 1.3 : 1.0,
      ));

      if (comboCount > 1) {
        _audio.playSfx('combo');
      } else {
        _audio.playSfx('pop');
      }

      // Remove matched marbles
      chain.removeRange(left, right + 1);
    } else {
      if (!_isRollingBack) {
        comboCount = 0;
      }
    }
  }

  void _triggerBombBlast(Offset blastCenter) {
    _audio.playSfx('bomb');
    _spawnParticles(blastCenter, const Color(0xFFFF5722), count: 35, large: true);

    const double bombRadius = 90.0;
    final List<Marble> toRemove = [];

    for (final m in chain) {
      final Offset pos = track.evaluator.getPointAtDistance(m.distance);
      if ((pos - blastCenter).distance <= bombRadius) {
        toRemove.add(m);
        _spawnParticles(pos, m.color.primaryColor, count: 12);
      }
    }

    if (toRemove.isNotEmpty) {
      final int blastScore = toRemove.length * 120;
      score += blastScore;
      _addScoreProgress(blastScore);
      SaveManager.instance.incrementMetric('bombs', 1);
      SaveManager.instance.incrementMetric('pops', toRemove.length);
      floatingTexts.add(FloatingText(
        x: blastCenter.dx,
        y: blastCenter.dy - 20,
        text: 'PARTLAYIŞ! +$blastScore',
        color: const Color(0xFFFF9800),
        scale: 1.35,
      ));
      for (final m in toRemove) {
        chain.remove(m);
      }
    }
  }

  void _addScoreProgress(int points) {
    if (status == GameStatus.zumaMode) return;
    zumaProgress = (score / track.targetScore).clamp(0.0, 1.0);
    if (zumaProgress >= 1.0) {
      status = GameStatus.zumaMode;
      _marblesRemainingToSpawn = 0;
      if (!zumaModeAnnounced) {
        zumaModeAnnounced = true;
        _audio.playSfx('zuma');
        final Offset center = track.frogPosition;
        floatingTexts.add(FloatingText(
          x: center.dx,
          y: center.dy - 70,
          text: '★ ZUMA! ★',
          color: const Color(0xFFFBBF24),
          scale: 1.8,
          maxLife: 2.0,
        ));
        _spawnParticles(center, const Color(0xFFFBBF24), count: 40, large: true);
      }
    }
  }

  void _updateSpawner(double dt) {
    if (status != GameStatus.playing) return;
    if (_marblesRemainingToSpawn <= 0) return;

    _spawnCooldown -= dt;
    if (_spawnCooldown <= 0) {
      // Check if rear space is clear to spawn a marble at distance 0
      final double rearDist = chain.isNotEmpty ? chain.last.distance : double.infinity;
      if (rearDist >= ZumaPhysics.chainSpacing) {
        final newMarble = Marble(
          id: _nextMarbleId++,
          distance: 0.0,
          color: _pickRandomAvailableColor(),
          powerUp: _pickRandomPowerUp(),
        );
        chain.add(newMarble);
        _marblesRemainingToSpawn--;
        _spawnCooldown = 0.45;
      }
    }
  }

  void _updateEffects(double dt) {
    particles.removeWhere((p) => !p.update(dt));
    floatingTexts.removeWhere((t) => !t.update(dt));
  }

  void _spawnParticles(Offset pos, Color color, {int count = 16, bool large = false}) {
    for (int i = 0; i < count; i++) {
      final double angle = _rng.nextDouble() * math.pi * 2;
      final double speed = (large ? 120.0 : 70.0) + _rng.nextDouble() * 140.0;
      particles.add(Particle(
        x: pos.dx,
        y: pos.dy,
        vx: math.cos(angle) * speed,
        vy: math.sin(angle) * speed,
        color: color,
        maxLife: 0.4 + _rng.nextDouble() * 0.4,
        size: (large ? 4.5 : 2.8) + _rng.nextDouble() * 2.5,
        sparkle: _rng.nextBool(),
      ));
    }
  }

  void _checkGameConditions(double dt) {
    if (chain.isEmpty) {
      // Chain fully cleared!
      if (status == GameStatus.zumaMode || _marblesRemainingToSpawn <= 0) {
        status = GameStatus.levelClear;
        _audio.playSfx('win');
        floatingTexts.add(FloatingText(
          x: track.frogPosition.dx,
          y: track.frogPosition.dy - 60,
          text: 'MƏRHƏLƏ TAMAMLANDI!',
          color: const Color(0xFF10B981),
          scale: 1.6,
          maxLife: 3.0,
        ));
      }
      return;
    }

    final double frontDist = chain.first.distance;
    final double totalTrackLength = track.evaluator.totalLength;

    // Check danger threshold (82% of track)
    if (frontDist >= totalTrackLength * ZumaPhysics.dangerThresholdRatio) {
      _dangerSoundTimer -= dt;
      if (_dangerSoundTimer <= 0) {
        _audio.playSfx('danger');
        _dangerSoundTimer = 0.9;
      }
    }

    // Check Skull Pit Game Over!
    if (frontDist >= totalTrackLength) {
      status = GameStatus.gameOver;
      _audio.playSfx('gameover');
      floatingTexts.add(FloatingText(
        x: track.evaluator.skullPoint.dx,
        y: track.evaluator.skullPoint.dy - 30,
        text: 'OYUN BİTDİ!',
        color: const Color(0xFFEF4444),
        scale: 1.6,
        maxLife: 3.0,
      ));
    }
  }
}
