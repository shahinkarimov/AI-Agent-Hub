abstract class StorageBackend {
  Future<String?> readString(String key);
  Future<void> writeString(String key, String value);
}

StorageBackend getStorageBackend() =>
    throw UnsupportedError('Storage backend not implemented for current platform');
