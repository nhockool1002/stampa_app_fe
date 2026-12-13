import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../local/offline_store.dart';
import 'api_client.dart';

/// Lưu access/refresh token. Điện thoại: Keychain / Keystore (flutter_secure_storage). Web: kv cục bộ.
class SessionStore {
  SessionStore(this._kv);
  final OfflineStore _kv;
  static const _key = 'stampa_session';
  static const _secure = FlutterSecureStorage();
  Session? _cache;
  bool _loaded = false;

  Future<Session?> load() async {
    if (_loaded) return _cache;
    final raw = kIsWeb ? await _kv.kvGet(_key) : await _secure.read(key: _key);
    _cache = Session.fromJson(raw);
    _loaded = true;
    return _cache;
  }

  Future<void> save(Session? s) async {
    _cache = s;
    _loaded = true;
    final raw = s == null ? null : _encode(s);
    if (kIsWeb) {
      await _kv.kvSet(_key, raw ?? '');
    } else if (raw == null) {
      await _secure.delete(key: _key);
    } else {
      await _secure.write(key: _key, value: raw);
    }
  }

  static String _encode(Session s) => '{"a":"${s.accessToken}","r":"${s.refreshToken}","e":${s.accessExpiresAt.millisecondsSinceEpoch}}';
}
