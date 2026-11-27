import 'package:flutter/material.dart';
import '../../core/audio/sound_manager.dart';
import '../../core/storage/save_manager.dart';
import '../app_theme.dart';
import '../../game/models/level_track.dart';
import 'game_screen.dart';

class LevelSelectScreen extends StatelessWidget {
  const LevelSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final save = SaveManager.instance;
    final levels = LevelTrack.getAllLevels();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'MƏRHƏLƏ SEÇİMİ',
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5, color: AppTheme.gold),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [Color(0xFF1E2836), Color(0xFF111822), Color(0xFF080C12)],
          ),
        ),
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          itemCount: levels.length,
          itemBuilder: (context, index) {
            final track = levels[index];
            final int lvlNum = track.levelNumber;
            final bool isUnlocked = lvlNum <= save.unlockedLevel;
            final int highScore = save.highScores[lvlNum] ?? 0;
            final int stars = save.levelStars[lvlNum] ?? 0;

            return Card(
              color: isUnlocked ? AppTheme.panelBg : const Color(0xFF111720),
              elevation: isUnlocked ? 5 : 1,
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isUnlocked ? track.templeThemeColor.withAlpha(180) : Colors.white12,
                  width: 1.5,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: isUnlocked
                    ? () {
                        SoundManager.instance.playSfx('click');
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => GameScreen(levelIndex: lvlNum),
                          ),
                        );
                      }
                    : null,
                child: Padding(
                  padding: const EdgeInsets.all(18.0),
                  child: Row(
                    children: [
                      // Level Number Badge
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isUnlocked ? track.templeThemeColor.withAlpha(40) : Colors.black26,
                          border: Border.all(
                            color: isUnlocked ? track.templeThemeColor : Colors.grey,
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: isUnlocked
                              ? Text(
                                  '$lvlNum',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    color: track.templeThemeColor,
                                  ),
                                )
                              : const Icon(Icons.lock, color: Colors.grey),
                        ),
                      ),
                      const SizedBox(width: 16),

                      // Level Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              track.titleAz,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: isUnlocked ? Colors.white : Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              track.descriptionAz,
                              style: TextStyle(
                                fontSize: 13,
                                color: isUnlocked ? const Color(0xFF94A3B8) : Colors.white30,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            if (isUnlocked)
                              Row(
                                children: [
                                  // Star rating
                                  for (int s = 1; s <= 3; s++)
                                    Icon(
                                      Icons.star,
                                      size: 18,
                                      color: s <= stars ? AppTheme.gold : Colors.white24,
                                    ),
                                  const SizedBox(width: 14),
                                  Text(
                                    'Yüksək Xal: $highScore',
                                    style: const TextStyle(fontSize: 12, color: AppTheme.gold),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),

                      if (isUnlocked)
                        const Icon(Icons.chevron_right, color: AppTheme.gold, size: 28),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
