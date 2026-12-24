import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

/// Cấu hình kết nối dev1002-api-center — truyền lúc build:
/// `flutter run --dart-define-from-file=env/dev.json` (env/*.json không commit, xem env/example.json).
class ApiConfig {
  static const base = String.fromEnvironment('STAMPA_API_BASE', defaultValue: 'https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp');
  static const appId = String.fromEnvironment('STAMPA_APP_ID');
  static const appSecret = String.fromEnvironment('STAMPA_APP_SECRET');

  /// Bản web xem thử (web-preview/): gọi `/api/proxy` cùng tên miền, máy chủ giữ secret và ký thay.
  /// Bản build này KHÔNG được chứa STAMPA_APP_ID / STAMPA_APP_SECRET.
  static const proxy = bool.fromEnvironment('STAMPA_WEB_PROXY');

  /// `?data=demo` trên bản web xem thử → dùng dữ liệu mẫu.
  static bool get configured => proxy ? Uri.base.queryParameters['data'] != 'demo' : appId.isNotEmpty && appSecret.isNotEmpty;

  static Uri proxyUrl(String path, String query, {Uri? origin}) =>
      (origin ?? Uri.base).resolve('/api/proxy?p=${ApiClient.rfc3986(path)}${query.isEmpty ? '' : '&q=${ApiClient.rfc3986(query)}'}');

  /// Kho R2 chưa bật CORS nên trình duyệt phải tải ảnh / con dấu qua `/api/cdn`. App trên máy dùng URL gốc.
  static String assetUrl(String url) => proxy ? Uri.base.resolve('/api/cdn?u=${ApiClient.rfc3986(url)}').toString() : url;
}

/// Lỗi trả về từ api-center (envelope success=false) hoặc lỗi mạng.
class ApiException implements Exception {
  ApiException(this.status, this.code, this.message, {this.requestId});
  final int status; // 0 = lỗi mạng / timeout
  final String code; // VD STAMPA_TRIP_NOT_FOUND, AUTH_USER_TOKEN_INVALID, NETWORK
  final String message;
  final String? requestId;
  bool get isNetwork => status == 0;
  bool get isAuth => code == 'AUTH_USER_TOKEN_INVALID' || code == 'STAMPA_REFRESH_INVALID' || code == 'AUTH_REQUIRED';

  /// Lỗi dữ liệu vĩnh viễn (4xx nghiệp vụ) — gửi lại cũng vô ích.
  bool get isPermanent => status >= 400 && status < 500 && !isAuth && status != 408 && status != 429;
  @override
  String toString() => '$code ($status): $message';
}

/// Phiên đăng nhập hiện tại (access + refresh token).
class Session {
  const Session({required this.accessToken, required this.refreshToken, required this.accessExpiresAt});
  final String accessToken, refreshToken;
  final DateTime accessExpiresAt;
  bool get nearExpiry => DateTime.now().isAfter(accessExpiresAt.subtract(const Duration(seconds: 60)));

  Map<String, Object> toJson() => {'a': accessToken, 'r': refreshToken, 'e': accessExpiresAt.millisecondsSinceEpoch};
  static Session? fromJson(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final j = jsonDecode(raw) as Map<String, dynamic>;
    return Session(accessToken: j['a'], refreshToken: j['r'], accessExpiresAt: DateTime.fromMillisecondsSinceEpoch(j['e']));
  }

  /// Từ `data` của AUTH_LOGIN_* / AUTH_EMAIL_VERIFY_OTP / AUTH_REFRESH_TOKEN.
  static Session fromAuthData(Map<String, dynamic> d) => Session(
        accessToken: d['access_token'] as String,
        refreshToken: d['refresh_token'] as String,
        accessExpiresAt: DateTime.now().add(Duration(seconds: (d['access_expires_in'] as num?)?.toInt() ?? 3600)),
      );
}

