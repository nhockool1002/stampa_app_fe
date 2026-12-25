// Nghiệm thu bản đồ (stamppaapp#9): các luồng dùng bản đồ, mã TC khớp docs/testcases/nghiem_thu_ban_do.md.
// Chạy ở chế độ không có mạng → bản đồ vẽ sẵn, để kiểm tra logic màn hình không phụ thuộc bản đồ gốc của nền tảng.
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stampa/core/theme.dart';
import 'package:stampa/data/local/offline_store.dart';
import 'package:stampa/data/providers.dart';
import 'package:stampa/data/repository.dart';
import 'package:stampa/features/explore/destination_screen.dart';
import 'package:stampa/features/map/map_screen.dart';
import 'package:stampa/features/map/replay_screen.dart';
import 'package:stampa/features/map/trip_detail_screen.dart';
import 'package:stampa/widgets/route_map.dart';
import 'package:stampa/widgets/stampa_map.dart';

late GoRouter _router;
final _repo = MockStampaRepository(); // dùng chung: dữ liệu mẫu được nạp sẵn một lần ở setUpAll

Future<ProviderContainer> _open(WidgetTester t, String path, {OfflineStore? store}) async {
  t.view.physicalSize = const Size(1170, 2532);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  _router = GoRouter(initialLocation: path, routes: [
    GoRoute(path: '/map', builder: (_, _) => const MapScreen()),
    GoRoute(path: '/trip/:id', builder: (_, s) => TripDetailScreen(tripId: s.pathParameters['id']!), routes: [
      GoRoute(path: 'replay', builder: (_, s) => ReplayScreen(tripId: s.pathParameters['id']!)),
    ]),
    GoRoute(path: '/destination/:slug', builder: (_, s) => DestinationScreen(slug: s.pathParameters['slug']!)),
    GoRoute(path: '/place/:id', builder: (_, s) => Scaffold(body: Text('place ${s.pathParameters['id']}'))),
  ]);
  final c = ProviderContainer(overrides: [
    offlineStoreProvider.overrideWithValue(store ?? MemoryOfflineStore()),
    repoProvider.overrideWithValue(_repo),
    mapHttpProvider.overrideWithValue(MockClient((_) async => throw http.ClientException('offline'))),
  ]);
  addTearDown(c.dispose);
  await t.pumpWidget(UncontrolledProviderScope(container: c, child: MaterialApp.router(theme: AppTheme.light(), routerConfig: _router)));
  await _settle(t);
  return c;
}

/// Không dùng pumpAndSettle: phát lại và ghi hành trình có hoạt cảnh chạy liên tục.
Future<void> _settle(WidgetTester t, [int n = 12]) async {
  for (var i = 0; i < n; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await t.pump(const Duration(milliseconds: 100));
  }
}

/// Nút lọc trên cùng (danh sách cuộn ngang), không phải tiêu đề trùng tên ở bảng dưới.
Finder _chip(String label) => find.descendant(of: find.byWidgetPredicate((w) => w is ListView && w.scrollDirection == Axis.horizontal), matching: find.text(label)).first;

