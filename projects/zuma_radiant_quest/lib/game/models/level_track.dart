import 'package:flutter/material.dart';
import 'game_types.dart';
import 'path_evaluator.dart';

class LevelTrack {
  final int levelNumber;
  final String titleAz;
  final String descriptionAz;
  final Offset frogPosition;
  final List<BezierSegment> segments;
  final List<MarbleColor> availableColors;
  final int targetScore;
  final List<Offset> coinSpots;
  final int initialMarblesCount;
  final double baseSpeed;
  final Color templeThemeColor;

  late final PathEvaluator evaluator;

  LevelTrack({
    required this.levelNumber,
    required this.titleAz,
    required this.descriptionAz,
    required this.frogPosition,
    required this.segments,
    required this.availableColors,
    required this.targetScore,
    required this.coinSpots,
    this.initialMarblesCount = 38,
    this.baseSpeed = ZumaPhysics.normalChainSpeed,
    this.templeThemeColor = const Color(0xFF10B981),
  }) {
    evaluator = PathEvaluator(segments);
  }

  static List<LevelTrack> getAllLevels() {
    return [
      _createLevel1(),
      _createLevel2(),
      _createLevel3(),
      _createLevel4(),
      _createLevel5(),
      _createLevel6(),
      _createLevel7(),
      _createLevel8(),
      _createLevel9(),
      _createLevel10(),
    ];
  }

  /// Level 1: Spiral of Quetzalcoatl
  static LevelTrack _createLevel1() {
    const Offset frog = Offset(500, 380);
    final segments = [
      const BezierSegment(Offset(80, 80), Offset(350, 50), Offset(750, 50), Offset(920, 160)),
      const BezierSegment(Offset(920, 160), Offset(980, 280), Offset(960, 550), Offset(860, 650)),
      const BezierSegment(Offset(860, 650), Offset(720, 720), Offset(250, 720), Offset(120, 600)),
      const BezierSegment(Offset(120, 600), Offset(50, 480), Offset(100, 260), Offset(240, 200)),
      const BezierSegment(Offset(240, 200), Offset(400, 150), Offset(700, 180), Offset(760, 320)),
      const BezierSegment(Offset(760, 320), Offset(800, 480), Offset(680, 550), Offset(520, 540)),
      const BezierSegment(Offset(520, 540), Offset(380, 530), Offset(330, 460), Offset(360, 380)),
    ];

    return LevelTrack(
      levelNumber: 1,
      titleAz: 'Quetzalcoatl Qülləsi',
      descriptionAz: 'Qədim lələkli ilanın müqəddəs spiralı boyunca yaqut və zümrüdləri birləşdirin.',
      frogPosition: frog,
      segments: segments,
      availableColors: [MarbleColor.ruby, MarbleColor.sapphire, MarbleColor.emerald, MarbleColor.topaz],
      targetScore: 2800,
      coinSpots: [const Offset(120, 120), const Offset(880, 680)],
      initialMarblesCount: 36,
      baseSpeed: 50.0,
      templeThemeColor: const Color(0xFF10B981),
    );
  }

  /// Level 2: Emerald River Path
  static LevelTrack _createLevel2() {
    const Offset frog = Offset(500, 375);
    final segments = [
      const BezierSegment(Offset(60, 120), Offset(240, 60), Offset(420, 180), Offset(500, 120)),
      const BezierSegment(Offset(500, 120), Offset(580, 60), Offset(760, 80), Offset(920, 180)),
      const BezierSegment(Offset(920, 180), Offset(990, 320), Offset(880, 420), Offset(760, 420)),
      const BezierSegment(Offset(760, 420), Offset(620, 420), Offset(580, 240), Offset(450, 240)),
      const BezierSegment(Offset(450, 240), Offset(300, 240), Offset(160, 340), Offset(160, 480)),
      const BezierSegment(Offset(160, 480), Offset(160, 620), Offset(320, 680), Offset(500, 660)),
      const BezierSegment(Offset(500, 660), Offset(680, 640), Offset(840, 620), Offset(780, 520)),
    ];

    return LevelTrack(
      levelNumber: 2,
      titleAz: 'Zümrüd Çayı Cığırı',
      descriptionAz: 'Məbəd çayının dalğavari dolanbaclarında muncuqlara dəqiq zərbə vurun.',
      frogPosition: frog,
      segments: segments,
      availableColors: [MarbleColor.ruby, MarbleColor.sapphire, MarbleColor.emerald, MarbleColor.topaz],
      targetScore: 3400,
      coinSpots: [const Offset(100, 660), const Offset(900, 100), const Offset(500, 40)],
      initialMarblesCount: 42,
      baseSpeed: 54.0,
      templeThemeColor: const Color(0xFF06B6D4),
    );
  }

