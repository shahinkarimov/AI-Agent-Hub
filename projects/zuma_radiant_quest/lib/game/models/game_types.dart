import 'package:flutter/material.dart';

enum MarbleColor {
  ruby,      // Red
  sapphire,  // Blue
  emerald,   // Green
  topaz,     // Yellow / Amber
  amethyst,  // Purple
  diamond,   // Cyan / Diamond
}

enum PowerUpType {
  none,
  bomb,      // Radial blast destroying ~6-8 nearby marbles
  reverse,   // Forces chain backward for 3 seconds
  slow,      // Slows chain to 40% speed for 4 seconds
  accuracy,  // Laser guide line for precise shots
}

enum GameStatus {
  ready,
  playing,
  paused,
  zumaMode,
  levelClear,
  gameOver,
}

class ZumaPhysics {
  static const double marbleRadius = 15.0;
  static const double marbleDiameter = 30.0;
  static const double chainSpacing = 30.0;
  static const double bulletSpeed = 1250.0;
  static const double bulletRadius = 15.0;

  static const double normalChainSpeed = 52.0;
  static const double rollbackSpeed = 900.0;
  static const double reverseSpeed = 160.0;
  static const double slowSpeedFactor = 0.38;

  static const double dangerThresholdRatio = 0.82; // 82% towards skull triggers danger
}

extension MarbleColorExt on MarbleColor {
  Color get primaryColor {
    switch (this) {
      case MarbleColor.ruby:
        return const Color(0xFFE63946);
      case MarbleColor.sapphire:
        return const Color(0xFF2A6FDB);
      case MarbleColor.emerald:
        return const Color(0xFF10B981);
      case MarbleColor.topaz:
        return const Color(0xFFFBBF24);
      case MarbleColor.amethyst:
        return const Color(0xFF9333EA);
      case MarbleColor.diamond:
        return const Color(0xFF06B6D4);
    }
  }

  Color get glowColor {
    switch (this) {
      case MarbleColor.ruby:
        return const Color(0xFFFF6B6B);
      case MarbleColor.sapphire:
        return const Color(0xFF60A5FA);
      case MarbleColor.emerald:
        return const Color(0xFF34D399);
      case MarbleColor.topaz:
        return const Color(0xFFFDE68A);
      case MarbleColor.amethyst:
        return const Color(0xFFC084FC);
      case MarbleColor.diamond:
        return const Color(0xFF67E8F9);
    }
  }

  Color get shadowColor {
    switch (this) {
      case MarbleColor.ruby:
        return const Color(0xFF7F1D1D);
      case MarbleColor.sapphire:
        return const Color(0xFF1E3A8A);
      case MarbleColor.emerald:
        return const Color(0xFF064E3B);
      case MarbleColor.topaz:
        return const Color(0xFF78350F);
      case MarbleColor.amethyst:
        return const Color(0xFF581C87);
      case MarbleColor.diamond:
        return const Color(0xFF164E63);
    }
  }

  String get displayNameAz {
    switch (this) {
      case MarbleColor.ruby:
        return 'Yaqut (Qırmızı)';
      case MarbleColor.sapphire:
        return 'Sapfir (Mavi)';
      case MarbleColor.emerald:
        return 'Zümrüd (Yaşıl)';
      case MarbleColor.topaz:
        return 'Topaz (Sarı)';
      case MarbleColor.amethyst:
        return 'Ametist (Bənövşəyi)';
      case MarbleColor.diamond:
        return 'Almaz (Firuzəyi)';
    }
  }
}
