import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:maplibre/maplibre.dart';
import 'package:stampa/core/map/boundaries.dart';
import 'package:stampa/core/map/map_geo.dart';
import 'package:stampa/data/api/api_client.dart';
import 'package:stampa/data/api/api_repository.dart';
import 'package:stampa/data/local/offline_store.dart';
import 'package:stampa/data/models.dart';
import 'package:stampa/data/providers.dart';
import 'package:stampa/data/repository.dart';

bool _inRing(Geographic p, List<Geographic> r) {
  var s = false;
  for (var i = 0; i < r.length; i++) {
    final a = r[i], b = r[(i + 1) % r.length];
    if ((a.lat > p.lat) != (b.lat > p.lat) && p.lon < (b.lon - a.lon) * (p.lat - a.lat) / (b.lat - a.lat) + a.lon) s = !s;
  }
  return s;
}

String? _provinceAt(BoundaryPack pack, double lat, double lng) {
  final p = Geographic(lon: lng, lat: lat);
  for (final e in pack.shapes.entries) {
    for (final f in e.value) {
      if (_inRing(p, [for (final q in f.geometry!.exterior!.positions) Geographic(lon: q.x, lat: q.y)])) return e.key;
    }
  }
  return null;
}

Uint8List _pack(String slug) => Uint8List.fromList(const GZipEncoder().encode(utf8.encode(jsonEncode({
      'type': 'FeatureCollection',
      'features': [
        {'type': 'Feature', 'properties': {'destination_slug': slug}, 'geometry': {'type': 'Polygon', 'coordinates': [[[1, 1], [2, 1], [2, 2], [1, 1]]]}},
      ],
    }))));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Gói đóng sẵn: khớp danh mục 63 tỉnh; mọi đảo đã duyệt nằm đúng Đà Nẵng, Khánh Hoà', () async {
    final repo = MockStampaRepository();
    final pack = await repo.boundaries();
    expect(pack.shapes.keys.toSet(), {for (final d in await repo.destinations('VN')) d.slug});
    final labels = (jsonDecode(File('../maps/archipelagos.json').readAsStringSync()) as Map)['approved_labels'] as List;
    expect(labels.length, 62);
    for (final l in labels) {
      final [lng as num, lat as num] = l['label'] as List;
      expect(_provinceAt(pack, lat.toDouble(), lng.toDouble()), lat > 14 ? 'da-nang' : 'khanh-hoa', reason: '${l['name']}');
    }
    expect(_provinceAt(pack, 11.94, 108.44), 'lam-dong'); // Đà Lạt
    expect(_provinceAt(pack, 21.03, 105.85), 'ha-noi');
  });

  test('Tô đúng các tỉnh có con dấu; bộ 34 tỉnh thì không tô bằng ranh giới 63', () async {
    Future<(int, int)> areas(String set) async {
      final repo = MockStampaRepository(provinceSet: set);
      final c = ProviderContainer(overrides: [offlineStoreProvider.overrideWithValue(MemoryOfflineStore()), repoProvider.overrideWithValue(repo)]);
      addTearDown(c.dispose);
      c.listen(visitedAreasProvider, (_, _) {});
      final got = await c.read(visitedAreasProvider.future);
      final pack = await repo.boundaries();
      final want = [for (final s in await c.read(myStampsProvider.future)) ...?pack.shapes[s.slug]].length;
      return (got.fold(0, (s, a) => s + a.shapes.length), want);
    }

    final (got, want) = await areas('VN-63');
    expect(got, want);
    expect(got, greaterThan(0));
    expect((await areas('VN-34')).$1, 0);
  });

  test('GET_BOUNDARY_PACK: bản mới dùng từ lần sau; sai sha256, bản cũ hoặc mất mạng thì giữ bản đang có', () async {
    final store = MemoryOfflineStore();
    final file = _pack('moi');
    Future<BoundaryPack> open(Map<String, Object?>? data) async {
      final api = ApiClient(
        deviceId: 'd', platform: 'ios', appVersion: '1', loadSession: () async => null, saveSession: (_) async {},
        proxy: true, baseUrl: 'https://api.test', httpClient: MockClient((r) async {
          if (data == null) throw http.ClientException('offline');
          return http.Response(jsonEncode({'success': true, 'code': 'SUCCESS', 'message': '', 'data': data}), 200);
        }),
      );
      final repo = ApiStampaRepository(api, store, MockStampaRepository(), signedIn: () async => false, cdn: MockClient((_) async => http.Response.bytes(file, 200)));
      final now = await repo.boundaries();
      await repo.refreshBoundaries(now.version);
      return now;
    }

    Map<String, Object?> v(String version, [String? sha]) => {'boundaries_version': version, 'download_url': 'https://r2.test/vn.gz', 'sha256': sha ?? '${sha256.convert(file)}'};
    const old = BoundaryPack.bundledVersion;
    expect((await open(null)).version, old);
    expect((await open({'boundaries_version': old, 'unchanged': true})).version, old);
    expect((await open(v('2027-01-05', 'sai'))).version, old);
    expect((await open(v('2020-01-01'))).version, old);
    expect((await open(v('2027-01-05'))).version, old); // đang tải ngầm
    final next = await open(null);
    expect((next.version, next.shapes.keys.single), ('2027-01-05', 'moi'));
    await store.kvSet('boundaries:VN', '{hỏng');
    expect((await open(null)).version, old);
  });

  test('Tệp ranh giới: đọc được cả bản đã giải nén; dữ liệu lạ thì báo lỗi', () {
    final raw = Uint8List.fromList(const GZipDecoder().decodeBytes(_pack('a')));
    expect(BoundaryPack.parse(raw, version: '1').shapes.keys, ['a']);
    for (final bad in ['{}', '[]', 'x', '{"features":[]}']) {
      expect(() => BoundaryPack.parse(Uint8List.fromList(utf8.encode(bad)), version: '1'), throwsFormatException, reason: bad);
    }
  });

  group('Tuyến chia đoạn', () {
    List<List<double>> line(double from, int n) => [for (var i = 0; i < n; i++) [11.0, from + i * .01]];
    Trip trip(Map<String, Object?> route, {List<Object?>? replay}) => Trip.fromApiDetail({'trip_id': 'x', 'route': route, 'replay_track': replay});
    final a = line(108, 3), b = line(108.5, 4);

    test('Có segments: không nối qua chỗ ngắt, có hay không có replay_track', () {
      final plain = trip({'z14': [...a, ...b], 'segments': [a, b]});
      final replay = trip({'z14': [...a, ...b], 'segments': [a, b]}, replay: [for (final p in [...a, ...b]) [0, p[0], p[1], 0]]);
      for (final t in [plain, replay]) {
        expect([for (final p in t.parts) p.length], [3, 4]);
        expect(t.route.length, 7);
        expect(t.copyWith(photosCount: 1).parts.length, 2);
      }
    });

    test('Không có segments, hoặc chỉ một đoạn: như cũ', () {
      expect(trip({'z14': a}).parts.single.length, 3);
      expect(trip({'z14': a, 'segments': [a]}, replay: [for (final p in a) [0, p[0], p[1], 0]]).parts.single.length, 3);
      expect(trip({}).parts.single, isEmpty);
    });

    test('replay_track không khớp chỗ ngắt: vẽ theo segments', () {
      final t = trip({'segments': [a, b]}, replay: [[0, 20.0, 105.0, 0], [1, 20.1, 105.0, 0]]);
      expect([for (final p in t.parts) p.length], [3, 4]);
      expect(t.route.first.lat, 11);
    });

    test('Phát lại: tiến độ chạy qua các đoạn, dừng ở cuối đoạn rồi nhảy sang đoạn sau', () {
      final t = trip({'segments': [a, b]});
      List<int> at(double p) => [for (final s in partsUntil(t.parts, p)) s.length];
      expect(at(0), [2]);
      expect(at(1), [3, 4]);
      expect(at(2.5 / 6), [3]);
      expect(partsUntil(t.parts, 2.5 / 6).last.last.lng, closeTo(108.02, 1e-9));
      expect(partsUntil(t.parts, 4.5 / 6).last.last.lng, closeTo(108.515, 1e-9));
      expect(at(4.5 / 6), [3, 3]);
      expect(partsUntil([const []], .5), isEmpty);
    });
  });
}
