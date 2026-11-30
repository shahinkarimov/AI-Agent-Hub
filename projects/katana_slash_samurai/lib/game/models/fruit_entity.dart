import 'package:flutter/material.dart';
import 'game_types.dart';

class Fruit {
  final int id;
  final FruitType type;
  Offset position;
  Offset velocity;
  double rotation;
  double rotationSpeed;
  final double radius;
  bool isSliced = false;
  bool isOffscreen = false;
  double lifeTime = 0.0;

  Fruit({
    required this.id,
    required this.type,
    required this.position,
    required this.velocity,
    required this.radius,
    this.rotation = 0.0,
    this.rotationSpeed = 1.5,
  });

  FruitConfig get config => FruitConfig.all[type]!;
  bool get isBomb => config.isBomb;
  bool get isSpecial => config.isSpecial;

  void update(double dt, double gravity, double timeDilation) {
    if (isSliced) return;
    final double effectiveDt = dt * timeDilation;
    lifeTime += effectiveDt;

    // Apply gravity
    velocity = Offset(velocity.dx, velocity.dy + gravity * effectiveDt);

    // Apply position
    position = Offset(
      position.dx + velocity.dx * effectiveDt,
      position.dy + velocity.dy * effectiveDt,
    );

    // Apply rotation
    rotation += rotationSpeed * effectiveDt;
  }

  bool checkBladeSlice(Offset p1, Offset p2) {
    if (isSliced) return false;

    // Vector from p1 to p2
    final double dx = p2.dx - p1.dx;
    final double dy = p2.dy - p1.dy;
    final double segLenSq = dx * dx + dy * dy;

    if (segLenSq == 0) {
      final double distSq = (position.dx - p1.dx) * (position.dx - p1.dx) +
          (position.dy - p1.dy) * (position.dy - p1.dy);
      return distSq <= (radius * radius);
    }

    // Projection scalar t of fruit center onto line segment
    final double t = (((position.dx - p1.dx) * dx + (position.dy - p1.dy) * dy) / segLenSq)
        .clamp(0.0, 1.0);

    // Nearest point on segment
    final double nearestX = p1.dx + t * dx;
    final double nearestY = p1.dy + t * dy;

    final double distSq = (position.dx - nearestX) * (position.dx - nearestX) +
        (position.dy - nearestY) * (position.dy - nearestY);

    return distSq <= (radius * radius);
  }
}

class HalfFruit {
  final FruitType type;
  Offset position;
  Offset velocity;
  double rotation;
  double rotationSpeed;
  final double sliceAngle; // Blade angle in radians
  final bool isLeftHalf;
  final double radius;
  double opacity = 1.0;
  double lifeTime = 0.0;

  HalfFruit({
    required this.type,
    required this.position,
    required this.velocity,
    required this.sliceAngle,
    required this.isLeftHalf,
    required this.radius,
    required this.rotation,
    required this.rotationSpeed,
  });

  FruitConfig get config => FruitConfig.all[type]!;

  void update(double dt, double gravity, double timeDilation) {
    final double effectiveDt = dt * timeDilation;
    lifeTime += effectiveDt;

    // Apply gravity
    velocity = Offset(velocity.dx, velocity.dy + gravity * effectiveDt);

    // Apply position
    position = Offset(
      position.dx + velocity.dx * effectiveDt,
      position.dy + velocity.dy * effectiveDt,
    );

    // Spin rapidly
    rotation += rotationSpeed * effectiveDt;

    // Fade out after 1.8 seconds
    if (lifeTime > 1.8) {
      opacity = (1.0 - (lifeTime - 1.8) / 0.5).clamp(0.0, 1.0);
    }
  }

  bool get isDead => opacity <= 0.0 || position.dy > 1200;
}

class JuiceSplashParticle {
  Offset position;
  Offset velocity;
  final Color color;
  final double size;
  final double maxLife;
  double currentLife = 0.0;

  JuiceSplashParticle({
    required this.position,
    required this.velocity,
    required this.color,
    required this.size,
    required this.maxLife,
  });

  void update(double dt, double gravity) {
    currentLife += dt;
    velocity = Offset(velocity.dx, velocity.dy + (gravity * 0.4) * dt);
    position = Offset(
      position.dx + velocity.dx * dt,
      position.dy + velocity.dy * dt,
    );
  }

  double get alpha => (1.0 - (currentLife / maxLife)).clamp(0.0, 1.0);
  bool get isDead => currentLife >= maxLife;
}

class JuiceStain {
  final Offset position;
  final Color color;
  final double radius;
  final List<Offset> dripOffsets;
  double opacity = 0.88;
  double lifeTime = 0.0;

  JuiceStain({
    required this.position,
    required this.color,
    required this.radius,
    required this.dripOffsets,
  });

  void update(double dt) {
    lifeTime += dt;
    // Slowly fades over 12 seconds
    if (lifeTime > 7.0) {
      opacity = (0.88 - (lifeTime - 7.0) / 6.0).clamp(0.0, 0.88);
    }
  }

  bool get isDead => opacity <= 0.0;
}

class BladePoint {
  final Offset position;
  final DateTime timestamp;

  BladePoint(this.position, this.timestamp);
}

class FloatingScore {
  Offset position;
  final String text;
  final Color color;
  final double fontSize;
  double life = 0.0;
  static const double duration = 1.0;

  FloatingScore({
    required this.position,
    required this.text,
    required this.color,
    this.fontSize = 28.0,
  });

  void update(double dt) {
    life += dt;
    // Floats gently upwards
    position = Offset(position.dx, position.dy - 65.0 * dt);
  }

  double get opacity => (1.0 - (life / duration)).clamp(0.0, 1.0);
  double get scale => 1.0 + (life / duration) * 0.3;
  bool get isDead => life >= duration;
}