/// HTTP client ký App Sign (HMAC-SHA256) cho mọi request + gắn Bearer JWT khi cần,
/// tự làm mới access token (xoay vòng refresh token) và thử lại 1 lần khi token hết hạn.
class ApiClient {
  ApiClient({
    required this.deviceId,
    required this.platform,
    required this.appVersion,
    required this.loadSession,
    required this.saveSession,
    http.Client? httpClient,
    this.baseUrl = ApiConfig.base,
    this.appId = ApiConfig.appId,
    this.appSecret = ApiConfig.appSecret,
    this.timeout = const Duration(seconds: 20),
    this.proxy = ApiConfig.proxy,
  }) : _http = httpClient ?? http.Client();

  final String baseUrl, appId, appSecret, deviceId, platform, appVersion;
  final Future<Session?> Function() loadSession;
  final Future<void> Function(Session?) saveSession;
  final Duration timeout;
  final bool proxy;
  final http.Client _http;
  Future<Session?>? _refreshing;

  /// Đọc device_id từ máy. Phải chờ đọc xong: server từ chối làm mới phiên nếu device_id khác lúc đăng nhập.
  Future<String> Function()? deviceIdOf;
  Future<String> get _device async => await deviceIdOf?.call() ?? deviceId;

  /// Gọi khi phiên hết hạn hẳn (refresh thất bại) — app đưa user về màn đăng nhập.
  void Function()? onSessionExpired;

  static final _rnd = Random.secure();
  static String _nonce() => List.generate(16, (_) => _rnd.nextInt(256).toRadixString(16).padLeft(2, '0')).join();

  /// Encode giống encodeURIComponent (RFC 3986) — khớp `cryptoutil.RFC3986QueryEscape` phía server.
  static String rfc3986(String s) {
    const unreserved = r"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_.!~*'()";
    final b = StringBuffer();
    for (final byte in utf8.encode(s)) {
      final ch = String.fromCharCode(byte);
      if (byte < 128 && unreserved.contains(ch)) {
        b.write(ch);
      } else {
        b.write('%${byte.toRadixString(16).toUpperCase().padLeft(2, '0')}');
      }
    }
    return b.toString();
  }

  /// Query đã sắp xếp theo key (ASCII) — dùng cho cả URL lẫn canonical string.
  static String sortedQuery(Map<String, Object?>? q) {
    if (q == null) return '';
    final keys = q.keys.where((k) => q[k] != null).toList()..sort();
    return [for (final k in keys) '${rfc3986(k)}=${rfc3986('${q[k]}')}'].join('&');
  }

  /// Chữ ký: HMAC_SHA256(secret, METHOD\nPATH\nQUERY\nTIMESTAMP\nNONCE\nSHA256(body)) — hex.
  static String sign({required String secret, required String method, required String path, required String query, required String timestamp, required String nonce, required List<int> body}) {
    final canonical = [method, path, query, timestamp, nonce, sha256.convert(body).toString()].join('\n');
    return Hmac(sha256, utf8.encode(secret)).convert(utf8.encode(canonical)).toString();
  }

  Future<dynamic> get(String path, {Map<String, Object?>? query, bool auth = true}) => send('GET', path, query: query, auth: auth);
  Future<dynamic> post(String path, {Object? body, bool auth = true}) => send('POST', path, body: body ?? const {}, auth: auth);
  Future<dynamic> patch(String path, {Object? body, bool auth = true}) => send('PATCH', path, body: body ?? const {}, auth: auth);
  Future<dynamic> delete(String path, {Object? body, bool auth = true}) => send('DELETE', path, body: body ?? const {}, auth: auth);

