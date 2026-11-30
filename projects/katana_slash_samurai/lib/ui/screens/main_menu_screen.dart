import 'package:flutter/material.dart';
import '../../core/audio/sound_manager.dart';
import '../../core/storage/save_manager.dart';
import '../../game/models/game_types.dart';
import '../app_theme.dart';
import 'game_screen.dart';
import 'guide_screen.dart';
import 'quests_screen.dart';
import 'shop_screen.dart';

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  @override
  void initState() {
    super.initState();
    // Play dojo music
    final dojoTheme = SaveManager.instance.selectedDojo;
    final int track = DojoTheme.values.indexOf(dojoTheme) + 1;
    SoundManager.instance.playBgm(track);
  }

  void _refresh() {
    setState(() {});
  }

  void _openGame(GameMode mode) async {
    SoundManager.instance.playSfx('slash');
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GameScreen(mode: mode),
      ),
    );
    _refresh();
  }

  void _openShop() async {
    SoundManager.instance.playSfx('slash');
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ShopScreen()),
    );
    _refresh();
  }

  void _openQuests() async {
    SoundManager.instance.playSfx('slash');
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const QuestsScreen()),
    );
    _refresh();
  }

  void _openGuide() async {
    SoundManager.instance.playSfx('slash');
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const GuideScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final save = SaveManager.instance;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1A0A0E),
              Color(0xFF0F172A),
              Color(0xFF070B14),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top Bar with Coins and Audio Toggles
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Coin Counter Chip
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppTheme.accentGold, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.accentGold.withValues(alpha: 0.25),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.monetization_on, color: AppTheme.accentGold, size: 24),
                          const SizedBox(width: 8),
                          Text(
                            '${save.coins} Qızıl',
                            style: const TextStyle(
                              color: AppTheme.accentGold,
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Audio Toggles
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            save.sfxEnabled ? Icons.volume_up : Icons.volume_off,
                            color: save.sfxEnabled ? AppTheme.accentGold : AppTheme.textMuted,
                          ),
                          onPressed: () {
                            setState(() {
                              save.sfxEnabled = !save.sfxEnabled;
                              save.save();
                            });
                          },
                        ),
                        IconButton(
                          icon: Icon(
                            save.bgmEnabled ? Icons.music_note : Icons.music_off,
                            color: save.bgmEnabled ? AppTheme.accentGold : AppTheme.textMuted,
                          ),
                          onPressed: () {
                            setState(() {
                              save.bgmEnabled = !save.bgmEnabled;
                              save.save();
                              if (save.bgmEnabled) {
                                final track = DojoTheme.values.indexOf(save.selectedDojo) + 1;
                                SoundManager.instance.playBgm(track);
                              } else {
                                SoundManager.instance.stopBgm();
                              }
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const Spacer(flex: 1),

              // Title Logo & Japanese Emblem
              Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryCrimson.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.primaryCrimson),
                      ),
                      child: const Text(
                        '侍 · 刃の達人',
                        style: TextStyle(
                          color: AppTheme.accentGold,
                          letterSpacing: 6,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Color(0xFFFFFFFF), Color(0xFFFFD54F), Color(0xFFFF5252)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ).createShader(bounds),
                      child: const Text(
                        'KATANA SLASH',
                        style: TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 3,
                          color: Colors.white,
                          shadows: [
                            Shadow(blurRadius: 18, color: AppTheme.primaryCrimson, offset: Offset(0, 4)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'SAMURAY MEYVƏ KƏSİMİ',
                      style: TextStyle(
                        fontSize: 14,
                        letterSpacing: 4,
                        color: AppTheme.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(flex: 2),

              // Game Modes Selection Cards
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    _buildModeButton(
                      mode: GameMode.classic,
                      title: 'KLASSİK REJİM',
                      subtitle: '3 Can · Bombalardan qaç · Əsl Samuray sınağı',
                      highScore: save.highScores[GameMode.classic] ?? 0,
                      color: const Color(0xFFDC2626),
                      icon: Icons.flash_on,
                    ),
                    const SizedBox(height: 12),
                    _buildModeButton(
                      mode: GameMode.zen,
                      title: 'ZEN REJİMİ',
                      subtitle: '90 Saniyə · Sakit axın · Sıfır bomba',
                      highScore: save.highScores[GameMode.zen] ?? 0,
                      color: const Color(0xFF10B981),
                      icon: Icons.spa,
                    ),
                    const SizedBox(height: 12),
                    _buildModeButton(
                      mode: GameMode.arcade,
                      title: 'ARKADA REJİMİ',
                      subtitle: '60 Saniyə · Xüsusi Bananlar və Fırtına',
                      highScore: save.highScores[GameMode.arcade] ?? 0,
                      color: const Color(0xFF8B5CF6),
                      icon: Icons.whatshot,
                    ),
                  ],
                ),
              ),

              const Spacer(flex: 2),

              // Bottom Navigation Buttons (Shop, Quests, Guide)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildBottomNavButton(
                        icon: Icons.storefront,
                        label: 'Dojo Mağazası',
                        onTap: _openShop,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildBottomNavButton(
                        icon: Icons.assignment,
                        label: 'Tapşırıqlar',
                        onTap: _openQuests,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildBottomNavButton(
                        icon: Icons.menu_book,
                        label: 'Təlimat',
                        onTap: _openGuide,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeButton({
    required GameMode mode,
    required String title,
    required String subtitle,
    required int highScore,
    required Color color,
    required IconData icon,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openGame(mode),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.7), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'REKORD',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.accentGold,
                      letterSpacing: 1,
                    ),
                  ),
                  Text(
                    '$highScore',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.accentGold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.surfaceCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.surfaceCardLight),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: AppTheme.accentGold, size: 22),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textLight,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
