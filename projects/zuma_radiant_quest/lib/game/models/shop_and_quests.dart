import 'package:flutter/material.dart';

enum ShooterSkin {
  frog,       // Zümrüd Mayya Qurbağası (Default)
  dragon,     // Qızıl Əjdaha (Quetzalcoatl Dragon)
  salamander, // Alov Salamandrası (Fiery Molten Lizard)
  turtle,     // Mistik Qoruyucu Tısbağa (Sapphire Armored Turtle)
  scarab,     // Kosmik Qızıl Skarobey (Cyber Scarab)
}

extension ShooterSkinExt on ShooterSkin {
  String get id => name;

  String get titleAz {
    switch (this) {
      case ShooterSkin.frog:
        return 'Zümrüd Mayya Qurbağası';
      case ShooterSkin.dragon:
        return 'Əfsanəvi Qızıl Əjdaha';
      case ShooterSkin.salamander:
        return 'Alov Salamandrası';
      case ShooterSkin.turtle:
        return 'Qədim Mistik Tısbağa';
      case ShooterSkin.scarab:
        return 'Kosmik Qızıl Skarobey';
    }
  }

  String get descriptionAz {
    switch (this) {
      case ShooterSkin.frog:
        return 'Klassik və sürətli Mayya jade daş qurbağası. Zümrüd parıltısı və topaz gözlər.';
      case ShooterSkin.dragon:
        return 'Qədim lələkli ilanın qızıl gücü. Ağzından odlu parıltı ilə kristalları fırladır.';
      case ShooterSkin.salamander:
        return 'Vulkanik lavaların dərinliklərindən doğulmuş qızmar odlu salamandra.';
      case ShooterSkin.turtle:
        return 'Sapfir zirehli nəhəng müqəddəs tısbağa. Sarsılmaz sabitlik və dəqiq hədəf.';
      case ShooterSkin.scarab:
        return 'Səma və kəhkəşan enerjisi ilə bəzədilmiş neon firuzəyi skarobey böcəyi.';
    }
  }

  int get price {
    switch (this) {
      case ShooterSkin.frog:
        return 0;
      case ShooterSkin.salamander:
        return 600;
      case ShooterSkin.turtle:
        return 850;
      case ShooterSkin.scarab:
        return 1200;
      case ShooterSkin.dragon:
        return 1800;
    }
  }

  Color get primaryColor {
    switch (this) {
      case ShooterSkin.frog:
        return const Color(0xFF10B981);
      case ShooterSkin.dragon:
        return const Color(0xFFFBBF24);
      case ShooterSkin.salamander:
        return const Color(0xFFEF4444);
      case ShooterSkin.turtle:
        return const Color(0xFF2563EB);
      case ShooterSkin.scarab:
        return const Color(0xFF06B6D4);
    }
  }

  IconData get icon {
    switch (this) {
      case ShooterSkin.frog:
        return Icons.cruelty_free;
      case ShooterSkin.dragon:
        return Icons.auto_awesome;
      case ShooterSkin.salamander:
        return Icons.local_fire_department;
      case ShooterSkin.turtle:
        return Icons.shield;
      case ShooterSkin.scarab:
        return Icons.bug_report;
    }
  }
}

enum TempleTheme {
  mayanSlate,   // Klassik Mayya Daşı (Default)
  lushJungle,   // Zümrüd Yağış Meşəsi
  elDorado,     // Qızıl El Dorado Sarayı
  volcanicLava, // Vulkanik Lav Dənizi
  cosmicNebula, // Kosmik Kəhkəşan Məbədi
}

extension TempleThemeExt on TempleTheme {
  String get id => name;

  String get titleAz {
    switch (this) {
      case TempleTheme.mayanSlate:
        return 'Klassik Mayya Daşı';
      case TempleTheme.lushJungle:
        return 'Zümrüd Yağış Meşəsi';
      case TempleTheme.elDorado:
        return 'Qızıl El Dorado';
      case TempleTheme.volcanicLava:
        return 'Vulkanik Lav Dənizi';
      case TempleTheme.cosmicNebula:
        return 'Kosmik Kəhkəşan';
    }
  }

