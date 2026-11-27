import 'package:flutter/material.dart';
import '../../core/audio/sound_manager.dart';
import '../../core/storage/save_manager.dart';
import '../app_theme.dart';
import '../../game/models/shop_and_quests.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final SaveManager _save = SaveManager.instance;
  final SoundManager _audio = SoundManager.instance;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'MƏBƏD MAĞAZASI',
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5, color: AppTheme.gold),
        ),
        centerTitle: true,
        actions: [
          // Current Coins Badge
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.panelBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.gold, width: 1.5),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.monetization_on, color: AppTheme.gold, size: 20),
                    const SizedBox(width: 6),
                    Text(
                      '${_save.coins} Qızıl',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 15),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.gold,
          indicatorWeight: 3.5,
          labelColor: AppTheme.gold,
          unselectedLabelColor: Colors.white60,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          tabs: const [
            Tab(icon: Icon(Icons.cruelty_free), text: 'Atıcı Heyvanlar'),
            Tab(icon: Icon(Icons.wallpaper), text: 'Məbəd Fonları'),
            Tab(icon: Icon(Icons.music_note), text: 'Musiqi Temaları'),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [Color(0xFF1E2836), Color(0xFF111822), Color(0xFF080C12)],
          ),
        ),
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildShooterSkinsTab(),
            _buildTempleThemesTab(),
            _buildMusicThemesTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildShooterSkinsTab() {
    final skins = ShooterSkin.values;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: skins.length,
      itemBuilder: (context, index) {
        final skin = skins[index];
        final bool isUnlocked = _save.unlockedShooters.contains(skin.name);
        final bool isSelected = _save.selectedShooter == skin;
        final bool canAfford = _save.coins >= skin.price;

        return _buildShopCard(
          icon: skin.icon,
          title: skin.titleAz,
          description: skin.descriptionAz,
          price: skin.price,
          accentColor: skin.primaryColor,
          isUnlocked: isUnlocked,
          isSelected: isSelected,
          canAfford: canAfford,
          onAction: () {
            if (isUnlocked) {
              _save.selectShooter(skin);
              _audio.playSfx('click');
            } else if (canAfford) {
              _save.buyShooter(skin);
              _audio.playSfx('coin');
            }
            setState(() {});
          },
        );
      },
    );
  }

  Widget _buildTempleThemesTab() {
    final themes = TempleTheme.values;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: themes.length,
      itemBuilder: (context, index) {
        final theme = themes[index];
        final bool isUnlocked = _save.unlockedThemes.contains(theme.name);
        final bool isSelected = _save.selectedTheme == theme;
        final bool canAfford = _save.coins >= theme.price;

        return _buildShopCard(
          icon: Icons.landscape_rounded,
          title: theme.titleAz,
          description: theme.descriptionAz,
          price: theme.price,
          accentColor: theme.accentColor,
          isUnlocked: isUnlocked,
          isSelected: isSelected,
          canAfford: canAfford,
          onAction: () {
            if (isUnlocked) {
              _save.selectTheme(theme);
              _audio.playSfx('click');
            } else if (canAfford) {
              _save.buyTheme(theme);
              _audio.playSfx('coin');
            }
            setState(() {});
          },
        );
      },
    );
  }

  Widget _buildMusicThemesTab() {
    final musics = MusicTheme.values;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: musics.length,
      itemBuilder: (context, index) {
        final music = musics[index];
        final bool isUnlocked = _save.unlockedMusics.contains(music.name);
        final bool isSelected = _save.selectedMusic == music;
        final bool canAfford = _save.coins >= music.price;

        return _buildShopCard(
          icon: Icons.library_music_rounded,
          title: music.titleAz,
          description: music.descriptionAz,
          price: music.price,
          accentColor: AppTheme.amethyst,
          isUnlocked: isUnlocked,
          isSelected: isSelected,
          canAfford: canAfford,
          onAction: () {
            if (isUnlocked) {
              _save.selectMusic(music);
              _audio.playMusicTheme(music);
              _audio.playSfx('click');
            } else if (canAfford) {
              _save.buyMusic(music);
              _audio.playMusicTheme(music);
              _audio.playSfx('coin');
            }
            setState(() {});
          },
        );
      },
    );
  }

  Widget _buildShopCard({
    required IconData icon,
    required String title,
    required String description,
    required int price,
    required Color accentColor,
    required bool isUnlocked,
    required bool isSelected,
    required bool canAfford,
    required VoidCallback onAction,
  }) {
    return Card(
      color: AppTheme.panelBg,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isSelected ? AppTheme.gold : accentColor.withAlpha(120),
          width: isSelected ? 2.5 : 1.2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Icon Badge
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accentColor.withAlpha(35),
                border: Border.all(color: accentColor, width: 2),
              ),
              child: Center(
                child: Icon(icon, color: accentColor, size: 30),
              ),
            ),
            const SizedBox(width: 16),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                      if (price > 0 && !isUnlocked)
                        Row(
                          children: [
                            const Icon(Icons.monetization_on, color: AppTheme.gold, size: 18),
                            const SizedBox(width: 4),
                            Text(
                              '$price',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.gold,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8), height: 1.3),
                  ),
                  const SizedBox(height: 10),

                  // Action Button
                  Align(
                    alignment: Alignment.centerRight,
                    child: _buildActionButton(
                      isUnlocked: isUnlocked,
                      isSelected: isSelected,
                      canAfford: canAfford,
                      price: price,
                      onAction: onAction,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required bool isUnlocked,
    required bool isSelected,
    required bool canAfford,
    required int price,
    required VoidCallback onAction,
  }) {
    if (isSelected) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF065F46),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF34D399), width: 1.5),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, color: Color(0xFF34D399), size: 16),
            SizedBox(width: 6),
            Text(
              'SEÇİLDİ',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ],
        ),
      );
    }

    if (isUnlocked) {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1E293B),
          foregroundColor: Colors.white,
          side: const BorderSide(color: AppTheme.gold, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: onAction,
        child: const Text('SEÇ', style: TextStyle(fontWeight: FontWeight.bold)),
      );
    }

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: canAfford ? AppTheme.gold : Colors.grey.shade800,
        foregroundColor: canAfford ? const Color(0xFF1F2937) : Colors.white38,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: canAfford ? onAction : null,
      child: Text(
        canAfford ? 'AL ($price Qızıl)' : 'Kifayət qədər qızıl yoxdur',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }
}
