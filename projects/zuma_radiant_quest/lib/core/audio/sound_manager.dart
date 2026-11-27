import 'package:flutter/services.dart';
import '../../game/models/shop_and_quests.dart';
import '../storage/save_manager.dart';
import 'wav_synthesizer.dart';

class SoundManager {
  SoundManager._();
  static final SoundManager instance = SoundManager._();

  static const MethodChannel _channel = MethodChannel('zuma_radiant_quest/native');
  final Map<String, Uint8List> _sfxCache = {};
  final Map<int, Uint8List> _bgmCache = {};
  int _currentBgmTrack = -1;

  void preload() {
    _sfxCache['shoot'] = WavSynthesizer.generateShoot();
    _sfxCache['click'] = WavSynthesizer.generateClick();
    _sfxCache['pop'] = WavSynthesizer.generatePop();
    _sfxCache['bomb'] = WavSynthesizer.generateBomb();
    _sfxCache['combo'] = WavSynthesizer.generateCombo();
    _sfxCache['rollback'] = WavSynthesizer.generateRollback();
    _sfxCache['zuma'] = WavSynthesizer.generateZuma();
    _sfxCache['danger'] = WavSynthesizer.generateDanger();
    _sfxCache['coin'] = WavSynthesizer.generateCoin();
    _sfxCache['win'] = WavSynthesizer.generateWin();
    _sfxCache['gameover'] = WavSynthesizer.generateGameOver();
  }

  Future<void> playSfx(String name) async {
    if (!SaveManager.instance.sfxEnabled) return;
    try {
      Uint8List? bytes = _sfxCache[name];
      if (bytes == null) {
        if (name == 'shoot') {
          bytes = WavSynthesizer.generateShoot();
        } else if (name == 'click') {
          bytes = WavSynthesizer.generateClick();
        } else if (name == 'pop') {
          bytes = WavSynthesizer.generatePop();
        } else if (name == 'bomb') {
          bytes = WavSynthesizer.generateBomb();
        } else if (name == 'combo') {
          bytes = WavSynthesizer.generateCombo();
        } else if (name == 'rollback') {
          bytes = WavSynthesizer.generateRollback();
        } else if (name == 'zuma') {
          bytes = WavSynthesizer.generateZuma();
        } else if (name == 'danger') {
          bytes = WavSynthesizer.generateDanger();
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

  Future<void> playMusicTheme(MusicTheme theme) async {
    await playBgm(theme.audioIndex);
  }

  Future<void> playBgm(int trackIndex) async {
    if (!SaveManager.instance.bgmEnabled) return;
    final int effectiveTrack = ((trackIndex - 1) % 4) + 1;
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