  String get descriptionAz {
    switch (this) {
      case TempleTheme.mayanSlate:
        return 'Klassik daş döşəmə və runik qədim oyma naxışlar.';
      case TempleTheme.lushJungle:
        return 'Tropik zümrüd yarpaqları, mamır basmış qədim daşlar və zəngin təbiət.';
      case TempleTheme.elDorado:
        return 'Tamamilə saf qızıldan oyulmuş İnka və Mayya imperiya sarayı.';
      case TempleTheme.volcanicLava:
        return 'Qaynar lava çartlaqları, qırmızı tüstü və qorxmaz obsidian sütunlar.';
      case TempleTheme.cosmicNebula:
        return 'Ulduz qasırğası, parlaq bənövşəyi dumanlıq və kəhkəşan portalları.';
    }
  }

  int get price {
    switch (this) {
      case TempleTheme.mayanSlate:
        return 0;
      case TempleTheme.lushJungle:
        return 500;
      case TempleTheme.volcanicLava:
        return 800;
      case TempleTheme.cosmicNebula:
        return 1200;
      case TempleTheme.elDorado:
        return 1600;
    }
  }

  Color get accentColor {
    switch (this) {
      case TempleTheme.mayanSlate:
        return const Color(0xFF64748B);
      case TempleTheme.lushJungle:
        return const Color(0xFF10B981);
      case TempleTheme.elDorado:
        return const Color(0xFFFBBF24);
      case TempleTheme.volcanicLava:
        return const Color(0xFFEF4444);
      case TempleTheme.cosmicNebula:
        return const Color(0xFF8B5CF6);
    }
  }
}

enum MusicTheme {
  tribal,      // Mayya Qəbilə Ritmləri
  forest,      // Mistik Meşə Sədası
  warDrums,    // Alovlu Döyüş Təbilləri
  cosmicSynth, // Kosmik Kəhkəşan Melodiyası
}

extension MusicThemeExt on MusicTheme {
  String get id => name;

  String get titleAz {
    switch (this) {
      case MusicTheme.tribal:
        return 'Mayya Qəbilə Ritmləri';
      case MusicTheme.forest:
        return 'Mistik Meşə Sədası';
      case MusicTheme.warDrums:
        return 'Alovlu Döyüş Təbilləri';
      case MusicTheme.cosmicSynth:
        return 'Kosmik Səma Hissləri';
    }
  }

  String get descriptionAz {
    switch (this) {
      case MusicTheme.tribal:
        return 'Bambuk fleyta və ənənəvi qəbilə təbillərinin harmoniyası.';
      case MusicTheme.forest:
        return 'Sakitləşdirici tropik meşə quşları və mistik zənglər.';
      case MusicTheme.warDrums:
        return 'Sürətli, ritmik və adrenalin dolu qədim cəngavər döyüş təbili.';
      case MusicTheme.cosmicSynth:
        return 'Gözəl futuristik kosmos akkordları və ulduz akkordları.';
    }
  }

  int get price {
    switch (this) {
      case MusicTheme.tribal:
        return 0;
      case MusicTheme.forest:
        return 400;
      case MusicTheme.warDrums:
        return 650;
      case MusicTheme.cosmicSynth:
        return 900;
    }
  }

  int get audioIndex {
    switch (this) {
      case MusicTheme.tribal:
        return 1;
      case MusicTheme.forest:
        return 2;
      case MusicTheme.warDrums:
        return 3;
      case MusicTheme.cosmicSynth:
        return 4;
    }
  }
}

enum QuestPeriod { daily, weekly, monthly }

class QuestDef {
  final String id;
  final String titleAz;
  final String descriptionAz;
  final QuestPeriod period;
  final int targetCount;
  final int rewardCoins;
  final String metricKey; // e.g. 'pops', 'bombs', 'coins', 'combos', 'score'

  const QuestDef({
    required this.id,
    required this.titleAz,
    required this.descriptionAz,
    required this.period,
    required this.targetCount,
    required this.rewardCoins,
    required this.metricKey,
  });

