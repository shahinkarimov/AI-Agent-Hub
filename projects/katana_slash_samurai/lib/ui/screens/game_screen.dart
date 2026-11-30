import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import '../../core/storage/save_manager.dart';
import '../../game/engine/katana_engine.dart';
import '../../game/models/game_types.dart';
import '../../game/rendering/katana_painter.dart';
import '../app_theme.dart';

class GameScreen extends StatefulWidget {
  final GameMode mode;

  const GameScreen({super.key, required this.mode});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with SingleTickerProviderStateMixin {
  late final KatanaEngine engine;
  late final Ticker _ticker;
  late final FocusNode _focusNode;
  Duration _lastElapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    engine = KatanaEngine(mode: widget.mode);
    _focusNode = FocusNode();

    // Start 60fps Game Loop
    _ticker = createTicker((elapsed) {
      if (_lastElapsed == Duration.zero) {
        _lastElapsed = elapsed;
        return;
      }
      final double dt = (elapsed - _lastElapsed).inMicroseconds / 1000000.0;
      _lastElapsed = elapsed;

      // Cap dt to prevent delta spikes on lag
      final double safeDt = dt.clamp(0.001, 0.05);
      engine.update(safeDt);
    });
    _ticker.start();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _ticker.dispose();
    super.dispose();
  }

  void _onKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return;

