import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/audio/sound_manager.dart';
import '../../core/storage/save_manager.dart';
import '../../game/models/shop_and_quests.dart';
import '../app_theme.dart';

class QuestsScreen extends StatefulWidget {
  const QuestsScreen({super.key});

  @override
  State<QuestsScreen> createState() => _QuestsScreenState();
}

class _QuestsScreenState extends State<QuestsScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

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

  void _claimReward(QuestItem quest) {
    final success = SaveManager.instance.claimQuest(quest);
    if (success) {
      SoundManager.instance.playSfx('coin');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Təbriklər! +${quest.rewardCoins} Qızıl qazandınız!'),
          backgroundColor: const Color(0xFF10B981),
        ),
      );
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final save = SaveManager.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SAMURAY TAPŞIRIQLARI',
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
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          tabs: const [
            Tab(text: 'Gündəlik'),
            Tab(text: 'Həftəlik'),
            Tab(text: 'Aylıq'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildQuestList(QuestPeriod.daily),
          _buildQuestList(QuestPeriod.weekly),
          _buildQuestList(QuestPeriod.monthly),
        ],
      ),
    );
  }

  Widget _buildQuestList(QuestPeriod period) {
    final save = SaveManager.instance;
    final list = ShopAndQuestsData.quests.where((q) => q.period == period).toList();

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final quest = list[index];
        final int progress = save.getQuestProgress(quest.id);
        final bool isClaimed = save.isQuestClaimed(quest.id);
        final bool isReady = progress >= quest.targetValue && !isClaimed;
        final double ratio = math.min(1.0, progress / quest.targetValue);

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.surfaceCard,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isReady
                  ? AppTheme.accentGold
                  : isClaimed
                      ? AppTheme.surfaceCardLight
                      : const Color(0xFF334155),
              width: isReady ? 2 : 1,
            ),
            boxShadow: isReady
                ? [
                    BoxShadow(
                      color: AppTheme.accentGold.withValues(alpha: 0.3),
                      blurRadius: 12,
                    ),
                  ]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      quest.titleAz,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.accentGold.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.accentGold),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.monetization_on, color: AppTheme.accentGold, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '+${quest.rewardCoins}',
                          style: const TextStyle(
                            color: AppTheme.accentGold,
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                quest.descriptionAz,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textMuted,
                ),
              ),
              const SizedBox(height: 14),

              // Progress Bar
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 10,
                  backgroundColor: Colors.black.withValues(alpha: 0.4),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isClaimed
                        ? Colors.grey
                        : isReady
                            ? const Color(0xFF10B981)
                            : AppTheme.accentGold,
                  ),
                ),
              ),
              const SizedBox(height: 8),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'İrəliləyiş: ${math.min(progress, quest.targetValue)} / ${quest.targetValue}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textMuted,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (isClaimed)
                    const Text(
                      'GÖTÜRÜLDÜ ✓',
                      style: TextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    )
                  else if (isReady)
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentGold,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => _claimReward(quest),
                      child: const Text(
                        'MÜKAFATI GÖTÜR',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                    )
                  else
                    const Text(
                      'İcrada...',
                      style: TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
