import 'dart:convert';

import 'package:flutter/services.dart';

import 'models.dart';
import '../core/map/boundaries.dart';
import 'province_set.dart';

/// SVG con dấu: [template] = true nếu là template đóng gói (còn §INK§/§ACC§/§DATE§), false = SVG hoàn chỉnh từ R2.
typedef StampSvg = ({String svg, bool template});

typedef SearchResult = ({
  List<({String slug, String name, bool visited})> destinations,
  List<({String id, String name, String type, String province})> places,
  List<({String id, String name, String username})> users,
});

/// Hợp đồng dữ liệu của app.
/// - [ApiStampaRepository] (lib/data/api) gọi api-center thật khi build có `--dart-define-from-file=env/dev.json`.
/// - [MockStampaRepository] đọc assets/mock/*.json — bản demo / test, không cần mạng.
abstract class StampaRepository {
  /// Gọi một API theo mã (VD `LIKE_TRIP`) — dùng cho hàng đợi đồng bộ và thao tác trực tiếp.
  Future<dynamic> send(String code, [Map<String, Object?>? payload]);
  Future<List<Place>> places(List<String> ids);
  Future<StampSvg> stampSvg({required String country, required String slug, required String frame, required String variant});
  Future<SearchResult> search(String q);
  Future<Profile> publicProfile(String userId);
  Future<({List<FollowUser> items, String? next})> follows(String userId, {required bool followers, String? cursor});
  Future<StampDetail?> stampDetail(String country, String slug);
  Future<MapOverview> mapOverview();

  /// GET_APP_CONFIG (bản demo: cấu hình giả).
  Future<Json> appConfig();

  /// Ranh giới tỉnh Việt Nam (GET_BOUNDARY_PACK).
  Future<BoundaryPack> boundaries();
  Future<Profile> me();
  Future<PassportSummary> passportSummary({required bool world});
  Future<List<Destination>> destinations(String country);
  Future<List<CountryInfo>> countries();
  Future<List<VnRegion>> vnRegions();
  Future<List<MyStamp>> myStamps(String country);
  Future<Map<String, DateTime>> myCountryStamps();
  Future<List<ExtremePoint>> extremePoints(String country);
  Future<List<VisitedGroup>> visitedPlaces();
  Future<List<Badge>> badges();
  Future<List<PlaceType>> placeTypes();
  Future<List<Trip>> myTrips();
  Future<Trip> trip(String id);
  Future<List<Comment>> comments(String tripId);
  Future<DestinationPage> destinationPage(String slug);
  Future<Guide> guide(String slug);
  Future<Place> place(String id);
  Future<List<FeedItem>> feed();
  Future<List<FeedItem>> featuredTrips();
  Future<List<({String slug, String name, bool visited, int visitors, int seed})>> popularDestinations();
  Future<List<AppNotification>> notifications();
  Future<({String headline, List<ProPlan> plans, List<List<String>> compare})> proPlans();
}

class MockStampaRepository implements StampaRepository {
  /// [provinceSet]: giả lập server đổi bộ danh mục tỉnh. Xem thử bộ 34: `--dart-define=STAMPA_PROVINCE_SET=VN-34`.
  MockStampaRepository({this.provinceSet = const String.fromEnvironment('STAMPA_PROVINCE_SET', defaultValue: defaultProvinceSet)});
  final String provinceSet;

  @override
  Future<Json> appConfig() async => {
        'province_sets': {'VN': provinceSet},
      };

  @override
  Future<BoundaryPack> boundaries() async {
    final d = await rootBundle.load(BoundaryPack.bundledAsset);
    return BoundaryPack.parse(d.buffer.asUint8List(d.offsetInBytes, d.lengthInBytes), version: BoundaryPack.bundledVersion);
  }

  final _cache = <String, dynamic>{};

  Future<dynamic> _j(String path) async => _cache[path] ??= jsonDecode(await rootBundle.loadString(path));
  Future<Json> _m(String name) async => (await _j('assets/mock/$name.json')) as Json;
  Future<void> _lag() => Future.delayed(const Duration(milliseconds: 250)); // mô phỏng mạng

