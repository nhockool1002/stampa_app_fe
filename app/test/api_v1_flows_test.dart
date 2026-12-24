import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image/image.dart' as img;
import 'package:stampa/core/byte_limit.dart';
import 'package:stampa/data/api/api_client.dart';
import 'package:stampa/data/api/api_repository.dart';
import 'package:stampa/data/local/database.dart';
import 'package:stampa/data/local/offline_store.dart';
import 'package:stampa/data/media/photo_prep.dart';
import 'package:stampa/data/models.dart';
import 'package:stampa/data/providers.dart';
import 'package:stampa/data/repository.dart';
import 'package:stampa/data/trip_actions.dart';
import 'package:stampa/widgets/common.dart' show imageCacheKey;

typedef Call = ({String method, String path, Map<String, dynamic> body, Map<String, String> query});

/// Server giả: trả `data` theo "METHOD /path"; Map có khoá `_err` = lỗi nghiệp vụ (status, code).
class Fake {
  Fake(this.routes);
  final Map<String, Object? Function(Call)> routes;
  final calls = <Call>[];
  List<Call> of(String key) => calls.where((c) => '${c.method} ${c.path}' == key).toList();

  late final client = MockClient((req) async {
    final path = req.url.path.replaceFirst('/api/v1/stampaapp', '');
    final Call c = (method: req.method, path: path, body: req.body.isEmpty ? {} : jsonDecode(req.body) as Map<String, dynamic>, query: req.url.queryParameters);
    calls.add(c);
    final r = routes['${c.method} $path']?.call(c);
    final err = r is Map && r['_err'] != null ? r['_err'] as (int, String) : (r == null ? (404, 'WSP_ENDPOINT_NOT_FOUND') : null);
    return http.Response(jsonEncode(err == null ? {'success': true, 'code': 'SUCCESS', 'data': r} : {'success': false, 'code': err.$2, 'message': err.$2}), err?.$1 ?? 200,
        headers: {'content-type': 'application/json; charset=utf-8'});
  });
}

