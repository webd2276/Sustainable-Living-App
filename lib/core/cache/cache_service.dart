import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/app_bootstrap.dart';

final cacheServiceProvider = Provider<CacheService>((ref) {
  return CacheService(ref.watch(appBootstrapProvider).cacheBox);
});

class CacheService {
  const CacheService(this._box);

  final dynamic _box;

  T? read<T>(String key) {
    final value = _box.get(key);
    return value is T ? value : null;
  }

  Future<void> write(String key, Object? value) => _box.put(key, value);

  Future<void> invalidate(String key) => _box.delete(key);
}
