import 'dart:math' as math;
import 'dart:typed_data';

/// Generates procedural 16-bit mono 22050Hz PCM audio in WAV format.
class WavSynthesizer {
  static const int sampleRate = 22050;

  static Uint8List createWav(List<double> samples) {
    final int numSamples = samples.length;
    final int subChunk2Size = numSamples * 2;
    final int chunkSize = 36 + subChunk2Size;
    final ByteData byteData = ByteData(44 + subChunk2Size);

    // RIFF header
    byteData.setUint8(0, 0x52); // 'R'
    byteData.setUint8(1, 0x49); // 'I'
    byteData.setUint8(2, 0x46); // 'F'
    byteData.setUint8(3, 0x46); // 'F'
    byteData.setUint32(4, chunkSize, Endian.little);
    byteData.setUint8(8, 0x57);  // 'W'
    byteData.setUint8(9, 0x41);  // 'A'
    byteData.setUint8(10, 0x56); // 'V'
    byteData.setUint8(11, 0x45); // 'E'

    // fmt subchunk
    byteData.setUint8(12, 0x66); // 'f'
    byteData.setUint8(13, 0x6D); // 'm'
    byteData.setUint8(14, 0x74); // 't'
    byteData.setUint8(15, 0x20); // ' '
    byteData.setUint32(16, 16, Endian.little);
    byteData.setUint16(20, 1, Endian.little);  // PCM
    byteData.setUint16(22, 1, Endian.little);  // Mono
    byteData.setUint32(24, sampleRate, Endian.little);
    byteData.setUint32(28, sampleRate * 2, Endian.little);
    byteData.setUint16(32, 2, Endian.little);
    byteData.setUint16(34, 16, Endian.little);

    // data subchunk
    byteData.setUint8(36, 0x64); // 'd'
    byteData.setUint8(37, 0x61); // 'a'
    byteData.setUint8(38, 0x74); // 't'
    byteData.setUint8(39, 0x61); // 'a'
    byteData.setUint32(40, subChunk2Size, Endian.little);

    int offset = 44;
    for (int i = 0; i < numSamples; i++) {
      final double s = samples[i].clamp(-1.0, 1.0);
      final int intSample = (s * 32767).round().clamp(-32768, 32767);
      byteData.setInt16(offset, intSample, Endian.little);
      offset += 2;
    }

    return byteData.buffer.asUint8List();
  }

