import 'package:flutter/material.dart';
import '../../core/audio/sound_manager.dart';
import '../../core/storage/save_manager.dart';
import '../../game/models/game_types.dart';
import '../app_theme.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _buyBlade(BladeSkin skin) {
    final save = SaveManager.instance;
    final cfg = BladeConfig.all[skin]!;

    if (save.coins < cfg.price) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kifayət qədər qızılınız yoxdur!'),
          backgroundColor: AppTheme.primaryCrimson,
        ),
      );
      return;
    }

    final success = save.unlockBlade(skin);
    if (success) {
      SoundManager.instance.playSfx('coin');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${cfg.nameAz} uğurla alındı və təchiz edildi!'),
          backgroundColor: const Color(0xFF10B981),
        ),
      );
      setState(() {});
    }
  }

  void _selectBlade(BladeSkin skin) {
    SaveManager.instance.selectBlade(skin);
    SoundManager.instance.playSfx('slash');
    setState(() {});
  }

  void _buyDojo(DojoTheme theme) {
    final save = SaveManager.instance;
    final cfg = DojoConfig.all[theme]!;

    if (save.coins < cfg.price) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kifayət qədər qızılınız yoxdur!'),
          backgroundColor: AppTheme.primaryCrimson,
        ),
      );
      return;
    }

    final success = save.unlockDojo(theme);
    if (success) {
      SoundManager.instance.playSfx('coin');
      final int track = DojoTheme.values.indexOf(theme) + 1;
      SoundManager.instance.playBgm(track);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${cfg.nameAz} uğurla alındı və aktiv edildi!'),
          backgroundColor: const Color(0xFF10B981),
        ),
      );
      setState(() {});
    }
  }

  void _selectDojo(DojoTheme theme) {
    SaveManager.instance.selectDojo(theme);
    final int track = DojoTheme.values.indexOf(theme) + 1;
    SoundManager.instance.playBgm(track);
    SoundManager.instance.playSfx('slash');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final save = SaveManager.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'DOJO MAĞAZASI',
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                const Icon(Icons.monetization_on, color: AppTheme.accentGold, size: 22),
                const SizedBox(width: 6),
                Text(
                  '${save.coins}',
                  style: const TextStyle(
                    color: AppTheme.accentGold,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.accentGold,
          labelColor: AppTheme.accentGold,
          unselectedLabelColor: AppTheme.textMuted,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          tabs: const [
            Tab(icon: Icon(Icons.flash_on), text: 'Qatanalar'),
            Tab(icon: Icon(Icons.temple_buddhist), text: 'Dojolar'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildBladesTab(),
          _buildDojosTab(),
        ],
      ),
    );
  }

  Widget _buildBladesTab() {
    final save = SaveManager.instance;

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: BladeSkin.values.length,
      itemBuilder: (context, index) {
        final skin = BladeSkin.values[index];
        final cfg = BladeConfig.all[skin]!;
        final bool isUnlocked = save.unlockedBlades.contains(skin.name);
        final bool isSelected = save.selectedBlade == skin;

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surfaceCard,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected
                  ? AppTheme.accentGold
                  : isUnlocked
                      ? cfg.glowColor.withValues(alpha: 0.6)
                      : AppTheme.surfaceCardLight,
              width: isSelected ? 2 : 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppTheme.accentGold.withValues(alpha: 0.3),
                      blurRadius: 12,
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              // Blade Color Swatch / Visual Chip
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [cfg.trailColor, cfg.glowColor],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: cfg.glowColor.withValues(alpha: 0.6),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: const Icon(Icons.colorize, color: Colors.black, size: 28),
              ),
              const SizedBox(width: 16),

              // Title and Description
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          cfg.nameAz,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        if (isSelected)
                          Container(
                            margin: const EdgeInsets.only(left: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.accentGold,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'SEÇİLİB',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      cfg.descAz,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // Action Button
              if (isSelected)
                const Icon(Icons.check_circle, color: AppTheme.accentGold, size: 32)
              else if (isUnlocked)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0284C7),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => _selectBlade(skin),
                  child: const Text('Seç'),
                )
              else
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentGold,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.monetization_on, size: 16),
                  label: Text('${cfg.price}'),
                  onPressed: () => _buyBlade(skin),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDojosTab() {
    final save = SaveManager.instance;

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: DojoTheme.values.length,
      itemBuilder: (context, index) {
        final theme = DojoTheme.values[index];
        final cfg = DojoConfig.all[theme]!;
        final bool isUnlocked = save.unlockedDojos.contains(theme.name);
        final bool isSelected = save.selectedDojo == theme;

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surfaceCard,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected
                  ? AppTheme.accentGold
                  : isUnlocked
                      ? cfg.accentGlow.withValues(alpha: 0.6)
                      : AppTheme.surfaceCardLight,
              width: isSelected ? 2 : 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppTheme.accentGold.withValues(alpha: 0.3),
                      blurRadius: 12,
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              // Dojo Theme Color Swatch
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [cfg.wallTop, cfg.floorColor],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: cfg.accentGlow, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: cfg.accentGlow.withValues(alpha: 0.4),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Icon(Icons.temple_buddhist, color: cfg.accentGlow, size: 28),
              ),
              const SizedBox(width: 16),

              // Title and Description
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          cfg.nameAz,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        if (isSelected)
                          Container(
                            margin: const EdgeInsets.only(left: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.accentGold,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'AKTİV',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      cfg.descAz,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // Action Button
              if (isSelected)
                const Icon(Icons.check_circle, color: AppTheme.accentGold, size: 32)
              else if (isUnlocked)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0284C7),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => _selectDojo(theme),
                  child: const Text('Seç'),
                )
              else
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentGold,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.monetization_on, size: 16),
                  label: Text('${cfg.price}'),
                  onPressed: () => _buyDojo(theme),
                ),
            ],
          ),
        );
      },
    );
  }
}
