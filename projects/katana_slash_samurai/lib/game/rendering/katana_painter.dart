import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/fruit_entity.dart';
import '../models/game_types.dart';

class KatanaPainter extends CustomPainter {
  final DojoTheme dojoTheme;
  final BladeSkin bladeSkin;
  final List<Fruit> fruits;
  final List<HalfFruit> halfFruits;
  final List<JuiceSplashParticle> particles;
  final List<JuiceStain> stains;
  final List<BladePoint> bladeTrail;
  final List<FloatingScore> floatingScores;
  final double animationTime;
  final bool isFrozen;
  final bool isFrenzy;

  KatanaPainter({
    required this.dojoTheme,
    required this.bladeSkin,
    required this.fruits,
    required this.halfFruits,
    required this.particles,
    required this.stains,
    required this.bladeTrail,
    required this.floatingScores,
    required this.animationTime,
    this.isFrozen = false,
    this.isFrenzy = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Paint Dojo Background
    _drawDojoBackground(canvas, size);

    // 2. Paint Wall Juice Stains
    _drawJuiceStains(canvas);

    // 3. Paint Sliced Half Fruits (falling & spinning)
    for (final half in halfFruits) {
      _drawHalfFruit(canvas, half);
    }

    // 4. Paint Whole Flying Fruits
    for (final fruit in fruits) {
      _drawWholeFruit(canvas, fruit);
    }

    // 5. Paint Juice Splash Burst Particles
    _drawJuiceParticles(canvas);

    // 6. Paint Katana Blade Swipe Trail
    _drawBladeTrail(canvas);

    // 7. Paint Floating Score Texts
    _drawFloatingScores(canvas);

    // 8. Paint Freeze / Frenzy Screen Overlay
    if (isFrozen) {
      _drawFreezeOverlay(canvas, size);
    } else if (isFrenzy) {
      _drawFrenzyOverlay(canvas, size);
    }
  }

  // ==========================================
  // 1. DOJO BACKGROUND
  // ==========================================
  void _drawDojoBackground(Canvas canvas, Size size) {
    final cfg = DojoConfig.all[dojoTheme]!;

    // Gradient Wall
    final wallPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [cfg.wallTop, cfg.wallBottom],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), wallPaint);