  /// Level 3: Altar of the Sun
  static LevelTrack _createLevel3() {
    const Offset frog = Offset(500, 375);
    final segments = [
      const BezierSegment(Offset(500, 60), Offset(750, 60), Offset(940, 200), Offset(940, 375)),
      const BezierSegment(Offset(940, 375), Offset(940, 580), Offset(750, 700), Offset(500, 700)),
      const BezierSegment(Offset(500, 700), Offset(250, 700), Offset(60, 580), Offset(60, 375)),
      const BezierSegment(Offset(60, 375), Offset(60, 180), Offset(260, 140), Offset(420, 150)),
      const BezierSegment(Offset(420, 150), Offset(620, 160), Offset(800, 250), Offset(800, 375)),
      const BezierSegment(Offset(800, 375), Offset(800, 500), Offset(660, 580), Offset(500, 580)),
      const BezierSegment(Offset(500, 580), Offset(340, 580), Offset(240, 480), Offset(240, 375)),
    ];

    return LevelTrack(
      levelNumber: 3,
      titleAz: 'Günəş Məbədi Mehrabı',
      descriptionAz: 'Qızılı günəş halqalarında ametist kristalları peyda olur.',
      frogPosition: frog,
      segments: segments,
      availableColors: [
        MarbleColor.ruby,
        MarbleColor.sapphire,
        MarbleColor.emerald,
        MarbleColor.topaz,
        MarbleColor.amethyst,
      ],
      targetScore: 4200,
      coinSpots: [const Offset(120, 120), const Offset(880, 620), const Offset(500, 280)],
      initialMarblesCount: 46,
      baseSpeed: 58.0,
      templeThemeColor: const Color(0xFFFBBF24),
    );
  }

  /// Level 4: Mystic Runic Maze
  static LevelTrack _createLevel4() {
    const Offset frog = Offset(500, 375);
    final segments = [
      const BezierSegment(Offset(100, 700), Offset(80, 400), Offset(140, 120), Offset(360, 100)),
      const BezierSegment(Offset(360, 100), Offset(550, 80), Offset(650, 220), Offset(650, 320)),
      const BezierSegment(Offset(650, 320), Offset(650, 460), Offset(850, 500), Offset(920, 360)),
      const BezierSegment(Offset(920, 360), Offset(960, 180), Offset(820, 80), Offset(680, 100)),
      const BezierSegment(Offset(680, 100), Offset(480, 120), Offset(320, 240), Offset(320, 420)),
      const BezierSegment(Offset(320, 420), Offset(320, 620), Offset(550, 680), Offset(720, 620)),
      const BezierSegment(Offset(720, 620), Offset(820, 560), Offset(700, 460), Offset(550, 460)),
    ];

    return LevelTrack(
      levelNumber: 4,
      titleAz: 'Mistik Runa Labirinti',
      descriptionAz: 'Düyünlü runik keçidlər və kəsişən cığırlar kəllənin ağzına doğru axır.',
      frogPosition: frog,
      segments: segments,
      availableColors: [
        MarbleColor.ruby,
        MarbleColor.sapphire,
        MarbleColor.emerald,
        MarbleColor.topaz,
        MarbleColor.amethyst,
      ],
      targetScore: 5000,
      coinSpots: [const Offset(150, 220), const Offset(850, 200), const Offset(480, 600)],
      initialMarblesCount: 50,
      baseSpeed: 62.0,
      templeThemeColor: const Color(0xFF9333EA),
    );
  }

  /// Level 5: Crypt of the Skull King
  static LevelTrack _createLevel5() {
    const Offset frog = Offset(500, 375);
    final segments = [
      const BezierSegment(Offset(920, 80), Offset(600, 40), Offset(250, 80), Offset(120, 200)),
      const BezierSegment(Offset(120, 200), Offset(20, 340), Offset(80, 580), Offset(240, 680)),
      const BezierSegment(Offset(240, 680), Offset(420, 740), Offset(720, 720), Offset(880, 600)),
      const BezierSegment(Offset(880, 600), Offset(960, 480), Offset(900, 300), Offset(780, 220)),
      const BezierSegment(Offset(780, 220), Offset(640, 160), Offset(380, 200), Offset(280, 300)),
      const BezierSegment(Offset(280, 300), Offset(180, 400), Offset(240, 540), Offset(380, 560)),
      const BezierSegment(Offset(380, 560), Offset(550, 580), Offset(720, 480), Offset(660, 360)),
      const BezierSegment(Offset(660, 360), Offset(620, 280), Offset(450, 260), Offset(420, 340)),
    ];

    return LevelTrack(
      levelNumber: 5,
      titleAz: 'Qədim Kəllə Sərdabəsi',
      descriptionAz: 'Bütün 6 qiymətli daş və qəzəbli kəllənin yüksək sürətli qasırğası.',
      frogPosition: frog,
      segments: segments,
      availableColors: [
        MarbleColor.ruby,
        MarbleColor.sapphire,
        MarbleColor.emerald,
        MarbleColor.topaz,
        MarbleColor.amethyst,
        MarbleColor.diamond,
      ],
      targetScore: 6500,
      coinSpots: [const Offset(100, 100), const Offset(920, 680), const Offset(220, 450), const Offset(780, 400)],
      initialMarblesCount: 56,
      baseSpeed: 68.0,
      templeThemeColor: const Color(0xFFE63946),
    );
  }

