import 'package:flutter/material.dart';
import '../../core/audio/sound_manager.dart';
import '../../core/storage/save_manager.dart';
import '../../game/models/shop_and_quests.dart';
import '../app_theme.dart';
import 'game_screen.dart';
import 'guide_screen.dart';
import 'level_select_screen.dart';
import 'quests_screen.dart';
import 'shop_screen.dart';

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  final SaveManager _save = SaveManager.instance;
  final SoundManager _audio = SoundManager.instance;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _audio.playMusicTheme(_save.selectedMusic);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Aztec Temple Pattern
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.25,
                  colors: [
                    Color(0xFF1E2836),
                    Color(0xFF111822),
                    Color(0xFF080C12),
                  ],
                ),
              ),
            ),
          ),

          // Central Menu Panel
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Animated Aztec Sun Medallion & Glowing Logo
                  AnimatedBuilder(
                    animation: _animController,
                    builder: (context, child) {
                      return Transform.rotate(
                        angle: _animController.value * 0.1 - 0.05,
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const RadialGradient(
                              colors: [Color(0xFFFFFBEB), AppTheme.gold, Color(0xFFB45309)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.gold.withAlpha(150),
                                blurRadius: 32,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Icon(Icons.shield, size: 54, color: Color(0xFF78350F)),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // Game Title
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [Color(0xFFFFFBEB), AppTheme.gold, Color(0xFFF59E0B)],
                    ).createShader(bounds),
                    child: const Text(
                      'ZUMA RADIANT QUEST',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2.5,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Qədim Mayya Məbədinin Parlaq Zümrüd və Kosmik Macərası',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF94A3B8),
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Coins, Unlocked Level & Selected Skin Status Card
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppTheme.panelBg.withAlpha(210),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.gold.withAlpha(120), width: 1.5),
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 20,
                      runSpacing: 8,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.monetization_on, color: AppTheme.gold, size: 22),
                            const SizedBox(width: 6),
                            Text(
                              '${_save.coins} Qızıl',
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star, color: AppTheme.gold, size: 22),
                            const SizedBox(width: 6),
                            Text(
                              'Açıq Mərhələ: ${_save.unlockedLevel}/10',
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(_save.selectedShooter.icon, color: _save.selectedShooter.primaryColor, size: 22),
                            const SizedBox(width: 6),
                            Text(
                              _save.selectedShooter.titleAz,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: _save.selectedShooter.primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),

                  // Menu Buttons
                  _buildMenuButton(
                    icon: Icons.play_arrow_rounded,
                    label: 'OYNA',
                    color: AppTheme.gold,
                    textColor: const Color(0xFF1F2937),
                    onTap: () {
                      _audio.playSfx('click');
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => GameScreen(levelIndex: _save.unlockedLevel.clamp(1, 10)),
                        ),
                      ).then((_) => setState(() {}));
                    },
                  ),
                  const SizedBox(height: 12),

                  _buildMenuButton(
                    icon: Icons.grid_view_rounded,
                    label: 'MƏRHƏLƏ SEÇİMİ (10 Mərhələ)',
                    color: const Color(0xFF1E293B),
                    textColor: Colors.white,
                    borderColor: AppTheme.jade,
                    onTap: () {
                      _audio.playSfx('click');
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LevelSelectScreen()),
                      ).then((_) => setState(() {}));
                    },
                  ),
                  const SizedBox(height: 12),

                  _buildMenuButton(
                    icon: Icons.storefront_rounded,
                    label: 'MƏBƏD MAĞAZASI',
                    color: const Color(0xFF1E293B),
                    textColor: Colors.white,
                    borderColor: const Color(0xFFD97706),
                    onTap: () {
                      _audio.playSfx('click');
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ShopScreen()),
                      ).then((_) => setState(() {}));
                    },
                  ),
                  const SizedBox(height: 12),

                  _buildMenuButton(
                    icon: Icons.assignment_rounded,
                    label: 'MƏBƏD TAPŞIRIQLARI',
                    color: const Color(0xFF1E293B),
                    textColor: Colors.white,
                    borderColor: const Color(0xFF8B5CF6),
                    onTap: () {
                      _audio.playSfx('click');
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const QuestsScreen()),
                      ).then((_) => setState(() {}));
                    },
                  ),
                  const SizedBox(height: 12),

                  _buildMenuButton(
                    icon: Icons.menu_book_rounded,
                    label: 'TƏLİMAT VƏ QAYDALAR',
                    color: const Color(0xFF1E293B),
                    textColor: Colors.white,
                    borderColor: const Color(0xFF3B82F6),
                    onTap: () {
                      _audio.playSfx('click');
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const GuideScreen()),
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  // Sound & Music Toggles Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton.filledTonal(
                        onPressed: () {
                          _save.toggleSfx();
                          setState(() {});
                        },
                        icon: Icon(
                          _save.sfxEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                          color: _save.sfxEnabled ? AppTheme.gold : Colors.grey,
                        ),
                        tooltip: 'Səs Effektləri',
                      ),
                      const SizedBox(width: 16),
                      IconButton.filledTonal(
                        onPressed: () {
                          _save.toggleBgm();
                          if (_save.bgmEnabled) {
                            _audio.playMusicTheme(_save.selectedMusic);
                          } else {
                            _audio.stopBgm();
                          }
                          setState(() {});
                        },
                        icon: Icon(
                          _save.bgmEnabled ? Icons.music_note_rounded : Icons.music_off_rounded,
                          color: _save.bgmEnabled ? AppTheme.jade : Colors.grey,
                        ),
                        tooltip: 'Fon Musiqisi',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuButton({
    required IconData icon,
    required String label,
    required Color color,
    required Color textColor,
    Color? borderColor,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 310,
      height: 50,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: textColor, size: 22),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          side: BorderSide(color: borderColor ?? AppTheme.gold, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}
