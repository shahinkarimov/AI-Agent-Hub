import 'package:flutter/material.dart';

enum FruitType {
  watermelon,
  orange,
  strawberry,
  kiwi,
  pineapple,
  coconut,
  dragonFruit,
  starfruit,
  freezeBanana,
  frenzyBanana,
  doubleBanana,
  bomb,
}

enum GameMode {
  classic,
  zen,
  arcade,
}

enum BladeSkin {
  classicSteel,
  flameDragon,
  frostBite,
  thunderStorm,
  goldenEmperor,
}

enum DojoTheme {
  classicWood,
  sakuraGarden,
  nightBamboo,
  volcanoTemple,
  cyberTokyo,
}

class FruitConfig {
  final FruitType type;
  final String nameAz;
  final double radius;
  final int points;
  final Color primaryColor;
  final Color secondaryColor;
  final Color innerColor;
  final Color rindColor;
  final Color juiceColor;
  final bool isSpecial;
  final bool isBomb;

  const FruitConfig({
    required this.type,
    required this.nameAz,
    required this.radius,
    required this.points,
    required this.primaryColor,
    required this.secondaryColor,
    required this.innerColor,
    required this.rindColor,
    required this.juiceColor,
    this.isSpecial = false,
    this.isBomb = false,
  });

  static const Map<FruitType, FruitConfig> all = {
    FruitType.watermelon: FruitConfig(
      type: FruitType.watermelon,
      nameAz: 'Qarpız',
      radius: 46.0,
      points: 2,
      primaryColor: Color(0xFF1B5E20), // deep emerald green rind
      secondaryColor: Color(0xFF4CAF50), // lighter stripes
      innerColor: Color(0xFFFF1744), // juicy crimson red
      rindColor: Color(0xFFC8E6C9), // pale green inner rind
      juiceColor: Color(0xFFFF5252),
    ),
    FruitType.orange: FruitConfig(
      type: FruitType.orange,
      nameAz: 'Portağal',
      radius: 38.0,
      points: 1,
      primaryColor: Color(0xFFFF6D00), // deep vibrant orange
      secondaryColor: Color(0xFFFFAB40), // shiny amber
      innerColor: Color(0xFFFF9100), // pulp wedges
      rindColor: Color(0xFFFFE0B2), // pith white/orange
      juiceColor: Color(0xFFFFAB00),
    ),
    FruitType.strawberry: FruitConfig(
      type: FruitType.strawberry,
      nameAz: 'Çiyələk',
      radius: 32.0,
      points: 3,
      primaryColor: Color(0xFFD50000), // ruby red
      secondaryColor: Color(0xFFFF1744),
      innerColor: Color(0xFFFF5252),
      rindColor: Color(0xFFFFCDD2),
      juiceColor: Color(0xFFFF1744),
    ),
    FruitType.kiwi: FruitConfig(
      type: FruitType.kiwi,
      nameAz: 'Kivi',
      radius: 34.0,
      points: 2,
      primaryColor: Color(0xFF5D4037), // fuzzy brown skin
      secondaryColor: Color(0xFF795548),
      innerColor: Color(0xFF76FF03), // vivid electric green flesh
      rindColor: Color(0xFFAED581),
      juiceColor: Color(0xFF64DD17),
    ),
    FruitType.pineapple: FruitConfig(
      type: FruitType.pineapple,
      nameAz: 'Ananas',
      radius: 44.0,
      points: 4,
      primaryColor: Color(0xFFFF8F00), // diamond patterned gold
      secondaryColor: Color(0xFFFFB300),
      innerColor: Color(0xFFFFD600), // vibrant pineapple yellow
      rindColor: Color(0xFFFFECB3),
      juiceColor: Color(0xFFFFC107),
    ),
    FruitType.coconut: FruitConfig(
      type: FruitType.coconut,
      nameAz: 'Kokos',
      radius: 40.0,
      points: 3,
      primaryColor: Color(0xFF3E2723), // dark coconut husk
      secondaryColor: Color(0xFF4E342E),
      innerColor: Color(0xFFFFFFFF), // pure coconut meat
      rindColor: Color(0xFF8D6E63),
      juiceColor: Color(0xFFF5F5F5),
    ),
    FruitType.dragonFruit: FruitConfig(
      type: FruitType.dragonFruit,
      nameAz: 'Əjdaha Meyvəsi',
      radius: 42.0,
      points: 5,
      primaryColor: Color(0xFFC2185B), // magenta scales
      secondaryColor: Color(0xFFE91E63),
      innerColor: Color(0xFFFAFAFA), // speckled white pulp
      rindColor: Color(0xFF00E676), // green tips
      juiceColor: Color(0xFFF06292),
    ),
    FruitType.starfruit: FruitConfig(
      type: FruitType.starfruit,
      nameAz: 'Ulduz Meyvəsi',
      radius: 36.0,
      points: 4,
      primaryColor: Color(0xFFAEEA00), // lime green ridges
      secondaryColor: Color(0xFFC6FF00),
      innerColor: Color(0xFFEEFF41), // star shaped yellow flesh
      rindColor: Color(0xFFF4FF81),
      juiceColor: Color(0xFFCDDC39),
    ),
    FruitType.freezeBanana: FruitConfig(
      type: FruitType.freezeBanana,
      nameAz: 'Buzlu Banan',
      radius: 40.0,
      points: 2,
      primaryColor: Color(0xFF00E5FF), // cyan glacial banana
      secondaryColor: Color(0xFF18FFFF),
      innerColor: Color(0xFFE0F7FA),
      rindColor: Color(0xFF80DEEA),
      juiceColor: Color(0xFF00B0FF),
      isSpecial: true,
    ),
    FruitType.frenzyBanana: FruitConfig(
      type: FruitType.frenzyBanana,
      nameAz: 'Frenzi Banan',
      radius: 40.0,
      points: 2,
      primaryColor: Color(0xFFFF3D00), // fiery crimson banana
      secondaryColor: Color(0xFFFF6E40),
      innerColor: Color(0xFFFBE9E7),
      rindColor: Color(0xFFFFAB91),
      juiceColor: Color(0xFFFF3D00),
      isSpecial: true,
    ),
    FruitType.doubleBanana: FruitConfig(
      type: FruitType.doubleBanana,
      nameAz: 'İkiqat Banan',
      radius: 40.0,
      points: 2,
      primaryColor: Color(0xFFFFD600), // shining 24k gold banana
      secondaryColor: Color(0xFFFFEA00),
      innerColor: Color(0xFFFFFDE7),
      rindColor: Color(0xFFFFF59D),
      juiceColor: Color(0xFFFFD600),
      isSpecial: true,
    ),
    FruitType.bomb: FruitConfig(
      type: FruitType.bomb,
      nameAz: 'Bomba',
      radius: 38.0,
      points: 0,
      primaryColor: Color(0xFF212121), // cast iron black
      secondaryColor: Color(0xFF424242),
      innerColor: Color(0xFFFF3D00), // fiery core
      rindColor: Color(0xFF757575),
      juiceColor: Color(0xFFFF5722),
      isBomb: true,
    ),
  };
}

