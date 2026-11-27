import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'game_types.dart';

class Marble {
  final int id;
  double distance; // Position along track curve
  MarbleColor color;
  PowerUpType powerUp;
  double scale;
  bool isPopping;
  double popProgress; // 0.0 to 1.0
  double rollAngle;   // Rotation angle for visual roll

  Marble({
    required this.id,
    required this.distance,
    required this.color,
    this.powerUp = PowerUpType.none,
    this.scale = 1.0,
    this.isPopping = false,
    this.popProgress = 0.0,
    this.rollAngle = 0.0,
  });

  Marble copyWith({
    int? id,
    double? distance,
    MarbleColor? color,
    PowerUpType? powerUp,
    double? scale,
    bool? isPopping,
    double? popProgress,
    double? rollAngle,
  }) {
    return Marble(
      id: id ?? this.id,
      distance: distance ?? this.distance,
      color: color ?? this.color,
      powerUp: powerUp ?? this.powerUp,
      scale: scale ?? this.scale,
      isPopping: isPopping ?? this.isPopping,
      popProgress: popProgress ?? this.popProgress,
      rollAngle: rollAngle ?? this.rollAngle,
    );
  }
}

class BulletMarble {
  double x;
  double y;
  double vx;
  double vy;
  MarbleColor color;
  PowerUpType powerUp;
  bool active;

  BulletMarble({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.color,
    this.powerUp = PowerUpType.none,
    this.active = true,
  });

  void update(double dt) {
    if (!active) return;
    x += vx * dt;
    y += vy * dt;
  }
}

class Particle {
  double x;
  double y;
  double vx;
  double vy;
  Color color;
  double life; // 1.0 down to 0.0
  double maxLife;
  double size;
  bool sparkle;

  Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.color,
    required this.maxLife,
    this.size = 3.5,
    this.sparkle = false,
  }) : life = maxLife;

  bool update(double dt) {
    x += vx * dt;
    y += vy * dt;
    vx *= 0.94;
    vy *= 0.94;
    life -= dt;
    return life > 0;
  }
}

class FloatingText {
  double x;
  double y;
  final String text;
  final Color color;
  double life;
  final double maxLife;
  final double scale;

  FloatingText({
    required this.x,
    required this.y,
    required this.text,
    required this.color,
    this.maxLife = 0.9,
    this.scale = 1.0,
  }) : life = maxLife;

  bool update(double dt) {
    y -= 45.0 * dt;
    life -= dt;
    return life > 0;
  }
}

class BonusCoin {
  final Offset position;
  bool active;
  double timer;
  double rotation;

  BonusCoin({
    required this.position,
    this.active = false,
    this.timer = 0.0,
    this.rotation = 0.0,
  });

  void update(double dt) {
    rotation += dt * 3.5;
    if (rotation > math.pi * 2) {
      rotation -= math.pi * 2;
    }
    if (active) {
      timer -= dt;
      if (timer <= 0) {
        active = false;
      }
    }
  }
}
