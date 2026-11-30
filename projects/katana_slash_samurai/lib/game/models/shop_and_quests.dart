enum QuestPeriod {
  daily,
  weekly,
  monthly,
}

class QuestItem {
  final String id;
  final String titleAz;
  final String descriptionAz;
  final int targetValue;
  final int rewardCoins;
  final QuestPeriod period;

  const QuestItem({
    required this.id,
    required this.titleAz,
    required this.descriptionAz,
    required this.targetValue,
    required this.rewardCoins,
    required this.period,
  });
}

class ShopAndQuestsData {
  static const List<QuestItem> quests = [
    // Daily Quests
    QuestItem(
      id: 'd_slice_50',
      titleAz: 'Günün Təlimi',
      descriptionAz: 'Gündəlik təlimdə 50 meyvə kəsərək katananı itilə.',
      targetValue: 50,
      rewardCoins: 100,
      period: QuestPeriod.daily,
    ),
    QuestItem(
      id: 'd_combo_5',
      titleAz: 'Kombat Ustası',
      descriptionAz: 'Tək bir zərbə ilə ən azı 3 meyvə kəsərək 5 dəfə Combo et.',
      targetValue: 5,
      rewardCoins: 150,
      period: QuestPeriod.daily,
    ),
    QuestItem(
      id: 'd_zen_100',
      titleAz: 'Zen Harmoniyası',
      descriptionAz: 'Zen rejimində dinc və səhvsiz 100 xal topla.',
      targetValue: 100,
      rewardCoins: 120,
      period: QuestPeriod.daily,
    ),

    // Weekly Quests
    QuestItem(
      id: 'w_slice_500',
      titleAz: 'Böyük Qılınc Ustası',
      descriptionAz: 'Bu həftə ərzində ümumilikdə 500 meyvə kəs.',
      targetValue: 500,
      rewardCoins: 400,
      period: QuestPeriod.weekly,
    ),
    QuestItem(
      id: 'w_arcade_250',
      titleAz: 'Arkada Fırtınası',
      descriptionAz: 'Arkada rejimində banan gücləndiriciləri ilə 250 xal qazan.',
      targetValue: 250,
      rewardCoins: 500,
      period: QuestPeriod.weekly,
    ),
    QuestItem(
      id: 'w_classic_150',
      titleAz: 'Ehtiyatlı Samuray',
      descriptionAz: 'Klassik rejimdə bombalardan qaçaraq 150 xal əldə et.',
      targetValue: 150,
      rewardCoins: 450,
      period: QuestPeriod.weekly,
    ),

    // Monthly Quests
    QuestItem(
      id: 'm_slice_2000',
      titleAz: 'Əfsanəvi Samuray',
      descriptionAz: 'Bu ay katananın gücü ilə 2000 meyvəni yarıya böl.',
      targetValue: 2000,
      rewardCoins: 1200,
      period: QuestPeriod.monthly,
    ),
    QuestItem(
      id: 'm_combo_50',
      titleAz: 'Kombat Dahisi',
      descriptionAz: 'Ay ərzində 50 dəfə möhtəşəm Kombo icra et.',
      targetValue: 50,
      rewardCoins: 1000,
      period: QuestPeriod.monthly,
    ),
    QuestItem(
      id: 'm_master_score',
      titleAz: 'Böyük Şöhrət',
      descriptionAz: 'İstənilən rejimdə tək oyunda 400+ rekord xal qazan.',
      targetValue: 400,
      rewardCoins: 1500,
      period: QuestPeriod.monthly,
    ),
  ];
}