  static Uint8List generateShoot() {
    final int count = (sampleRate * 0.12).round();
    final List<double> s = List<double>.filled(count, 0.0);
    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final double freq = 620.0 - t * 360.0;
      final double env = math.sin(t * math.pi) * (1.0 - t * 0.7);
      s[i] = (math.sin(2 * math.pi * freq * (i / sampleRate)) * 0.7 +
              math.sin(4 * math.pi * freq * (i / sampleRate)) * 0.3) * env;
    }
    return createWav(s);
  }

  static Uint8List generateClick() {
    final int count = (sampleRate * 0.05).round();
    final List<double> s = List<double>.filled(count, 0.0);
    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final double env = math.exp(-t * 20.0);
      final double freq = 1750.0 - t * 650.0;
      s[i] = math.sin(2 * math.pi * freq * (i / sampleRate)) * env * 0.88;
    }
    return createWav(s);
  }

  static Uint8List generatePop() {
    final int count = (sampleRate * 0.2).round();
    final List<double> s = List<double>.filled(count, 0.0);
    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final double env = math.exp(-t * 7.5);
      final double f1 = 587.33 + t * 240.0; // D5
      final double f2 = 739.99 + t * 300.0; // F#5
      final double f3 = 880.00 + t * 350.0; // A5
      s[i] = (math.sin(2 * math.pi * f1 * (i / sampleRate)) * 0.45 +
              math.sin(2 * math.pi * f2 * (i / sampleRate)) * 0.35 +
              math.sin(2 * math.pi * f3 * (i / sampleRate)) * 0.2) * env;
    }
    return createWav(s);
  }

  static Uint8List generateBomb() {
    final int count = (sampleRate * 0.48).round();
    final List<double> s = List<double>.filled(count, 0.0);
    final math.Random rng = math.Random(42);
    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final double env = math.exp(-t * 6.0);
      final double freq = 160.0 * (1.0 - t * 0.8);
      final double sine = math.sin(2 * math.pi * freq * (i / sampleRate));
      final double noise = (rng.nextDouble() * 2.0 - 1.0) * math.exp(-t * 10.0);
      s[i] = (sine * 0.7 + noise * 0.5) * env;
    }
    return createWav(s);
  }

  static Uint8List generateCombo() {
    final int count = (sampleRate * 0.35).round();
    final List<double> s = List<double>.filled(count, 0.0);
    final List<double> notes = [659.25, 783.99, 987.77, 1318.51, 1567.98];
    final int noteLen = count ~/ notes.length;
    for (int i = 0; i < count; i++) {
      final int nIdx = (i ~/ noteLen).clamp(0, notes.length - 1);
      final double noteT = (i % noteLen) / noteLen;
      final double env = math.exp(-noteT * 5.5);
      s[i] = math.sin(2 * math.pi * notes[nIdx] * (i / sampleRate)) * env * 0.85;
    }
    return createWav(s);
  }

  static Uint8List generateRollback() {
    final int count = (sampleRate * 0.28).round();
    final List<double> s = List<double>.filled(count, 0.0);
    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final double freq = 240.0 + t * 500.0;
      final double env = math.sin(t * math.pi) * 0.8;
      s[i] = math.sin(2 * math.pi * freq * (i / sampleRate)) * env;
    }
    return createWav(s);
  }

  static Uint8List generateZuma() {
    final int count = (sampleRate * 0.9).round();
    final List<double> s = List<double>.filled(count, 0.0);
    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final double env = math.exp(-t * 3.2);
      final double g1 = math.sin(2 * math.pi * 174.61 * (i / sampleRate)) * 0.55;
      final double g2 = math.sin(2 * math.pi * 349.23 * (i / sampleRate)) * 0.35;
      final double g3 = math.sin(2 * math.pi * 523.25 * (i / sampleRate)) * 0.25;
      final double g4 = math.sin(2 * math.pi * 698.46 * (i / sampleRate)) * 0.15;
      s[i] = (g1 + g2 + g3 + g4) * env;
    }
    return createWav(s);
  }

  static Uint8List generateDanger() {
    final int count = (sampleRate * 0.25).round();
    final List<double> s = List<double>.filled(count, 0.0);
    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final double freq = (t < 0.5) ? 920.0 : 690.0;
      final double env = math.sin(t * math.pi) * 0.75;
      s[i] = math.sin(2 * math.pi * freq * (i / sampleRate)) * env;
    }
    return createWav(s);
  }

  static Uint8List generateCoin() {
    final int count = (sampleRate * 0.24).round();
    final List<double> s = List<double>.filled(count, 0.0);
    final int half = count ~/ 2;
    for (int i = 0; i < count; i++) {
      final double freq = (i < half) ? 1396.91 : 1864.66;
      final double t = (i < half) ? (i / half) : ((i - half) / half);
      final double env = math.exp(-t * 5.5);
      s[i] = math.sin(2 * math.pi * freq * (i / sampleRate)) * env * 0.85;
    }
    return createWav(s);
  }

  static Uint8List generateWin() {
    final int count = (sampleRate * 1.1).round();
    final List<double> s = List<double>.filled(count, 0.0);
    final List<double> chord = [523.25, 659.25, 783.99, 1046.50, 1318.51];
    final int step = count ~/ chord.length;
    for (int i = 0; i < count; i++) {
      final int idx = (i ~/ step).clamp(0, chord.length - 1);
      final double t = (i % step) / step;
      final double env = (idx == chord.length - 1) ? math.exp(-t * 1.3) : math.exp(-t * 3.8);
      s[i] = math.sin(2 * math.pi * chord[idx] * (i / sampleRate)) * env * 0.85;
    }
    return createWav(s);
  }

  static Uint8List generateGameOver() {
    final int count = (sampleRate * 0.85).round();
    final List<double> s = List<double>.filled(count, 0.0);
    final math.Random rng = math.Random(13);
    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final double env = math.exp(-t * 3.2);
      final double freq = 220.0 * (1.0 - t * 0.85);
      final double tone = math.sin(2 * math.pi * freq * (i / sampleRate));
      final double noise = (rng.nextDouble() * 2.0 - 1.0) * 0.38;
      s[i] = (tone * 0.65 + noise) * env * 0.85;
    }
    return createWav(s);
  }

  /// Generates one of the 4 rich music themes
  static Uint8List generateMusicTheme(int themeIndex) {
    const double duration = 4.0;
    final int totalSamples = (sampleRate * duration).round();
    final List<double> s = List<double>.filled(totalSamples, 0.0);
    final math.Random rng = math.Random(400 + themeIndex * 13);

    const int beats = 8;
    final int beatSamples = totalSamples ~/ beats;

    if (themeIndex == 1) {
      // 1. TRIBAL: Classic Mayan Drums & Flute
      final List<double> scale = [220.0, 261.63, 293.66, 329.63, 392.00, 440.0, 523.25];
      for (int b = 0; b < beats; b++) {
        final int start = b * beatSamples;
        final int kickLen = (sampleRate * 0.15).round();
        for (int i = 0; i < kickLen && (start + i) < totalSamples; i++) {
          final double t = i / kickLen;
          final double kFreq = (b % 2 == 0) ? 95.0 - t * 55.0 : 78.0 - t * 45.0;
          s[start + i] += math.sin(2 * math.pi * kFreq * (i / sampleRate)) * math.exp(-t * 9.0) * 0.45;
        }
        final int shakerStart = start + (beatSamples ~/ 2);
        final int shakeLen = (sampleRate * 0.04).round();
        for (int i = 0; i < shakeLen && (shakerStart + i) < totalSamples; i++) {
          final double t = i / shakeLen;
          s[shakerStart + i] += (rng.nextDouble() * 2.0 - 1.0) * math.exp(-t * 14.0) * 0.13;
        }
      }
      final List<int> melody = [0, 2, 3, 5, 4, 3, 2, 0];
      final int stepSamples = totalSamples ~/ melody.length;
      for (int step = 0; step < melody.length; step++) {
        final int mStart = step * stepSamples;
        final double noteFreq = scale[melody[step]];
        final int nLen = (stepSamples * 0.85).round();
        for (int i = 0; i < nLen && (mStart + i) < totalSamples; i++) {
          final double t = i / nLen;
          final double env = math.sin(t * math.pi) * (1.0 - t * 0.3);
          s[mStart + i] += (math.sin(2 * math.pi * noteFreq * (i / sampleRate)) * 0.22 +
                            math.sin(4 * math.pi * noteFreq * (i / sampleRate)) * 0.08) * env;
        }
      }
    } else if (themeIndex == 2) {
      // 2. FOREST: Mystic Forest Chimes & Organic Flute
      final List<double> scale = [329.63, 392.00, 440.00, 493.88, 587.33, 659.25];
      for (int b = 0; b < beats; b++) {
        final int start = b * beatSamples;
        // Soft wooden cajon / woodblock tap
        final int tapLen = (sampleRate * 0.07).round();
        for (int i = 0; i < tapLen && (start + i) < totalSamples; i++) {
          final double t = i / tapLen;
          s[start + i] += math.sin(2 * math.pi * (280.0 - t * 100.0) * (i / sampleRate)) * math.exp(-t * 15.0) * 0.3;
        }
      }
      // Gentle mystical bell chimes
      for (int b = 0; b < 16; b++) {
        final int cStart = b * (totalSamples ~/ 16);
        final double cFreq = scale[rng.nextInt(scale.length)];
        final int cLen = (sampleRate * 0.2).round();
        for (int i = 0; i < cLen && (cStart + i) < totalSamples; i++) {
          final double t = i / cLen;
          s[cStart + i] += math.sin(2 * math.pi * cFreq * (i / sampleRate)) * math.exp(-t * 8.0) * 0.16;
        }
      }
    } else if (themeIndex == 3) {
      // 3. WAR DRUMS: Intense War March & Horns
      final List<double> hornNotes = [130.81, 164.81, 196.00, 261.63]; // C3, E3, G3, C4
      for (int b = 0; b < beats; b++) {
        final int start = b * beatSamples;
        // Heavy war bass drum
        final int drumLen = (sampleRate * 0.18).round();
        for (int i = 0; i < drumLen && (start + i) < totalSamples; i++) {
          final double t = i / drumLen;
          s[start + i] += math.sin(2 * math.pi * (110.0 - t * 65.0) * (i / sampleRate)) * math.exp(-t * 7.5) * 0.6;
        }
        // Rapid snare roll
        if (b % 2 == 1) {
          final int rollLen = (sampleRate * 0.08).round();
          for (int i = 0; i < rollLen && (start + i) < totalSamples; i++) {
            final double t = i / rollLen;
            s[start + i] += (rng.nextDouble() * 2.0 - 1.0) * math.exp(-t * 12.0) * 0.22;
          }
        }
      }
      // Powerful brass horn blasts
      final int half = totalSamples ~/ 2;
      for (int part = 0; part < 2; part++) {
        final int hStart = part * half;
        final double hFreq = hornNotes[part * 2 + 1];
        final int hLen = (half * 0.8).round();
        for (int i = 0; i < hLen && (hStart + i) < totalSamples; i++) {
          final double t = i / hLen;
          final double hornTone = math.sin(2 * math.pi * hFreq * (i / sampleRate)) * 0.25 +
                                  math.sin(4 * math.pi * hFreq * (i / sampleRate)) * 0.15;
          s[hStart + i] += hornTone * math.sin(t * math.pi);
        }
      }
    } else {
      // 4. COSMIC SYNTH: Deep Ambient Pad & Starlight Arpeggio
      final List<double> arp = [440.0, 554.37, 659.25, 880.0, 1108.73, 1318.51];
      final int stepSamples = totalSamples ~/ 12;
      for (int i = 0; i < totalSamples; i++) {
        // Deep sub-bass pad
        s[i] += math.sin(2 * math.pi * 55.0 * (i / sampleRate)) * 0.28 +
                math.sin(2 * math.pi * 110.0 * (i / sampleRate)) * 0.15;
      }
      for (int step = 0; step < 12; step++) {
        final int aStart = step * stepSamples;
        final double aFreq = arp[step % arp.length];
        final int aLen = (stepSamples * 0.7).round();
        for (int i = 0; i < aLen && (aStart + i) < totalSamples; i++) {
          final double t = i / aLen;
          s[aStart + i] += math.sin(2 * math.pi * aFreq * (i / sampleRate)) * math.exp(-t * 6.0) * 0.2;
        }
      }
    }

    return createWav(s);
  }
}