  /// Gửi request đã ký; trả về `data` của envelope. Ném [ApiException] khi thất bại.
  Future<dynamic> send(String method, String path, {Map<String, Object?>? query, Object? body, bool auth = true, bool retried = false}) async {
    if (!proxy && (appId.isEmpty || appSecret.isEmpty)) {
      throw ApiException(0, 'CONFIG_MISSING', 'Chưa cấu hình STAMPA_APP_ID / STAMPA_APP_SECRET (--dart-define-from-file=env/dev.json).');
    }
    Session? session;
    if (auth) {
      session = await loadSession();
      if (session != null && session.nearExpiry) session = await refresh();
      if (session == null) throw ApiException(401, 'AUTH_USER_TOKEN_INVALID', 'Bạn cần đăng nhập để tiếp tục.');
    }
    final uri = Uri.parse(baseUrl + path);
    final q = sortedQuery(query);
    final bytes = body == null ? <int>[] : utf8.encode(jsonEncode(body));
    final ts = (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString();
    final nonce = _nonce();
    final device = await _device;
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'X-Platform': platform,
      'X-App-Version': appVersion,
      if (device.isNotEmpty) 'X-Device-ID': device,
      'Accept-Language': 'vi',
      if (!proxy) ...{
        'X-App-ID': appId,
        'X-Timestamp': ts,
        'X-Nonce': nonce,
        'X-Signature': sign(secret: appSecret, method: method, path: uri.path, query: q, timestamp: ts, nonce: nonce, body: bytes),
      },
      if (session != null) 'Authorization': 'Bearer ${session.accessToken}',
    };
    final url = proxy ? ApiConfig.proxyUrl(path, q) : Uri.parse('${uri.scheme}://${uri.authority}${uri.path}${q.isEmpty ? '' : '?$q'}');
    http.Response res;
    try {
      final req = http.Request(method, url)..headers.addAll(headers);
      if (body != null) req.bodyBytes = bytes;
      res = await http.Response.fromStream(await _http.send(req).timeout(timeout));
    } on TimeoutException {
      throw ApiException(0, 'NETWORK', 'Máy chủ phản hồi quá lâu. Vui lòng thử lại.');
    } catch (e) {
      throw ApiException(0, 'NETWORK', 'Không kết nối được máy chủ.');
    }
    Map<String, dynamic> env;
    try {
      env = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException(res.statusCode, 'BAD_RESPONSE', 'Phản hồi không hợp lệ từ máy chủ (HTTP ${res.statusCode}).');
    }
    if (env['success'] == true) return env['data'];
    final err = ApiException(res.statusCode, '${env['code'] ?? 'UNKNOWN'}', _fieldErrors(env['errors']) ?? '${env['message'] ?? 'Đã có lỗi xảy ra.'}', requestId: env['request_id'] as String?);
    if (auth && err.code == 'AUTH_USER_TOKEN_INVALID' && !retried) {
      final s = await refresh();
      if (s != null) return send(method, path, query: query, body: body, auth: auth, retried: true);
    }
    throw err;
  }

  static const _fieldNames = {
    'username': 'Tên người dùng', 'email': 'Email', 'password': 'Mật khẩu', 'login': 'Tên đăng nhập', 'display_name': 'Tên hiển thị',
    'bio': 'Giới thiệu', 'text': 'Bình luận', 'title': 'Tên chuyến đi', 'otp': 'Mã xác nhận',
  };

  /// `errors: [{field, reason}]` của VAL_INVALID_PARAMETERS → câu cụ thể cho các ô người dùng tự nhập.
  static String? _fieldErrors(Object? errors) {
    if (errors is! List) return null;
    final lines = [
      for (final e in errors)
        if (e is Map && _fieldNames.containsKey(e['field']) && e['reason'] != null) '${_fieldNames[e['field']]}: ${e['reason']}'
    ];
    return lines.isEmpty ? null : lines.join('\n');
  }

  /// AUTH_REFRESH_TOKEN — gộp các lần gọi đồng thời thành 1.
  Future<Session?> refresh() => _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);

  Future<Session?> _doRefresh() async {
    final cur = await loadSession();
    if (cur == null) return null;
    try {
      final d = await send('POST', '/auth/refresh', body: {'refresh_token': cur.refreshToken, 'device_id': await _device}, auth: false) as Map<String, dynamic>;
      final s = Session.fromAuthData(d);
      await saveSession(s);
      return s;
    } on ApiException catch (e) {
      if (!e.isAuth) return cur; // mất mạng / server lỗi tạm thời: giữ phiên, lần sau thử lại
      await saveSession(null);
      onSessionExpired?.call();
      return null;
    }
  }
}
