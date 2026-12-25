import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stampa/core/map/map_geo.dart';
import 'package:stampa/core/map/map_style.dart';
import 'package:stampa/core/map/map_style_loader.dart';
import 'package:stampa/data/app_config.dart';
import 'package:stampa/data/local/offline_store.dart';
import 'package:stampa/data/models.dart';

Map<String, dynamic> _style({Object? filter = const ['==', ['get', 'class'], 'village']}) => {
      'version': 8,
      'glyphs': 'https://x/{fontstack}/{range}.pbf',
      'sources': {'openmaptiles': {'type': 'vector', 'url': 'https://x'}},
      'layers': [
        {'id': 'bg', 'type': 'background'},
        {'id': 'border', 'type': 'line', 'source': 'openmaptiles', 'source-layer': 'boundary'},
        {'id': 'village', 'type': 'symbol', 'source': 'openmaptiles', 'source-layer': 'place', 'filter': ?filter, 'layout': {'text-font': ['Noto Sans Regular'], 'text-field': ['get', 'name']}},
        {'id': 'road', 'type': 'symbol', 'source': 'openmaptiles', 'source-layer': 'transportation_name', 'layout': {'text-field': ['get', 'ref']}},
      ],
    };

void main() {
  test('Hoàng Sa, Trường Sa: mọi lớp nhãn và ranh giới đều bị loại khỏi hai vùng, có nhãn Việt Nam ở mọi mức zoom', () {
    for (final dark in [true, false]) {
      final s = jsonDecode(prepareMapStyle(jsonEncode(_style()), dark: dark)) as Map;
      final layers = (s['layers'] as List).cast<Map>();
      for (final l in layers.where((l) => l['id'] != vnLabelLayer && (l['type'] == 'symbol' || l['source-layer'] == 'boundary'))) {
        expect('within'.allMatches(jsonEncode(l['filter'])).length, 2, reason: '${l['id']}');
      }
      final label = layers.last;
      expect(label['id'], vnLabelLayer);
      expect(label.containsKey('minzoom') || label.containsKey('maxzoom'), isFalse);
      expect(label['layout']['text-allow-overlap'], isTrue);
      final names = jsonEncode(s['sources'][vnLabelSource]);
      expect(names, allOf(contains('Hoàng Sa'), contains('Trường Sa'), contains('Việt Nam')));
    }
  });

  test('Vùng loại nhãn bao trùm các đảo đã thấy có nhãn chữ Hán', () {
    bool inside(List<List<double>> r, double x, double y) {
      var c = false;
      for (var i = 0, j = r.length - 1; i < r.length; j = i++) {
        if ((r[i][1] > y) != (r[j][1] > y) && x < (r[j][0] - r[i][0]) * (y - r[i][1]) / (r[j][1] - r[i][1]) + r[i][0]) c = !c;
      }
      return c;
    }

    final hs = vnArchipelagos[0].ring, ts = vnArchipelagos[1].ring;
    for (final (lng, lat) in [(112.33, 16.83), (111.6, 16.5), (111.2, 15.78), (112.73, 16.67)]) {
      expect(inside(hs, lng, lat), isTrue, reason: '$lng,$lat');
    }
    for (final (lng, lat) in [(111.92, 8.64), (114.28, 9.72), (114.08, 10.92), (114.36, 10.38), (112.9, 7.9), (115.54, 9.9)]) {
      expect(inside(ts, lng, lat), isTrue, reason: '$lng,$lat');
    }
    expect(inside(ts, 118.73, 9.74), isFalse, reason: 'Puerto Princesa');
    expect(inside(hs, 109.5, 18.25), isFalse, reason: 'đảo Hải Nam');
  });

  test('Nhãn ưu tiên tiếng Việt; số hiệu đường giữ nguyên', () {
    final layers = (jsonDecode(prepareMapStyle(jsonEncode(_style()), dark: false))['layers'] as List).cast<Map>();
    expect(layers.firstWhere((l) => l['id'] == 'village')['layout']['text-field'][1], ['get', 'name:vi']);
    expect(layers.firstWhere((l) => l['id'] == 'road')['layout']['text-field'], ['get', 'ref']);
  });

  test('Gói bản đồ Stampa: vùng quần đảo khớp với app; style tự dựng giữ nhãn riêng, vẫn được lọc', () {
    final j = jsonDecode(File('../maps/archipelagos.json').readAsStringSync())['archipelagos'] as List;
    expect(j.length, vnArchipelagos.length);
    for (final (i, a) in vnArchipelagos.indexed) {
      expect((j[i]['name'], jsonEncode(j[i]['label']), jsonEncode(j[i]['ring'])), (a.name, jsonEncode(a.label), jsonEncode(a.ring)));
    }
    final src = _style()..['metadata'] = {'stampa:schema': 'protomaps-4'};
    (src['layers'] as List)
      ..[1]['source-layer'] = 'boundaries'
      ..[2]['source-layer'] = 'places'
      ..add({'id': vnIslandsLayer, 'type': 'symbol', 'source': 'x', 'layout': {'text-field': ['get', 'name']}});
    final layers = (jsonDecode(prepareMapStyle(jsonEncode(src), dark: false))['layers'] as List).cast<Map>();
    Map of(String id) => layers.firstWhere((l) => l['id'] == id);
    expect(of('village')['layout']['text-field'], ['get', 'name']);
    expect(jsonEncode(of('village')['filter']), contains('within'));
    expect(jsonEncode(of('border')['filter']), contains('within'));
    expect(of(vnIslandsLayer).containsKey('filter'), isFalse);
    expect(layers.last['id'], vnLabelLayer);
  });

  test('Style không chèn được bộ lọc hai quần đảo thì bị từ chối', () {
    expect(() => prepareMapStyle(jsonEncode(_style(filter: ['==', 'class', 'village'])), dark: false), throwsFormatException);
    expect(() => prepareMapStyle('{}', dark: false), throwsFormatException);
  });

  test('Ghi công theo nguồn đang hiển thị, kể cả khi server ghi thiếu', () {
    String of(Map<String, dynamic> extra) => prepareMapStyle(jsonEncode(_style()..addAll(extra)), dark: false);
    const server = '© OpenStreetMap contributors · openstreetmap.org/copyright';
    final ofm = of({'glyphs': 'https://tiles.openfreemap.org/fonts/{fontstack}/{range}.pbf'});
    expect(mapAttributionFor(ofm, server), 'OpenFreeMap © OpenMapTiles Data from OpenStreetMap');
    expect(mapAttributionFor(ofm, stampaMapAttribution), defaultMapAttribution);
    expect(mapAttributionFor(of({'metadata': {'stampa:schema': 'protomaps-4'}}), server), 'Protomaps © OpenStreetMap');
    expect(mapAttributionFor(of({'glyphs': 'https://khac.vn/{fontstack}/{range}.pbf'}), server), server);
    expect(mapAttributionFor(of({'glyphs': 'https://khac.vn/{fontstack}/{range}.pbf'}), null), defaultMapAttribution);
  });

  group('Tải style', () {
    final urls = AppConfig.fromJson({'map_styles': {'light': 'https://srv/a.json', 'dark': 'mapbox://x'}}).stylesFor(dark: false);

    test('mapbox:// hoặc thiếu → OpenFreeMap; có https thì thử của server trước', () {
      expect(urls, ['https://srv/a.json', defaultMapStyles.light]);
      expect(AppConfig.fromJson({'map_styles': {'dark': 'mapbox://x'}}).stylesFor(dark: true), [defaultMapStyles.dark]);
      expect(AppConfig.fromJson(const {}).mapAttribution, defaultMapAttribution);
    });

    test('Style của server lỗi → dùng mặc định; mất mạng → dùng bản đã lưu; chưa lưu → null', () async {
      final store = MemoryOfflineStore();
      final ok = MockClient((r) async => r.url.host == 'srv' ? http.Response('x', 500) : http.Response.bytes(utf8.encode(jsonEncode(_style())), 200));
      final down = MockClient((r) async => throw http.ClientException('offline'));
      expect(await loadMapStyle(down, store, urls, dark: false), isNull);
      final first = await loadMapStyle(ok, store, urls, dark: false);
      expect(first, contains(vnLabelLayer));
      expect(await loadMapStyle(down, store, urls, dark: false), first);
    });
  });

  test('Toạ độ [lat, lng] của API → [lng, lat] của MapLibre', () {
    final g = toGeo(LatLng.fromList([10.77, 106.7]));
    expect((g.lon, g.lat), (106.7, 10.77));
    final b = boundsOf(const [LatLng(10, 106), LatLng(12, 108)])!;
    expect((b.west, b.south, b.east, b.north), (106.0, 10.0, 108.0, 12.0));
    expect(boundsOf(const [LatLng(10, 106)])!.north, greaterThan(10));
    expect(boundsOf(const []), isNull);
  });

  test('Tuyến phát lại: nội suy đầu tuyến', () {
    const r = [LatLng(0, 0), LatLng(0, 10), LatLng(0, 20)];
    expect(routeUntil(r, .25).last.lng, 5);
    expect(routeUntil(r, 0).length, 2);
    expect(routeUntil(r, 1), r);
  });
}
