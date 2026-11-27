import 'package:flutter/material.dart';
import '../../core/audio/sound_manager.dart';
import '../../core/storage/save_manager.dart';
import '../app_theme.dart';
import '../../game/models/shop_and_quests.dart';

class QuestsScreen extends StatefulWidget {
  const QuestsScreen({super.key});

  @override
  State<QuestsScreen> createState() => _QuestsScreenState();
}

class _QuestsScreenState extends State<QuestsScreen> with SingleTickerProviderStateMixin {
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
          'MƏBƏD TAPŞIRIQLARI',
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5, color: AppTheme.gold),
        ),
        centerTitle: true,
        actions: [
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
            Tab(icon: Icon(Icons.today_rounded), text: 'Gündəlik'),
            Tab(icon: Icon(Icons.date_range_rounded), text: 'Həftəlik'),
            Tab(icon: Icon(Icons.event_available_rounded), text: 'Aylıq Əfsanə'),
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
            _buildQuestList(QuestPeriod.daily),
            _buildQuestList(QuestPeriod.weekly),
            _buildQuestList(QuestPeriod.monthly),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestList(QuestPeriod period) {
    final allQuests = QuestDef.getAllQuests().where((q) => q.period == period).toList();

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: allQuests.length,
      itemBuilder: (context, index) {
        final q = allQuests[index];
        final int current = _save.getMetricForQuest(q).clamp(0, q.targetCount);
        final bool isClaimed = _save.isQuestClaimed(q.id);
        final bool isReadyToClaim = current >= q.targetCount && !isClaimed;
        final double progress = (current / q.targetCount).clamp(0.0, 1.0);

        return Card(
          color: AppTheme.panelBg,
          margin: const EdgeInsets.only(bottom: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: isReadyToClaim
                  ? AppTheme.gold
                  : isClaimed
                      ? const Color(0xFF065F46)
                      : Colors.white12,
              width: isReadyToClaim ? 2.0 : 1.2,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Title & Reward Badge
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        q.titleAz,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.gold.withAlpha(25),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.gold, width: 1.2),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.monetization_on, color: AppTheme.gold, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            '+${q.rewardCoins}',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: AppTheme.gold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Description
                Text(
                  q.descriptionAz,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                ),
                const SizedBox(height: 12),

                // Progress Bar & Counts
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 10,
                          backgroundColor: const Color(0xFF1E293B),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isClaimed ? AppTheme.jade : AppTheme.gold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      '$current / ${q.targetCount}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isReadyToClaim ? AppTheme.gold : Colors.white70,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Action / Claim Button
                Align(
                  alignment: Alignment.centerRight,
                  child: _buildClaimButton(
                    isClaimed: isClaimed,
                    isReady: isReadyToClaim,
                    progress: progress,
                    rewardCoins: q.rewardCoins,
                    onClaim: () {
                      if (_save.claimQuest(q)) {
                        _audio.playSfx('win');
                        setState(() {});
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildClaimButton({
    required bool isClaimed,
    required bool isReady,
    required double progress,
    required int rewardCoins,
    required VoidCallback onClaim,
  }) {
    if (isClaimed) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF065F46),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF34D399), width: 1.2),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, color: Color(0xFF34D399), size: 16),
            SizedBox(width: 6),
            Text(
              'MÜKAFAT ALINDI',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ],
        ),
      );
    }

    if (isReady) {
      return ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.gold,
          foregroundColor: const Color(0xFF1F2937),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 5,
        ),
        onPressed: onClaim,
        icon: const Icon(Icons.card_giftcard, size: 18),
        label: Text('MÜKAFATI AL (+$rewardCoins Qızıl)', style: const TextStyle(fontWeight: FontWeight.w900)),
      );
    }

    final int pct = (progress * 100).floor();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'Davam edir ($pct%)',
        style: const TextStyle(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }
}