class _SignedIn extends AuthNotifier {
  @override
  Future<AuthState> build() async => const AuthState(signedIn: true, user: {'user_id': 'me'});
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late OfflineStore store;
  late AppDatabase db;
  late Directory tmp;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = DriftOfflineStore(db);
    tmp = Directory.systemTemp.createTempSync('stampa_test');
    PhotoFiles.useDir(tmp);
  });
  tearDown(() async {
    await db.close();
    tmp.deleteSync(recursive: true);
  });

  Future<ProviderContainer> start(Fake f, {http.Client? upload}) async {
    final api = ApiClient(
        deviceId: 'dev-12345678', platform: 'ios', appVersion: 't', httpClient: f.client, appId: 'a', appSecret: 's', baseUrl: 'https://x.test/api/v1/stampaapp',
        loadSession: () async => Session(accessToken: 'jwt', refreshToken: 'r', accessExpiresAt: DateTime.now().add(const Duration(hours: 1))),
        saveSession: (_) async {});
    final c = ProviderContainer(overrides: [
      useApiProvider.overrideWithValue(true),
      offlineStoreProvider.overrideWithValue(store),
      authProvider.overrideWith(_SignedIn.new),
      repoProvider.overrideWithValue(ApiStampaRepository(api, store, MockStampaRepository(), signedIn: () async => true)),
      if (upload != null) uploadClientProvider.overrideWithValue(upload),
    ]);
    addTearDown(c.dispose);
    await c.read(authProvider.future);
    return c;
  }

  Map<String, Object?> claim(String id, String slug, [String? trip]) =>
      {'client_claim_id': id, 'destination_slug': slug, 'country': 'VN', 'stamped_at': '2026-12-01T00:00:00Z', 'lat': 11.9, 'lng': 108.4, 'accuracy_m': 500, 'method': 'manual_checkin', 'trip_id': ?trip};

  Future<void> finishedTrip(String id) async {
    await store.startTrip(id: id, title: 'Chuyến thử', startedAt: DateTime(2026, 12, 1, 8));
    await store.appendPoints(id, 0, [(t: DateTime(2026, 12, 1, 8), lat: 11.94, lng: 108.45, alt: null), (t: DateTime(2026, 12, 1, 9), lat: 11.96, lng: 108.47, alt: null)]);
    await store.updateTrip(id, status: 'finished', endedAt: DateTime(2026, 12, 1, 10), distanceM: 5000);
  }

  final jpeg = img.encodeJpg(img.Image(width: 8, height: 8));

  test('IMPORT_GUEST_DATA: gộp con dấu + Muốn đến, xoá khỏi hàng đợi; dấu gắn chuyến ở lại', () async {
    await store.enqueue('CLAIM_STAMP', claim('c1', 'lam-dong'));
    await store.enqueue('CLAIM_STAMP', claim('c2', 'ha-noi', 'local-trip'));
    await store.enqueue('TOGGLE_WISHLIST', {'target_type': 'place', 'target_id': 'p1', 'wishlisted': true});
    final f = Fake({'POST /me/import-guest': (_) => {'imported': {'stamps': 1, 'wishlist': 1}, 'skipped_duplicates': {'stamps': 0}}});
    final c = await start(f);
    await c.read(syncProvider.notifier).importGuestData();
    final body = f.of('POST /me/import-guest').single.body;
    expect((body['stamps'] as List).single['client_id'], 'c1');
    expect(body['wishlist_place_ids'], ['p1']);
    expect([for (final q in await store.pending()) jsonDecode(q.payload)['client_claim_id']], ['c2']);
  });

  test('IMPORT_GUEST_DATA lỗi hoặc server bỏ qua tỉnh lạ → giữ nguyên hàng đợi', () async {
    await store.enqueue('CLAIM_STAMP', claim('c1', 'lam-dong'));
    for (final res in [
      {'_err': (500, 'SYS_INTERNAL_ERROR')},
      {'imported': {'stamps': 0}, 'skipped_duplicates': {'stamps': 0}},
    ]) {
      final c = await start(Fake({'POST /me/import-guest': (_) => res}));
      await c.read(syncProvider.notifier).importGuestData();
      expect(await store.pendingCount(), 1);
    }
  });

  test('Danh mục server trống: con dấu được giữ lại, không chặn yêu cầu sau', () async {
    await store.enqueue('CLAIM_STAMP', claim('c1', 'lam-dong'));
    await store.enqueue('UPDATE_SETTINGS', {'privacy': {}});
    final f = Fake({'POST /passport/stamps/claim': (_) => {'_err': (404, 'STAMPA_DESTINATION_UNKNOWN')}, 'PATCH /me/settings': (_) => {}});
    final c = await start(f);
    await c.read(syncProvider.notifier).syncNow();
    expect(f.of('PATCH /me/settings').length, 1);
    expect([for (final q in await store.pending()) q.endpoint], ['CLAIM_STAMP']);
  });

  test('Ảnh: xin URL → PUT → gắn vào chuyến theo trip_id server; chi tiết chuyến hiện ảnh trên máy', () async {
    await finishedTrip('L1');
    await store.kvSet('trip_map:L1', 'S1');
    final puts = <http.Request>[];
    final upload = MockClient((r) async {
      puts.add(r);
      return http.Response('', 200);
    });
    final f = Fake({
      'POST /media/upload-url': (_) => {'uploads': [{'media_id': 'm1', 'upload_url': 'https://r2.test/k?sig=1', 'method': 'PUT', 'headers': {'Content-Type': 'image/jpeg'}}]},
      'POST /trips/photos': (_) => {'attached': [{'photo_id': 'ph1', 'media_id': 'm1'}], 'failed': []},
      'DELETE /trips/photos': (_) => {'deleted': ['ph1']},
      'GET /trips': (_) => {'items': []},
    });
    final c = await start(f, upload: upload);
    await c.read(tripActionsProvider).addPhoto('L1', (jpeg: jpeg, takenAt: DateTime(2026, 12, 1, 9), lat: 11.95, lng: 108.46));
    await c.read(syncProvider.notifier).syncNow();

    expect(puts.single.headers['Content-Type'], 'image/jpeg');
    expect(puts.single.bodyBytes, jpeg);
    final att = f.of('POST /trips/photos').single.body;
    expect((att['trip_id'], (att['photos'] as List).single['media_id'], (att['photos'] as List).single['lat']), ('S1', 'm1', 11.95));
    expect(await store.pendingCount(), 0);

    final t = await c.read(tripProvider('L1').future);
    final p = t.dayDetails.single.photos.single;
    expect((p.id, t.photosCount, File(p.path!).existsSync()), ('ph1', 1, true));

    await c.read(tripActionsProvider).deletePhoto(t, p);
    expect(f.of('DELETE /trips/photos').single.body, {'trip_id': 'S1', 'photo_ids': ['ph1']});
    expect(File(p.path!).existsSync(), false);
  });

  test('Ảnh: kho lưu trữ lỗi → giữ trong hàng đợi để thử lại', () async {
    await finishedTrip('L1');
    await store.kvSet('trip_map:L1', 'S1');
    final f = Fake({'POST /media/upload-url': (_) => {'uploads': [{'media_id': 'm1', 'upload_url': 'https://r2.test/k', 'headers': {}}]}});
    final c = await start(f, upload: MockClient((_) async => http.Response('', 403)));
    await c.read(tripActionsProvider).addPhoto('L1', (jpeg: jpeg, takenAt: null, lat: null, lng: null));
    await c.read(syncProvider.notifier).syncNow();
    expect([for (final q in await store.pending()) q.endpoint], [uploadPhotoTask]);
    expect(f.of('POST /trips/photos'), isEmpty);
  });

  test('UPDATE_TRIP: chuyến chưa đồng bộ xếp hàng, đã đồng bộ gọi thẳng; DELETE_TRIP dọn hàng đợi', () async {
    await finishedTrip('L1');
    await store.enqueue('START_TRIP', {'client_trip_id': 'L1'});
    final f = Fake({'GET /trips': (_) => {'items': []}, 'PATCH /trips': (_) => {'trip': {}}, 'DELETE /trips': (_) => {'deleted': true}});
    final c = await start(f);
    var t = (await c.read(myTripsProvider.future)).single;
    await c.read(tripActionsProvider).update(t, title: 'Tên mới');
    expect(f.of('PATCH /trips'), isEmpty);
    t = (await c.read(myTripsProvider.future)).single;
    expect((t.title, t.visibility), ('Tên mới', 'private'));

    await store.kvSet('trip_map:L1', 'S1');
    await c.read(tripActionsProvider).update(t, visibility: 'public');
    expect(f.of('PATCH /trips').single.body, {'trip_id': 'S1', 'visibility': 'public'});
    expect((await c.read(myTripsProvider.future)).single.visibility, 'public');

    await store.enqueue('CLAIM_STAMP', claim('c1', 'lam-dong', 'L1'));
    await c.read(tripActionsProvider).delete(t);
    expect(f.of('DELETE /trips').single.body, {'trip_id': 'S1', 'keep_stamps': true});
    expect(await store.finishedTrips(), isEmpty);
    expect([for (final q in await store.pending()) q.endpoint], ['CLAIM_STAMP']);
  });

  test('LIST_FOLLOWS, GET_STAMP_DETAIL, GET_MAP_OVERVIEW đọc đúng JSON server', () async {
    final f = Fake({
      'GET /users/follows': (c) => {'items': [{'user_id': 'u1', 'username': null, 'display_name': 'An', 'is_following': true}], 'next_cursor': c.query['cursor'] == null ? '123' : null},
      'GET /passport/stamps/detail': (c) => c.query['destination_slug'] == 'lam-dong'
          ? {'slug': 'lam-dong', 'method': 'guest_import', 'stamped_at': '2026-12-01T00:00:00Z', 'visits_count': 1, 'trips': [{'trip_id': 'S1', 'title': 'Đà Lạt', 'started_at': '2026-12-01T00:00:00Z', 'days': 2, 'distance_km': 12.5}]}
          : {'_err': (404, 'STAMPA_STAMP_NOT_FOUND')},
      'GET /map/overview': (_) => {'routes': [{'trip_id': 'S1', 'polyline': [[11.9, 108.4], [12, 108.5]]}, {'trip_id': 'S2', 'polyline': [[21, 105.8], [21.1, 105.9]]}], 'photo_clusters': [{'lat': 21.0, 'lng': 105.8, 'count': 3, 'trip_id': 'S2'}]},
    });
    final c = await start(f);
    final repo = c.read(repoProvider);
    final a = await repo.follows('me', followers: true);
    expect((a.items.single.name, a.next), ('An', '123'));
    expect((await repo.follows('me', followers: true, cursor: a.next)).next, isNull);
    expect((await repo.stampDetail('VN', 'lam-dong'))!.trips.single.title, 'Đà Lạt');
    expect(await repo.stampDetail('VN', 'ha-noi'), isNull);
    await finishedTrip('L1');
    await store.kvSet('trip_map:L1', 'S1'); // S1 đã có bản trên máy → không vẽ trùng
    final o = await c.read(mapOverviewProvider.future);
    expect((o.routes.keys.join(), o.clusters.single.count), ('S2', 3));
    expect(f.of('GET /map/overview').single.query['bbox'], '-180,-90,180,90');
  });

  test('preparePhoto: đọc giờ + toạ độ rồi xoá sạch EXIF, xoay và thu nhỏ', () async {
    final src = img.Image(width: 400, height: 200);
    src.exif.imageIfd['Orientation'] = 6; // xoay 90°
    src.exif.exifIfd['DateTimeOriginal'] = '2026:12:01 09:30:00';
    src.exif.gpsIfd['GPSLatitudeRef'] = img.IfdValueAscii('N');
    src.exif.gpsIfd['GPSLatitude'] = img.IfdValueRational.list([img.Rational(11, 1), img.Rational(57, 1), img.Rational(0, 1)]);
    src.exif.gpsIfd['GPSLongitudeRef'] = img.IfdValueAscii('W');
    src.exif.gpsIfd['GPSLongitude'] = img.IfdValueRational.list([img.Rational(108, 1), img.Rational(30, 1), img.Rational(0, 1)]);
    final p = (await preparePhoto(img.encodeJpg(src), maxSide: 100))!;
    expect(p.takenAt, DateTime(2026, 12, 1, 9, 30));
    expect(p.lat, closeTo(11.95, 1e-6));
    expect(p.lng, closeTo(-108.5, 1e-6));
    final out = img.decodeJpg(p.jpeg)!;
    expect((out.width, out.height), (50, 100));
    expect(out.exif.isEmpty || (out.exif.gpsIfd.isEmpty && out.exif.exifIfd['DateTimeOriginal'] == null), true);
    expect(latin1.decode(p.jpeg).contains('Exif'), false);
    expect(await preparePhoto(utf8.encode('không phải ảnh')), isNull);
  });

  test('Trip/Comment/Profile đọc is_mine và recent_trips', () {
    expect(Trip.fromApiDetail({'trip_id': 'x', 'is_mine': false}).isMine, false);
    expect(Comment.fromApi({'comment_id': 'c', 'is_mine': true}).mine, true);
    expect(Profile.fromApi({'user_id': 'u', 'recent_trips': [{'trip_id': 't1', 'title': 'A', 'days': 2, 'distance_km': 3}]}).recentTrips.single.tripId, 't1');
  });

  test('URL ảnh: đọc photos[].url, avatar_url, cover_url; bỏ media id thô', () {
    const u = 'https://r2.test/stampaapp/media/a.jpg?X-Amz-Signature=1';
    final t = Trip.fromApiDetail({
      'trip_id': 'x', 'started_at': '2026-12-01T00:00:00Z',
      'days': [{'day': 1, 'date': '2026-12-01', 'photo_clusters': [
        {'lat': 1.0, 'lng': 2.0, 'cover_url': u, 'photo_ids': ['p1', 'p2'], 'photos': [{'photo_id': 'p1', 'url': u, 'lat': 1.1, 'lng': 2.1, 'caption': 'Hồ'}, {'photo_id': 'p2', 'url': null, 'lat': null, 'lng': null, 'caption': null}]},
        {'lat': 3.0, 'lng': 4.0, 'photo_ids': ['p3']},
      ]}],
    });
    final ps = t.dayDetails.single.photos;
    expect([for (final p in ps) (p.id, p.url, p.caption, p.pos!.lat)], [('p1', u, 'Hồ', 1.1), ('p2', null, '', 1.0), ('p3', null, '', 3.0)]);
    expect(Trip.fromApi({'trip_id': 'x', 'cover_url': u}).copyWith(photosCount: 1).coverUrl, u);
    final f = FeedItem.fromApi({'trip_id': 'x', 'cover_url': '0b1c-uuid', 'author': {'avatar_url': u}}).toggleLike();
    expect((f.coverUrl, f.authorAvatar), (null, u));
    expect(Profile.fromApi({'avatar_url': u}).avatarUrl, u);
    expect(Comment.fromApi({'author': {'avatar_url': u}}).avatar, u);
    expect(AppNotification.fromApi({'actor': {'avatar_url': u}}).avatar, u);
    expect(Place.fromApi({'photos': [{'url': u}, {'url': null}]}).copyWith(visited: true).photoUrls, [u]);
    // Cùng một ảnh, chữ ký mới → cùng khoá cache.
    expect(imageCacheKey(u), imageCacheKey('https://r2.test/stampaapp/media/a.jpg?X-Amz-Signature=2'));
  });

  test('Gắn ảnh khi server chưa thấy tệp (STAMPA_MEDIA_NOT_READY) → giữ trong hàng đợi; hết hạn mức → bỏ', () async {
    await finishedTrip('L1');
    await store.kvSet('trip_map:L1', 'S1');
    for (final (reason, left) in [('STAMPA_MEDIA_NOT_READY', 1), ('STAMPA_PHOTO_QUOTA', 0)]) {
      final f = Fake({
        'POST /media/upload-url': (_) => {'uploads': [{'media_id': 'm1', 'upload_url': 'https://r2.test/k', 'headers': {}}]},
        'POST /trips/photos': (_) => {'attached': [], 'failed': [{'media_id': 'm1', 'reason': reason}]},
      });
      final c = await start(f, upload: MockClient((_) async => http.Response('', 200)));
      if (left == 1) await c.read(tripActionsProvider).addPhoto('L1', (jpeg: jpeg, takenAt: null, lat: null, lng: null));
      await c.read(syncProvider.notifier).syncNow();
      expect(await store.pendingCount(), left, reason: reason);
    }
  });

  test('VAL_INVALID_PARAMETERS: hiện lý do của ô người dùng nhập, bỏ trường kỹ thuật', () async {
    final api = ApiClient(
        deviceId: 'd', platform: 'ios', appVersion: 't', appId: 'a', appSecret: 's', baseUrl: 'https://x.test', loadSession: () async => null, saveSession: (_) async {},
        httpClient: MockClient((_) async => http.Response(
            jsonEncode({'success': false, 'code': 'VAL_INVALID_PARAMETERS', 'message': 'chung', 'errors': [{'field': 'password', 'reason': 'Quá dài.'}, {'field': 'device_id', 'reason': 'x'}]}), 422,
            headers: {'content-type': 'application/json; charset=utf-8'})));
    await expectLater(api.post('/auth/register', auth: false), throwsA(isA<ApiException>().having((e) => e.message, 'message', 'Mật khẩu: Quá dài.')));
  });

  test('ByteLimit: đếm byte UTF-8, không cắt giữa chữ, không cắt khi bộ gõ đang ghép', () {
    TextEditingValue v(String t, {TextRange composing = TextRange.empty}) => TextEditingValue(text: t, composing: composing);
    const f = ByteLimit(5);
    expect(f.formatEditUpdate(v(''), v('abcde')).text, 'abcde');
    expect(f.formatEditUpdate(v('abcde'), v('abcdef')).text, 'abcde');
    expect(f.formatEditUpdate(v(''), v('ệệ')).text, 'ệ');
    expect(f.formatEditUpdate(v('ệ'), v('ệệ', composing: const TextRange(start: 1, end: 2))).text, 'ệệ');
  });

  test('Ảnh bìa con dấu: nhận URL, bỏ media id thô', () {
    expect(MyStamp.fromJson({'slug': 'ha-noi', 'cover_photo_url': 'https://r2.test/a.jpg'}).coverUrl, 'https://r2.test/a.jpg');
    expect(StampDetail.fromApi({'trips': [{'trip_id': 't', 'cover_url': 'uuid'}]}).trips.single.coverUrl, null);
  });

  group('Làm mới phiên', () {
    Future<(Session?, List<Map>)> run(int status, Object body) async {
      Session? saved = Session(accessToken: 'old', refreshToken: 'r1', accessExpiresAt: DateTime.now().subtract(const Duration(hours: 1)));
      final sent = <Map>[];
      final api = ApiClient(
          deviceId: '', platform: 'ios', appVersion: 't', appId: 'a', appSecret: 's', baseUrl: 'https://x.test', loadSession: () async => saved, saveSession: (s) async => saved = s,
          httpClient: MockClient((r) async {
            if (!r.url.path.endsWith('/auth/refresh')) return http.Response('{"success":true,"data":{}}', 200);
            sent.add(jsonDecode(r.body) as Map);
            return http.Response(jsonEncode(body), status);
          }))
        ..deviceIdOf = () => Future.delayed(const Duration(milliseconds: 20), () => 'dev-12345678'); // máy đọc chậm
      try {
        await api.get('/me');
      } on ApiException catch (_) {}
      return (saved, sent);
    }

    test('mở app sau hơn 1 giờ: chờ đọc device_id rồi mới làm mới', () async {
      final (s, sent) = await run(200, {'success': true, 'data': {'access_token': 'new', 'refresh_token': 'r2', 'access_expires_in': 3600}});
      expect(sent.single, {'refresh_token': 'r1', 'device_id': 'dev-12345678'});
      expect(s!.refreshToken, 'r2');
    });
    test('server lỗi 500: giữ phiên', () async => expect((await run(500, {'success': false, 'code': 'SYS_INTERNAL_ERROR'})).$1?.refreshToken, 'r1'));
    test('phiên bị thu hồi: đăng xuất', () async => expect((await run(401, {'success': false, 'code': 'STAMPA_REFRESH_INVALID'})).$1, null));
  });

  test('Nơi đã đi trước đây: gửi đúng ngày đã chọn, không gắn chuyến', () async {
    final f = Fake({'POST /passport/stamps/claim': (_) => {'already_stamped': false}, 'GET /passport/stamps': (_) => {'items': []}});
    final c = await start(f);
    await c.read(myStampsProvider.notifier).claim('lam-dong', 'Lâm Đồng', visitedOn: DateTime(2019, 5, 20));
    await c.read(syncProvider.notifier).syncNow();
    final body = f.of('POST /passport/stamps/claim').single.body;
    expect(DateTime.parse(body['stamped_at']).toLocal(), DateTime(2019, 5, 20, 12));
    expect(body['method'], 'past_visit');
    expect(body.keys, isNot(anyElement(anyOf('trip_id', 'lat', 'lng', 'accuracy_m'))));
    expect((await store.claims('VN')).single.stampedAt, DateTime(2019, 5, 20, 12));
  });

  test('Hết 10 lượt thủ công / ngày: giữ dấu lại, chuyến đi vẫn được gửi', () async {
    for (final id in ['c1', 'c2', 'c3']) {
      await store.enqueue('CLAIM_STAMP', claim(id, 'lam-dong'));
    }
    await store.enqueue('START_TRIP', {'client_trip_id': 't1', 'started_at': '2026-12-01T00:00:00Z'});
    final f = Fake({'POST /passport/stamps/claim': (_) => {'_err': (429, 'STAMPA_MANUAL_CHECKIN_LIMIT')}, 'POST /trips': (_) => {'trip_id': 's1'}, 'POST /trips/start': (_) => {'trip_id': 's1'}});
    final c = await start(f);
    await c.read(syncProvider.notifier).syncNow();
    expect(f.of('POST /passport/stamps/claim').length, 1);
    expect([for (final q in await store.pending()) q.endpoint], ['CLAIM_STAMP', 'CLAIM_STAMP', 'CLAIM_STAMP']);
    expect(await store.kvGet('trip_map:t1'), 's1');
  });

  test('Dấu thủ công bị chặn vì tốc độ: không bị bỏ âm thầm', () async {
    await store.enqueue('CLAIM_STAMP', claim('c1', 'lam-dong'));
    final c = await start(Fake({'POST /passport/stamps/claim': (_) => {'_err': (403, 'STAMPA_LOCATION_SUSPICIOUS')}}));
    await c.read(syncProvider.notifier).syncNow();
    expect((await store.pending()).length, 1);
  });

  group('Sửa ngày / xoá con dấu', () {
    Map<String, Object?> list([String at = '2019-12-01T05:00:00Z']) => {'items': [{'slug': 'ca-mau', 'status': 'stamped', 'stamped_at': at, 'method': 'past_visit', 'frame': 'C'}]};

    test('sửa ngày: gửi PATCH stamped_at; trước khi đồng bộ vẫn hiện ngày mới', () async {
      final f = Fake({'GET /passport/stamps': (_) => list(), 'PATCH /passport/stamps': (_) => {'slug': 'ca-mau'}});
      final c = await start(f);
      await c.read(myStampsProvider.future);
      await c.read(myStampsProvider.notifier).setDate('ca-mau', DateTime(2018, 3, 4));
      c.invalidate(myStampsProvider);
      expect((await c.read(myStampsProvider.future)).single.stampedAt, DateTime(2018, 3, 4, 12));
      await c.read(syncProvider.notifier).syncNow();
      expect(DateTime.parse(f.of('PATCH /passport/stamps').single.body['stamped_at']).toLocal(), DateTime(2018, 3, 4, 12));
    });

    test('xoá: tham số ở query; không hiện lại trước khi đồng bộ; đóng lại được', () async {
      final f = Fake({'GET /passport/stamps': (_) => list(), 'DELETE /passport/stamps': (_) => {'deleted': true}, 'POST /passport/stamps/claim': (_) => {'already_stamped': false}});
      final c = await start(f);
      await c.read(myStampsProvider.future);
      final n = c.read(myStampsProvider.notifier);
      await n.remove('ca-mau');
      c.invalidate(myStampsProvider);
      expect(await c.read(myStampsProvider.future), isEmpty);
      expect((await c.read(myStampsProvider.notifier).claim('ca-mau', 'Cà Mau', visitedOn: DateTime(2020, 1, 1))).already, false);
      await c.read(syncProvider.notifier).syncNow();
      expect(f.of('DELETE /passport/stamps').single.query, {'country': 'VN', 'destination_slug': 'ca-mau'});
      expect([for (final x in f.calls) if (x.method != 'GET') x.method], ['DELETE', 'POST']);
    });

    test('dấu chưa gửi: sửa ngày thì gửi ngày mới, xoá thì không gửi nữa', () async {
      await store.enqueue('CLAIM_STAMP', claim('c1', 'lam-dong'));
      await store.enqueue('CLAIM_STAMP', claim('c2', 'ha-noi'));
      final f = Fake({'GET /passport/stamps': (_) => {'items': []}, 'POST /passport/stamps/claim': (_) => {}, 'PATCH /passport/stamps': (_) => {}, 'DELETE /passport/stamps': (_) => {'_err': (404, 'STAMPA_STAMP_NOT_FOUND')}});
      final c = await start(f);
      final n = c.read(myStampsProvider.notifier);
      await c.read(myStampsProvider.future);
      await n.setDate('lam-dong', DateTime(2017, 1, 2));
      await n.remove('ha-noi');
      await c.read(syncProvider.notifier).syncNow();
      final sent = f.of('POST /passport/stamps/claim').single.body;
      expect(sent['client_claim_id'], 'c1');
      expect(DateTime.parse(sent['stamped_at']).toLocal(), DateTime(2017, 1, 2, 12));
      expect(await store.pending(), isEmpty);
    });

    test('import-guest bỏ qua past_visit', () async {
      await store.enqueue('CLAIM_STAMP', {...claim('c1', 'lam-dong'), 'method': 'past_visit'});
      final f = Fake({});
      final c = await start(f);
      await c.read(syncProvider.notifier).importGuestData();
      expect(f.of('POST /me/import-guest'), isEmpty);
      expect((await store.pending()).length, 1);
    });
  });
}
