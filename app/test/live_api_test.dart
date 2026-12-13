// Gọi api-center THẬT (chỉ endpoint App Sign, không ghi dữ liệu). Bỏ qua khi không có cấu hình.
//   flutter test test/live_api_test.dart --dart-define-from-file=env/dev.json
import 'package:flutter_test/flutter_test.dart';
import 'package:stampa/data/api/api_client.dart';

void main() {
  final api = ApiClient(deviceId: 'live-test-device', platform: 'ios', appVersion: '0.3.0', loadSession: () async => null, saveSession: (_) async {});
  final skip = ApiConfig.configured ? false : 'Chưa có env/dev.json';

  test('GET_APP_CONFIG', () async {
    final d = await api.get('/app/config', auth: false, query: {'platform': 'ios', 'app_version': '0.3.0'}) as Map;
    expect(d['stamp_cdn_base'], startsWith('https://'));
    // ignore: avoid_print
    print('config: cdn=${d['stamp_cdn_base']} catalog_version="${d['catalog_version']}"');
  }, skip: skip);

  for (final (code, path, q) in [
    ('GET_REGIONS_CATALOG', '/catalog/regions', <String, Object?>{}),
    ('GET_PLACE_TYPES', '/catalog/place-types', <String, Object?>{}),
    ('GET_PRO_PLANS', '/pro/plans', <String, Object?>{}),
    ('GET_DESTINATIONS VN', '/catalog/destinations', <String, Object?>{'country': 'VN'}),
    ('SEARCH (cần JWT)', '/search', <String, Object?>{'q': 'đà lạt'}),
  ]) {
    test(code, () async {
      try {
        final d = await api.send('GET', path, query: q, auth: false);
        // ignore: avoid_print
        print('$code → OK ${d.toString().substring(0, d.toString().length.clamp(0, 160))}');
      } on ApiException catch (e) {
        // ignore: avoid_print
        print('$code → ${e.status} ${e.code}: ${e.message}');
        expect(e.code, isNot(startsWith('SIG_')), reason: 'chữ ký phải hợp lệ');
        expect(e.code, isNot('REQ_MISSING_HEADERS'));
      }
    }, skip: skip);
  }
}
