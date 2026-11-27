import 'package:flutter/material.dart';

enum MarbleColor {
  ruby,      // Radiant Neon Red / Crimson
  sapphire,  // Electric Royal Blue / Cyan
  emerald,   // Ultra-Vivid Neon Emerald Green
  topaz,     // Solar Molten Gold / Bright Amber
  amethyst,  // Luminous Violet / Magenta
  diamond,   // Prismatic Celestial Cyan / White
}

enum PowerUpType {
  none,
  bomb,      // Radial blast destroying ~6-8 nearby marbles
  reverse,   // Forces chain backward for 3.5 seconds
  slow,      // Slows chain to 40% speed for 4.5 seconds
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
  static const double marbleRadius = 15.5;
  static const double marbleDiameter = 31.0;
  static const double chainSpacing = 31.0;
  static const double bulletSpeed = 1300.0;
  static const double bulletRadius = 15.5;

  static const double normalChainSpeed = 52.0;
  static const double rollbackSpeed = 920.0;
  static const double reverseSpeed = 165.0;
  static const double slowSpeedFactor = 0.38;

  static const double dangerThresholdRatio = 0.82;
}

extension MarbleColorExt on MarbleColor {
  Color get primaryColor {
    switch (this) {
      case MarbleColor.ruby:
        return const Color(0xFFFF0D55);
      case MarbleColor.sapphire:
        return const Color(0xFF0070F3);
      case MarbleColor.emerald:
        return const Color(0xFF00E676);
      case MarbleColor.topaz:
        return const Color(0xFFFFD600);
      case MarbleColor.amethyst:
        return const Color(0xFFC026D3);
      case MarbleColor.diamond:
        return const Color(0xFF00F5D4);
    }
  }

  Color get glowColor {
    switch (this) {
      case MarbleColor.ruby:
        return const Color(0xFFFF7597);
      case MarbleColor.sapphire:
        return const Color(0xFF60A5FA);
      case MarbleColor.emerald:
        return const Color(0xFF69F0AE);
      case MarbleColor.topaz:
        return const Color(0xFFFFF176);
      case MarbleColor.amethyst:
        return const Color(0xFFF0ABFC);
      case MarbleColor.diamond:
        return const Color(0xFFA7F3D0);
    }
  }

  Color get coreHighlight {
    switch (this) {
      case MarbleColor.ruby:
        return const Color(0xFFFFE4E6);
      case MarbleColor.sapphire:
        return const Color(0xFFE0F2FE);
      case MarbleColor.emerald:
        return const Color(0xFFDCFCE7);
      case MarbleColor.topaz:
        return const Color(0xFFFEFCE8);
      case MarbleColor.amethyst:
        return const Color(0xFFFAF5FF);
      case MarbleColor.diamond:
        return const Color(0xFFF0FDFA);
    }
  }

  Color get shadowColor {
    switch (this) {
      case MarbleColor.ruby:
        return const Color(0xFF881337);
      case MarbleColor.sapphire:
        return const Color(0xFF1E3A8A);
      case MarbleColor.emerald:
        return const Color(0xFF064E3B);
      case MarbleColor.topaz:
        return const Color(0xFF78350F);
      case MarbleColor.amethyst:
        return const Color(0xFF581C87);
      case MarbleColor.diamond:
        return const Color(0xFF134E4A);
    }
  }

  String get displayNameAz {
    switch (this) {
      case MarbleColor.ruby:
        return 'Yaqut (Parlaq Qırmızı)';
      case MarbleColor.sapphire:
        return 'Sapfir (Elektrik Mavi)';
      case MarbleColor.emerald:
        return 'Zümrüd (İşıqlı Yaşıl)';
      case MarbleColor.topaz:
        return 'Topaz (Qızılı Sarı)';
      case MarbleColor.amethyst:
        return 'Ametist (Bənövşəyi)';
      case MarbleColor.diamond:
        return 'Almaz (Firuzəyi)';
    }
  }
}
