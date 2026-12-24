import 'dart:async';
import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stampa/core/theme.dart';
import 'package:stampa/data/local/offline_store.dart';
import 'package:stampa/data/models.dart';
import 'package:stampa/data/providers.dart';
import 'package:stampa/data/repository.dart';
import 'package:stampa/features/activity/follows_screen.dart';
import 'package:stampa/features/activity/profile_screen.dart';
import 'package:stampa/features/map/trip_detail_screen.dart';
import 'package:stampa/widgets/common.dart';
import 'package:stampa/widgets/skeleton.dart';

/// Repository giả: ghi lại các mã API được gọi.
class Repo extends MockStampaRepository {
  Repo({this.mine = true});
  final bool mine;
  final sent = <(String, Map<String, Object?>?)>[];
  bool commentDeleted = false;

  @override
  Future<dynamic> send(String code, [Map<String, Object?>? payload]) async {
    sent.add((code, payload));
    if (code == 'DELETE_TRIP_COMMENT') commentDeleted = true;
    return {};
  }

  @override
  Future<List<Trip>> myTrips() async => const [];
  @override
  Future<Trip> trip(String id) async => Trip.fromApiDetail({
        'trip_id': id, 'title': 'Đà Lạt', 'visibility': 'public', 'is_mine': mine, 'started_at': '2026-12-01T01:00:00Z', 'ended_at': '2026-12-01T09:00:00Z',
        'stats': {'distance_km': 12.5, 'moving_seconds': 3600, 'photos': 2},
        'route': {'z14': [[11.9, 108.4], [11.95, 108.45]]},
        'days': [{'day': 1, 'date': '2026-12-01', 'distance_km': 12.5, 'places': [], 'photo_clusters': [{'lat': 11.9, 'lng': 108.4, 'photo_ids': ['p1', 'p2']}]}],
      });
  @override
  Future<List<Comment>> comments(String tripId) async => [if (!commentDeleted) Comment.fromApi({'comment_id': 'c1', 'text': 'Đẹp quá', 'is_mine': true, 'author': {'user_id': 'me', 'display_name': 'Tôi'}})];
  @override
  Future<Profile> publicProfile(String userId) async => Profile.fromApi({
        'user_id': userId, 'display_name': 'An', 'followers_count': 5, 'following_count': 2,
        'recent_trips': [{'trip_id': 't9', 'title': 'Hà Giang', 'days': 3, 'distance_km': 300}],
      });
}