  @override
  Future<Profile> me() async => Profile.fromJson(await _m('me'));

  @override
  Future<PassportSummary> passportSummary({required bool world}) async {
    await _lag();
    final j = Map<String, dynamic>.from(await _m(world ? 'passport_summary_world' : 'passport_summary_VN'));
    if (!world) {
      // Số tỉnh đếm từ danh mục đang dùng, giống server.
      final cat = ProvinceCatalog(provinceSet, await destinations('VN'));
      final total = cat.destinations.length, stamped = cat.project(await myStamps('VN')).length;
      j['headline'] = {'stamped': stamped, 'total': total, 'percent': (stamped * 1000 / total).round() / 10};
    }
    return PassportSummary.fromJson(j);
  }

  @override
  Future<List<Destination>> destinations(String country) async {
    final idx = (await _j('assets/stamps/index.json')) as Json;
    final all = [for (final d in (idx['destinations'][country] as List? ?? const [])) Destination.fromJson(d)];
    if (country != 'VN' || provinceSet == defaultProvinceSet) return all;
    final base = {for (final d in all) d.slug: d};
    return [
      for (final x in (await _m('provinces_$provinceSet'))['destinations'] as List)
        if (base[x['slug']] case final d?) d.copyWith(name: x['name'], mergedFrom: [for (final m in x['merged_from'] as List) '$m']),
    ];
  }

  @override
  Future<List<CountryInfo>> countries() async {
    final idx = (await _j('assets/stamps/index.json')) as Json;
    return [for (final c in idx['countries'] as List) CountryInfo.fromJson(c)];
  }

  @override
  Future<List<VnRegion>> vnRegions() async {
    final j = await _m('vn_regions');
    return [
      for (final r in j['regions'] as List)
        VnRegion(r['code'], r['name'], [
          for (final p in r['provinces'] as List) ProvincePoint(p['slug'], r['code'], LatLng((p['lat'] as num).toDouble(), (p['lng'] as num).toDouble()))
        ])
    ];
  }

  @override
  Future<List<MyStamp>> myStamps(String country) async {
    if (country != 'VN') return const [];
    return [for (final s in (await _m('stamps_VN'))['items'] as List) MyStamp.fromJson(s)];
  }

  @override
  Future<Map<String, DateTime>> myCountryStamps() async =>
      {for (final s in (await _m('stamps_world'))['items'] as List) s['iso'] as String: DateTime.parse(s['stamped_at'])};

  @override
  Future<List<ExtremePoint>> extremePoints(String country) async =>
      [for (final p in (await _m('extreme_points_VN'))['points'] as List) ExtremePoint.fromJson(p)];

  @override
  Future<List<VisitedGroup>> visitedPlaces() async => [for (final g in (await _m('visited_places'))['groups'] as List) VisitedGroup.fromJson(g)];

  @override
  Future<List<Badge>> badges() async => [for (final b in (await _m('badges'))['badges'] as List) Badge.fromJson(b)];

  @override
  Future<List<PlaceType>> placeTypes() async => [for (final t in (await _m('place_types'))['types'] as List) PlaceType.fromJson(t)];

  @override
  Future<List<Trip>> myTrips() async {
    await _lag();
    return [for (final t in (await _m('trips'))['items'] as List) Trip.fromJson(t)];
  }

  @override
  Future<Trip> trip(String id) async => (await myTrips()).firstWhere((t) => t.id == id);

  @override
  Future<List<Comment>> comments(String tripId) async {
    if (tripId != 'trp_dalat') return const [];
    return [for (final c in (await _m('comments_trp_dalat'))['items'] as List) Comment.fromJson(c)];
  }

