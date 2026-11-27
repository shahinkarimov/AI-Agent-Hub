import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/storage/save_manager.dart';
import '../engine/zuma_engine.dart';
import '../models/game_types.dart';
import '../models/marble_entity.dart';
import '../models/shop_and_quests.dart';

class ZumaPainter extends CustomPainter {
  final ZumaEngine engine;
  final double animationValue;

  ZumaPainter({
    required this.engine,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double scaleX = size.width / 1000.0;
    final double scaleY = size.height / 750.0;
    final double scale = math.min(scaleX, scaleY);

    final double offsetX = (size.width - 1000.0 * scale) / 2.0;
    final double offsetY = (size.height - 750.0 * scale) / 2.0;

    canvas.save();
    canvas.translate(offsetX, offsetY);
    canvas.scale(scale, scale);

    final theme = SaveManager.instance.selectedTheme;

    // 1. Draw Themed Background
    _drawThemedBackground(canvas, theme);

    // 2. Draw Track Groove
    _drawTrackGroove(canvas, theme);

    // 3. Draw Skull Pit Destination
    _drawSkullPit(canvas);

    // 4. Draw Bonus Coins
    _drawBonusCoins(canvas);

    // 5. Draw Marble Chain with Glowing Jewels
    _drawMarbleChain(canvas);

    // 6. Draw Enriched Shooter (Enlarged + Themed Skin)
    _drawEnlargedShooter(canvas);

    // 7. Draw Active Bullet Marble
    _drawBullet(canvas);

    // 8. Draw Particles & Visual Effects
    _drawParticles(canvas);

    // 9. Draw Floating Texts
    _drawFloatingTexts(canvas);

    canvas.restore();
  }

  void _drawThemedBackground(Canvas canvas, TempleTheme theme) {
    const Rect bounds = Rect.fromLTWH(0, 0, 1000, 750);

    switch (theme) {
      case TempleTheme.mayanSlate:
        final Paint bgPaint = Paint()
          ..shader = RadialGradient(
            center: Alignment.center,
            radius: 1.15,
            colors: const [Color(0xFF222933), Color(0xFF141921), Color(0xFF090D12)],
          ).createShader(bounds);
        canvas.drawRect(bounds, bgPaint);
        _drawStoneGrid(canvas, const Color(0x15FFFFFF));
        break;

      case TempleTheme.lushJungle:
        final Paint bgPaint = Paint()
          ..shader = RadialGradient(
            center: Alignment.center,
            radius: 1.15,
            colors: const [Color(0xFF0F2E23), Color(0xFF091F18), Color(0xFF05120E)],
          ).createShader(bounds);
        canvas.drawRect(bounds, bgPaint);
        _drawStoneGrid(canvas, const Color(0x2010B981));
        // Jungle foliage accents
        final leafPaint = Paint()..color = const Color(0x1810B981)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);
        canvas.drawCircle(const Offset(120, 120), 160, leafPaint);
        canvas.drawCircle(const Offset(880, 620), 180, leafPaint);
        break;

      case TempleTheme.elDorado:
        final Paint bgPaint = Paint()
          ..shader = RadialGradient(
            center: Alignment.center,
            radius: 1.15,
            colors: const [Color(0xFF3D2E0B), Color(0xFF241A04), Color(0xFF140E02)],
          ).createShader(bounds);
        canvas.drawRect(bounds, bgPaint);
        _drawStoneGrid(canvas, const Color(0x35FBBF24));
        // Golden sun glow
        final goldGlow = Paint()..color = const Color(0x22FBBF24)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 70);
        canvas.drawCircle(const Offset(500, 375), 240, goldGlow);
        break;

      case TempleTheme.volcanicLava:
        final Paint bgPaint = Paint()
          ..shader = RadialGradient(
            center: Alignment.center,
            radius: 1.15,
            colors: const [Color(0xFF331414), Color(0xFF1F0808), Color(0xFF0D0202)],
          ).createShader(bounds);
        canvas.drawRect(bounds, bgPaint);
        _drawStoneGrid(canvas, const Color(0x20EF4444));
        // Magma veins glow
        final lavaGlow = Paint()..color = const Color(0x28EF4444)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 50);
        canvas.drawCircle(const Offset(200, 550), 150, lavaGlow);
        canvas.drawCircle(const Offset(800, 200), 150, lavaGlow);
        break;

