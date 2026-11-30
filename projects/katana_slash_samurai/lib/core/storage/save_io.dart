import 'dart:io';
import 'package:flutter/services.dart';
import 'save_stub.dart';
export 'save_stub.dart';

class IoStorageBackend implements StorageBackend {
  static const MethodChannel _channel = MethodChannel('katana_slash_samurai/native');
  String? _cachedDir;

  Future<String> _getSaveDirectory() async {
    if (_cachedDir != null) return _cachedDir!;
    try {
      final String? nativeDir = await _channel.invokeMethod<String>('getSaveDir');
      if (nativeDir != null && nativeDir.isNotEmpty) {
        final dir = Directory(nativeDir);
        if (!dir.existsSync()) {
          dir.createSync(recursive: true);
        }
        _cachedDir = nativeDir;
        return nativeDir;
      }
    } catch (_) {}

    final fallback = Directory('${Directory.current.path}/.katana_save');
    if (!fallback.existsSync()) {
      fallback.createSync(recursive: true);
    }
    _cachedDir = fallback.path;
    return fallback.path;
  }

  @override
  Future<String?> readString(String key) async {
    try {
      final base = await _getSaveDirectory();
      final file = File('$base/$key.json');
      if (await file.exists()) {
        return await file.readAsString();
      }
    } catch (_) {}
    return null;
  }

  @override
  Future<void> writeString(String key, String value) async {
    try {
      final base = await _getSaveDirectory();
      final file = File('$base/$key.json');
      await file.writeAsString(value, flush: true);
    } catch (_) {}
  }
}

StorageBackend getStorageBackend() => IoStorageBackend();
