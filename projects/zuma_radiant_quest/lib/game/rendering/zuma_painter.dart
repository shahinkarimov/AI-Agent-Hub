import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../engine/zuma_engine.dart';
import '../models/game_types.dart';
import '../models/marble_entity.dart';

class ZumaPainter extends CustomPainter {
  final ZumaEngine engine;
  final double animationValue; // For pulsing glows, rotating coins & skull eyes

  ZumaPainter({
    required this.engine,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Virtual coordinate system is 1000 x 750
    // Scale and translate canvas to fit actual screen size maintaining aspect ratio
    final double scaleX = size.width / 1000.0;
    final double scaleY = size.height / 750.0;
    final double scale = math.min(scaleX, scaleY);

    final double offsetX = (size.width - 1000.0 * scale) / 2.0;
    final double offsetY = (size.height - 750.0 * scale) / 2.0;

    canvas.save();
    canvas.translate(offsetX, offsetY);
    canvas.scale(scale, scale);

    // 1. Draw Temple Stone Floor & Runes
    _drawTempleBackground(canvas);

    // 2. Draw Carved Stone Track Groove
    _drawTrackGroove(canvas);

    // 3. Draw Skull Pit (Destination)
    _drawSkullPit(canvas);

    // 4. Draw Bonus Coins
    _drawBonusCoins(canvas);

    // 5. Draw Chain Marbles
    _drawMarbleChain(canvas);

    // 6. Draw Frog Shooter (Center)
    _drawFrogShooter(canvas);

    // 7. Draw Active Bullet Marble
    _drawBullet(canvas);

    // 8. Draw Particles & Visual Effects
    _drawParticles(canvas);

    // 9. Draw Floating Texts
    _drawFloatingTexts(canvas);

    canvas.restore();
  }

  void _drawTempleBackground(Canvas canvas) {
    const Rect bounds = Rect.fromLTWH(0, 0, 1000, 750);

    // Dark Mayan Slate / Sandstone base
    final Paint bgPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 1.1,
        colors: [
          const Color(0xFF1E242B),
          const Color(0xFF13171C),
          const Color(0xFF0B0D10),
        ],
      ).createShader(bounds);
    canvas.drawRect(bounds, bgPaint);

    // Carved stone tiles grid
    final Paint tileLinePaint = Paint()
      ..color = const Color(0x18FFFFFF)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const double tileSize = 100.0;
    for (double x = 0; x <= 1000; x += tileSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, 750), tileLinePaint);
    }
    for (double y = 0; y <= 750; y += tileSize) {
      canvas.drawLine(Offset(0, y), Offset(1000, y), tileLinePaint);
    }

    // Temple theme corner accents
    final Color themeCol = engine.track.templeThemeColor;
    final Paint glowAccent = Paint()
      ..color = themeCol.withAlpha(20)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 60);

    canvas.drawCircle(const Offset(100, 100), 140, glowAccent);
    canvas.drawCircle(const Offset(900, 100), 140, glowAccent);
    canvas.drawCircle(const Offset(100, 650), 140, glowAccent);
    canvas.drawCircle(const Offset(900, 650), 140, glowAccent);
  }

  void _drawTrackGroove(Canvas canvas) {
    final Path trackPath = engine.track.evaluator.getVisualPath();

    // 1. Deep carved shadow (outer dark channel)
    final Paint grooveShadow = Paint()
      ..color = const Color(0xFF000000)
      ..strokeWidth = 38.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(trackPath, grooveShadow);

    // 2. Stone channel bed
    final Paint grooveBed = Paint()
      ..color = const Color(0xFF1A1F26)
      ..strokeWidth = 32.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(trackPath, grooveBed);

    // 3. Golden runic track inner edge line
    final Paint runeEdge = Paint()
      ..color = const Color(0x35FBBF24)
      ..strokeWidth = 2.0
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
    canvas.rotate(skullAngle + math.pi); // Face towards arriving marbles

    // Swirling dark vortex behind skull
    final Paint vortexPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          inDanger ? const Color(0xAAEF4444) : const Color(0xAA8B5CF6),
          Colors.transparent,
        ],
      ).createShader(const Rect.fromLTWH(-40, -40, 80, 80));
    canvas.drawCircle(Offset.zero, 38, vortexPaint);

    // Carved Stone Skull Head
    final Paint skullPaint = Paint()..color = const Color(0xFF374151);
    canvas.drawOval(const Rect.fromLTWH(-28, -26, 56, 52), skullPaint);

    // Jaw / Teeth
    final Paint jawPaint = Paint()..color = const Color(0xFF1F2937);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-18, 12, 36, 18), const Radius.circular(6)),
      jawPaint,
    );

    // Deep Eye Sockets
    final Paint socketPaint = Paint()..color = const Color(0xFF111827);
    canvas.drawCircle(const Offset(-11, -6), 8.5, socketPaint);
    canvas.drawCircle(const Offset(11, -6), 8.5, socketPaint);

    // Glowing menacing eyes (pulsing red in danger, amber when calm)
    final double pulse = 0.6 + 0.4 * math.sin(animationValue * math.pi * 4);
    final Color eyeColor = inDanger
        ? Color.lerp(const Color(0xFFDC2626), const Color(0xFFEF4444), pulse)!
        : const Color(0xFFFBBF24);

    final Paint eyeGlow = Paint()
      ..color = eyeColor
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, inDanger ? 8.0 : 4.0);
    canvas.drawCircle(const Offset(-11, -6), 4.5, eyeGlow);
    canvas.drawCircle(const Offset(11, -6), 4.5, eyeGlow);

    final Paint eyeCore = Paint()..color = const Color(0xFFFFFFFF);
    canvas.drawCircle(const Offset(-11, -6), 2.0, eyeCore);
    canvas.drawCircle(const Offset(11, -6), 2.0, eyeCore);

    canvas.restore();
  }

  void _drawBonusCoins(Canvas canvas) {
    for (final coin in engine.bonusCoins) {
      if (!coin.active) continue;

      canvas.save();
      canvas.translate(coin.position.dx, coin.position.dy);

      // Rotating gold sparkle rays
      final double rayAngle = coin.rotation;
      final Paint rayPaint = Paint()
        ..color = const Color(0x66FDE68A)
        ..strokeWidth = 2.0;
      for (int i = 0; i < 8; i++) {
        final double a = rayAngle + i * (math.pi / 4);
        canvas.drawLine(
          Offset(math.cos(a) * 16, math.sin(a) * 16),
          Offset(math.cos(a) * 26, math.sin(a) * 26),
          rayPaint,
        );
      }

      // Coin base 3D medallion
      final Paint coinBase = Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.3),
          colors: [
            Color(0xFFFFFBEB),
            Color(0xFFFBBF24),
            Color(0xFFB45309),
          ],
        ).createShader(const Rect.fromLTWH(-18, -18, 36, 36));
      canvas.drawCircle(Offset.zero, 18, coinBase);

      // Rim
      final Paint rimPaint = Paint()
        ..color = const Color(0xFF92400E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawCircle(Offset.zero, 18, rimPaint);

      // Center Aztec Sun Glyph
      final Paint glyphPaint = Paint()
        ..color = const Color(0xFF78350F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawCircle(Offset.zero, 8, glyphPaint);
      canvas.drawCircle(Offset.zero, 3, Paint()..color = const Color(0xFF78350F));

      canvas.restore();
    }
  }

  void _drawMarbleChain(Canvas canvas) {
    // Draw in reverse order (rear to front) for proper depth overlapping
    for (int i = engine.chain.length - 1; i >= 0; i--) {
      final Marble m = engine.chain[i];
      final Offset pos = engine.track.evaluator.getPointAtDistance(m.distance);

      _drawSingleMarble(canvas, pos, m.color, m.powerUp, m.rollAngle, m.scale);
    }
  }

  void _drawSingleMarble(
    Canvas canvas,
    Offset center,
    MarbleColor color,
    PowerUpType powerUp,
    double rollAngle,
    double scale,
  ) {
    final double r = ZumaPhysics.marbleRadius * scale;
    if (r <= 0.5) return;

    final Rect rect = Rect.fromCircle(center: center, radius: r);

    // 1. Soft bottom drop shadow onto track bed
    final Paint shadowPaint = Paint()
      ..color = const Color(0x66000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0);
    canvas.drawCircle(center + const Offset(2.0, 4.0), r * 0.95, shadowPaint);

    // 2. Realistic 3D Sphere Radial Gradient
    final Paint spherePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.38, -0.38), // Top-left specular light
        radius: 0.95,
        stops: const [0.0, 0.25, 0.72, 1.0],
        colors: [
          color.glowColor,
          color.primaryColor,
          color.shadowColor,
          const Color(0xFF0A0F16),
        ],
      ).createShader(rect);
    canvas.drawCircle(center, r, spherePaint);

    // 3. Dark Outer Rim Bevel
    final Paint rimPaint = Paint()
      ..color = const Color(0x55000000)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5 * scale;
    canvas.drawCircle(center, r, rimPaint);

    // 4. Power-Up Glyph Inside Marble (if applicable)
    if (powerUp != PowerUpType.none) {
      _drawPowerUpGlyph(canvas, center, powerUp, scale);
    }

    // 5. Bright Curvature Specular White Reflection Highlight
    final Paint highlightPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.45, -0.45),
        radius: 0.45,
        colors: [
          Colors.white.withAlpha(220),
          Colors.white.withAlpha(0),
        ],
      ).createShader(rect);
    canvas.drawCircle(center + Offset(-r * 0.35, -r * 0.35), r * 0.4, highlightPaint);
  }

  void _drawPowerUpGlyph(Canvas canvas, Offset center, PowerUpType type, double scale) {
    final Paint glyphPaint = Paint()
      ..color = Colors.white
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0 * scale;

    switch (type) {
      case PowerUpType.bomb:
        // Bomb circle with burning fuse
        canvas.drawCircle(center + Offset(0, 2 * scale), 5 * scale, Paint()..color = const Color(0xFF1F2937));
        canvas.drawCircle(center + Offset(0, 2 * scale), 5 * scale, glyphPaint);
        canvas.drawLine(
          center + Offset(0, -3 * scale),
          center + Offset(4 * scale, -7 * scale),
          glyphPaint..strokeWidth = 1.5 * scale,
        );
        // Fuse spark
        canvas.drawCircle(
          center + Offset(4 * scale, -7 * scale),
          2.0 * scale,
          Paint()..color = const Color(0xFFFBBF24),
        );
        break;

      case PowerUpType.reverse:
        // Rewind double left arrows <<
        final Path p = Path()
          ..moveTo(center.dx - 1 * scale, center.dy - 5 * scale)
          ..lineTo(center.dx - 6 * scale, center.dy)
          ..lineTo(center.dx - 1 * scale, center.dy + 5 * scale)
          ..moveTo(center.dx + 5 * scale, center.dy - 5 * scale)
          ..lineTo(center.dx, center.dy)
          ..lineTo(center.dx + 5 * scale, center.dy + 5 * scale);
        canvas.drawPath(p, glyphPaint);
        break;

      case PowerUpType.slow:
        // Snowflake ❄️
        for (int i = 0; i < 3; i++) {
          final double a = i * (math.pi / 3);
          canvas.drawLine(
            center + Offset(math.cos(a) * 6 * scale, math.sin(a) * 6 * scale),
            center - Offset(math.cos(a) * 6 * scale, math.sin(a) * 6 * scale),
            glyphPaint,
          );
        }
        break;

      case PowerUpType.accuracy:
        // Crosshair 🎯
        canvas.drawCircle(center, 5 * scale, glyphPaint);
        canvas.drawLine(center + Offset(-7 * scale, 0), center + Offset(7 * scale, 0), glyphPaint);
        canvas.drawLine(center + Offset(0, -7 * scale), center + Offset(0, 7 * scale), glyphPaint);
        break;

      case PowerUpType.none:
        break;
    }
  }

  void _drawFrogShooter(Canvas canvas) {
    final Offset pos = engine.track.frogPosition;
    final double angle = engine.frogAngle;

    canvas.save();
    canvas.translate(pos.dx, pos.dy);

    // Laser sight line (if accuracy power-up is active)
    if (engine.accuracyTimer > 0) {
      final Paint laserPaint = Paint()
        ..color = const Color(0xCC00F5D4)
        ..strokeWidth = 2.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);
      final double endX = math.cos(angle) * 750.0;
      final double endY = math.sin(angle) * 750.0;
      canvas.drawLine(Offset.zero, Offset(endX, endY), laserPaint);

      final Paint coreLaser = Paint()
        ..color = Colors.white
        ..strokeWidth = 1.0;
      canvas.drawLine(Offset.zero, Offset(endX, endY), coreLaser);
    }

    // Rotate frog body towards target
    canvas.rotate(angle);

    // 1. Stone pedestal platform shadow
    final Paint pedestalShadow = Paint()
      ..color = const Color(0x99000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12.0);
    canvas.drawCircle(const Offset(0, 6), 54, pedestalShadow);

    // 2. Carved Stone Pedestal
    final Paint pedestal = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFF374151), Color(0xFF1F2937), Color(0xFF111827)],
      ).createShader(const Rect.fromLTWH(-52, -52, 104, 104));
    canvas.drawCircle(Offset.zero, 52, pedestal);

    // Aztec gold circular border
    final Paint goldRing = Paint()
      ..color = const Color(0xFFD97706)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;
    canvas.drawCircle(Offset.zero, 50, goldRing);

    // 3. Frog Body (Obsidian / Jade green carved stone)
    final Paint frogBody = Paint()
      ..shader = const RadialGradient(
        center: Alignment(0.0, -0.2),
        colors: [
          Color(0xFF10B981), // Jade Green
          Color(0xFF047857),
          Color(0xFF064E3B),
        ],
      ).createShader(const Rect.fromLTWH(-40, -38, 80, 76));

    // Frog rear thighs
    canvas.drawOval(const Rect.fromLTWH(-44, -36, 28, 48), frogBody);
    canvas.drawOval(const Rect.fromLTWH(-44, -12, 28, 48), frogBody);

    // Frog central torso
    canvas.drawOval(const Rect.fromLTWH(-32, -30, 64, 60), frogBody);

    // Frog Head snout (facing positive X)
    final Path headPath = Path()
      ..moveTo(0, -28)
      ..quadraticBezierTo(42, -26, 46, 0)
      ..quadraticBezierTo(42, 26, 0, 28)
      ..close();
    canvas.drawPath(headPath, frogBody);

    // 4. Gold Spine Engravings
    final Paint spinePaint = Paint()
      ..color = const Color(0xFFFBBF24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawLine(const Offset(-24, 0), const Offset(12, 0), spinePaint);

    // 5. Frog Eyes (Glowing Aztec Topaz Gems)
    final Paint eyeSocket = Paint()..color = const Color(0xFF064E3B);
    canvas.drawCircle(const Offset(24, -22), 9, eyeSocket);
    canvas.drawCircle(const Offset(24, 22), 9, eyeSocket);

    final Paint eyeGem = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.3, -0.3),
        colors: [Color(0xFFFEF08A), Color(0xFFF59E0B), Color(0xFF78350F)],
      ).createShader(const Rect.fromLTWH(15, -31, 18, 18));
    canvas.drawCircle(const Offset(24, -22), 7, eyeGem);
    canvas.drawCircle(const Offset(24, 22), 7, eyeGem);

    // Pupils facing forward
    canvas.drawCircle(const Offset(26, -22), 2.5, Paint()..color = const Color(0xFF111827));
    canvas.drawCircle(const Offset(26, 22), 2.5, Paint()..color = const Color(0xFF111827));

    // 6. Next Marble (Nestled on Frog's Back)
    _drawSingleMarble(
      canvas,
      const Offset(-16, 0),
      engine.nextColor,
      PowerUpType.none,
      0.0,
      0.72, // Slightly smaller preview
    );

    // 7. Loaded Active Marble (Held in Frog's Mouth)
    _drawSingleMarble(
      canvas,
      const Offset(34, 0),
      engine.loadedColor,
      PowerUpType.none,
      0.0,
      1.0,
    );

    canvas.restore();
  }

  void _drawBullet(Canvas canvas) {
    final BulletMarble? b = engine.bullet;
    if (b == null || !b.active) return;

    final Offset pos = Offset(b.x, b.y);

    // Motion Trail Glow
    final double angle = math.atan2(b.vy, b.vx);
    final Paint trailPaint = Paint()
      ..color = b.color.glowColor.withAlpha(90)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8.0);
    final Offset tail = pos - Offset(math.cos(angle) * 35.0, math.sin(angle) * 35.0);
    canvas.drawLine(tail, pos, trailPaint..strokeWidth = 14.0);

    // Bullet Marble
    _drawSingleMarble(canvas, pos, b.color, b.powerUp, 0.0, 1.0);
  }

  void _drawParticles(Canvas canvas) {
    for (final p in engine.particles) {
      final double progress = (p.life / p.maxLife).clamp(0.0, 1.0);
      final Paint pPaint = Paint()
        ..color = p.color.withAlpha((progress * 255).round())
        ..style = PaintingStyle.fill;

      if (p.sparkle) {
        // Star cross
        final double s = p.size * progress;
        canvas.drawLine(Offset(p.x - s, p.y), Offset(p.x + s, p.y), pPaint..strokeWidth = 1.5);
        canvas.drawLine(Offset(p.x, p.y - s), Offset(p.x, p.y + s), pPaint..strokeWidth = 1.5);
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
          fontSize: 18.0 * t.scale,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
          shadows: [
            Shadow(
              color: Colors.black.withAlpha((alpha * 200).round()),
              offset: const Offset(2, 2),
              blurRadius: 4.0,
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