    // Theme Specific Decor
    switch (dojoTheme) {
      case DojoTheme.classicWood:
        _drawClassicWoodTheme(canvas, size, cfg);
        break;
      case DojoTheme.sakuraGarden:
        _drawSakuraTheme(canvas, size, cfg);
        break;
      case DojoTheme.nightBamboo:
        _drawNightBambooTheme(canvas, size, cfg);
        break;
      case DojoTheme.volcanoTemple:
        _drawVolcanoTheme(canvas, size, cfg);
        break;
      case DojoTheme.cyberTokyo:
        _drawCyberTheme(canvas, size, cfg);
        break;
    }
  }

  void _drawClassicWoodTheme(Canvas canvas, Size size, DojoConfig cfg) {
    // Vertical Hinoki cypress wood planks
    const int plankCount = 14;
    final double plankW = size.width / plankCount;
    final plankPaint = Paint()
      ..color = cfg.woodStripeColor.withValues(alpha: 0.6)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    for (int i = 0; i <= plankCount; i++) {
      final double x = i * plankW;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), plankPaint);
    }

    // Horizontal Dojo support beams
    final beamPaint = Paint()
      ..color = const Color(0xFF140B07)
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(0, size.height * 0.22, size.width, 14), beamPaint);
    canvas.drawRect(Rect.fromLTWH(0, size.height * 0.72, size.width, 16), beamPaint);

    // Warm ambient lantern glow on left and right
    final lanternGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          cfg.accentGlow.withValues(alpha: 0.18),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(
        center: Offset(size.width * 0.15, size.height * 0.25),
        radius: 180,
      ));
    canvas.drawCircle(Offset(size.width * 0.15, size.height * 0.25), 180, lanternGlow);

    final lanternGlowRight = Paint()
      ..shader = RadialGradient(
        colors: [
          cfg.accentGlow.withValues(alpha: 0.18),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(
        center: Offset(size.width * 0.85, size.height * 0.25),
        radius: 180,
      ));
    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.25), 180, lanternGlowRight);
  }

  void _drawSakuraTheme(Canvas canvas, Size size, DojoConfig cfg) {
    // Distant moon
    final moonPaint = Paint()
      ..color = const Color(0xFFFFF0F5).withValues(alpha: 0.85)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(Offset(size.width * 0.75, size.height * 0.22), 55, moonPaint);

    // Drifting Sakura Cherry Blossom Petals
    final petalPaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 22; i++) {
      final double pX = (size.width * (0.05 + 0.9 * ((i * 37) % 100) / 100.0) +
              math.sin(animationTime * 1.5 + i) * 30.0) %
          size.width;
      final double pY = (size.height * ((i * 43) % 100) / 100.0 +
              animationTime * 35.0 +
              i * 18.0) %
          size.height;
      final double rot = animationTime * 2.0 + i;

      canvas.save();
      canvas.translate(pX, pY);
      canvas.rotate(rot);
      petalPaint.color = const Color(0xFFFF80AB).withValues(alpha: 0.75);
      canvas.drawOval(
        const Rect.fromLTWH(-6, -3, 12, 6),
        petalPaint,
      );
      canvas.restore();
    }
  }

  void _drawNightBambooTheme(Canvas canvas, Size size, DojoConfig cfg) {
    // Tall bamboo stalks in background
    final bambooPaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 9; i++) {
      final double x = size.width * (i / 8.5) + (i % 2 == 0 ? 15 : -10);
      final double w = 18.0 + (i % 3) * 6;
      bambooPaint.color = const Color(0xFF0A1F13).withValues(alpha: 0.85);
      canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height), bambooPaint);

      // Bamboo nodes
      final nodePaint = Paint()
        ..color = const Color(0xFF1B4D2E)
        ..strokeWidth = 3;
      for (double y = 80; y < size.height; y += 120) {
        canvas.drawLine(Offset(x - 2, y), Offset(x + w + 2, y), nodePaint);
      }
    }

    // Glowing green fireflies
    for (int i = 0; i < 18; i++) {
      final double fx = (size.width * (0.1 + 0.8 * ((i * 29) % 100) / 100.0) +
              math.sin(animationTime * 1.8 + i) * 25.0) %
          size.width;
      final double fy = (size.height * (0.1 + 0.8 * ((i * 47) % 100) / 100.0) +
              math.cos(animationTime * 1.2 + i * 2) * 20.0) %
          size.height;

      final glow = Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF69F0AE).withValues(alpha: 0.8),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: Offset(fx, fy), radius: 14));
      canvas.drawCircle(Offset(fx, fy), 14, glow);
    }
  }

  void _drawVolcanoTheme(Canvas canvas, Size size, DojoConfig cfg) {
    // Volcanic magma glow at bottom
    final magmaGlow = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [
          const Color(0xFFFF3D00).withValues(alpha: 0.35),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, size.height * 0.6, size.width, size.height * 0.4));
    canvas.drawRect(
        Rect.fromLTWH(0, size.height * 0.6, size.width, size.height * 0.4), magmaGlow);

    // Rising fiery embers
    final emberPaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 26; i++) {
      final double ex = (size.width * ((i * 31) % 100) / 100.0 +
              math.sin(animationTime * 3.0 + i) * 18.0) %
          size.width;
      final double ey = (size.height - (animationTime * 80.0 + i * 35.0) % size.height);
      emberPaint.color = (i % 2 == 0 ? const Color(0xFFFF9100) : const Color(0xFFFF3D00))
          .withValues(alpha: 0.8);
      canvas.drawCircle(Offset(ex, ey), 2.5 + (i % 3), emberPaint);
    }
  }

  void _drawCyberTheme(Canvas canvas, Size size, DojoConfig cfg) {
    // Perspective Cyber Grid at bottom
    final gridPaint = Paint()
      ..color = const Color(0xFF00E5FF).withValues(alpha: 0.18)
      ..strokeWidth = 1.2;

    final double horizonY = size.height * 0.65;
    for (double y = horizonY; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final double centerX = size.width * 0.5;
    for (int i = -10; i <= 10; i++) {
      final double bottomX = centerX + i * 55.0;
      canvas.drawLine(Offset(centerX, horizonY), Offset(bottomX, size.height), gridPaint);
    }

    // Neon skyline silhouette
    final skyPaint = Paint()..color = const Color(0xFF060914);
    for (int i = 0; i < 12; i++) {
      final double bx = i * (size.width / 11.0);
      final double bh = 60.0 + ((i * 47) % 110);
      canvas.drawRect(Rect.fromLTWH(bx, horizonY - bh, size.width / 11.0 + 1, bh), skyPaint);
    }
  }

  // ==========================================
  // 2. WALL JUICE STAINS
  // ==========================================
  void _drawJuiceStains(Canvas canvas) {
    for (final stain in stains) {
      final stainPaint = Paint()
        ..color = stain.color.withValues(alpha: stain.opacity * 0.45)
        ..style = PaintingStyle.fill;

      // Organic splatter shape
      canvas.drawCircle(stain.position, stain.radius, stainPaint);

      for (int i = 0; i < 5; i++) {
        final double angle = i * (math.pi * 2 / 5);
        final Offset blobPos = stain.position +
            Offset(math.cos(angle), math.sin(angle)) * (stain.radius * 0.8);
        canvas.drawCircle(blobPos, stain.radius * 0.45, stainPaint);
      }

      // Gravity drip streaks
      final dripPaint = Paint()
        ..color = stain.color.withValues(alpha: stain.opacity * 0.4)
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round;
      for (final drip in stain.dripOffsets) {
        canvas.drawLine(stain.position + drip, stain.position + drip + const Offset(0, 18), dripPaint);
      }
    }
  }

  // ==========================================
  // 3. WHOLE FLYING FRUITS
  // ==========================================
  void _drawWholeFruit(Canvas canvas, Fruit fruit) {
    canvas.save();
    canvas.translate(fruit.position.dx, fruit.position.dy);
    canvas.rotate(fruit.rotation);

    switch (fruit.type) {
      case FruitType.watermelon:
        _drawWholeWatermelon(canvas, fruit.radius);
        break;
      case FruitType.orange:
        _drawWholeOrange(canvas, fruit.radius);
        break;
      case FruitType.strawberry:
        _drawWholeStrawberry(canvas, fruit.radius);
        break;
      case FruitType.kiwi:
        _drawWholeKiwi(canvas, fruit.radius);
        break;
      case FruitType.pineapple:
        _drawWholePineapple(canvas, fruit.radius);
        break;
      case FruitType.coconut:
        _drawWholeCoconut(canvas, fruit.radius);
        break;
      case FruitType.dragonFruit:
        _drawWholeDragonFruit(canvas, fruit.radius);
        break;
      case FruitType.starfruit:
        _drawWholeStarfruit(canvas, fruit.radius);
        break;
      case FruitType.freezeBanana:
      case FruitType.frenzyBanana:
      case FruitType.doubleBanana:
        _drawWholeBanana(canvas, fruit.radius, fruit.type);
        break;
      case FruitType.bomb:
        _drawBomb(canvas, fruit.radius);
        break;
    }

    canvas.restore();
  }

  // --- Watermelon ---
  void _drawWholeWatermelon(Canvas canvas, double r) {
    // 3D Spherical Base Gradient
    final spherePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.4),
        radius: 0.85,
        colors: [
          const Color(0xFF4CAF50), // bright green highlight
          const Color(0xFF2E7D32),
          const Color(0xFF1B5E20), // deep shadow
          const Color(0xFF0E3812),
        ],
        stops: const [0.0, 0.4, 0.75, 1.0],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: r));
    canvas.drawCircle(Offset.zero, r, spherePaint);

    // Dark Wavy Emerald Stripes
    final stripePaint = Paint()
      ..color = const Color(0xFF0B290E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7.5
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 6; i++) {
      final double angle = i * (math.pi / 3);
      final path = Path();
      for (double d = -r * 0.9; d <= r * 0.9; d += 10) {
        final double wave = math.sin(d * 0.25) * 5.0;
        final double x = d * math.cos(angle) - wave * math.sin(angle);
        final double y = d * math.sin(angle) + wave * math.cos(angle);
        if (d == -r * 0.9) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(path, stripePaint);
    }

    // Top Specular Highlight Gloss
    final glossPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.55),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: Offset(-r * 0.35, -r * 0.35), radius: r * 0.45));
    canvas.drawCircle(Offset(-r * 0.35, -r * 0.35), r * 0.45, glossPaint);
  }

  // --- Orange ---
  void _drawWholeOrange(Canvas canvas, double r) {
    // 3D Spherical Orange Gradient
    final spherePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.35),
        radius: 0.9,
        colors: [
          const Color(0xFFFFD54F), // radiant warm highlight
          const Color(0xFFFF9800),
          const Color(0xFFE65100), // deep amber shadow
          const Color(0xFFBF360C),
        ],
        stops: const [0.0, 0.45, 0.8, 1.0],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: r));
    canvas.drawCircle(Offset.zero, r, spherePaint);

    // Textured Orange Zest Pores
    final porePaint = Paint()..color = const Color(0xFFE65100).withValues(alpha: 0.25);
    for (int i = 0; i < 28; i++) {
      final double ang = i * 2.399;
      final double dist = math.sqrt(i / 28) * (r * 0.85);
      canvas.drawCircle(Offset(math.cos(ang) * dist, math.sin(ang) * dist), 1.2, porePaint);
    }

    // Green Calyx / Stem & Leaves
    final stemPaint = Paint()..color = const Color(0xFF2E7D32);
    canvas.drawCircle(Offset(0, -r * 0.92), 4.5, stemPaint);

    final leafPath = Path();
    leafPath.moveTo(0, -r * 0.92);
    leafPath.quadraticBezierTo(r * 0.45, -r * 1.15, r * 0.6, -r * 0.85);
    leafPath.quadraticBezierTo(r * 0.3, -r * 0.75, 0, -r * 0.92);
    canvas.drawPath(leafPath, stemPaint);

    // Gloss
    final glossPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.6),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(-r * 0.35, -r * 0.35), radius: r * 0.35));
    canvas.drawCircle(Offset(-r * 0.35, -r * 0.35), r * 0.35, glossPaint);
  }

  // --- Strawberry ---
  void _drawWholeStrawberry(Canvas canvas, double r) {
    // Conical Heart Berry Silhouette
    final bodyPath = Path();
    bodyPath.moveTo(0, r * 1.05); // bottom tip
    bodyPath.cubicTo(
      -r * 1.1, r * 0.5,
      -r * 0.9, -r * 0.75,
      0, -r * 0.75,
    );
    bodyPath.cubicTo(
      r * 0.9, -r * 0.75,
      r * 1.1, r * 0.5,
      0, r * 1.05,
    );

    final spherePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.3),
        radius: 0.95,
        colors: [
          const Color(0xFFFF5252),
          const Color(0xFFD50000),
          const Color(0xFF880E4F),
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: r));
    canvas.drawPath(bodyPath, spherePaint);

    // Seed Pits with Yellow Seeds
    final seedPitPaint = Paint()..color = const Color(0xFF880E4F).withValues(alpha: 0.65);
    final seedPaint = Paint()..color = const Color(0xFFFFEE58);

    for (int row = -2; row <= 4; row++) {
      final double y = row * (r * 0.22);
      final int count = 5 - (row.abs());
      for (int c = 0; c < count; c++) {
        final double x = (c - (count - 1) / 2) * (r * 0.32);
        canvas.drawOval(Rect.fromCenter(center: Offset(x, y), width: 3.5, height: 5.0), seedPitPaint);
        canvas.drawOval(Rect.fromCenter(center: Offset(x, y), width: 2.2, height: 3.5), seedPaint);
      }
    }

    // Top Green Calyx Leaves
    final calyxPaint = Paint()..color = const Color(0xFF43A047);
    for (int i = 0; i < 5; i++) {
      final double ang = -math.pi / 2 + (i - 2) * 0.45;
      final leafPath = Path();
      leafPath.moveTo(0, -r * 0.75);
      leafPath.lineTo(math.cos(ang) * (r * 0.65), -r * 0.75 + math.sin(ang) * (r * 0.45));
      leafPath.lineTo(math.cos(ang + 0.15) * (r * 0.4), -r * 0.75 + math.sin(ang + 0.15) * (r * 0.3));
      leafPath.close();
      canvas.drawPath(leafPath, calyxPaint);
    }
  }

  // --- Kiwi ---
  void _drawWholeKiwi(Canvas canvas, double r) {
    // Oval Kiwi Silhouette
    final kiwiRect = Rect.fromCenter(center: Offset.zero, width: r * 2.1, height: r * 1.8);
    final kiwiPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.35),
        radius: 0.9,
        colors: [
          const Color(0xFF8D6E63), // light brown highlight
          const Color(0xFF5D4037),
          const Color(0xFF3E2723), // deep shadow
        ],
      ).createShader(kiwiRect);
    canvas.drawOval(kiwiRect, kiwiPaint);

    // Fuzzy Outer Hair Lines
    final hairPaint = Paint()
      ..color = const Color(0xFF3E2723).withValues(alpha: 0.35)
      ..strokeWidth = 1.0;
    for (int i = 0; i < 30; i++) {
      final double ang = i * (math.pi * 2 / 30);
      final Offset edge = Offset(math.cos(ang) * (r * 1.05), math.sin(ang) * (r * 0.9));
      final Offset outward = Offset(math.cos(ang) * (r * 1.12), math.sin(ang) * (r * 0.96));
      canvas.drawLine(edge, outward, hairPaint);
    }

    // Wooden Stem End Cap
    final capPaint = Paint()..color = const Color(0xFF27150F);
    canvas.drawCircle(Offset(-r * 0.98, 0), 5.5, capPaint);
  }

  // --- Pineapple ---
  void _drawWholePineapple(Canvas canvas, double r) {
    // Barrel Body
    final bodyRect = Rect.fromCenter(center: Offset(0, r * 0.2), width: r * 1.8, height: r * 2.1);
    final bodyPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.2),
        radius: 0.9,
        colors: [
          const Color(0xFFFFD54F),
          const Color(0xFFFF8F00),
          const Color(0xFFE65100),
          const Color(0xFF4E342E),
        ],
      ).createShader(bodyRect);
    canvas.drawRRect(RRect.fromRectAndRadius(bodyRect, Radius.circular(r * 0.7)), bodyPaint);

    // Diamond Armor Scales
    final scalePaint = Paint()
      ..color = const Color(0xFF5D4037).withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    for (double y = -r * 0.6; y <= r * 0.9; y += r * 0.3) {
      for (double x = -r * 0.6; x <= r * 0.6; x += r * 0.3) {
        final path = Path();
        path.moveTo(x, y - 9);
        path.lineTo(x + 9, y);
        path.lineTo(x, y + 9);
        path.lineTo(x - 9, y);
        path.close();
        canvas.drawPath(path, scalePaint);
      }
    }

    // Spiky Emerald Crown Fronds at Top
    final crownPaint = Paint()..color = const Color(0xFF2E7D32);
    for (int i = -3; i <= 3; i++) {
      final double ang = -math.pi / 2 + i * 0.22;
      final crownPath = Path();
      crownPath.moveTo(-6, -r * 0.75);
      crownPath.lineTo(math.cos(ang) * (r * 1.3), -r * 0.75 + math.sin(ang) * (r * 1.1));
      crownPath.lineTo(6, -r * 0.75);
      crownPath.close();
      canvas.drawPath(crownPath, crownPaint);
    }
  }

  // --- Coconut ---
  void _drawWholeCoconut(Canvas canvas, double r) {
    // Spherical Brown Shell
    final spherePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.35),
        radius: 0.9,
        colors: [
          const Color(0xFF6D4C41),
          const Color(0xFF4E342E),
          const Color(0xFF27150F),
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: r));
    canvas.drawCircle(Offset.zero, r, spherePaint);

    // Coconut Husk Fibers
    final fiberPaint = Paint()
      ..color = const Color(0xFF1B0D08).withValues(alpha: 0.4)
      ..strokeWidth = 1.2;
    for (int i = 0; i < 22; i++) {
      final double y = -r * 0.75 + i * (r * 1.5 / 22);
      canvas.drawLine(Offset(-r * 0.8, y), Offset(r * 0.8, y + 4), fiberPaint);
    }

    // 3 Dark Eyes at Top
    final eyePaint = Paint()..color = const Color(0xFF1B0D08);
    canvas.drawCircle(Offset(-7, -r * 0.5), 4.5, eyePaint);
    canvas.drawCircle(Offset(7, -r * 0.5), 4.5, eyePaint);
    canvas.drawCircle(Offset(0, -r * 0.32), 4.0, eyePaint);
  }

  // --- Dragon Fruit (Pitaya) ---
  void _drawWholeDragonFruit(Canvas canvas, double r) {
    // Magenta Oval Body
    final bodyRect = Rect.fromCenter(center: Offset.zero, width: r * 1.8, height: r * 2.2);
    final bodyPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.3),
        radius: 0.9,
        colors: [
          const Color(0xFFFF4081),
          const Color(0xFFE91E63),
          const Color(0xFF880E4F),
        ],
      ).createShader(bodyRect);
    canvas.drawOval(bodyRect, bodyPaint);

    // Overlapping Scales with Bright Green Tips
    for (int i = 0; i < 14; i++) {
      final double ang = i * (math.pi * 2 / 14);
      final double dist = r * 0.78;
      final scalePath = Path();
      final Offset base = Offset(math.cos(ang) * dist, math.sin(ang) * (dist * 1.15));
      final Offset tip = Offset(math.cos(ang) * (dist + 16), math.sin(ang) * (dist * 1.15 + 16));

      scalePath.moveTo(base.dx - 8, base.dy);
      scalePath.quadraticBezierTo(tip.dx, tip.dy, base.dx + 8, base.dy);
      scalePath.close();

      final scaleGrad = Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFFE91E63),
            const Color(0xFF00E676), // neon green tip
          ],
        ).createShader(Rect.fromPoints(base, tip));
      canvas.drawPath(scalePath, scaleGrad);
    }
  }

  // --- Starfruit ---
  void _drawWholeStarfruit(Canvas canvas, double r) {
    // 5-point star ridges
    final starPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.25, -0.25),
        radius: 0.85,
        colors: [
          const Color(0xFFEEFF41),
          const Color(0xFFCDDC39),
          const Color(0xFF827717),
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: r));

    final starPath = Path();
    for (int i = 0; i < 10; i++) {
      final double ang = -math.pi / 2 + i * (math.pi / 5);
      final double radius = (i % 2 == 0) ? r : r * 0.58;
      final double x = math.cos(ang) * radius;
      final double y = math.sin(ang) * radius;
      if (i == 0) {
        starPath.moveTo(x, y);
      } else {
        starPath.lineTo(x, y);
      }
    }
    starPath.close();
    canvas.drawPath(starPath, starPaint);

    // Ridge highlights
    final ridgePaint = Paint()
      ..color = const Color(0xFFCCFF90)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    for (int i = 0; i < 5; i++) {
      final double ang = -math.pi / 2 + i * (math.pi * 2 / 5);
      canvas.drawLine(Offset.zero, Offset(math.cos(ang) * r, math.sin(ang) * r), ridgePaint);
    }
  }

  // --- Arcade Bananas (Freeze / Frenzy / Double) ---
  void _drawWholeBanana(Canvas canvas, double r, FruitType type) {
    // Curved Banana Silhouette
    final bananaPath = Path();
    bananaPath.moveTo(-r * 0.85, r * 0.7);
    bananaPath.quadraticBezierTo(0, -r * 0.55, r * 0.85, -r * 0.35);
    bananaPath.quadraticBezierTo(0, -r * 0.05, -r * 0.85, r * 0.7);
    bananaPath.close();

    Color c1, c2, c3;
    if (type == FruitType.freezeBanana) {
      c1 = const Color(0xFFE0F7FA);
      c2 = const Color(0xFF00E5FF);
      c3 = const Color(0xFF0091EA);
    } else if (type == FruitType.frenzyBanana) {
      c1 = const Color(0xFFFFD54F);
      c2 = const Color(0xFFFF3D00);
      c3 = const Color(0xFFBF360C);
    } else {
      // double banana (pure gold)
      c1 = const Color(0xFFFFF9C4);
      c2 = const Color(0xFFFFD600);
      c3 = const Color(0xFFFF6F00);
    }

    final bananaPaint = Paint()
      ..shader = LinearGradient(
        colors: [c1, c2, c3],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: r));
    canvas.drawPath(bananaPath, bananaPaint);

    // Special banana aura particles
    if (type == FruitType.freezeBanana) {
      final iceGlow = Paint()
        ..color = const Color(0xFF00E5FF).withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
      canvas.drawPath(bananaPath, iceGlow);
    } else if (type == FruitType.frenzyBanana) {
      final fireGlow = Paint()
        ..color = const Color(0xFFFF3D00).withValues(alpha: 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
      canvas.drawPath(bananaPath, fireGlow);
    } else {
      final goldGlow = Paint()
        ..color = const Color(0xFFFFD600).withValues(alpha: 0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
      canvas.drawPath(bananaPath, goldGlow);
    }
  }

  // --- Bomb ---
  void _drawBomb(Canvas canvas, double r) {
    // Cast iron black sphere
    final bombPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.4),
        radius: 0.85,
        colors: [
          const Color(0xFF616161),
          const Color(0xFF212121),
          const Color(0xFF0D0D0D),
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: r));
    canvas.drawCircle(Offset.zero, r, bombPaint);

    // Iron Cap
    final capPaint = Paint()..color = const Color(0xFF424242);
    canvas.drawRect(Rect.fromCenter(center: Offset(0, -r * 0.95), width: 14, height: 10), capPaint);

    // Twisted burning rope fuse
    final fusePath = Path();
    fusePath.moveTo(0, -r * 0.95);
    fusePath.cubicTo(
      15, -r * 1.25,
      -10, -r * 1.5,
      8, -r * 1.75,
    );
    final fusePaint = Paint()
      ..color = const Color(0xFF8D6E63)
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke;
    canvas.drawPath(fusePath, fusePaint);

    // Burning Sparking Flame Tip
    final Offset sparkPos = Offset(8, -r * 1.75);
    final sparkGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFF9C4),
          const Color(0xFFFF9100),
          const Color(0xFFFF3D00).withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: sparkPos, radius: 18));
    canvas.drawCircle(sparkPos, 18, sparkGlow);

    // Skull & Bones emblem on front
    final skullPaint = Paint()..color = const Color(0xFFE0E0E0);
    canvas.drawCircle(Offset(0, -2), 9, skullPaint);
    canvas.drawRect(Rect.fromLTWH(-6, 3, 12, 6), skullPaint);
    final eyePaint = Paint()..color = const Color(0xFF1E1E1E);
    canvas.drawCircle(const Offset(-3.5, -2), 2.2, eyePaint);
    canvas.drawCircle(const Offset(3.5, -2), 2.2, eyePaint);
  }

  // ==========================================
  // 4. SLICED HALF FRUITS
  // ==========================================
  void _drawHalfFruit(Canvas canvas, HalfFruit half) {
    canvas.save();
    canvas.translate(half.position.dx, half.position.dy);
    canvas.rotate(half.rotation);

    final double r = half.radius;
    final Rect clipRect = Rect.fromCircle(center: Offset.zero, radius: r * 1.3);

    // Clip half along slice plane
    canvas.save();
    canvas.rotate(half.sliceAngle);
    if (half.isLeftHalf) {
      canvas.clipRect(Rect.fromLTRB(-r * 1.5, -r * 1.5, r * 1.5, 0));
    } else {
      canvas.clipRect(Rect.fromLTRB(-r * 1.5, 0, r * 1.5, r * 1.5));
    }
    canvas.rotate(-half.sliceAngle);

    // Draw full outer sphere inside clipped half
    final Paint alphaPaint = Paint()..color = Colors.white.withValues(alpha: half.opacity);
    canvas.saveLayer(clipRect, alphaPaint);

    switch (half.type) {
      case FruitType.watermelon:
        _drawWholeWatermelon(canvas, r);
        break;
      case FruitType.orange:
        _drawWholeOrange(canvas, r);
        break;
      case FruitType.strawberry:
        _drawWholeStrawberry(canvas, r);
        break;
      case FruitType.kiwi:
        _drawWholeKiwi(canvas, r);
        break;
      case FruitType.pineapple:
        _drawWholePineapple(canvas, r);
        break;
      case FruitType.coconut:
        _drawWholeCoconut(canvas, r);
        break;
      case FruitType.dragonFruit:
        _drawWholeDragonFruit(canvas, r);
        break;
      case FruitType.starfruit:
        _drawWholeStarfruit(canvas, r);
        break;
      case FruitType.freezeBanana:
      case FruitType.frenzyBanana:
      case FruitType.doubleBanana:
        _drawWholeBanana(canvas, r, half.type);
        break;
      case FruitType.bomb:
        _drawBomb(canvas, r);
        break;
    }

    // Now overlay the sliced interior cross section along the cut diameter
    canvas.save();
    canvas.rotate(half.sliceAngle);
    _drawCutCrossSection(canvas, r, half.type);
    canvas.restore();

    canvas.restore(); // end saveLayer
    canvas.restore(); // end clipRect
    canvas.restore(); // end half translation
  }

  void _drawCutCrossSection(Canvas canvas, double r, FruitType type) {
    final double diameter = r * 2.0;

    switch (type) {
      case FruitType.watermelon:
        // Crimson Flesh
        final fleshPaint = Paint()..color = const Color(0xFFFF1744);
        canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: diameter, height: r * 0.45), fleshPaint);

        // White Albedo / Rind Border
        final rindPaint = Paint()
          ..color = const Color(0xFFC8E6C9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5;
        canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: diameter, height: r * 0.45), rindPaint);

        // Black Watermelon Seeds
        final seedPaint = Paint()..color = const Color(0xFF212121);
        for (int i = -3; i <= 3; i++) {
          if (i == 0) continue;
          final double x = i * (r * 0.24);
          canvas.drawOval(Rect.fromCenter(center: Offset(x, 0), width: 3.5, height: 5.5), seedPaint);
        }
        break;

      case FruitType.orange:
        // White Pith
        final pithPaint = Paint()..color = const Color(0xFFFFF3E0);
        canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: diameter, height: r * 0.45), pithPaint);

        // Juicy Orange Wedges
        final wedgePaint = Paint()..color = const Color(0xFFFF9100);
        for (int i = 0; i < 8; i++) {
          final double ang = i * (math.pi * 2 / 8);
          final Offset wPos = Offset(math.cos(ang) * (r * 0.55), math.sin(ang) * (r * 0.14));
          canvas.drawCircle(wPos, r * 0.12, wedgePaint);
        }

        // Center Axis
        final axisPaint = Paint()..color = Colors.white;
        canvas.drawCircle(Offset.zero, 3.5, axisPaint);
        break;

      case FruitType.strawberry:
        // Ruby Core
        final berryCore = Paint()..color = const Color(0xFFFF5252);
        canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: diameter * 0.8, height: r * 0.4), berryCore);
        final whiteStrands = Paint()
          ..color = const Color(0xFFFFEBEE)
          ..strokeWidth = 1.5;
        canvas.drawLine(Offset(-r * 0.5, 0), Offset(r * 0.5, 0), whiteStrands);
        break;

      case FruitType.kiwi:
        // Lime Green Pulp
        final limePaint = Paint()..color = const Color(0xFF76FF03);
        canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: diameter, height: r * 0.45), limePaint);

        // Creamy Core
        final corePaint = Paint()..color = const Color(0xFFF1F8E9);
        canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: r * 0.55, height: r * 0.18), corePaint);

        // Ring of Black Seeds
        final seedPaintKiwi = Paint()..color = const Color(0xFF1B1B1B);
        for (int i = 0; i < 14; i++) {
          final double a = i * (math.pi * 2 / 14);
          final Offset sPos = Offset(math.cos(a) * (r * 0.45), math.sin(a) * (r * 0.12));
          canvas.drawCircle(sPos, 1.8, seedPaintKiwi);
        }
        break;

      case FruitType.pineapple:
        // Golden Yellow Flesh
        final pineFlesh = Paint()..color = const Color(0xFFFFD600);
        canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: diameter, height: r * 0.45), pineFlesh);

        // Fibrous Center Core
        final pineCore = Paint()..color = const Color(0xFFFFF9C4);
        canvas.drawCircle(Offset.zero, r * 0.2, pineCore);
        break;

      case FruitType.coconut:
        // Pure White Coconut Meat Ring
        final meatPaint = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9.0;
        canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: diameter * 0.88, height: r * 0.4), meatPaint);
        break;

      case FruitType.dragonFruit:
        // White Flesh with Dense Black Specks
        final whiteFlesh = Paint()..color = const Color(0xFFFAFAFA);
        canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: diameter, height: r * 0.45), whiteFlesh);

        final blackSpeck = Paint()..color = const Color(0xFF212121);
        for (int i = 0; i < 22; i++) {
          final double sx = -r * 0.75 + ((i * 37) % (r * 1.5).toInt());
          final double sy = -r * 0.1 + ((i * 19) % (r * 0.2).toInt());
          canvas.drawCircle(Offset(sx, sy), 1.4, blackSpeck);
        }
        break;

      case FruitType.starfruit:
        final starCore = Paint()..color = const Color(0xFFEEFF41);
        canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: diameter, height: r * 0.45), starCore);
        break;

      default:
        break;
    }
  }

  // ==========================================
  // 5. JUICE PARTICLES BURST
  // ==========================================
  void _drawJuiceParticles(Canvas canvas) {
    for (final p in particles) {
      final pPaint = Paint()
        ..color = p.color.withValues(alpha: p.alpha)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(p.position, p.size, pPaint);
    }
  }

  // ==========================================
  // 6. KATANA BLADE SWIPE TRAIL
  // ==========================================
  void _drawBladeTrail(Canvas canvas) {
    if (bladeTrail.length < 2) return;

    final bladeCfg = BladeConfig.all[bladeSkin]!;
    final now = DateTime.now();

    // Filter points younger than 220ms
    final recent = bladeTrail.where((p) {
      return now.difference(p.timestamp).inMilliseconds < 220;
    }).toList();

    if (recent.length < 2) return;

    // Outer Glow Path
    final Path trailPath = Path();
    trailPath.moveTo(recent.first.position.dx, recent.first.position.dy);

    for (int i = 1; i < recent.length; i++) {
      final pPrev = recent[i - 1].position;
      final pCurr = recent[i].position;
      final pMid = Offset((pPrev.dx + pCurr.dx) * 0.5, (pPrev.dy + pCurr.dy) * 0.5);
      trailPath.quadraticBezierTo(pPrev.dx, pPrev.dy, pMid.dx, pMid.dy);
    }
    trailPath.lineTo(recent.last.position.dx, recent.last.position.dy);

    // 1. Broad Neon Aura Blur
    final auraPaint = Paint()
      ..color = bladeCfg.glowColor.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = bladeCfg.baseWidth * 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawPath(trailPath, auraPaint);

    // 2. Colored Trail Body
    final trailPaint = Paint()
      ..color = bladeCfg.trailColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = bladeCfg.baseWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(trailPath, trailPaint);

    // 3. Sharp White Center Core
    final corePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = bladeCfg.baseWidth * 0.35
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(trailPath, corePaint);

    // 4. Sparkle tip at blade lead
    final leadPos = recent.last.position;
    final sparkPaint = Paint()..color = bladeCfg.particleColor;
    for (int i = 0; i < 4; i++) {
      final double ang = i * (math.pi / 2);
      final Offset sp = leadPos + Offset(math.cos(ang), math.sin(ang)) * (bladeCfg.baseWidth * 1.5);
      canvas.drawLine(leadPos, sp, sparkPaint..strokeWidth = 2.0);
    }
  }

  // ==========================================
  // 7. FLOATING SCORES
  // ==========================================
  void _drawFloatingScores(Canvas canvas) {
    for (final score in floatingScores) {
      final textSpan = TextSpan(
        text: score.text,
        style: TextStyle(
          color: score.color.withValues(alpha: score.opacity),
          fontSize: score.fontSize * score.scale,
          fontWeight: FontWeight.w900,
          fontFamily: 'sans-serif',
          shadows: [
            Shadow(
              blurRadius: 10,
              color: Colors.black.withValues(alpha: score.opacity * 0.8),
              offset: const Offset(2, 2),
            ),
          ],
        ),
      );

      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        score.position - Offset(textPainter.width * 0.5, textPainter.height * 0.5),
      );
    }
  }

  // ==========================================
  // 8. FREEZE & FRENZY OVERLAYS
  // ==========================================
  void _drawFreezeOverlay(Canvas canvas, Size size) {
    final freezeBorder = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.transparent,
          const Color(0xFF00E5FF).withValues(alpha: 0.32),
        ],
        stops: const [0.75, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), freezeBorder);
  }

  void _drawFrenzyOverlay(Canvas canvas, Size size) {
    final frenzyBorder = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.transparent,
          const Color(0xFFFF3D00).withValues(alpha: 0.35),
        ],
        stops: const [0.72, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), frenzyBorder);
  }

  @override
  bool shouldRepaint(covariant KatanaPainter oldDelegate) => true;
}
