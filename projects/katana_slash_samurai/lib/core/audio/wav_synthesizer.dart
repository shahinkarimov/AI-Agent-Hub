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
    byteData.setUint16(20, 1, Endian.little); // PCM
    byteData.setUint16(22, 1, Endian.little); // Mono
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

  /// Katana blade swoosh through the air
  static Uint8List generateSlash() {
    final int count = (sampleRate * 0.11).round();
    final List<double> s = List<double>.filled(count, 0.0);
    final math.Random rng = math.Random(101);

    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final double env = math.sin(t * math.pi) * (1.0 - t * 0.3);
      final double freq = 1600.0 - t * 1100.0;
      final double noise = (rng.nextDouble() * 2.0 - 1.0) * 0.45;
      final double sine = math.sin(2 * math.pi * freq * (i / sampleRate)) * 0.55;
      s[i] = (noise + sine) * env * 0.95;
    }
    return createWav(s);
  }

  /// Juicy fruit slicing squish / splat
  static Uint8List generateSplat() {
    final int count = (sampleRate * 0.15).round();
    final List<double> s = List<double>.filled(count, 0.0);
    final math.Random rng = math.Random(202);

    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final double env = math.exp(-t * 9.0);
      final double bass = math.sin(2 * math.pi * (180.0 - t * 80.0) * (i / sampleRate)) * 0.5;
      final double squish = (rng.nextDouble() * 2.0 - 1.0) * (1.0 - t) * 0.5;
      final double mid = math.sin(2 * math.pi * 520.0 * (i / sampleRate)) * 0.3 * (1.0 - t * 0.8);
      s[i] = (bass + squish + mid) * env;
    }
    return createWav(s);
  }

  /// Combo chime fanfare (E5 -> G#5 -> B5 -> E6)
  static Uint8List generateCombo() {
    final int count = (sampleRate * 0.28).round();
    final List<double> s = List<double>.filled(count, 0.0);
    final List<double> notes = [659.25, 830.61, 987.77, 1318.51];

    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final int noteIdx = (t * notes.length).floor().clamp(0, notes.length - 1);
      final double subT = (t * notes.length) - noteIdx;
      final double env = math.exp(-subT * 4.5);
      final double freq = notes[noteIdx];
      s[i] = (math.sin(2 * math.pi * freq * (i / sampleRate)) * 0.7 +
              math.sin(4 * math.pi * freq * (i / sampleRate)) * 0.3) *
          env *
          0.85;
    }
    return createWav(s);
  }

  /// Hissing fuse spark
  static Uint8List generateBombFuse() {
    final int count = (sampleRate * 0.14).round();
    final List<double> s = List<double>.filled(count, 0.0);
    final math.Random rng = math.Random(303);

    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final double env = math.sin(t * math.pi);
      final double crackle = (rng.nextDouble() > 0.85 ? 1.0 : -0.2) * (rng.nextDouble() * 2 - 1);
      s[i] = crackle * env * 0.7;
    }
    return createWav(s);
  }

  /// Booming bomb detonation explosion
  static Uint8List generateBombExplosion() {
    final int count = (sampleRate * 0.55).round();
    final List<double> s = List<double>.filled(count, 0.0);
    final math.Random rng = math.Random(404);

    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final double env = math.exp(-t * 4.2);
      final double subBass = math.sin(2 * math.pi * (110.0 - t * 75.0) * (i / sampleRate)) * 0.6;
      final double rumble = (rng.nextDouble() * 2.0 - 1.0) * 0.45;
      s[i] = (subBass + rumble) * env;
    }
    return createWav(s);
  }

  /// Freeze banana ice crystal chime
  static Uint8List generateFreeze() {
    final int count = (sampleRate * 0.35).round();
    final List<double> s = List<double>.filled(count, 0.0);

    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final double env = math.exp(-t * 5.0);
      final double f1 = 1760.0; // A6
      final double f2 = 2637.0; // E7
      final double vibrato = math.sin(2 * math.pi * 8.0 * (i / sampleRate)) * 15.0;
      s[i] = (math.sin(2 * math.pi * (f1 + vibrato) * (i / sampleRate)) * 0.6 +
              math.sin(2 * math.pi * (f2 + vibrato) * (i / sampleRate)) * 0.4) *
          env *
          0.85;
    }
    return createWav(s);
  }

  /// Frenzy banana taiko strike
  static Uint8List generateFrenzy() {
    final int count = (sampleRate * 0.32).round();
    final List<double> s = List<double>.filled(count, 0.0);

    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final double env = math.exp(-t * 6.0);
      final double taiko = math.sin(2 * math.pi * (180.0 - t * 60.0) * (i / sampleRate)) * 0.7;
      final double gong = math.sin(2 * math.pi * 587.0 * (i / sampleRate)) * 0.3 * (1.0 - t);
      s[i] = (taiko + gong) * env * 0.9;
    }
    return createWav(s);
  }

  /// Double points sparkle fanfare
  static Uint8List generateDouble() {
    final int count = (sampleRate * 0.25).round();
    final List<double> s = List<double>.filled(count, 0.0);
    final List<double> notes = [523.25, 659.25, 783.99, 1046.50];

    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final int nIdx = (t * notes.length).floor().clamp(0, notes.length - 1);
      final double subT = (t * notes.length) - nIdx;
      final double env = math.exp(-subT * 5.0);
      final double freq = notes[nIdx];
      s[i] = math.sin(2 * math.pi * freq * (i / sampleRate)) * env * 0.8;
    }
    return createWav(s);
  }

  /// Metallic coin chime
  static Uint8List generateCoin() {
    final int count = (sampleRate * 0.18).round();
    final List<double> s = List<double>.filled(count, 0.0);

    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final double env = math.exp(-t * 7.5);
      final double f1 = 2093.0; // C7
      final double f2 = 2637.0; // E7
      s[i] = (math.sin(2 * math.pi * f1 * (i / sampleRate)) * 0.6 +
              math.sin(2 * math.pi * f2 * (i / sampleRate)) * 0.4) *
          env *
          0.85;
    }
    return createWav(s);
  }

  /// Game victory samurai fanfare
  static Uint8List generateWin() {
    final int count = (sampleRate * 0.45).round();
    final List<double> s = List<double>.filled(count, 0.0);
    final List<double> chords = [440.0, 523.25, 659.25, 880.0];

    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final double env = math.exp(-t * 3.5);
      double val = 0.0;
      for (final freq in chords) {
        val += math.sin(2 * math.pi * freq * (i / sampleRate)) * 0.22;
      }
      s[i] = val * env;
    }
    return createWav(s);
  }

  /// Game over descending gong
  static Uint8List generateGameOver() {
    final int count = (sampleRate * 0.55).round();
    final List<double> s = List<double>.filled(count, 0.0);

    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final double env = math.exp(-t * 3.2);
      final double f = 220.0 - t * 90.0;
      s[i] = (math.sin(2 * math.pi * f * (i / sampleRate)) * 0.7 +
              math.sin(2 * math.pi * (f * 1.5) * (i / sampleRate)) * 0.3) *
          env *
          0.85;
    }
    return createWav(s);
  }

  /// Procedural Japanese Shamisen/Koto/Flute BGM loops (~4.5s loopable)
  static Uint8List generateMusicTheme(int themeIndex) {
    const double duration = 4.8;
    final int count = (sampleRate * duration).round();
    final List<double> s = List<double>.filled(count, 0.0);

    // Traditional Japanese Scales:
    // Insen (D, Eb, G, A, C) or Hirajoshi (A, B, C, E, F)
    final List<double> melodyNotes = themeIndex == 1
        ? [293.66, 311.13, 392.00, 440.00, 523.25, 587.33, 440.00, 392.00] // Insen
        : themeIndex == 2
            ? [220.00, 246.94, 261.63, 329.63, 349.23, 440.00, 329.63, 261.63] // Hirajoshi Sakura
            : themeIndex == 3
                ? [196.00, 220.00, 261.63, 293.66, 392.00, 293.66, 261.63, 220.00] // Bamboo
                : themeIndex == 4
                    ? [146.83, 164.81, 196.00, 220.00, 293.66, 220.00, 196.00, 146.83] // Volcano
                    : [329.63, 392.00, 440.00, 493.88, 659.25, 493.88, 440.00, 392.00]; // Cyber Tokyo

    const double noteDuration = duration / 8.0;

    for (int i = 0; i < count; i++) {
      final double t = i / sampleRate;
      final int step = (t / noteDuration).floor().clamp(0, 7);
      final double stepT = (t - (step * noteDuration)) / noteDuration;

      // Shamisen pluck envelope
      final double pluckEnv = math.exp(-stepT * 6.5);
      final double freq = melodyNotes[step];

      // Plucked string harmonics (sharp transient + gentle decay)
      final double pluck = (math.sin(2 * math.pi * freq * t) * 0.5 +
              math.sin(4 * math.pi * freq * t) * 0.25 +
              math.sin(6 * math.pi * freq * t) * 0.12) *
          pluckEnv;

      // Gentle Shakuhachi flute breath undertone
      final double fluteEnv = math.sin(stepT * math.pi) * 0.25;
      final double flute = math.sin(2 * math.pi * (freq * 2.0) * t) * fluteEnv;

      // Soft rhythmic Taiko heartbeat pulse on steps 0, 2, 4, 6
      double taikoPulse = 0.0;
      if (step % 2 == 0) {
        final double taikoEnv = math.exp(-stepT * 10.0);
        taikoPulse = math.sin(2 * math.pi * 75.0 * t) * taikoEnv * 0.35;
      }

      s[i] = (pluck * 0.6 + flute * 0.25 + taikoPulse * 0.3) * 0.75;
    }

    return createWav(s);
  }
}