class BladeConfig {
  final BladeSkin skin;
  final String nameAz;
  final String descAz;
  final Color trailColor;
  final Color glowColor;
  final Color particleColor;
  final double baseWidth;
  final int price;

  const BladeConfig({
    required this.skin,
    required this.nameAz,
    required this.descAz,
    required this.trailColor,
    required this.glowColor,
    required this.particleColor,
    required this.baseWidth,
    required this.price,
  });

  static const Map<BladeSkin, BladeConfig> all = {
    BladeSkin.classicSteel: BladeConfig(
      skin: BladeSkin.classicSteel,
      nameAz: 'Klassik Polad',
      descAz: 'Ənənəvi katananın təravətli parlaq poladı.',
      trailColor: Color(0xFFFFFFFF),
      glowColor: Color(0xFF90CAF9),
      particleColor: Color(0xFFE0E0E0),
      baseWidth: 9.0,
      price: 0,
    ),
    BladeSkin.flameDragon: BladeConfig(
      skin: BladeSkin.flameDragon,
      nameAz: 'Alovlu Əjdaha',
      descAz: 'Əjdaha nəfəsi kimi yandırıcı crimson və narıncı alov izi.',
      trailColor: Color(0xFFFF3D00),
      glowColor: Color(0xFFFF9100),
      particleColor: Color(0xFFFFD600),
      baseWidth: 12.0,
      price: 300,
    ),
    BladeSkin.frostBite: BladeConfig(
      skin: BladeSkin.frostBite,
      nameAz: 'Buzlu Şaxta',
      descAz: 'Büllur buz kristalları və dondurucu parlaq mavi iz.',
      trailColor: Color(0xFF00E5FF),
      glowColor: Color(0xFF80D8FF),
      particleColor: Color(0xFFE1F5FE),
      baseWidth: 10.0,
      price: 500,
    ),
    BladeSkin.thunderStorm: BladeConfig(
      skin: BladeSkin.thunderStorm,
      nameAz: 'Göy Qürultusu',
      descAz: 'İldırım sürətli elektrik qığılcımları və bənövşəyi şüa.',
      trailColor: Color(0xFFD500F9),
      glowColor: Color(0xFF7C4DFF),
      particleColor: Color(0xFFEA80FC),
      baseWidth: 11.0,
      price: 750,
    ),
    BladeSkin.goldenEmperor: BladeConfig(
      skin: BladeSkin.goldenEmperor,
      nameAz: 'Qızıl İmperator',
      descAz: 'İmperator sarayının 24K parıltılı qızıl və zümrüd işığı.',
      trailColor: Color(0xFFFFD600),
      glowColor: Color(0xFFFFAB00),
      particleColor: Color(0xFFFFF9C4),
      baseWidth: 13.0,
      price: 1000,
    ),
  };
}