StampaMap _map(WidgetTester t) => t.widget<StampaMap>(find.byType(StampaMap).last);
String get _path => _router.state.uri.path;

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // Font thật của app — font mặc định của môi trường test rộng hơn nhiều, gây báo tràn sai.
    for (final f in jsonDecode(await rootBundle.loadString('FontManifest.json')) as List) {
      final l = FontLoader(f['family'] as String);
      for (final a in f['fonts'] as List) {
        l.addFont(rootBundle.load(a['asset'] as String));
      }
      await l.load();
    }
    final page = await _repo.destinationPage('lam-dong');
    await Future.wait([_repo.myTrips(), _repo.destinations('VN'), _repo.vnRegions(), _repo.myStamps('VN'), _repo.mapOverview(), _repo.comments('trp_dalat'), _repo.places(page.placeIds), _repo.placeTypes(), _repo.me()]);
  });

  testWidgets('TC-501, 502: tất cả hành trình → lọc một chuyến → quay lại tất cả', (t) async {
    await _open(t, '/map');
    expect(_map(t).routes.where((r) => r.length > 1).length, 3);
    final all = _map(t).clusters.length;
    expect(all, greaterThan(1));
    await t.tap(_chip('Đà Lạt mùa dã quỳ'));
    await _settle(t);
    expect(_map(t).routes.length, 1);
    expect(_map(t).clusters.length, lessThan(all));
    await t.tap(_chip('Tất cả hành trình'));
    await _settle(t);
    expect(_map(t).clusters.length, all);
  });

  testWidgets('TC-503: bấm cụm ảnh mở đúng chuyến', (t) async {
    await _open(t, '/map');
    _map(t).onClusterTap!(0);
    await _settle(t);
    expect(find.byType(TripDetailScreen), findsOneWidget);
  });

  testWidgets('TC-504, 505: định vị bật/tắt; nút phát lại mở màn Phát lại', (t) async {
    await _open(t, '/map');
    expect(_map(t).follow, isNull);
    await t.tap(find.byTooltip('Định vị vị trí hiện tại'));
    await _settle(t);
    expect(_map(t).follow, isNotNull);
    expect(_map(t).current, isNotNull);
    await t.tap(find.byTooltip('Định vị vị trí hiện tại'));
    await _settle(t);
    expect(_map(t).follow, isNull);
    await t.tap(find.byTooltip('Phát lại hành trình'));
    await _settle(t);
    expect(find.byType(ReplayScreen), findsOneWidget);
  });

  testWidgets('TC-601 → 605: ghi hành trình, thêm ảnh, tạm dừng, tiếp tục, kết thúc', (t) async {
    final c = await _open(t, '/map');
    await t.tap(find.text('Ghi hành trình'));
    await _settle(t, 25);
    expect(c.read(trackingProvider).status, TrackingStatus.recording);
    expect(_map(t).follow, isNotNull);
    expect(_map(t).onClusterTap, isNull);
    final n = c.read(trackingProvider).points.length;
    await _settle(t, 30);
    expect(c.read(trackingProvider).points.length, greaterThan(n));
    expect(_map(t).routes.single.length, c.read(trackingProvider).points.length);

    await t.tap(find.textContaining('Chụp / Thêm ảnh'));
    await _settle(t);
    expect(_map(t).clusters.length, 1);

    await t.tap(find.text('Tạm dừng'));
    await _settle(t);
    final paused = c.read(trackingProvider).points.length;
    await _settle(t, 30);
    expect(c.read(trackingProvider).points.length, paused);
    await t.tap(find.text('Tiếp tục'));
    await _settle(t, 30);
    expect(c.read(trackingProvider).points.length, greaterThan(paused));

    await t.ensureVisible(find.text('Kết thúc chuyến đi'));
    await _settle(t, 5);
    await t.tap(find.text('Kết thúc chuyến đi'));
    await _settle(t);
    await t.tap(find.text('Tiếp tục ghi'));
    await _settle(t);
    expect(c.read(trackingProvider).status, TrackingStatus.recording);
    await t.tap(find.text('Kết thúc chuyến đi'));
    await _settle(t);
    await t.tap(find.text('Kết thúc'));
    await _settle(t);
    expect(c.read(trackingProvider).status, TrackingStatus.idle);
    await t.tap(find.text('Đóng'));
    await _settle(t);
    expect(_map(t).follow, isNull);
  });

  testWidgets('TC-606: app bị tắt khi đang ghi → mở lại thấy tuyến cũ, ở trạng thái tạm dừng', (t) async {
    final store = MemoryOfflineStore();
    final a = await _open(t, '/map', store: store);
    await t.tap(find.text('Ghi hành trình'));
    await _settle(t, 60);
    a.read(trackingProvider.notifier).pause();
    await _settle(t);
    final n = a.read(trackingProvider).points.length;
    await t.pumpWidget(const SizedBox());
    final b = await _open(t, '/map', store: store);
    expect(b.read(trackingProvider).status, TrackingStatus.paused);
    expect(b.read(trackingProvider).restored, isTrue);
    expect(_map(t).routes.single.length, n);
  });

  testWidgets('TC-701, 702, 703: thẻ bản đồ trong chuyến đi → mở toàn màn hình → đóng', (t) async {
    await _open(t, '/trip/trp_dalat');
    expect(_map(t).interactive, isFalse);
    expect(_map(t).routes.single.length, greaterThan(1));
    await t.tap(find.byType(StampaMap));
    await _settle(t);
    expect(_map(t).interactive, isTrue);
    expect(find.byTooltip('Đóng bản đồ'), findsOneWidget);
    expect(find.text('Tải lại bản đồ'), findsOneWidget);
    await t.tap(find.byTooltip('Đóng bản đồ'));
    await _settle(t);
    expect(find.byTooltip('Đóng bản đồ'), findsNothing);
  });

  testWidgets('TC-801 → 805: phát lại tự chạy, tạm dừng, tua, tốc độ, tỷ lệ khung, đóng', (t) async {
    await _open(t, '/trip/trp_dalat/replay');
    final a = _map(t).progress;
    await _settle(t, 5);
    expect(_map(t).progress, greaterThan(a));
    expect(_map(t).smoothFollow, isTrue);
    await t.tap(find.byTooltip('Tạm dừng'));
    await _settle(t, 3);
    final p = _map(t).progress;
    await _settle(t, 5);
    expect(_map(t).progress, p);
    t.widget<Slider>(find.byType(Slider)).onChanged!(.5);
    await _settle(t, 3);
    expect(_map(t).progress, .5);
    expect(_map(t).follow, isNotNull);
    await t.tap(find.text('2×'));
    await t.tap(find.text('1:1 Vuông'));
    await _settle(t, 5);
    final box = t.getSize(find.byType(StampaMap).last);
    expect((box.width - box.height).abs(), lessThan(1));
    t.widget<Slider>(find.byType(Slider)).onChanged!(1);
    await _settle(t, 3);
    expect(_map(t).follow, isNull); // cuối tuyến: thấy toàn tuyến
    await t.tap(find.byTooltip('Phát'));
    await _settle(t, 3);
    expect(_map(t).progress, lessThan(.5)); // phát lại từ đầu
    await t.tap(find.byTooltip('Đóng'));
    await _settle(t);
    expect(find.byType(ReplayScreen), findsNothing);
  });

  testWidgets('TC-901, 902: trang tỉnh có địa điểm → bấm điểm trên bản đồ mở địa điểm', (t) async {
    await _open(t, '/destination/lam-dong');
    await t.scrollUntilVisible(find.byType(StampaMap), 300, scrollable: find.byType(Scrollable).first);
    await _settle(t);
    expect(_map(t).focus, isNotNull);
    expect(_map(t).clusters, isNotEmpty);
    _map(t).onClusterTap!(0);
    await _settle(t);
    expect(_path, startsWith('/place/'));
  });

  testWidgets('TC-903: trang tỉnh chưa có cẩm nang vẫn hiện bản đồ đúng vùng', (t) async {
    await _open(t, '/destination/ca-mau');
    expect(_map(t).clusters, isEmpty);
    expect(_map(t).focus!.pos.lat, closeTo(9.18, .5));
    expect(find.byType(RouteMap), findsWidgets);
  });
}
