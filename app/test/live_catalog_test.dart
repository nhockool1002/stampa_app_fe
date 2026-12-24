// Đối chiếu danh mục THẬT trên server với bộ dấu đóng gói trong app (chỉ đọc).
//   flutter test test/live_catalog_test.dart --dart-define-from-file=env/dev.json
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:stampa/data/api/api_client.dart';
import 'package:stampa/data/api/api_repository.dart';
import 'package:stampa/data/local/offline_store.dart';
import 'package:stampa/data/repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = null; // cho phép gọi mạng thật
  final skip = ApiConfig.configured ? false : 'Chưa có env/dev.json';
  final api = ApiClient(deviceId: 'live-test-device', platform: 'ios', appVersion: '0.3.0', loadSession: () async => null, saveSession: (_) async {}, httpClient: http.Client());
  final bundled = MockStampaRepository();
  final store = MemoryOfflineStore();
  ApiStampaRepository repo() => ApiStampaRepository(api, store, bundled, signedIn: () async => false, cdn: http.Client());

  test('GET_DESTINATIONS VN: 63 tỉnh, đủ 4 khuôn × 4 biến thể, slug khớp bộ đóng gói', () async {
    final list = await repo().destinations('VN');
    expect(list.length, 63);
    expect({for (final d in list) d.slug}, {for (final d in await bundled.destinations('VN')) d.slug});
    for (final d in list) {
      expect(d.svg.keys.toSet(), {'C', 'R', 'O', 'G'}, reason: d.slug);
      for (final f in d.svg.values) {
        expect(f.keys.toSet(), containsAll(['primary', 'dark', 'unvisited']), reason: d.slug);
      }
    }
    expect((await store.kvGet('catalog:dest:VN'))!.contains('"catalog_version":"'), true);
    expect((await repo().destinations('VN')).length, 63, reason: 'lần 2 gửi version, nhận unchanged');
  }, skip: skip);

  test('Con dấu lấy từ R2: tỉnh, quốc gia; ngày đóng thay được', () async {
    final r = repo();
    for (final (c, s) in [('VN', 'ha-noi'), ('VN', 'lam-dong'), ('VN', '_country'), ('JP', '_country')]) {
      for (final v in ['primary', 'dark', 'unvisited']) {
        final x = await r.stampSvg(country: c, slug: s, frame: 'C', variant: v);
        expect(x.template, false, reason: '$c/$s/$v phải lấy từ server');
        expect(x.svg.contains('id="stamp-date"'), true, reason: '$c/$s/$v');
        if (s == 'lam-dong') expect(x.svg.contains('LÂM ĐỒNG'), true, reason: 'chữ tiếng Việt không được vỡ dấu');
      }
    }
  }, skip: skip);

  test('GET_REGIONS_CATALOG: đủ quốc gia', () async {
    final a = {for (final c in await repo().countries()) c.iso}, b = {for (final c in await bundled.countries()) c.iso};
    // ignore: avoid_print
    print('server ${a.length}, app ${b.length}, thiếu ${b.difference(a)}, thừa ${a.difference(b)}');
    expect(b.difference(a), isEmpty);
  }, skip: skip);
}