Future<void> show(WidgetTester t, Repo repo, Widget home) async {
  t.view.physicalSize = const Size(1170, 6000);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => home),
    GoRoute(path: '/user/:id/follows', builder: (_, s) => FollowsScreen(userId: s.pathParameters['id']!, followers: s.uri.queryParameters['type'] != 'following')),
    GoRoute(path: '/:rest(.*)', builder: (_, s) => Scaffold(body: Text('ROUTE ${s.uri}'))),
  ]);
  await t.pumpWidget(ProviderScope(
    overrides: [
      useApiProvider.overrideWithValue(true),
      offlineStoreProvider.overrideWithValue(MemoryOfflineStore()),
      repoProvider.overrideWithValue(repo),
    ],
    child: MaterialApp.router(theme: AppTheme.dark(), routerConfig: router),
  ));
  await settle(t);
}

Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  // Font thật của app — font mặc định của môi trường test rộng hơn nhiều, gây báo tràn sai.
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    for (final f in manifest) {
      final l = FontLoader(f['family'] as String);
      for (final a in f['fonts'] as List) {
        l.addFont(rootBundle.load(a['asset'] as String));
      }
      await l.load();
    }
  });

  testWidgets('Chi tiết chuyến của mình: đổi quyền xem, đổi tên, xoá bình luận, xoá ảnh, xoá chuyến', (t) async {
    final repo = Repo();
    await show(t, repo, const TripDetailScreen(tripId: 'S1'));
    expect(find.text('Thêm ảnh vào chuyến'), findsOneWidget);

    await t.tap(find.text('Chỉ mình tôi').last);
    await settle(t);
    expect(repo.sent.last.$1, 'UPDATE_TRIP');
    expect(repo.sent.last.$2, {'trip_id': 'S1', 'visibility': 'private'});

    await t.tap(find.byTooltip('Tuỳ chọn chuyến đi'));
    await settle(t);
    await t.tap(find.text('Đổi tên'));
    await settle(t);
    await t.enterText(find.byType(TextField).last, 'Tên mới');
    await t.tap(find.text('Lưu'));
    await settle(t);
    expect(repo.sent.last.$2, {'trip_id': 'S1', 'title': 'Tên mới'});

    await t.tap(find.byTooltip('Xoá bình luận'));
    await settle(t);
    await t.tap(find.text('Xoá'));
    await settle(t);
    expect(repo.sent.last, isA<(String, Map<String, Object?>?)>().having((e) => e.$1, 'mã', 'DELETE_TRIP_COMMENT'));
    expect(find.text('Đẹp quá'), findsNothing);

    await t.longPress(find.bySemanticsLabel('Ảnh').first);
    await settle(t);
    await t.tap(find.text('Xoá'));
    await settle(t);
    expect(repo.sent.last.$1, 'DELETE_TRIP_PHOTO');

    await t.tap(find.byTooltip('Tuỳ chọn chuyến đi'));
    await settle(t);
    await t.tap(find.text('Xoá chuyến đi'));
    await settle(t);
    await t.tap(find.text('Xoá'));
    await settle(t);
    expect(repo.sent.last.$2, {'trip_id': 'S1', 'keep_stamps': true});
    expect(find.text('ROUTE /map'), findsOneWidget);
  });

  testWidgets('Chuyến của người khác: không có nút sửa, xoá, thêm ảnh, quyền xem', (t) async {
    await show(t, Repo(mine: false), const TripDetailScreen(tripId: 'S1'));
    expect(find.text('Đà Lạt'), findsOneWidget);
    for (final s in ['Thêm ảnh vào chuyến', 'Ai có thể xem?', 'Nhập ảnh cũ từ thư viện']) {
      expect(find.text(s), findsNothing);
    }
    expect(find.byTooltip('Tuỳ chọn chuyến đi'), findsNothing);
  });

  testWidgets('Hồ sơ người khác: chuyến thật từ server, mở danh sách theo dõi và theo dõi', (t) async {
    final repo = Repo();
    await show(t, repo, const ProfileScreen(userId: 'u1'));
    expect(find.text('Hà Giang'), findsOneWidget);
    expect(find.text('Một vài con dấu'), findsNothing);
    await t.tap(find.text('Người theo dõi'));
    await settle(t);
    expect(find.byType(FollowsScreen), findsOneWidget);
    await t.tap(find.widgetWithText(TextButton, 'Theo dõi').first);
    await settle(t);
    expect(repo.sent.last.$1, anyOf('FOLLOW_USER', 'UNFOLLOW_USER'));
  });

  testWidgets('Ảnh server: đang tải có skeleton, tải lỗi về ảnh giữ chỗ, không văng lỗi', (t) async {
    const u = 'https://r2.test/a.jpg?sig=1';
    final reply = Completer<http.Response>();
    CachedNetworkImageProvider.defaultCacheManager = CacheManager(Config('test',
        repo: NonStoringObjectProvider(), fileSystem: MemoryCacheSystem(), fileService: HttpFileService(httpClient: MockClient((_) => reply.future))));
    await t.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      home: const Column(children: [PhotoBox(seed: 1, url: u, width: 100, height: 100, label: 'Hồ'), Avatar(seed: 1, name: 'An', url: u)]),
    ));
    await t.pump();
    expect(find.byType(SkelBox), findsOneWidget);
    reply.complete(http.Response('expired', 403));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await settle(t);
    expect(t.takeException(), isNull);
    expect(find.byType(SkelBox), findsNothing);
    expect(find.text('Hồ'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    await t.pump(const Duration(seconds: 11)); // hẹn giờ dọn cache của flutter_cache_manager
  });
}