class DojoConfig {
  final DojoTheme theme;
  final String nameAz;
  final String descAz;
  final Color wallTop;
  final Color wallBottom;
  final Color floorColor;
  final Color woodStripeColor;
  final Color accentGlow;
  final int price;

  const DojoConfig({
    required this.theme,
    required this.nameAz,
    required this.descAz,
    required this.wallTop,
    required this.wallBottom,
    required this.floorColor,
    required this.woodStripeColor,
    required this.accentGlow,
    required this.price,
  });

  static const Map<DojoTheme, DojoConfig> all = {
    DojoTheme.classicWood: DojoConfig(
      theme: DojoTheme.classicWood,
      nameAz: 'Klassik Taxta Dojo',
      descAz: 'Cilalanmış Hinoki ağacından ənənəvi samuray salonu.',
      wallTop: Color(0xFF2C1B14),
      wallBottom: Color(0xFF1A100B),
      floorColor: Color(0xFF3E2723),
      woodStripeColor: Color(0xFF20130D),
      accentGlow: Color(0xFFFFB300),
      price: 0,
    ),
    DojoTheme.sakuraGarden: DojoConfig(
      theme: DojoTheme.sakuraGarden,
      nameAz: 'Sakura Gilas Bağı',
      descAz: 'Qürub çağı tökülən çəhrayı sakura ləçəkləri və zərif hava.',
      wallTop: Color(0xFF371B28),
      wallBottom: Color(0xFF1A0A14),
      floorColor: Color(0xFF4A154B),
      woodStripeColor: Color(0xFF280B18),
      accentGlow: Color(0xFFFF80AB),
      price: 250,
    ),
    DojoTheme.nightBamboo: DojoConfig(
      theme: DojoTheme.nightBamboo,
      nameAz: 'Gecə Bambuk Cəngəlliyi',
      descAz: 'Gecə ay işığında dumanlı yaşıl bambuk meşəsi və atəşböcəkləri.',
      wallTop: Color(0xFF0F2417),
      wallBottom: Color(0xFF07140B),
      floorColor: Color(0xFF1B3824),
      woodStripeColor: Color(0xFF0A1C11),
      accentGlow: Color(0xFF69F0AE),
      price: 450,
    ),
    DojoTheme.volcanoTemple: DojoConfig(
      theme: DojoTheme.volcanoTemple,
      nameAz: 'Vulkan Ətəyi Məbəd',
      descAz: 'Qırmızı alov parıltısı və qara obsidian qaya atmosferi.',
      wallTop: Color(0xFF330D09),
      wallBottom: Color(0xFF1A0503),
      floorColor: Color(0xFF42120B),
      woodStripeColor: Color(0xFF240604),
      accentGlow: Color(0xFFFF5722),
      price: 700,
    ),
    DojoTheme.cyberTokyo: DojoConfig(
      theme: DojoTheme.cyberTokyo,
      nameAz: 'Ulduzlu Kiber Şəhər',
      descAz: 'Gələcəyin Tokio neon işıqları və kiber samuray estetikası.',
      wallTop: Color(0xFF0D132A),
      wallBottom: Color(0xFF050814),
      floorColor: Color(0xFF151C3B),
      woodStripeColor: Color(0xFF080D21),
      accentGlow: Color(0xFF00E5FF),
      price: 900,
    ),
  };
}
