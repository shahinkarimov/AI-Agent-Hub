import 'dart:math' as math;
import 'dart:typed_data';

/// Generates procedural 16-bit mono 22050Hz PCM audio in WAV format.
/// Eliminates all third-party native plugin dependencies for 100% stable playback.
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
    byteData.setUint32(16, 16, Endian.little); // Subchunk1Size (16 for PCM)
    byteData.setUint16(20, 1, Endian.little);  // AudioFormat (1 = PCM)
    byteData.setUint16(22, 1, Endian.little);  // NumChannels (1 = Mono)
    byteData.setUint32(24, sampleRate, Endian.little); // SampleRate
    byteData.setUint32(28, sampleRate * 2, Endian.little); // ByteRate (sampleRate * numChannels * bits/8)
    byteData.setUint16(32, 2, Endian.little);  // BlockAlign (numChannels * bits/8)
    byteData.setUint16(34, 16, Endian.little); // BitsPerSample (16)

    // data subchunk
    byteData.setUint8(36, 0x64); // 'd'
    byteData.setUint8(37, 0x61); // 'a'
    byteData.setUint8(38, 0x74); // 't'
    byteData.setUint8(39, 0x61); // 'a'
    byteData.setUint32(40, subChunk2Size, Endian.little);

    // Write 16-bit PCM samples
    int offset = 44;
    for (int i = 0; i < numSamples; i++) {
      final double s = samples[i].clamp(-1.0, 1.0);
      final int intSample = (s * 32767).round().clamp(-32768, 32767);
      byteData.setInt16(offset, intSample, Endian.little);
      offset += 2;
    }

    return byteData.buffer.asUint8List();
  }

  /// Frog mouth projectile shoot sound (punchy organic chirp)
  static Uint8List generateShoot() {
    final int count = (sampleRate * 0.12).round();
    final List<double> s = List<double>.filled(count, 0.0);
    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final double freq = 580.0 - t * 340.0;
      final double env = math.sin(t * math.pi) * (1.0 - t * 0.8);
      s[i] = (math.sin(2 * math.pi * freq * (i / sampleRate)) * 0.7 +
              math.sin(4 * math.pi * freq * (i / sampleRate)) * 0.3) * env;
    }
    return createWav(s);
  }

  /// Marble collision click (crisp ceramic impact)
  static Uint8List generateClick() {
    final int count = (sampleRate * 0.05).round();
    final List<double> s = List<double>.filled(count, 0.0);
    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final double env = math.exp(-t * 18.0);
      final double freq = 1600.0 - t * 600.0;
      s[i] = math.sin(2 * math.pi * freq * (i / sampleRate)) * env * 0.85;
    }
    return createWav(s);
  }

  /// Marble match burst pop (jewel explosion chime)
  static Uint8List generatePop() {
    final int count = (sampleRate * 0.18).round();
    final List<double> s = List<double>.filled(count, 0.0);
    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final double env = math.exp(-t * 8.0);
      final double f1 = 523.25 + t * 200.0;
      final double f2 = 659.25 + t * 250.0;
      s[i] = (math.sin(2 * math.pi * f1 * (i / sampleRate)) * 0.5 +
              math.sin(2 * math.pi * f2 * (i / sampleRate)) * 0.4) * env;
    }
    return createWav(s);
  }

  /// Bomb explosion blast (low boom + noise blast)
  static Uint8List generateBomb() {
    final int count = (sampleRate * 0.45).round();
    final List<double> s = List<double>.filled(count, 0.0);
    final math.Random rng = math.Random(42);
    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final double env = math.exp(-t * 6.5);
      final double freq = 140.0 * (1.0 - t * 0.75);
      final double sine = math.sin(2 * math.pi * freq * (i / sampleRate));
      final double noise = (rng.nextDouble() * 2.0 - 1.0) * math.exp(-t * 12.0);
      s[i] = (sine * 0.65 + noise * 0.45) * env;
    }
    return createWav(s);
  }

  /// Combo fanfare (ascending bright chime)
  static Uint8List generateCombo() {
    final int count = (sampleRate * 0.32).round();
    final List<double> s = List<double>.filled(count, 0.0);
    final List<double> notes = [659.25, 783.99, 987.77, 1318.51]; // E5, G5, B5, E6
    final int noteLen = count ~/ notes.length;
    for (int i = 0; i < count; i++) {
      final int nIdx = (i ~/ noteLen).clamp(0, notes.length - 1);
      final double noteT = (i % noteLen) / noteLen;
      final double env = math.exp(-noteT * 5.0);
      s[i] = math.sin(2 * math.pi * notes[nIdx] * (i / sampleRate)) * env * 0.8;
    }
    return createWav(s);
  }

  /// Rollback magnetic suction whoosh
  static Uint8List generateRollback() {
    final int count = (sampleRate * 0.28).round();
    final List<double> s = List<double>.filled(count, 0.0);
    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final double freq = 220.0 + t * 440.0;
      final double env = math.sin(t * math.pi) * 0.75;
      s[i] = math.sin(2 * math.pi * freq * (i / sampleRate)) * env;
    }
    return createWav(s);
  }

  /// Resonant Mayan Temple gong (ZUMA mode achieved!)
  static Uint8List generateZuma() {
    final int count = (sampleRate * 0.85).round();
    final List<double> s = List<double>.filled(count, 0.0);
    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final double env = math.exp(-t * 3.5);
      final double g1 = math.sin(2 * math.pi * 174.61 * (i / sampleRate)) * 0.6; // F3
      final double g2 = math.sin(2 * math.pi * 349.23 * (i / sampleRate)) * 0.3; // F4
      final double g3 = math.sin(2 * math.pi * 523.25 * (i / sampleRate)) * 0.2; // C5
      s[i] = (g1 + g2 + g3) * env * 0.9;
    }
    return createWav(s);
  }

  /// Skull danger siren
  static Uint8List generateDanger() {
    final int count = (sampleRate * 0.25).round();
    final List<double> s = List<double>.filled(count, 0.0);
    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final double freq = (t < 0.5) ? 880.0 : 660.0;
      final double env = math.sin(t * math.pi) * 0.7;
      s[i] = math.sin(2 * math.pi * freq * (i / sampleRate)) * env;
    }
    return createWav(s);
  }

  /// Golden bonus coin collect chime
  static Uint8List generateCoin() {
    final int count = (sampleRate * 0.22).round();
    final List<double> s = List<double>.filled(count, 0.0);
    final int half = count ~/ 2;
    for (int i = 0; i < count; i++) {
      final double freq = (i < half) ? 1318.51 : 1760.0;
      final double t = (i < half) ? (i / half) : ((i - half) / half);
      final double env = math.exp(-t * 6.0);
      s[i] = math.sin(2 * math.pi * freq * (i / sampleRate)) * env * 0.8;
    }
    return createWav(s);
  }

  /// Stage victory fanfare
  static Uint8List generateWin() {
    final int count = (sampleRate * 1.0).round();
    final List<double> s = List<double>.filled(count, 0.0);
    final List<double> chord = [523.25, 659.25, 783.99, 1046.50];
    final int step = count ~/ chord.length;
    for (int i = 0; i < count; i++) {
      final int idx = (i ~/ step).clamp(0, chord.length - 1);
      final double t = (i % step) / step;
      final double env = (idx == chord.length - 1) ? math.exp(-t * 1.5) : math.exp(-t * 4.0);
      s[i] = math.sin(2 * math.pi * chord[idx] * (i / sampleRate)) * env * 0.85;
    }
    return createWav(s);
  }

  /// Game over stone pit crash
  static Uint8List generateGameOver() {
    final int count = (sampleRate * 0.8).round();
    final List<double> s = List<double>.filled(count, 0.0);
    final math.Random rng = math.Random(13);
    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final double env = math.exp(-t * 3.5);
      final double freq = 200.0 * (1.0 - t * 0.8);
      final double tone = math.sin(2 * math.pi * freq * (i / sampleRate));
      final double noise = (rng.nextDouble() * 2.0 - 1.0) * 0.35;
      s[i] = (tone * 0.65 + noise) * env * 0.85;
    }
    return createWav(s);
  }

  /// Seamless 4-second rhythmic Aztec / Mayan tribal percussion and flute loop
  static Uint8List generateBgm(int templeIndex) {
    const double duration = 4.0;
    final int totalSamples = (sampleRate * duration).round();
    final List<double> s = List<double>.filled(totalSamples, 0.0);

    // Pentatonic scale pitches for temple flutes: A3, C4, D4, E4, G4, A4, C5
    final List<double> scale = [220.0, 261.63, 293.66, 329.63, 392.00, 440.0, 523.25];
    final math.Random rng = math.Random(100 + templeIndex * 7);

    // Rhythm: 8 beats per 4 seconds (120 BPM)
    const int beats = 8;
    final int beatSamples = totalSamples ~/ beats;

    for (int b = 0; b < beats; b++) {
      final int start = b * beatSamples;

      // 1. Tribal Drum / Kick on every beat
      final int kickLen = (sampleRate * 0.14).round();
      for (int i = 0; i < kickLen && (start + i) < totalSamples; i++) {
        final double t = i / kickLen;
        final double kFreq = (b % 2 == 0) ? (90.0 - t * 50.0) : (75.0 - t * 40.0);
        final double kEnv = math.exp(-t * 9.0);
        s[start + i] += math.sin(2 * math.pi * kFreq * (i / sampleRate)) * kEnv * 0.45;
      }

      // 2. Maraca / Seed Shaker rhythm on eighth notes
      final int shakerStart = start + (beatSamples ~/ 2);
      final int shakeLen = (sampleRate * 0.04).round();
      for (int i = 0; i < shakeLen && (shakerStart + i) < totalSamples; i++) {
        final double t = i / shakeLen;
        final double n = (rng.nextDouble() * 2.0 - 1.0) * math.exp(-t * 14.0);
        s[shakerStart + i] += n * 0.12;
      }
    }

    // 3. Bamboo flute tribal melody sequence
    final List<int> melodySteps = (templeIndex == 1)
        ? [0, 2, 3, 5, 4, 3, 2, 0]
        : (templeIndex == 2)
            ? [2, 4, 5, 6, 5, 4, 2, 3]
            : (templeIndex == 3)
                ? [5, 4, 3, 5, 6, 5, 3, 2]
                : (templeIndex == 4)
                    ? [3, 2, 0, 2, 4, 5, 4, 2]
                    : [5, 6, 5, 3, 5, 4, 2, 0];

    final int stepSamples = totalSamples ~/ melodySteps.length;
    for (int step = 0; step < melodySteps.length; step++) {
      final int mStart = step * stepSamples;
      final double noteFreq = scale[melodySteps[step].clamp(0, scale.length - 1)];
      final int noteSamples = (stepSamples * 0.85).round();

      for (int i = 0; i < noteSamples && (mStart + i) < totalSamples; i++) {
        final double t = i / noteSamples;
        final double fluteEnv = math.sin(t * math.pi) * (1.0 - t * 0.35);
        final double fluteTone = math.sin(2 * math.pi * noteFreq * (i / sampleRate)) * 0.22 +
                                 math.sin(4 * math.pi * noteFreq * (i / sampleRate)) * 0.08;
        s[mStart + i] += fluteTone * fluteEnv;
      }
    }

    return createWav(s);
  }
}