      case TempleTheme.cosmicNebula:
        final Paint bgPaint = Paint()
          ..shader = RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: const [Color(0xFF1A103C), Color(0xFF0F0824), Color(0xFF060310)],
          ).createShader(bounds);
        canvas.drawRect(bounds, bgPaint);
        // Starlight clusters
        final math.Random rng = math.Random(77);
        final starPaint = Paint()..color = Colors.white.withAlpha(160);
        for (int i = 0; i < 45; i++) {
          final double sx = rng.nextDouble() * 1000;
          final double sy = rng.nextDouble() * 750;
          final double size = 1.0 + rng.nextDouble() * 2.0;
          canvas.drawCircle(Offset(sx, sy), size, starPaint);
        }
        final nebulaGlow = Paint()..color = const Color(0x25A855F7)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 80);
        canvas.drawCircle(const Offset(500, 375), 260, nebulaGlow);
        break;
    }
  }

  void _drawStoneGrid(Canvas canvas, Color lineColor) {
    final Paint linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    for (double x = 0; x <= 1000; x += 100) {
      canvas.drawLine(Offset(x, 0), Offset(x, 750), linePaint);
    }
    for (double y = 0; y <= 750; y += 100) {
      canvas.drawLine(Offset(0, y), Offset(1000, y), linePaint);
    }
  }

  void _drawTrackGroove(Canvas canvas, TempleTheme theme) {
    final Path trackPath = engine.track.evaluator.getVisualPath();

    final Paint grooveShadow = Paint()
      ..color = const Color(0xFF000000)
      ..strokeWidth = 42.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(trackPath, grooveShadow);

    final Paint grooveBed = Paint()
      ..color = const Color(0xFF151921)
      ..strokeWidth = 34.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(trackPath, grooveBed);

    final Paint runeEdge = Paint()
      ..color = theme.accentColor.withAlpha(70)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(trackPath, runeEdge);
  }

  void _drawSkullPit(Canvas canvas) {
    final Offset skullPos = engine.track.evaluator.skullPoint;
    final double skullAngle = engine.track.evaluator.getAngleAtDistance(engine.track.evaluator.totalLength);

    final bool inDanger = engine.chain.isNotEmpty &&
        engine.chain.first.distance >=
            engine.track.evaluator.totalLength * ZumaPhysics.dangerThresholdRatio;

    canvas.save();
    canvas.translate(skullPos.dx, skullPos.dy);
    canvas.rotate(skullAngle + math.pi);

    final Paint vortexPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          inDanger ? const Color(0xCCEF4444) : const Color(0xAA9333EA),
          Colors.transparent,
        ],
      ).createShader(const Rect.fromLTWH(-48, -48, 96, 96));
    canvas.drawCircle(Offset.zero, 44, vortexPaint);

    final Paint skullPaint = Paint()..color = const Color(0xFF3F4857);
    canvas.drawOval(const Rect.fromLTWH(-32, -30, 64, 60), skullPaint);

    final Paint jawPaint = Paint()..color = const Color(0xFF1E242F);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-20, 14, 40, 20), const Radius.circular(6)),
      jawPaint,
    );

    final Paint socketPaint = Paint()..color = const Color(0xFF0B0E14);
    canvas.drawCircle(const Offset(-13, -8), 10.0, socketPaint);
    canvas.drawCircle(const Offset(13, -8), 10.0, socketPaint);

    final double pulse = 0.5 + 0.5 * math.sin(animationValue * math.pi * 5);
    final Color eyeColor = inDanger
        ? Color.lerp(const Color(0xFFDC2626), const Color(0xFFFF3333), pulse)!
        : const Color(0xFFFFD600);

    final Paint eyeGlow = Paint()
      ..color = eyeColor
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, inDanger ? 10.0 : 5.0);
    canvas.drawCircle(const Offset(-13, -8), 5.5, eyeGlow);
    canvas.drawCircle(const Offset(13, -8), 5.5, eyeGlow);

    final Paint eyeCore = Paint()..color = Colors.white;
    canvas.drawCircle(const Offset(-13, -8), 2.5, eyeCore);
    canvas.drawCircle(const Offset(13, -8), 2.5, eyeCore);

    canvas.restore();
  }

  void _drawBonusCoins(Canvas canvas) {
    for (final coin in engine.bonusCoins) {
      if (!coin.active) continue;

      canvas.save();
      canvas.translate(coin.position.dx, coin.position.dy);

      final double rayAngle = coin.rotation;
      final Paint rayPaint = Paint()
        ..color = const Color(0x88FFD600)
        ..strokeWidth = 2.5;
      for (int i = 0; i < 8; i++) {
        final double a = rayAngle + i * (math.pi / 4);
        canvas.drawLine(
          Offset(math.cos(a) * 18, math.sin(a) * 18),
          Offset(math.cos(a) * 28, math.sin(a) * 28),
          rayPaint,
        );
      }

      final Paint coinBase = Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.35),
          colors: [Color(0xFFFFFBEB), Color(0xFFFFD600), Color(0xFFB45309)],
        ).createShader(const Rect.fromLTWH(-20, -20, 40, 40));
      canvas.drawCircle(Offset.zero, 20, coinBase);

      final Paint rimPaint = Paint()
        ..color = const Color(0xFF78350F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;
      canvas.drawCircle(Offset.zero, 20, rimPaint);

      final Paint glyphPaint = Paint()
        ..color = const Color(0xFF78350F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawCircle(Offset.zero, 9, glyphPaint);
      canvas.drawCircle(Offset.zero, 3.5, Paint()..color = const Color(0xFF78350F));

      canvas.restore();
    }
  }

  void _drawMarbleChain(Canvas canvas) {
    for (int i = engine.chain.length - 1; i >= 0; i--) {
      final Marble m = engine.chain[i];
      final Offset pos = engine.track.evaluator.getPointAtDistance(m.distance);
      _drawSingleVibrantMarble(canvas, pos, m.color, m.powerUp, m.rollAngle, m.scale, i);
    }
  }

  void _drawSingleVibrantMarble(
    Canvas canvas,
    Offset center,
    MarbleColor color,
    PowerUpType powerUp,
    double rollAngle,
    double scale,
    int index,
  ) {
    final double r = ZumaPhysics.marbleRadius * scale;
    if (r <= 0.5) return;

    final Rect rect = Rect.fromCircle(center: center, radius: r);

    // 1. Luminous Outer Bloom Aura (Glittering Emissive Halo)
    final Paint bloomPaint = Paint()
      ..color = color.glowColor.withAlpha(110)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7.0);
    canvas.drawCircle(center, r + 2.5, bloomPaint);

    // 2. Soft Track Drop Shadow
    final Paint shadowPaint = Paint()
      ..color = const Color(0x77000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0);
    canvas.drawCircle(center + const Offset(2.5, 4.0), r * 0.95, shadowPaint);

    // 3. Ultra-Radiant Multi-Stop Crystal Sphere
    final Paint spherePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.4, -0.4),
        radius: 0.95,
        stops: const [0.0, 0.28, 0.65, 0.88, 1.0],
        colors: [
          color.coreHighlight,
          color.glowColor,
          color.primaryColor,
          color.shadowColor,
          const Color(0xFF05080E),
        ],
      ).createShader(rect);
    canvas.drawCircle(center, r, spherePaint);

    // 4. Facet Diamond Shine Lines (Crystal Glisten)
    final Paint facetPaint = Paint()
      ..color = Colors.white.withAlpha(70)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawLine(
      center + Offset(-r * 0.45, -r * 0.2),
      center + Offset(r * 0.45, r * 0.3),
      facetPaint,
    );

    // 5. Rotating Sparkle Star Glint
    if ((index + (animationValue * 4).floor()) % 5 == 0) {
      final double glintSize = 4.5 * scale;
      final Paint glintPaint = Paint()
        ..color = Colors.white
        ..strokeWidth = 1.5;
      canvas.drawLine(
        center + Offset(-r * 0.4 - glintSize, -r * 0.4),
        center + Offset(-r * 0.4 + glintSize, -r * 0.4),
        glintPaint,
      );
      canvas.drawLine(
        center + Offset(-r * 0.4, -r * 0.4 - glintSize),
        center + Offset(-r * 0.4, -r * 0.4 + glintSize),
        glintPaint,
      );
    }

    // 6. Power-Up Glyph Inside Marble
    if (powerUp != PowerUpType.none) {
      _drawPowerUpGlyph(canvas, center, powerUp, scale);
    }

    // 7. Glossy Specular White Reflection Highlight
    final Paint highlightPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.5, -0.5),
        radius: 0.42,
        colors: [
          Colors.white.withAlpha(240),
          Colors.white.withAlpha(0),
        ],
      ).createShader(rect);
    canvas.drawCircle(center + Offset(-r * 0.35, -r * 0.35), r * 0.42, highlightPaint);
  }

  void _drawPowerUpGlyph(Canvas canvas, Offset center, PowerUpType type, double scale) {
    final Paint glyphPaint = Paint()
      ..color = Colors.white
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2 * scale;

    switch (type) {
      case PowerUpType.bomb:
        canvas.drawCircle(center + Offset(0, 2 * scale), 5.5 * scale, Paint()..color = const Color(0xFF1E293B));
        canvas.drawCircle(center + Offset(0, 2 * scale), 5.5 * scale, glyphPaint);
        canvas.drawLine(
          center + Offset(0, -3.5 * scale),
          center + Offset(4.5 * scale, -8 * scale),
          glyphPaint..strokeWidth = 1.8 * scale,
        );
        canvas.drawCircle(
          center + Offset(4.5 * scale, -8 * scale),
          2.5 * scale,
          Paint()..color = const Color(0xFFFFD600),
        );
        break;

      case PowerUpType.reverse:
        final Path p = Path()
          ..moveTo(center.dx - 1 * scale, center.dy - 6 * scale)
          ..lineTo(center.dx - 7 * scale, center.dy)
          ..lineTo(center.dx - 1 * scale, center.dy + 6 * scale)
          ..moveTo(center.dx + 6 * scale, center.dy - 6 * scale)
          ..lineTo(center.dx, center.dy)
          ..lineTo(center.dx + 6 * scale, center.dy + 6 * scale);
        canvas.drawPath(p, glyphPaint);
        break;

      case PowerUpType.slow:
        for (int i = 0; i < 3; i++) {
          final double a = i * (math.pi / 3);
          canvas.drawLine(
            center + Offset(math.cos(a) * 7 * scale, math.sin(a) * 7 * scale),
            center - Offset(math.cos(a) * 7 * scale, math.sin(a) * 7 * scale),
            glyphPaint,
          );
        }
        break;

      case PowerUpType.accuracy:
        canvas.drawCircle(center, 5.5 * scale, glyphPaint);
        canvas.drawLine(center + Offset(-8 * scale, 0), center + Offset(8 * scale, 0), glyphPaint);
        canvas.drawLine(center + Offset(0, -8 * scale), center + Offset(0, 8 * scale), glyphPaint);
        break;

      case PowerUpType.none:
        break;
    }
  }

  void _drawEnlargedShooter(Canvas canvas) {
    final Offset pos = engine.track.frogPosition;
    final double angle = engine.frogAngle;
    final skin = SaveManager.instance.selectedShooter;

    canvas.save();
    canvas.translate(pos.dx, pos.dy);

    // Laser sight guide line
    if (engine.accuracyTimer > 0) {
      final Paint laserPaint = Paint()
        ..color = const Color(0xEE00F5D4)
        ..strokeWidth = 3.0
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);
      final double endX = math.cos(angle) * 800.0;
      final double endY = math.sin(angle) * 800.0;
      canvas.drawLine(Offset.zero, Offset(endX, endY), laserPaint);

      final Paint coreLaser = Paint()
        ..color = Colors.white
        ..strokeWidth = 1.2;
      canvas.drawLine(Offset.zero, Offset(endX, endY), coreLaser);
    }

    // 1. Pedestal Platform (Enlarged ~30%: radius 66)
    final Paint pedestalShadow = Paint()
      ..color = const Color(0xBB000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16.0);
    canvas.drawCircle(const Offset(0, 8), 68, pedestalShadow);

    final Paint pedestal = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFF475569), Color(0xFF1E293B), Color(0xFF0F172A)],
      ).createShader(const Rect.fromLTWH(-66, -66, 132, 132));
    canvas.drawCircle(Offset.zero, 66, pedestal);

    final Paint goldRing = Paint()
      ..color = const Color(0xFFFBBF24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;
    canvas.drawCircle(Offset.zero, 63, goldRing);

    // Rotate shooter towards aim
    canvas.rotate(angle);

    // 2. Draw Specific Animal Skin
    switch (skin) {
      case ShooterSkin.frog:
        _drawFrogBody(canvas);
        break;
      case ShooterSkin.dragon:
        _drawDragonBody(canvas);
        break;
      case ShooterSkin.salamander:
        _drawSalamanderBody(canvas);
        break;
      case ShooterSkin.turtle:
        _drawTurtleBody(canvas);
        break;
      case ShooterSkin.scarab:
        _drawScarabBody(canvas);
        break;
    }

    // 3. Next Marble (on Back Notch)
    _drawSingleVibrantMarble(
      canvas,
      const Offset(-22, 0),
      engine.nextColor,
      PowerUpType.none,
      0.0,
      0.82,
      99,
    );

    // 4. Loaded Marble (held in Maw)
    _drawSingleVibrantMarble(
      canvas,
      const Offset(44, 0),
      engine.loadedColor,
      PowerUpType.none,
      0.0,
      1.12, // Prominently displayed
      100,
    );

    canvas.restore();
  }

  void _drawFrogBody(Canvas canvas) {
    // Ultra-Radiant Jade Green Body
    final Paint bodyPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(0.0, -0.2),
        colors: [Color(0xFF34D399), Color(0xFF10B981), Color(0xFF065F46)],
      ).createShader(const Rect.fromLTWH(-54, -48, 108, 96));

    // Thighs
    canvas.drawOval(const Rect.fromLTWH(-56, -46, 36, 62), bodyPaint);
    canvas.drawOval(const Rect.fromLTWH(-56, -16, 36, 62), bodyPaint);

    // Main Torso
    canvas.drawOval(const Rect.fromLTWH(-42, -38, 84, 76), bodyPaint);

    // Snout / Head
    final Path head = Path()
      ..moveTo(0, -36)
      ..quadraticBezierTo(54, -34, 58, 0)
      ..quadraticBezierTo(54, 34, 0, 36)
      ..close();
    canvas.drawPath(head, bodyPaint);

    // Golden Rune Spine
    final Paint runeSpine = Paint()
      ..color = const Color(0xFFFFD600)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawLine(const Offset(-32, 0), const Offset(16, 0), runeSpine);
    canvas.drawCircle(const Offset(-8, 0), 4, Paint()..color = const Color(0xFFFFD600));

    // Glowing Aztec Topaz Eyes
    final Paint eyeSocket = Paint()..color = const Color(0xFF064E3B);
    canvas.drawCircle(const Offset(30, -28), 12, eyeSocket);
    canvas.drawCircle(const Offset(30, 28), 12, eyeSocket);

    final Paint eyeGem = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.3, -0.3),
        colors: [Color(0xFFFEF08A), Color(0xFFFFD600), Color(0xFFB45309)],
      ).createShader(const Rect.fromLTWH(18, -40, 24, 24));
    canvas.drawCircle(const Offset(30, -28), 9.5, eyeGem);
    canvas.drawCircle(const Offset(30, 28), 9.5, eyeGem);

    canvas.drawCircle(const Offset(32, -28), 3.5, Paint()..color = const Color(0xFF0F172A));
    canvas.drawCircle(const Offset(32, 28), 3.5, Paint()..color = const Color(0xFF0F172A));
  }

  void _drawDragonBody(Canvas canvas) {
    // Golden Dragon
    final Paint body = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFDE68A), Color(0xFFF59E0B), Color(0xFF92400E)],
      ).createShader(const Rect.fromLTWH(-54, -48, 108, 96));

    // Dragon head horns
    final Path horns = Path()
      ..moveTo(-30, -20)..lineTo(-55, -45)..lineTo(-20, -30)
      ..moveTo(-30, 20)..lineTo(-55, 45)..lineTo(-20, 30);
    canvas.drawPath(horns, Paint()..color = const Color(0xFFDC2626)..style = PaintingStyle.stroke..strokeWidth = 5);

    // Torso
    canvas.drawOval(const Rect.fromLTWH(-40, -36, 80, 72), body);

    // Dragon snout
    final Path snout = Path()
      ..moveTo(0, -32)
      ..lineTo(56, -20)
      ..lineTo(62, 0)
      ..lineTo(56, 20)
      ..lineTo(0, 32)
      ..close();
    canvas.drawPath(snout, body);

    // Fiery Ruby Eyes
    canvas.drawCircle(const Offset(28, -24), 10, Paint()..color = const Color(0xFF7F1D1D));
    canvas.drawCircle(const Offset(28, 24), 10, Paint()..color = const Color(0xFF7F1D1D));
    canvas.drawCircle(const Offset(28, -24), 7, Paint()..color = const Color(0xFFFF0D55));
    canvas.drawCircle(const Offset(28, 24), 7, Paint()..color = const Color(0xFFFF0D55));
  }

  void _drawSalamanderBody(Canvas canvas) {
    // Fiery Crimson Salamander
    final Paint body = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFCA5A5), Color(0xFFEF4444), Color(0xFF7F1D1D)],
      ).createShader(const Rect.fromLTWH(-54, -48, 108, 96));

    canvas.drawOval(const Rect.fromLTWH(-52, -40, 32, 50), body);
    canvas.drawOval(const Rect.fromLTWH(-52, -10, 32, 50), body);
    canvas.drawOval(const Rect.fromLTWH(-40, -34, 80, 68), body);

    final Path head = Path()
      ..moveTo(0, -30)
      ..quadraticBezierTo(56, -24, 60, 0)
      ..quadraticBezierTo(56, 24, 0, 30)
      ..close();
    canvas.drawPath(head, body);

    // Molten Amber Eyes
    canvas.drawCircle(const Offset(30, -22), 9, Paint()..color = const Color(0xFFFFD600));
    canvas.drawCircle(const Offset(30, 22), 9, Paint()..color = const Color(0xFFFFD600));
  }

  void _drawTurtleBody(Canvas canvas) {
    // Armored Sapphire Turtle
    final Paint shell = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFF60A5FA), Color(0xFF2563EB), Color(0xFF1E3A8A)],
      ).createShader(const Rect.fromLTWH(-50, -46, 100, 92));

    canvas.drawCircle(const Offset(-10, 0), 45, shell);

    final Paint rim = Paint()..color = const Color(0xFFFBBF24)..style = PaintingStyle.stroke..strokeWidth = 3.5;
    canvas.drawCircle(const Offset(-10, 0), 45, rim);

    // Head
    canvas.drawOval(const Rect.fromLTWH(18, -20, 42, 40), shell);
    canvas.drawCircle(const Offset(42, -14), 6, Paint()..color = const Color(0xFF00F5D4));
    canvas.drawCircle(const Offset(42, 14), 6, Paint()..color = const Color(0xFF00F5D4));
  }

  void _drawScarabBody(Canvas canvas) {
    // Cyber Scarab
    final Paint wings = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFF22D3EE), Color(0xFF0891B2), Color(0xFF164E63)],
      ).createShader(const Rect.fromLTWH(-50, -46, 100, 92));

    canvas.drawOval(const Rect.fromLTWH(-42, -38, 84, 76), wings);

    final Paint goldTrim = Paint()..color = const Color(0xFFFFD600)..style = PaintingStyle.stroke..strokeWidth = 3;
    canvas.drawOval(const Rect.fromLTWH(-42, -38, 84, 76), goldTrim);

    // Pincers / Antennae
    final Path pincers = Path()
      ..moveTo(30, -22)..lineTo(62, -36)..lineTo(54, -14)
      ..moveTo(30, 22)..lineTo(62, 36)..lineTo(54, 14);
    canvas.drawPath(pincers, Paint()..color = const Color(0xFFFFD600)..style = PaintingStyle.stroke..strokeWidth = 3.5);

    canvas.drawCircle(const Offset(36, -12), 6, Paint()..color = const Color(0xFF00F5D4));
    canvas.drawCircle(const Offset(36, 12), 6, Paint()..color = const Color(0xFF00F5D4));
  }

  void _drawBullet(Canvas canvas) {
    final BulletMarble? b = engine.bullet;
    if (b == null || !b.active) return;

    final Offset pos = Offset(b.x, b.y);
    final double angle = math.atan2(b.vy, b.vx);

    final Paint trailPaint = Paint()
      ..color = b.color.glowColor.withAlpha(120)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10.0);
    final Offset tail = pos - Offset(math.cos(angle) * 42.0, math.sin(angle) * 42.0);
    canvas.drawLine(tail, pos, trailPaint..strokeWidth = 16.0);

    _drawSingleVibrantMarble(canvas, pos, b.color, b.powerUp, 0.0, 1.0, 0);
  }

  void _drawParticles(Canvas canvas) {
    for (final p in engine.particles) {
      final double progress = (p.life / p.maxLife).clamp(0.0, 1.0);
      final Paint pPaint = Paint()
        ..color = p.color.withAlpha((progress * 255).round())
        ..style = PaintingStyle.fill;

      if (p.sparkle) {
        final double s = p.size * progress;
        canvas.drawLine(Offset(p.x - s, p.y), Offset(p.x + s, p.y), pPaint..strokeWidth = 2.0);
        canvas.drawLine(Offset(p.x, p.y - s), Offset(p.x, p.y + s), pPaint..strokeWidth = 2.0);
      } else {
        canvas.drawCircle(Offset(p.x, p.y), p.size * progress, pPaint);
      }
    }
  }

  void _drawFloatingTexts(Canvas canvas) {
    for (final t in engine.floatingTexts) {
      final double alpha = (t.life / t.maxLife).clamp(0.0, 1.0);

      final textSpan = TextSpan(
        text: t.text,
        style: TextStyle(
          color: t.color.withAlpha((alpha * 255).round()),
          fontSize: 19.0 * t.scale,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.3,
          shadows: [
            Shadow(
              color: Colors.black.withAlpha((alpha * 220).round()),
              offset: const Offset(2, 2),
              blurRadius: 5.0,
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
        Offset(t.x - textPainter.width / 2, t.y - textPainter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant ZumaPainter oldDelegate) => true;
}