  @override
  Future<DestinationPage> destinationPage(String slug) async {
    final j = Map<String, dynamic>.from(await _m('destination_lam-dong'));
    if (slug != 'lam-dong') {
      // Mock: tỉnh chưa có nội dung cẩm nang → chỉ tên + trạng thái (đúng mô tả GET_DESTINATION_PAGE).
      final all = await destinations('VN');
      final known = ProvinceCatalog(provinceSet, all).resolve(slug, defaultProvinceSet);
      final d = all.firstWhere((e) => e.slug == known);
      final mine = (await myStamps('VN')).where((s) => s.slug == slug).firstOrNull;
      return DestinationPage(
          slug: slug, name: d.name, regionName: 'Việt Nam', heroSeed: slug.hashCode % 50, stamped: mine != null, stampedAt: mine?.stampedAt,
          seasonText: 'Cẩm nang cho nơi này đang được biên soạn.', placesCount: 0, myVisits: mine == null ? 0 : 1, typesCount: 0, placeIds: const []);
    }
    return DestinationPage.fromJson(j);
  }

  @override
  Future<Guide> guide(String slug) async => Guide.fromJson(await _m('guide_lam-dong'));

  @override
  Future<Place> place(String id) async {
    final all = ((await _m('places'))['places'] as List).cast<Json>();
    return Place.fromJson(all.firstWhere((p) => p['place_id'] == id, orElse: () => all.first));
  }

  @override
  Future<List<Place>> places(List<String> ids) async => [for (final id in ids) await place(id)];

  @override
  Future<List<FeedItem>> feed() async {
    await _lag();
    return [for (final f in (await _m('feed'))['items'] as List) FeedItem.fromJson(f)];
  }

  @override
  Future<List<FeedItem>> featuredTrips() => feed();

  @override
  Future<List<({String slug, String name, bool visited, int visitors, int seed})>> popularDestinations() async => [
        for (final d in (await _m('explore_home'))['popular_destinations'] as List)
          (slug: d['slug'] as String, name: d['name'] as String, visited: d['visited_by_me'] as bool, visitors: d['visitors_count'] as int, seed: d['seed'] as int)
      ];

  @override
  Future<List<AppNotification>> notifications() async =>
      [for (final n in (await _m('notifications'))['items'] as List) AppNotification.fromJson(n)];

  @override
  Future<({String headline, List<ProPlan> plans, List<List<String>> compare})> proPlans() async {
    final j = await _m('pro_plans');
    return (
      headline: j['headline'] as String,
      plans: [for (final p in j['plans'] as List) ProPlan.fromJson(p)],
      compare: [for (final r in j['compare'] as List) List<String>.from(r)]
    );
  }

  @override
  Future<StampSvg> stampSvg({required String country, required String slug, required String frame, required String variant}) async =>
      (svg: await stampSvgTemplate(country, slug, frame), template: true);

  @override
  Future<dynamic> send(String code, [Map<String, Object?>? payload]) => Future.delayed(const Duration(milliseconds: 150));

  @override
  Future<SearchResult> search(String q) async {
    final k = q.toLowerCase();
    final ds = await destinations('VN');
    return (
      destinations: [for (final d in ds) if (d.name.toLowerCase().contains(k) || d.slug.contains(k)) (slug: d.slug, name: d.name, visited: false)],
      places: <({String id, String name, String type, String province})>[],
      users: <({String id, String name, String username})>[],
    );
  }

  @override
  Future<Profile> publicProfile(String userId) => me();

  @override
  Future<({List<FollowUser> items, String? next})> follows(String userId, {required bool followers, String? cursor}) async {
    final seen = <String>{};
    return (
      items: [
        for (final f in await feed())
          if (seen.add(f.author)) FollowUser(userId: '${f.authorSeed}', name: f.author, username: '', isFollowing: !followers)
      ],
      next: null
    );
  }

  @override
  Future<StampDetail?> stampDetail(String country, String slug) async => null; // bản demo dùng dữ liệu sẵn có trên máy

  @override
  Future<MapOverview> mapOverview() async => const MapOverview();

  Future<String> stampSvgTemplate(String country, String slug, String frame) async {
    const fs = {'C': 'tron', 'R': 'chu-nhat', 'O': 'oval', 'G': 'bat-giac'};
    final path = slug == '_country' ? 'assets/stamps/countries/$country.svg' : 'assets/stamps/$country/$slug--${fs[frame]}.svg';
    return _cache[path] ??= await rootBundle.loadString(path);
  }
}
