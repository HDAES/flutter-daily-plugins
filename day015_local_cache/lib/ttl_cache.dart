import 'dart:convert';

abstract interface class CacheStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}

/// Small non-critical cache. Expired/invalid entries are ignored, not deleted
/// on read, so a concurrent writer's fresh entry is never removed by a reader.
class TtlCache {
  TtlCache(this.store, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final CacheStore store;
  final DateTime Function() _now;

  Future<void> write(String key, String value, Duration ttl) async {
    if (ttl.inMilliseconds <= 0) {
      throw ArgumentError.value(ttl, 'ttl', 'Must be at least 1 ms');
    }
    await store.write(key, jsonEncode({
      'value': value,
      'expiresAt': _now().add(ttl).millisecondsSinceEpoch,
    }));
  }

  Future<String?> read(String key) async {
    final raw = await store.read(key);
    if (raw == null) return null;
    try {
      final entry = jsonDecode(raw);
      if (entry is! Map<String, dynamic>) return null;
      final expiresAt = entry['expiresAt'];
      final value = entry['value'];
      if (expiresAt is! int || value is! String) return null;
      if (_now().millisecondsSinceEpoch >= expiresAt) return null;
      return value;
    } on FormatException {
      return null;
    }
  }

  Future<void> clear(String key) => store.remove(key);
}