  /// Level 6: Starry Galaxy Stairway
  static LevelTrack _createLevel6() {
    const Offset frog = Offset(500, 375);
    final segments = [
      const BezierSegment(Offset(80, 100), Offset(320, 80), Offset(680, 140), Offset(900, 100)),
      const BezierSegment(Offset(900, 100), Offset(960, 200), Offset(860, 260), Offset(700, 240)),
      const BezierSegment(Offset(700, 240), Offset(480, 220), Offset(240, 280), Offset(140, 360)),
      const BezierSegment(Offset(140, 360), Offset(60, 460), Offset(180, 520), Offset(350, 520)),
      const BezierSegment(Offset(350, 520), Offset(550, 520), Offset(780, 480), Offset(880, 580)),
      const BezierSegment(Offset(880, 580), Offset(920, 680), Offset(700, 700), Offset(520, 660)),
      const BezierSegment(Offset(520, 660), Offset(400, 620), Offset(340, 440), Offset(480, 450)),
    ];

    return LevelTrack(
      levelNumber: 6,
      titleAz: 'Ulduzlu Kəhkəşan Pillələri',
      descriptionAz: 'Ulduz qütblərindən axan ziqzaqvari parlaq kosmik cığır.',
      frogPosition: frog,
      segments: segments,
      availableColors: [
        MarbleColor.ruby,
        MarbleColor.sapphire,
        MarbleColor.emerald,
        MarbleColor.amethyst,
        MarbleColor.diamond,
      ],
      targetScore: 7200,
      coinSpots: [const Offset(100, 220), const Offset(900, 360), const Offset(200, 680)],
      initialMarblesCount: 58,
      baseSpeed: 70.0,
      templeThemeColor: const Color(0xFF38BDF8),
    );
  }

  /// Level 7: Fiery Volcanic Cavern
  static LevelTrack _createLevel7() {
    const Offset frog = Offset(500, 375);
    final segments = [
      const BezierSegment(Offset(100, 60), Offset(250, 180), Offset(180, 360), Offset(80, 500)),
      const BezierSegment(Offset(80, 500), Offset(20, 650), Offset(220, 720), Offset(400, 680)),
      const BezierSegment(Offset(400, 680), Offset(580, 640), Offset(720, 720), Offset(900, 640)),
      const BezierSegment(Offset(900, 640), Offset(980, 540), Offset(920, 380), Offset(820, 280)),
      const BezierSegment(Offset(820, 280), Offset(700, 160), Offset(520, 180), Offset(360, 240)),
      const BezierSegment(Offset(360, 240), Offset(240, 300), Offset(260, 460), Offset(380, 500)),
      const BezierSegment(Offset(380, 500), Offset(520, 540), Offset(660, 460), Offset(600, 360)),
    ];

    return LevelTrack(
      levelNumber: 7,
      titleAz: 'Odlu Vulkanik Mağara',
      descriptionAz: 'Qaynar lava və kükürdlü vulkan dərəsinin qorxunc dolanbacları.',
      frogPosition: frog,
      segments: segments,
      availableColors: [
        MarbleColor.ruby,
        MarbleColor.topaz,
        MarbleColor.emerald,
        MarbleColor.amethyst,
        MarbleColor.diamond,
      ],
      targetScore: 8000,
      coinSpots: [const Offset(500, 90), const Offset(120, 620), const Offset(880, 200)],
      initialMarblesCount: 62,
      baseSpeed: 72.0,
      templeThemeColor: const Color(0xFFF97316),
    );
  }

