import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stampa/data/api/api_client.dart';
import 'package:stampa/data/api/api_repository.dart';
import 'package:stampa/data/local/offline_store.dart';
import 'package:stampa/data/models.dart';
import 'package:stampa/data/repository.dart';

Map<String, Object?> ok(Object? data) => {'success': true, 'code': 'SUCCESS', 'message': '', 'request_id': 'r', 'timestamp': 1, 'data': data};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('stampUrl bỏ prefix lặp stampaapp/badges/', () {
    expect(ApiStampaRepository.stampUrl('https://pub-x.r2.dev/stampaapp/badges/', 'stampaapp/badges/svg/primary/VN/lam-dong--tron.svg'),
        'https://pub-x.r2.dev/stampaapp/badges/svg/primary/VN/lam-dong--tron.svg');
    expect(ApiStampaRepository.stampUrl('https://cdn.x/', 'svg/dark/VN/a--oval.svg'), 'https://cdn.x/svg/dark/VN/a--oval.svg');
  });

  test('Trip.fromApiDetail + DestinationPage.fromApi đọc đúng JSON server', () {
    final t = Trip.fromApiDetail({
      'trip_id': 'u1', 'title': 'Đà Lạt', 'visibility': 'public', 'started_at': '2026-12-01T01:00:00Z', 'ended_at': null,
      'stats': {'distance_km': 12.5, 'moving_seconds': 3600, 'photos': 2},
      'stamps': [{'slug': 'lam-dong', 'country': 'VN', 'stamped_at': '2026-12-01T02:00:00Z'}],
      'route': {'z6': [[11.9, 108.4]], 'z14': [[11.9, 108.4], [11.95, 108.45]]},
      'replay_track': null,
      'days': [{'day': 1, 'date': '2026-12-01', 'distance_km': 12.5, 'places': [], 'photo_clusters': [{'photo_ids': ['p1', 'p2']}]}],
      'likes_count': 3, 'comments_count': 1,
    });
    expect((t.route.length, t.stamps.join(), t.dayDetails.single.photos.length, t.distanceKm), (2, 'lam-dong', 2, 12.5));
    final (page, places) = DestinationPage.fromApi({
      'slug': 'lam-dong', 'name': 'Lâm Đồng', 'region_name': null, 'my_status': {'stamped': true, 'stamped_at': '2026-12-01T02:00:00Z'},
      'best_season': {'months': [], 'text': null}, 'stats': {'places_count': 1, 'my_visits': 0, 'types_count': 1},
      'map_points': [{'place_id': 'pl1', 'lat': 11.9, 'lng': 108.4}],
      'places_by_type': [{'type': 'lake', 'type_name': 'Hồ', 'items': [{'place_id': 'pl1', 'name': 'Hồ Tuyền Lâm', 'summary': 'x', 'wishlisted': true}]}],
    });
    expect((page.stamped, page.placeIds.join(), places.single.lat, places.single.wishlisted), (true, 'pl1', 11.9, true));
  });

  test('Danh mục: gửi ?version=, nhận unchanged → dùng bản đã lưu; khách không gọi API cần JWT', () async {
    final calls = <Uri>[];
    final client = MockClient((req) async {
      calls.add(req.url);
      expect(req.headers['X-Signature'], isNotEmpty);
      if (req.url.path.endsWith('/catalog/destinations')) {
        final v = req.url.queryParameters['version'];
        return http.Response(
            jsonEncode(ok(v == '20261213'
                ? {'catalog_version': v, 'unchanged': true}
                : {
                    'catalog_version': '20261213',
                    'country': {'iso': 'VN', 'country_stamp': {'svg': {}}},
                    'destinations': [
                      {'slug': 'lam-dong', 'name': 'Lâm Đồng', 'recommended_frame': 'C', 'icon': 'pine', 'landmark_vi': 'Đồi thông', 'landmark_en': 'pines', 'svg': {'C': {'primary': 'stampaapp/badges/svg/primary/VN/lam-dong--tron.svg'}}}
                    ],
                  })),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'});
      }
      return http.Response(jsonEncode({'success': false, 'code': 'WSP_ENDPOINT_NOT_FOUND', 'message': 'x'}), 404);
    });
    ApiStampaRepository repo() => ApiStampaRepository(
          ApiClient(deviceId: 'dev-12345678', platform: 'ios', appVersion: 't', loadSession: () async => null, saveSession: (_) async {}, httpClient: client, appId: 'app', appSecret: 's'),
          store,
          MockStampaRepository(),
          signedIn: () async => false,
        );
    final first = await repo().destinations('VN');
    expect(first.single.svg['C']!['primary'], contains('lam-dong--tron.svg'));
    final second = await repo().destinations('VN'); // repo mới → gọi lại kèm version
    expect(second.single.slug, 'lam-dong');
    expect(calls.last.queryParameters['version'], '20261213');

    await expectLater(repo().feed(), throwsA(isA<ApiException>().having((e) => e.isAuth, 'isAuth', true)));
    expect(await repo().myTrips(), isEmpty);
    expect(calls.where((u) => u.path.contains('/feed') || u.path.endsWith('/trips')), isEmpty);
  });
}

final store = MemoryOfflineStore();
