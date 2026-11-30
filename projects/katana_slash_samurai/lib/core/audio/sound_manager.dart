import 'package:flutter/services.dart';
import '../storage/save_manager.dart';
import 'wav_synthesizer.dart';

class SoundManager {
  SoundManager._();
  static final SoundManager instance = SoundManager._();

  static const MethodChannel _channel = MethodChannel('katana_slash_samurai/native');
  final Map<String, Uint8List> _sfxCache = {};
  final Map<int, Uint8List> _bgmCache = {};
  int _currentBgmTrack = -1;

  void preload() {
    _sfxCache['slash'] = WavSynthesizer.generateSlash();
    _sfxCache['splat'] = WavSynthesizer.generateSplat();
    _sfxCache['combo'] = WavSynthesizer.generateCombo();
    _sfxCache['bomb_fuse'] = WavSynthesizer.generateBombFuse();
    _sfxCache['bomb_explode'] = WavSynthesizer.generateBombExplosion();
    _sfxCache['freeze'] = WavSynthesizer.generateFreeze();
    _sfxCache['frenzy'] = WavSynthesizer.generateFrenzy();
    _sfxCache['double'] = WavSynthesizer.generateDouble();
    _sfxCache['coin'] = WavSynthesizer.generateCoin();
    _sfxCache['win'] = WavSynthesizer.generateWin();
    _sfxCache['gameover'] = WavSynthesizer.generateGameOver();
  }

  Future<void> playSfx(String name) async {
    if (!SaveManager.instance.sfxEnabled) return;
    try {
      Uint8List? bytes = _sfxCache[name];
      if (bytes == null) {
        if (name == 'slash') {
          bytes = WavSynthesizer.generateSlash();
        } else if (name == 'splat') {
          bytes = WavSynthesizer.generateSplat();
        } else if (name == 'combo') {
          bytes = WavSynthesizer.generateCombo();
        } else if (name == 'bomb_fuse') {
          bytes = WavSynthesizer.generateBombFuse();
        } else if (name == 'bomb_explode') {
          bytes = WavSynthesizer.generateBombExplosion();
        } else if (name == 'freeze') {
          bytes = WavSynthesizer.generateFreeze();
        } else if (name == 'frenzy') {
          bytes = WavSynthesizer.generateFrenzy();
        } else if (name == 'double') {
          bytes = WavSynthesizer.generateDouble();
        } else if (name == 'coin') {
          bytes = WavSynthesizer.generateCoin();
        } else if (name == 'win') {
          bytes = WavSynthesizer.generateWin();
        } else if (name == 'gameover') {
          bytes = WavSynthesizer.generateGameOver();
        }
        if (bytes != null) {
          _sfxCache[name] = bytes;
        }
      }

      if (bytes != null) {
        await _channel.invokeMethod('playSfx', {
          'name': name,
          'bytes': bytes,
        });
      }
    } catch (_) {}
  }

  Future<void> playBgm(int trackIndex) async {
    if (!SaveManager.instance.bgmEnabled) return;
    final int effectiveTrack = ((trackIndex - 1) % 5) + 1;
    if (_currentBgmTrack == effectiveTrack) return;
    try {
      Uint8List? bytes = _bgmCache[effectiveTrack];
      if (bytes == null) {
        bytes = WavSynthesizer.generateMusicTheme(effectiveTrack);
        _bgmCache[effectiveTrack] = bytes;
      }
      _currentBgmTrack = effectiveTrack;
      await _channel.invokeMethod('playBgm', {
        'bytes': bytes,
        'loop': true,
      });
    } catch (_) {}
  }

  Future<void> stopBgm() async {
    try {
      _currentBgmTrack = -1;
      await _channel.invokeMethod('stopBgm');
    } catch (_) {}
  }

  Future<void> setMuted(bool muted) async {
    try {
      await _channel.invokeMethod('setMuted', {'muted': muted});
    } catch (_) {}
  }
}