  /// Level 8: Frozen Crystal Peak
  static LevelTrack _createLevel8() {
    const Offset frog = Offset(500, 375);
    final segments = [
      const BezierSegment(Offset(920, 120), Offset(700, 60), Offset(450, 80), Offset(260, 120)),
      const BezierSegment(Offset(260, 120), Offset(100, 160), Offset(60, 320), Offset(140, 440)),
      const BezierSegment(Offset(140, 440), Offset(240, 580), Offset(450, 640), Offset(680, 620)),
      const BezierSegment(Offset(680, 620), Offset(860, 600), Offset(920, 460), Offset(840, 340)),
      const BezierSegment(Offset(840, 340), Offset(740, 220), Offset(550, 220), Offset(380, 260)),
      const BezierSegment(Offset(380, 260), Offset(260, 300), Offset(280, 440), Offset(400, 460)),
      const BezierSegment(Offset(400, 460), Offset(520, 480), Offset(620, 440), Offset(580, 360)),
    ];

    return LevelTrack(
      levelNumber: 8,
      titleAz: 'Donmuş Kristal Zirvəsi',
      descriptionAz: 'Buzlu dağ silsilələrində sürüşkən və parlaq almaz yolları.',
      frogPosition: frog,
      segments: segments,
      availableColors: [
        MarbleColor.sapphire,
        MarbleColor.diamond,
        MarbleColor.amethyst,
        MarbleColor.ruby,
        MarbleColor.emerald,
      ],
      targetScore: 8800,
      coinSpots: [const Offset(80, 100), const Offset(920, 700), const Offset(500, 140)],
      initialMarblesCount: 65,
      baseSpeed: 75.0,
      templeThemeColor: const Color(0xFF00F5D4),
    );
  }

  /// Level 9: Legendary Golden City - El Dorado
  static LevelTrack _createLevel9() {
    const Offset frog = Offset(500, 375);
    final segments = [
      const BezierSegment(Offset(80, 80), Offset(500, 20), Offset(750, 40), Offset(940, 160)),
      const BezierSegment(Offset(940, 160), Offset(980, 340), Offset(900, 520), Offset(800, 650)),
      const BezierSegment(Offset(800, 650), Offset(660, 740), Offset(320, 740), Offset(160, 640)),
      const BezierSegment(Offset(160, 640), Offset(50, 520), Offset(60, 320), Offset(180, 200)),
      const BezierSegment(Offset(180, 200), Offset(320, 120), Offset(650, 140), Offset(760, 260)),
      const BezierSegment(Offset(760, 260), Offset(840, 380), Offset(760, 520), Offset(640, 580)),
      const BezierSegment(Offset(640, 580), Offset(500, 620), Offset(340, 560), Offset(300, 440)),
      const BezierSegment(Offset(300, 440), Offset(280, 340), Offset(420, 280), Offset(440, 350)),
    ];

    return LevelTrack(
      levelNumber: 9,
      titleAz: 'Əfsanəvi Qızıl Şəhər - El Dorado',
      descriptionAz: 'Qızıl sütunlar və sonsuz zənginliklə dolu qədim İnka saray labirinti.',
      frogPosition: frog,
      segments: segments,
      availableColors: [
        MarbleColor.topaz,
        MarbleColor.ruby,
        MarbleColor.sapphire,
        MarbleColor.emerald,
        MarbleColor.amethyst,
        MarbleColor.diamond,
      ],
      targetScore: 10000,
      coinSpots: [const Offset(100, 380), const Offset(900, 380), const Offset(500, 480), const Offset(500, 60)],
      initialMarblesCount: 70,
      baseSpeed: 78.0,
      templeThemeColor: const Color(0xFFFBBF24),
    );
  }

  /// Level 10: Cosmic Infinity Portal
  static LevelTrack _createLevel10() {
    const Offset frog = Offset(500, 375);
    final segments = [
      const BezierSegment(Offset(100, 100), Offset(350, 50), Offset(650, 50), Offset(900, 120)),
      const BezierSegment(Offset(900, 120), Offset(980, 260), Offset(880, 460), Offset(720, 520)),
      const BezierSegment(Offset(720, 520), Offset(550, 560), Offset(450, 200), Offset(300, 220)),
      const BezierSegment(Offset(300, 220), Offset(140, 240), Offset(80, 420), Offset(180, 580)),
      const BezierSegment(Offset(180, 580), Offset(280, 700), Offset(600, 720), Offset(820, 660)),
      const BezierSegment(Offset(820, 660), Offset(940, 600), Offset(900, 360), Offset(780, 320)),
      const BezierSegment(Offset(780, 320), Offset(640, 280), Offset(580, 440), Offset(460, 440)),
      const BezierSegment(Offset(460, 440), Offset(360, 440), Offset(360, 340), Offset(440, 330)),
    ];

    return LevelTrack(
      levelNumber: 10,
      titleAz: 'Kosmik Sonsuzluq Portalı',
      descriptionAz: 'Final Boss! Sonsuzluq düyünü və fövqəladə sürətli kəhkəşan fırtınası.',
      frogPosition: frog,
      segments: segments,
      availableColors: [
        MarbleColor.ruby,
        MarbleColor.sapphire,
        MarbleColor.emerald,
        MarbleColor.topaz,
        MarbleColor.amethyst,
        MarbleColor.diamond,
      ],
      targetScore: 12500,
      coinSpots: [const Offset(120, 120), const Offset(880, 120), const Offset(120, 650), const Offset(880, 650)],
      initialMarblesCount: 78,
      baseSpeed: 82.0,
      templeThemeColor: const Color(0xFFA855F7),
    );
  }
}