    if (event.logicalKey == LogicalKeyboardKey.space ||
        event.logicalKey == LogicalKeyboardKey.keyP) {
      engine.togglePause();
    } else if (event.logicalKey == LogicalKeyboardKey.escape) {
      if (engine.isGameOver || engine.isPaused) {
        Navigator.of(context).pop();
      } else {
        engine.togglePause();
      }
    } else if (event.logicalKey == LogicalKeyboardKey.keyR) {
      engine.restart();
    }
  }

  void _onPointerDown(PointerDownEvent event) {
    engine.onPointerDown(event.localPosition);
  }

  void _onPointerMove(PointerMoveEvent event) {
    engine.onPointerMove(event.localPosition);
  }

  void _onPointerUp(PointerUpEvent event) {
    engine.onPointerUp();
  }

  @override
  Widget build(BuildContext context) {
    final save = SaveManager.instance;
    final dojoTheme = save.selectedDojo;
    final bladeSkin = save.selectedBlade;

    return Scaffold(
      backgroundColor: Colors.black,
      body: KeyboardListener(
        focusNode: _focusNode,
        autofocus: true,
        onKeyEvent: _onKeyEvent,
        child: LayoutBuilder(
          builder: (context, constraints) {
            engine.updateScreenSize(Size(constraints.maxWidth, constraints.maxHeight));

            return Stack(
              children: [
                // 1. Gesture Tracking & Custom Painter
                Positioned.fill(
                  child: Listener(
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: _onPointerDown,
                    onPointerMove: _onPointerMove,
                    onPointerUp: _onPointerUp,
                    child: AnimatedBuilder(
                      animation: engine,
                      builder: (context, _) {
                        return CustomPaint(
                          painter: KatanaPainter(
                            dojoTheme: dojoTheme,
                            bladeSkin: bladeSkin,
                            fruits: engine.fruits,
                            halfFruits: engine.halfFruits,
                            particles: engine.particles,
                            stains: engine.stains,
                            bladeTrail: engine.bladeTrail,
                            floatingScores: engine.floatingScores,
                            animationTime: engine.animationTime,
                            isFrozen: engine.isFrozen,
                            isFrenzy: engine.isFrenzy,
                          ),
                          size: Size(constraints.maxWidth, constraints.maxHeight),
                        );
                      },
                    ),
                  ),
                ),

              // 2. Top HUD Overlay
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: AnimatedBuilder(
                    animation: engine,
                    builder: (context, _) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Score & Mode indicator
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.stars, color: AppTheme.accentGold, size: 28),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${engine.score}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 36,
                                      fontWeight: FontWeight.w900,
                                      shadows: [
                                        Shadow(
                                          blurRadius: 12,
                                          color: AppTheme.accentGold,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              // Active Buff Tags
                              Row(
                                children: [
                                  if (engine.isFrozen)
                                    _buildBuffTag('❄ BUZ', const Color(0xFF00E5FF)),
                                  if (engine.isFrenzy)
                                    _buildBuffTag('🔥 FRENZİ', const Color(0xFFFF3D00)),
                                  if (engine.isDouble)
                                    _buildBuffTag('⚡ 2X XAL', const Color(0xFFFFD600)),
                                ],
                              ),
                            ],
                          ),

                          // Center Lives or Timer
                          if (widget.mode == GameMode.classic)
                            _buildLivesIndicator(engine.lives)
                          else
                            _buildTimerIndicator(engine.timeRemaining),

                          // Pause Button
                          IconButton(
                            icon: const Icon(Icons.pause_circle_filled, color: Colors.white, size: 38),
                            onPressed: () {
                              engine.togglePause();
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),

              // 3. Pause Modal Overlay
              AnimatedBuilder(
                animation: engine,
                builder: (context, _) {
                  if (!engine.isPaused || engine.isGameOver) {
                    return const SizedBox.shrink();
                  }
                  return _buildPauseDialog();
                },
              ),

              // 4. Game Over Modal Overlay
              AnimatedBuilder(
                animation: engine,
                builder: (context, _) {
                  if (!engine.isGameOver) {
                    return const SizedBox.shrink();
                  }
                  return _buildGameOverDialog();
                },
              ),
            ],
          );
        },
      ),
    ),
  );
  }

  Widget _buildBuffTag(String label, Color color) {
    return Container(
      margin: const EdgeInsets.only(top: 4, right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildLivesIndicator(int lives) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        final bool isAlive = index < lives;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Icon(
            isAlive ? Icons.favorite : Icons.close,
            color: isAlive ? const Color(0xFFFF1744) : Colors.grey.withValues(alpha: 0.6),
            size: 30,
            shadows: isAlive
                ? [
                    const Shadow(
                      blurRadius: 10,
                      color: Color(0xFFFF1744),
                    ),
                  ]
                : null,
          ),
        );
      }),
    );
  }

  Widget _buildTimerIndicator(double seconds) {
    final int sec = seconds.ceil();
    final Color color = sec <= 10 ? const Color(0xFFFF1744) : AppTheme.accentGold;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer, color: color, size: 20),
          const SizedBox(width: 6),
          Text(
            '$sec s',
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPauseDialog() {
    return Container(
      color: Colors.black.withValues(alpha: 0.75),
      child: Center(
        child: Container(
          width: 340,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: AppTheme.surfaceCard,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.accentGold, width: 2),
            boxShadow: [
              BoxShadow(
                color: AppTheme.accentGold.withValues(alpha: 0.3),
                blurRadius: 20,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'OYUN DAYANDIRILDI',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 24),
              _buildModalButton(
                label: 'DAVAM ET',
                icon: Icons.play_arrow,
                color: AppTheme.accentGold,
                onTap: () => engine.togglePause(),
              ),
              const SizedBox(height: 12),
              _buildModalButton(
                label: 'YENİDƏN BAŞLA',
                icon: Icons.refresh,
                color: const Color(0xFF3B82F6),
                onTap: () => engine.restart(),
              ),
              const SizedBox(height: 12),
              _buildModalButton(
                label: 'ƏSAS MENYU',
                icon: Icons.home,
                color: const Color(0xFFEF4444),
                onTap: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGameOverDialog() {
    final save = SaveManager.instance;
    final int bestScore = save.highScores[widget.mode] ?? 0;
    final bool isNewRecord = engine.score >= bestScore && engine.score > 0;
    final int earnedCoins = (engine.score * 0.25).round();

    return Container(
      color: Colors.black.withValues(alpha: 0.85),
      child: Center(
        child: Container(
          width: 360,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF2C1518),
                Color(0xFF1E293B),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.accentGold, width: 2),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryCrimson.withValues(alpha: 0.4),
                blurRadius: 25,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isNewRecord)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.accentGold,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    '★ YENİ REKORD! ★',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              Text(
                widget.mode == GameMode.zen || widget.mode == GameMode.arcade
                    ? 'VAXT BİTDİ!'
                    : 'TƏLİM BAŞA ÇATDI!',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 18),

              // Score Display
              Container(
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.surfaceCardLight),
                ),
                child: Column(
                  children: [
                    const Text(
                      'TOPLANAN XAL',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${engine.score}',
                      style: const TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.accentGold,
                      ),
                    ),
                    const Divider(color: AppTheme.surfaceCardLight, height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatMini('Kəsilən', '${engine.fruitsSlicedTotal}'),
                        _buildStatMini('Maks Kombo', 'x${engine.maxComboThisGame}'),
                        _buildStatMini('Qazanılan', '+$earnedCoins Qızıl'),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),
              _buildModalButton(
                label: 'YENİDƏN OYNA',
                icon: Icons.refresh,
                color: AppTheme.accentGold,
                onTap: () => engine.restart(),
              ),
              const SizedBox(height: 10),
              _buildModalButton(
                label: 'ƏSAS MENYU',
                icon: Icons.home,
                color: AppTheme.surfaceCardLight,
                onTap: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatMini(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildModalButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: color == AppTheme.accentGold ? Colors.black : Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        icon: Icon(icon, size: 20),
        label: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1),
        ),
        onPressed: onTap,
      ),
    );
  }
}
