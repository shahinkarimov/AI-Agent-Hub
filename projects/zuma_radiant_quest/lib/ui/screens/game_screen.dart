import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import '../../core/audio/sound_manager.dart';
import '../../core/storage/save_manager.dart';
import '../app_theme.dart';
import '../../game/engine/zuma_engine.dart';
import '../../game/models/game_types.dart';
import '../../game/models/level_track.dart';
import '../../game/rendering/zuma_painter.dart';

class GameScreen extends StatefulWidget {
  final int levelIndex;

  const GameScreen({super.key, required this.levelIndex});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with SingleTickerProviderStateMixin {
  late LevelTrack _track;
  late ZumaEngine _engine;
  late Ticker _ticker;

  final SaveManager _save = SaveManager.instance;
  final SoundManager _audio = SoundManager.instance;

  Duration _lastTime = Duration.zero;
  double _animTime = 0.0;
  bool _isPaused = false;
  bool _dialogShowing = false;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    final levels = LevelTrack.getAllLevels();
    final int idx = (widget.levelIndex - 1).clamp(0, levels.length - 1);
    _track = levels[idx];
    _engine = ZumaEngine(track: _track);

    _audio.playBgm(_track.levelNumber);

    _ticker = createTicker((elapsed) {
      if (_lastTime == Duration.zero) {
        _lastTime = elapsed;
        return;
      }
      final double dt = (elapsed - _lastTime).inMicroseconds / 1000000.0;
      _lastTime = elapsed;

      if (!_isPaused && mounted) {
        final double clampedDt = dt.clamp(0.0, 0.045);
        _engine.update(clampedDt);
        _animTime += clampedDt;

        if (_engine.status == GameStatus.levelClear && !_dialogShowing) {
          _dialogShowing = true;
          _save.recordLevelComplete(_track.levelNumber, _engine.score, _engine.coinsEarned);
          WidgetsBinding.instance.addPostFrameCallback((_) => _showLevelClearDialog());
        } else if (_engine.status == GameStatus.gameOver && !_dialogShowing) {
          _dialogShowing = true;
          WidgetsBinding.instance.addPostFrameCallback((_) => _showGameOverDialog());
        }

        setState(() {});
      }
    });

    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Offset _screenToVirtual(Offset screenPos, Size screenSize) {
    final double scale = math.min(screenSize.width / 1000.0, screenSize.height / 750.0);
    final double offsetX = (screenSize.width - 1000.0 * scale) / 2.0;
    final double offsetY = (screenSize.height - 750.0 * scale) / 2.0;
    return Offset(
      (screenPos.dx - offsetX) / scale,
      (screenPos.dy - offsetY) / scale,
    );
  }

  void _handlePointerHover(PointerHoverEvent event, Size screenSize) {
    if (_isPaused) return;
    final virtualPos = _screenToVirtual(event.localPosition, screenSize);
    _engine.setAimTarget(virtualPos);
  }

  void _handlePointerMove(PointerMoveEvent event, Size screenSize) {
    if (_isPaused) return;
    final virtualPos = _screenToVirtual(event.localPosition, screenSize);
    _engine.setAimTarget(virtualPos);
  }

  void _handlePointerDown(PointerDownEvent event, Size screenSize) {
    if (_isPaused || _dialogShowing) return;

    final virtualPos = _screenToVirtual(event.localPosition, screenSize);
    _engine.setAimTarget(virtualPos);

    // Right-click or tapping directly on frog swaps marble
    if (event.buttons == kSecondaryMouseButton ||
        (virtualPos - _track.frogPosition).distance < 45.0) {
      _engine.swapMarbles();
    } else {
      // Left-click or tap fires projectile
      _engine.shoot();
    }
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.space) {
        _engine.swapMarbles();
      } else if (event.logicalKey == LogicalKeyboardKey.keyP ||
                 event.logicalKey == LogicalKeyboardKey.escape) {
        _togglePause();
      }
    }
  }

  void _togglePause() {
    if (_dialogShowing) return;
    setState(() {
      _isPaused = !_isPaused;
    });
    if (_isPaused) {
      _showPauseDialog();
    }
  }

  void _restartLevel() {
    setState(() {
      _engine.init();
      _isPaused = false;
      _dialogShowing = false;
    });
  }

  void _nextLevel() {
    final levels = LevelTrack.getAllLevels();
    final int nextIdx = _track.levelNumber < levels.length ? _track.levelNumber + 1 : 1;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => GameScreen(levelIndex: nextIdx)),
    );
  }

  void _showPauseDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.panelBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppTheme.gold, width: 2),
        ),
        title: const Center(
          child: Text(
            'OYUN FASİLƏDƏDİR',
            style: TextStyle(fontWeight: FontWeight.w900, color: AppTheme.gold, letterSpacing: 1.5),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Davam etmək üçün seçim edin:',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 20),
            _buildDialogButton(
              label: 'DAVAM ET',
              color: AppTheme.jade,
              onTap: () {
                Navigator.pop(ctx);
                setState(() => _isPaused = false);
              },
            ),
            const SizedBox(height: 12),
            _buildDialogButton(
              label: 'YENİDƏN BAŞLA',
              color: const Color(0xFF3B82F6),
              onTap: () {
                Navigator.pop(ctx);
                _restartLevel();
              },
            ),
            const SizedBox(height: 12),
            _buildDialogButton(
              label: 'BAŞ MENYU',
              color: const Color(0xFFEF4444),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showLevelClearDialog() {
    int stars = 1;
    if (_engine.score >= 10000) {
      stars = 3;
    } else if (_engine.score >= 5000) {
      stars = 2;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.panelBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppTheme.jade, width: 2.5),
        ),
        title: const Center(
          child: Text(
            '★ MƏRHƏLƏ TAMAMLANDI! ★',
            style: TextStyle(fontWeight: FontWeight.w900, color: AppTheme.jade, letterSpacing: 1.2),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Stars
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int s = 1; s <= 3; s++)
                  Icon(
                    Icons.star_rounded,
                    size: 42,
                    color: s <= stars ? AppTheme.gold : Colors.white24,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Toplanmış Xal: ${_engine.score}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 6),
            Text(
              'Qazanılmış Qızıl: +${_engine.coinsEarned}',
              style: const TextStyle(fontSize: 16, color: AppTheme.gold, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            if (_track.levelNumber < 10)
              _buildDialogButton(
                label: 'NÖVBƏTİ MƏRHƏLƏ',
                color: AppTheme.gold,
                textColor: const Color(0xFF1F2937),
                onTap: () {
                  Navigator.pop(ctx);
                  _nextLevel();
                },
              ),
            if (_track.levelNumber < 10) const SizedBox(height: 12),
            _buildDialogButton(
              label: 'YENİDƏN OYNA',
              color: const Color(0xFF3B82F6),
              onTap: () {
                Navigator.pop(ctx);
                _restartLevel();
              },
            ),
            const SizedBox(height: 12),
            _buildDialogButton(
              label: 'BAŞ MENYU',
              color: const Color(0xFF475569),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.panelBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFEF4444), width: 2.5),
        ),
        title: const Center(
          child: Text(
            '💀 OYUN BİTDİ!',
            style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFEF4444), letterSpacing: 1.5),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Zəncir Qədim Kəllənin ağzına çatdı!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 15),
            ),
            const SizedBox(height: 14),
            Text(
              'Xalınız: ${_engine.score}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 22),
            _buildDialogButton(
              label: 'YENİDƏN CƏHD ET',
              color: AppTheme.gold,
              textColor: const Color(0xFF1F2937),
              onTap: () {
                Navigator.pop(ctx);
                _restartLevel();
              },
            ),
            const SizedBox(height: 12),
            _buildDialogButton(
              label: 'BAŞ MENYU',
              color: const Color(0xFF475569),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDialogButton({
    required String label,
    required Color color,
    Color textColor = Colors.white,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: onTap,
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final Size screenSize = Size(constraints.maxWidth, constraints.maxHeight);

          return Focus(
            focusNode: _focusNode,
            autofocus: true,
            onKeyEvent: (node, event) {
              _handleKeyEvent(event);
              return KeyEventResult.handled;
            },
            child: Listener(
              onPointerHover: (e) => _handlePointerHover(e, screenSize),
              onPointerMove: (e) => _handlePointerMove(e, screenSize),
              onPointerDown: (e) => _handlePointerDown(e, screenSize),
              child: Stack(
                children: [
                  // Game CustomPainter Canvas
                  Positioned.fill(
                    child: CustomPaint(
                      painter: ZumaPainter(
                        engine: _engine,
                        animationValue: _animTime,
                      ),
                    ),
                  ),

                  // Top HUD Overlay
                  Positioned(
                    top: 12,
                    left: 16,
                    right: 16,
                    child: SafeArea(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppTheme.panelBg.withAlpha(210),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppTheme.gold.withAlpha(120), width: 1.2),
                          boxShadow: const [
                            BoxShadow(color: Colors.black45, blurRadius: 10, offset: Offset(0, 4)),
                          ],
                        ),
                        child: Row(
                          children: [
                            // Back Button
                            IconButton(
                              icon: const Icon(Icons.arrow_back, color: AppTheme.gold),
                              tooltip: 'Geri',
                              onPressed: () {
                                _audio.playSfx('click');
                                Navigator.pop(context);
                              },
                            ),
                            const SizedBox(width: 8),

                            // Level Title
                            Text(
                              'Mərhələ ${_track.levelNumber}: ${_track.titleAz}',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const Spacer(),

                            // Zuma Progress Bar
                            Container(
                              width: 140,
                              height: 18,
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E293B),
                                borderRadius: BorderRadius.circular(9),
                                border: Border.all(
                                  color: _engine.status == GameStatus.zumaMode ? AppTheme.gold : Colors.white24,
                                  width: 1.5,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(9),
                                child: LinearProgressIndicator(
                                  value: _engine.zumaProgress,
                                  backgroundColor: Colors.transparent,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    _engine.status == GameStatus.zumaMode
                                        ? AppTheme.gold
                                        : AppTheme.jade,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),

                            // Score Counter
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E293B),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppTheme.gold.withAlpha(80)),
                              ),
                              child: Text(
                                'Xal: ${_engine.score}',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: AppTheme.gold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),

                            // Coins
                            Row(
                              children: [
                                const Icon(Icons.monetization_on, color: AppTheme.gold, size: 20),
                                const SizedBox(width: 4),
                                Text(
                                  '${_save.coins + _engine.coinsEarned}',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 12),

                            // Pause Button
                            IconButton(
                              icon: const Icon(Icons.pause, color: AppTheme.gold),
                              tooltip: 'Fasilə (P)',
                              onPressed: _togglePause,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
