import 'package:flutter/material.dart';
import '../../game/models/game_types.dart';
import '../app_theme.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SAMURAY TƏLİMATI',
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Section 1: Gameplay Rules
          _buildCard(
            title: '⚔️ Əsas Oyun Qaydaları',
            content: [
              '• Barmağınızı ekranda sürüşdürərək katananı hərəkət etdirin və havada uçan meyvələri kəsin.',
              '• Tək bir zərbə ilə 3 və daha çox meyvə kəsdikdə KOMBO xalları və bonus qızıllar qazanırsınız!',
              '• Klassik Rejim: 3 canınız var. Qaçırılan hər meyvə 1 can aparır. Bomba kəsmək oyunu dərhal bitirir!',
              '• Zen Rejimi: 90 saniyə ərzində rahat, heç bir bomba olmadan maksimum xal toplayın.',
              '• Arkada Rejimi: 60 saniyəlik fırtına! Xüsusi bananlar və gücləndiricilərlə yüksək rekordlar vurun.',
            ],
          ),
          const SizedBox(height: 18),

          // Section 2: Colorful Fruit Encyclopedia
          const Text(
            '🍓 RƏNGARƏNG MEYVƏ ENSİKLOPEDİYASI',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
              color: AppTheme.accentGold,
            ),
          ),
          const SizedBox(height: 12),

          ...FruitConfig.all.values.map((cfg) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.surfaceCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cfg.primaryColor.withValues(alpha: 0.7)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [cfg.primaryColor, cfg.secondaryColor],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: cfg.primaryColor.withValues(alpha: 0.5),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        cfg.isBomb
                            ? '💣'
                            : cfg.isSpecial
                                ? '🍌'
                                : '✦',
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cfg.nameAz,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          cfg.isBomb
                              ? 'Təhlükəli bomba! Klassik rejimdə dərhal uduzdurur, arkadada 10 xal silir.'
                              : cfg.isSpecial
                                  ? 'Xüsusi Arkada gücləndiricisi (Buz, Frenzi və ya 2X İkiqat xal).'
                                  : 'Parlaq və şirəli təbii meyvə. Kəsildikdə divara rəngli şirə sıçrayır.',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '+${cfg.points} Xal',
                      style: TextStyle(
                        color: cfg.juiceColor,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCard({required String title, required List<String> content}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.surfaceCardLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: AppTheme.accentGold,
            ),
          ),
          const SizedBox(height: 10),
          ...content.map(
            (line) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                line,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textLight,
                  height: 1.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
