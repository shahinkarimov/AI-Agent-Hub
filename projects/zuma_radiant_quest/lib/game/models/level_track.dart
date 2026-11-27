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
    ];
  }

  /// Level 1: Spiral of Quetzalcoatl
  static LevelTrack _createLevel1() {
    const Offset frog = Offset(500, 380);
    final segments = [
      const BezierSegment(
        Offset(80, 80),
        Offset(350, 50),
        Offset(750, 50),
        Offset(920, 160),
      ),
      const BezierSegment(
        Offset(920, 160),
        Offset(980, 280),
        Offset(960, 550),
        Offset(860, 650),
      ),
      const BezierSegment(
        Offset(860, 650),
        Offset(720, 720),
        Offset(250, 720),
        Offset(120, 600),
      ),
      const BezierSegment(
        Offset(120, 600),
        Offset(50, 480),
        Offset(100, 260),
        Offset(240, 200),
      ),
      const BezierSegment(
        Offset(240, 200),
        Offset(400, 150),
        Offset(700, 180),
        Offset(760, 320),
      ),
      const BezierSegment(
        Offset(760, 320),
        Offset(800, 480),
        Offset(680, 550),
        Offset(520, 540),
      ),
      const BezierSegment(
        Offset(520, 540),
        Offset(380, 530),
        Offset(330, 460),
        Offset(360, 380), // Skull Pit mouth
      ),
    ];

    return LevelTrack(
      levelNumber: 1,
      titleAz: 'Quetzalcoatl Qülləsi',
      descriptionAz: 'Qədim lələkli ilanın müqəddəs spiralı boyunca yaqut və zümrüdləri birləşdirin.',
      frogPosition: frog,
      segments: segments,
      availableColors: [
        MarbleColor.ruby,
        MarbleColor.sapphire,
        MarbleColor.emerald,
        MarbleColor.topaz,
      ],
      targetScore: 2800,
      coinSpots: [
        const Offset(120, 120),
        const Offset(880, 680),
      ],
      initialMarblesCount: 36,
      baseSpeed: 50.0,
      templeThemeColor: const Color(0xFF10B981),
    );
  }

  /// Level 2: Emerald River Path (Dual S-Curve)
  static LevelTrack _createLevel2() {
    const Offset frog = Offset(500, 375);
    final segments = [
      const BezierSegment(
        Offset(60, 120),
        Offset(240, 60),
        Offset(420, 180),
        Offset(500, 120),
      ),
      const BezierSegment(
        Offset(500, 120),
        Offset(580, 60),
        Offset(760, 80),
        Offset(920, 180),
      ),
      const BezierSegment(
        Offset(920, 180),
        Offset(990, 320),
        Offset(880, 420),
        Offset(760, 420),
      ),
      const BezierSegment(
        Offset(760, 420),
        Offset(620, 420),
        Offset(580, 240),
        Offset(450, 240),
      ),
      const BezierSegment(
        Offset(450, 240),
        Offset(300, 240),
        Offset(160, 340),
        Offset(160, 480),
      ),
      const BezierSegment(
        Offset(160, 480),
        Offset(160, 620),
        Offset(320, 680),
        Offset(500, 660),
      ),
      const BezierSegment(
        Offset(500, 660),
        Offset(680, 640),
        Offset(840, 620),
        Offset(780, 520), // Skull Pit mouth
      ),
    ];

    return LevelTrack(
      levelNumber: 2,
      titleAz: 'Zümrüd Çayı Cığırı',
      descriptionAz: 'Məbəd çayının dalğavari dolanbaclarında muncuqlara dəqiq zərbə vurun.',
      frogPosition: frog,
      segments: segments,
      availableColors: [
        MarbleColor.ruby,
        MarbleColor.sapphire,
        MarbleColor.emerald,
        MarbleColor.topaz,
      ],
      targetScore: 3400,
      coinSpots: [
        const Offset(100, 660),
        const Offset(900, 100),
        const Offset(500, 40),
      ],
      initialMarblesCount: 42,
      baseSpeed: 54.0,
      templeThemeColor: const Color(0xFF06B6D4),
    );
  }

  /// Level 3: Altar of the Sun
  static LevelTrack _createLevel3() {
    const Offset frog = Offset(500, 375);
    final segments = [
      const BezierSegment(
        Offset(500, 60),
        Offset(750, 60),
        Offset(940, 200),
        Offset(940, 375),
      ),
      const BezierSegment(
        Offset(940, 375),
        Offset(940, 580),
        Offset(750, 700),
        Offset(500, 700),
      ),
      const BezierSegment(
        Offset(500, 700),
        Offset(250, 700),
        Offset(60, 580),
        Offset(60, 375),
      ),
      const BezierSegment(
        Offset(60, 375),
        Offset(60, 180),
        Offset(260, 140),
        Offset(420, 150),
      ),
      const BezierSegment(
        Offset(420, 150),
        Offset(620, 160),
        Offset(800, 250),
        Offset(800, 375),
      ),
      const BezierSegment(
        Offset(800, 375),
        Offset(800, 500),
        Offset(660, 580),
        Offset(500, 580),
      ),
      const BezierSegment(
        Offset(500, 580),
        Offset(340, 580),
        Offset(240, 480),
        Offset(240, 375), // Skull Pit mouth
      ),
    ];

    return LevelTrack(
      levelNumber: 3,
      titleAz: 'Günəş Məbədi Mehrabı',
      descriptionAz: 'Qızılı günəş halqalarında ametist kristalları peyda olur. Vaxt itirməyin!',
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
      coinSpots: [
        const Offset(120, 120),
        const Offset(880, 620),
        const Offset(500, 280),
      ],
      initialMarblesCount: 46,
      baseSpeed: 58.0,
      templeThemeColor: const Color(0xFFFBBF24),
    );
  }

  /// Level 4: Mystic Runic Maze
  static LevelTrack _createLevel4() {
    const Offset frog = Offset(500, 375);
    final segments = [
      const BezierSegment(
        Offset(100, 700),
        Offset(80, 400),
        Offset(140, 120),
        Offset(360, 100),
      ),
      const BezierSegment(
        Offset(360, 100),
        Offset(550, 80),
        Offset(650, 220),
        Offset(650, 320),
      ),
      const BezierSegment(
        Offset(650, 320),
        Offset(650, 460),
        Offset(850, 500),
        Offset(920, 360),
      ),
      const BezierSegment(
        Offset(920, 360),
        Offset(960, 180),
        Offset(820, 80),
        Offset(680, 100),
      ),
      const BezierSegment(
        Offset(680, 100),
        Offset(480, 120),
        Offset(320, 240),
        Offset(320, 420),
      ),
      const BezierSegment(
        Offset(320, 420),
        Offset(320, 620),
        Offset(550, 680),
        Offset(720, 620),
      ),
      const BezierSegment(
        Offset(720, 620),
        Offset(820, 560),
        Offset(700, 460),
        Offset(550, 460), // Skull Pit mouth
      ),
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
      coinSpots: [
        const Offset(150, 220),
        const Offset(850, 200),
        const Offset(480, 600),
      ],
      initialMarblesCount: 50,
      baseSpeed: 62.0,
      templeThemeColor: const Color(0xFF9333EA),
    );
  }

  /// Level 5: Crypt of the Skull King
  static LevelTrack _createLevel5() {
    const Offset frog = Offset(500, 375);
    final segments = [
      const BezierSegment(
        Offset(920, 80),
        Offset(600, 40),
        Offset(250, 80),
        Offset(120, 200),
      ),
      const BezierSegment(
        Offset(120, 200),
        Offset(20, 340),
        Offset(80, 580),
        Offset(240, 680),
      ),
      const BezierSegment(
        Offset(240, 680),
        Offset(420, 740),
        Offset(720, 720),
        Offset(880, 600),
      ),
      const BezierSegment(
        Offset(880, 600),
        Offset(960, 480),
        Offset(900, 300),
        Offset(780, 220),
      ),
      const BezierSegment(
        Offset(780, 220),
        Offset(640, 160),
        Offset(380, 200),
        Offset(280, 300),
      ),
      const BezierSegment(
        Offset(280, 300),
        Offset(180, 400),
        Offset(240, 540),
        Offset(380, 560),
      ),
      const BezierSegment(
        Offset(380, 560),
        Offset(550, 580),
        Offset(720, 480),
        Offset(660, 360),
      ),
      const BezierSegment(
        Offset(660, 360),
        Offset(620, 280),
        Offset(450, 260),
        Offset(420, 340), // Skull Pit mouth
      ),
    ];

    return LevelTrack(
      levelNumber: 5,
      titleAz: 'Qədim Kəllə Sərdabəsi',
      descriptionAz: 'Final döyüşü! Bütün 6 qiymətli daş və qəzəbli kəllənin yüksək sürətli qasırğası.',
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
      coinSpots: [
        const Offset(100, 100),
        const Offset(920, 680),
        const Offset(220, 450),
        const Offset(780, 400),
      ],
      initialMarblesCount: 56,
      baseSpeed: 68.0,
      templeThemeColor: const Color(0xFFE63946),
    );
  }
}