  static List<QuestDef> getAllQuests() {
    return [
      // GÜNDƏLİK (Daily)
      const QuestDef(
        id: 'd_pops_1',
        titleAz: 'Günün Kristal Təmizliyi',
        descriptionAz: 'Gündəlik 80 ədəd qiymətli daşı məhv edin.',
        period: QuestPeriod.daily,
        targetCount: 80,
        rewardCoins: 150,
        metricKey: 'pops',
      ),
      const QuestDef(
        id: 'd_coins_1',
        titleAz: 'Qızıl Ovçusu',
        descriptionAz: 'Cığır kənarlarında peyda olan 3 günəş sikkəsini vurun.',
        period: QuestPeriod.daily,
        targetCount: 3,
        rewardCoins: 200,
        metricKey: 'coins',
      ),
      const QuestDef(
        id: 'd_combos_1',
        titleAz: 'Kombo Ustası',
        descriptionAz: 'Gündəlik 5 ardıcıl kombo partlayışı həyata keçirin.',
        period: QuestPeriod.daily,
        targetCount: 5,
        rewardCoins: 180,
        metricKey: 'combos',
      ),
      const QuestDef(
        id: 'd_bombs_1',
        titleAz: 'Odlu Zərbə',
        descriptionAz: 'Bomba gücləndiricisi ilə ən azı 3 dəfə güclü partlayış törədin.',
        period: QuestPeriod.daily,
        targetCount: 3,
        rewardCoins: 160,
        metricKey: 'bombs',
      ),

      // HƏFTƏLİK (Weekly)
      const QuestDef(
        id: 'w_pops_1',
        titleAz: 'Böyük Məbəd Qazıntısı',
        descriptionAz: 'Həftə ərzində ümumilikdə 600 ədəd daşı məhv edin.',
        period: QuestPeriod.weekly,
        targetCount: 600,
        rewardCoins: 800,
        metricKey: 'pops',
      ),
      const QuestDef(
        id: 'w_combos_1',
        titleAz: 'Qasırğa Zənciri',
        descriptionAz: 'Həftə boyunca ən azı 30 dəfə ardıcıl kombo partlayışı edin.',
        period: QuestPeriod.weekly,
        targetCount: 30,
        rewardCoins: 950,
        metricKey: 'combos',
      ),
      const QuestDef(
        id: 'w_coins_1',
        titleAz: 'Xəzinə Toplayıcısı',
        descriptionAz: 'Həftə ərzində 20 ədəd günəş sikkəsi toplayın.',
        period: QuestPeriod.weekly,
        targetCount: 20,
        rewardCoins: 1000,
        metricKey: 'coins',
      ),
      const QuestDef(
        id: 'w_levels_1',
        titleAz: 'Fəth Edilmiş Məbədlər',
        descriptionAz: 'Ən azı 10 dəfə mərhələləri tam zəfərlə başa vurun.',
        period: QuestPeriod.weekly,
        targetCount: 10,
        rewardCoins: 1200,
        metricKey: 'levels',
      ),

      // AYLİQ (Monthly)
      const QuestDef(
        id: 'm_pops_1',
        titleAz: 'İmperiya Kristal Sərdarı',
        descriptionAz: 'Ay ərzində 3000 ədəd daşı darmadağın edin.',
        period: QuestPeriod.monthly,
        targetCount: 3000,
        rewardCoins: 3000,
        metricKey: 'pops',
      ),
      const QuestDef(
        id: 'm_score_1',
        titleAz: 'Əfsanəvi Mayya Rekordu',
        descriptionAz: 'Ümumilikdə 100,000 xal sərhədini keçin.',
        period: QuestPeriod.monthly,
        targetCount: 100000,
        rewardCoins: 4000,
        metricKey: 'score',
      ),
      const QuestDef(
        id: 'm_combos_1',
        titleAz: 'Mistik Zəncir Tanrısı',
        descriptionAz: 'Ay ərzində 150 kombo zənciri qurun.',
        period: QuestPeriod.monthly,
        targetCount: 150,
        rewardCoins: 3500,
        metricKey: 'combos',
      ),
      const QuestDef(
        id: 'm_master_1',
        titleAz: 'Qədim Məbədin Hökmdarı',
        descriptionAz: 'Bütün 10 fərqli mərhələni fəth edərək zəfər qazanın.',
        period: QuestPeriod.monthly,
        targetCount: 10,
        rewardCoins: 5000,
        metricKey: 'levels',
      ),
    ];
  }
}
