import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:http/http.dart' as http;

import '../../core/map/boundaries.dart';
import '../local/offline_store.dart';
import '../app_config.dart';
import '../models.dart';
import '../province_set.dart';
import '../repository.dart';
import 'api_client.dart';
import 'endpoints.dart';

/// Repository gọi api-center thật (63 endpoint). Nguyên tắc:
/// - Danh mục (dấu, vùng, loại địa điểm, cẩm nang, gói Pro): cache trên máy theo `catalog_version`
///   (gửi `?version=`, server trả `unchanged: true` nếu không đổi); lỗi / server chưa có dữ liệu → dùng bộ dấu đóng gói sẵn.
/// - Dữ liệu cá nhân & cộng đồng cần đăng nhập: khách (chưa đăng nhập) chỉ thấy dữ liệu trên máy,
///   màn cộng đồng báo "cần đăng nhập".
/// - Ảnh con dấu: `stamp_cdn_base + svg[frame][variant]` (R2, HTTP cache trên máy); lỗi → template đóng gói sẵn.
class ApiStampaRepository implements StampaRepository {
  ApiStampaRepository(this.api, this.store, this.bundled, {required this.signedIn, http.Client? cdn}) : _cdn = cdn ?? http.Client();

  final ApiClient api;
  final OfflineStore store;
  final MockStampaRepository bundled; // bộ dấu + toạ độ tỉnh đóng gói sẵn trong app
  final Future<bool> Function() signedIn;
  final http.Client _cdn;

  final _mem = <String, Object>{};
  final _placeCache = <String, Place>{};
  final _countryStamp = <String, Map<String, Map<String, String>>>{};

  static const _needLogin = 'AUTH_REQUIRED';
  static ApiException loginRequired([String what = 'nội dung này']) => ApiException(401, _needLogin, 'Đăng nhập để xem $what.');

  // ------------------------------------------------------------------ gọi theo mã API
  /// Gọi endpoint theo mã (dùng cho hàng đợi đồng bộ và các thao tác trực tiếp).
  @override
  Future<dynamic> send(String code, [Map<String, Object?>? payload]) {
    final e = stampaEndpoints[code];
    if (e == null) throw ApiException(0, 'UNKNOWN_ENDPOINT', 'Không có endpoint $code');
    return e.method == 'GET' || code == 'DELETE_STAMP' // server đọc tham số của DELETE_STAMP ở query
        ? api.send(e.method, e.path, query: payload, auth: e.auth)
        : api.send(e.method, e.path, body: payload ?? const {}, auth: e.auth);
  }

  Future<Json> _get(String code, [Map<String, Object?>? q]) async => (await send(code, q) as Map).cast<String, dynamic>();

  Future<void> _requireLogin([String what = 'nội dung này']) async {
    if (!await signedIn()) throw loginRequired(what);
  }

  // ------------------------------------------------------------------ cấu hình & danh mục
  /// GET_APP_CONFIG — gọi 1 lần khi mở app, lưu lại để dùng offline.
  @override
  Future<Json> appConfig() async {
    final m = _mem['config'];
    if (m != null) return m as Json;
    try {
      final d = await _get('GET_APP_CONFIG', {'platform': api.platform, 'app_version': api.appVersion});
      await store.kvSet('api:app_config', jsonEncode(d));
      return _mem['config'] = d;
    } on ApiException {
      final raw = await store.kvGet('api:app_config');
      if (raw != null && raw.isNotEmpty) return _mem['config'] = jsonDecode(raw) as Json;
      rethrow;
    }
  }

  /// GET_BOUNDARY_PACK — trả ngay bản đã lưu hoặc bản đóng sẵn; server có bản mới thì tải ngầm, dùng từ lần mở app sau.
  @override
  Future<BoundaryPack> boundaries() async {
    var pack = await bundled.boundaries();
    try {
      final raw = await store.kvGet('boundaries:VN');
      if (raw != null && raw.isNotEmpty) {
        final j = jsonDecode(raw) as Json;
        // Phiên bản đặt theo ngày. App mới cài có thể đóng sẵn bản mới hơn bản đã lưu.
        if ('${j['version']}'.compareTo(pack.version) > 0) {
          pack = BoundaryPack.parse(base64Decode(j['data']), version: '${j['version']}', provinceSet: provinceSetOf(j['province_set']));
        }
      }
    } catch (_) {} // bản lưu hỏng → bản đóng sẵn
    unawaited(refreshBoundaries(pack.version));
    return pack;
  }

  Future<void> refreshBoundaries(String have) async {
    try {
      final d = await _get('GET_BOUNDARY_PACK', {'country': 'VN', 'version': have});
      final version = '${d['boundaries_version'] ?? ''}';
      if (d['unchanged'] == true || version.compareTo(have) <= 0) return;
      final res = await _cdn.get(Uri.parse('${d['download_url']}')).timeout(const Duration(seconds: 30));
      if (res.statusCode != 200 || '${sha256.convert(res.bodyBytes)}' != d['sha256']) throw FormatException('HTTP ${res.statusCode} hoặc sai sha256');
      final set = provinceSetOf(d['province_set']);
      BoundaryPack.parse(res.bodyBytes, version: version, provinceSet: set); // chỉ lưu bản đọc được
      await store.kvSet('boundaries:VN', jsonEncode({'version': version, 'province_set': set, 'data': base64Encode(res.bodyBytes)}));
    } catch (e) {
      debugPrint('ranh giới tỉnh: $e'); // giữ bản đang dùng
    }
  }

  /// Gọi danh mục có cơ chế version: dữ liệu lưu ở kv `catalog:<key>`.
  Future<Json?> _versioned(String key, String code, Map<String, Object?> q) async {
    final raw = await store.kvGet('catalog:$key');
    final cached = raw == null || raw.isEmpty ? null : jsonDecode(raw) as Json;
    try {
      final d = await _get(code, {...q, if (cached?['catalog_version'] != null) 'version': cached!['catalog_version']});
      if (d['unchanged'] == true && cached != null) return cached;
      await store.kvSet('catalog:$key', jsonEncode(d));
      return d;
    } on ApiException {
      return cached; // lỗi mạng / server chưa có dữ liệu → bản đã lưu (có thể null)
    }
  }

  Future<String> _provinceSet() async {
    try {
      return AppConfig.fromJson(await appConfig()).provinceSet;
    } on ApiException {
      return defaultProvinceSet;
    }
  }

  @override
  Future<List<Destination>> destinations(String country) async {
    final set = country == 'VN' ? await _provinceSet() : defaultProvinceSet;
    final key = set == defaultProvinceSet ? 'dest:$country' : 'dest:$country:$set'; // mỗi bộ danh mục một bản lưu
    final m = _mem[key];
    if (m != null) return m as List<Destination>;
    final d = await _versioned(key, 'GET_DESTINATIONS', {'country': country});
    final list = [for (final x in (d?['destinations'] as List? ?? const [])) Destination.fromApi((x as Map).cast())];
    final packed = await _packed(country, set);
    if (list.isEmpty) return packed; // server chưa import danh mục
    final cs = d?['country']?['country_stamp'];
    if (cs is Map) _countryStamp[country] = Destination.svgMap(cs['svg']);
    // Giữ lại landmark của bộ đóng gói khi server để trống.
    final local = {for (final b in packed) b.slug: b};
    final merged = [
      for (final x in list)
        if (local[x.slug] case final b?)
          x.copyWith(
            landmarkVi: x.landmarkVi.isEmpty ? b.landmarkVi : null,
            landmarkEn: x.landmarkVi.isEmpty ? b.landmarkEn : null,
            mergedFrom: x.mergedFrom.isEmpty ? b.mergedFrom : null,
          )
        else
          x,
    ];
    _mem[key] = merged;
    return merged;
  }

  /// Danh mục đóng gói trong app, dùng khi server chưa có dữ liệu.
  Future<List<Destination>> _packed(String country, String set) async {
    if (set == defaultProvinceSet) return bundled.destinations(country);
    try {
      return await MockStampaRepository(provinceSet: set).destinations(country);
    } catch (_) {
      return bundled.destinations(country); // bộ mới hơn bản app này
    }
  }

  @override
  Future<List<CountryInfo>> countries() async {
    final local = await bundled.countries();
    final d = await _versioned('regions', 'GET_REGIONS_CATALOG', {});
    final byIso = {for (final c in local) c.iso: c};
    final out = <String, CountryInfo>{};
    for (final cont in (d?['continents'] as List? ?? const [])) {
      for (final sub in (cont['subregions'] as List? ?? const [])) {
        for (final c in (sub['countries'] as List? ?? const [])) {
          final iso = '${c['iso']}';
          out.putIfAbsent(
              iso,
              () => CountryInfo(
                  iso: iso,
                  name: '${c['name'] ?? byIso[iso]?.name ?? iso}',
                  native: '${c['native'] ?? byIso[iso]?.native ?? ''}',
                  region: byIso[iso]?.region ?? '${sub['code']}',
                  landmarkVi: byIso[iso]?.landmarkVi ?? ''));
        }
      }
    }
    return out.isEmpty ? local : out.values.toList();
  }

  /// Toạ độ chấm tỉnh cho bản đồ chấm — API không có centroid nên dùng dữ liệu đóng gói.
  @override
  Future<List<VnRegion>> vnRegions() => bundled.vnRegions();

  @override
  Future<List<PlaceType>> placeTypes() async {
    try {
      final d = await _get('GET_PLACE_TYPES');
      final l = [for (final t in (d['types'] as List? ?? const [])) PlaceType.fromJson((t as Map).cast())];
      return l.isEmpty ? await bundled.placeTypes() : l;
    } on ApiException {
      return bundled.placeTypes();
    }
  }

  @override
  Future<Guide> guide(String slug) async {
    final durations = <String, List<({int day, int distanceKm, List<({String part, List<String> items})> slots})>>{};
    var faq = <({String question, String answer})>[];
    final results = await Future.wait([
      for (final dur in const ['2d', '3-4d', '5d+'])
        _get('GET_DESTINATION_GUIDE', {'destination_slug': slug, 'country': 'VN', 'duration': dur}).then<Json?>((v) => v, onError: (_) => null),
    ]);
    for (final d in results.whereType<Json>()) {
      final days = _guideDays(d['itinerary']);
      if (days.isNotEmpty) durations['${d['duration']}'] = days;
      if (faq.isEmpty && d['faq'] is List) {
        faq = [for (final f in d['faq'] as List) if (f is Map) (question: '${f['question'] ?? f['q'] ?? ''}', answer: '${f['answer'] ?? f['a'] ?? ''}')];
      }
    }
    if (durations.isEmpty) throw ApiException(404, 'STAMPA_GUIDE_NOT_AVAILABLE', 'Cẩm nang cho điểm đến này đang được biên soạn.');
    return Guide(durations, faq);
  }

  static List<({int day, int distanceKm, List<({String part, List<String> items})> slots})> _guideDays(Object? v) {
    final days = v is Map ? (v['days'] ?? v['itinerary']) : v;
    if (days is! List) return const [];
    return [
      for (var i = 0; i < days.length; i++)
        if (days[i] is Map)
          (
            day: (days[i]['day'] as num?)?.toInt() ?? i + 1,
            distanceKm: (days[i]['distance_km'] as num?)?.toInt() ?? 0,
            slots: [
              for (final s in (days[i]['slots'] as List? ?? const []))
                if (s is Map) (part: '${s['part'] ?? s['time'] ?? ''}', items: [for (final it in (s['items'] as List? ?? const [])) '$it'])
            ],
          )
    ];
  }

  @override
  Future<({String headline, List<ProPlan> plans, List<List<String>> compare})> proPlans() async {
    try {
      final d = await _get('GET_PRO_PLANS');
      String cell(Object? v) => v is bool ? (v ? '✓' : '—') : '${v ?? '—'}';
      final plans = [for (final p in (d['plans'] as List? ?? const [])) ProPlan.fromApi((p as Map).cast())];
      if (plans.isEmpty) return await bundled.proPlans();
      return (
        headline: '${d['headline'] ?? 'Mở rộng cuốn hộ chiếu của bạn.'}',
        plans: plans,
        compare: [for (final r in (d['compare'] as List? ?? const [])) if (r is Map) [cell(r['feature']), cell(r['free']), cell(r['pro'])]],
      );
    } on ApiException {
      return bundled.proPlans();
    }
  }

  // ------------------------------------------------------------------ ảnh con dấu (R2)
  @override
  Future<StampSvg> stampSvg({required String country, required String slug, required String frame, required String variant}) async {
    try {
      final cfg = await appConfig();
      final base = '${cfg['stamp_cdn_base'] ?? ''}';
      if (base.isEmpty || base.contains('cdn.stampa.app')) throw StateError('CDN chưa cấu hình');
      String? rel;
      if (slug == '_country') {
        await destinations(country);
        final m = _countryStamp[country];
        rel = (m?[frame] ?? m?.values.firstOrNull)?[variant];
      } else {
        final d = (await destinations(country)).where((x) => x.slug == slug).firstOrNull;
        rel = d?.svg[frame]?[variant];
      }
      if (rel == null || rel.isEmpty) throw StateError('Chưa có SVG trên server');
      final url = stampUrl(base, rel);
      final key = 'svg-utf8:$url'; // khoá cũ `svg:` chứa bản sai dấu tiếng Việt
      final cached = await store.kvGet(key);
      if (cached != null && cached.isNotEmpty) return (svg: cached, template: false);
      final res = await _cdn.get(Uri.parse(ApiConfig.assetUrl(url))).timeout(const Duration(seconds: 15));
      // R2 trả `image/svg+xml` không kèm charset → `res.body` sẽ đọc theo latin1 và vỡ dấu.
      final svg = utf8.decode(res.bodyBytes);
      if (res.statusCode != 200 || !svg.contains('<svg')) throw StateError('HTTP ${res.statusCode}');
      await store.kvSet(key, svg);
      return (svg: svg, template: false);
    } catch (_) {
      return bundled.stampSvg(country: country, slug: slug, frame: frame, variant: variant);
    }
  }

  /// Nối `stamp_cdn_base` với đường dẫn SVG tương đối (`svg/<variant>/<ISO>/...`).
  /// Danh mục cache từ trước 24/12/2026 còn tiền tố `stampaapp/badges/` trùng với base → vẫn bỏ phần lặp.
  static String stampUrl(String base, String rel) {
    var b = base.endsWith('/') ? base : '$base/';
    var r = rel.startsWith('/') ? rel.substring(1) : rel;
    if (rel.startsWith('http')) return rel;
    final origin = Uri.parse(b);
    final prefix = origin.path.replaceFirst(RegExp(r'^/'), '');
    if (prefix.isNotEmpty && r.startsWith(prefix)) r = r.substring(prefix.length);
    return b + r;
  }

  // ------------------------------------------------------------------ hộ chiếu
  @override
  Future<PassportSummary> passportSummary({required bool world}) async {
    if (!await signedIn()) {
      // Khách: tính từ con dấu đóng trên máy.
      final cat = ProvinceCatalog(await _provinceSet(), await destinations('VN'));
      final total = world ? (await countries()).length : cat.destinations.length;
      final stamped = world ? 1 : {for (final c in await store.claims('VN')) cat.resolve(c.slug, c.provinceSet)}.length;
      return PassportSummary(
          stamped: stamped, total: total, percent: total == 0 ? 0 : stamped * 100 / total, distanceKm: 0, movingSeconds: 0, tripsCount: 0, landmarks: 0, likes: 0, extremeTouched: 0, extremeTotal: world ? 0 : 4);
    }
    return PassportSummary.fromJson(await _get('GET_PASSPORT_SUMMARY', world ? {'scope': 'world'} : {'scope': 'country', 'country': 'VN'}));
  }

  @override
  Future<List<MyStamp>> myStamps(String country) async {
    if (!await signedIn()) return const [];
    final d = await _get('LIST_MY_STAMPS', {'scope': 'country', 'country': country, 'status': 'stamped'});
    return [
      for (final i in (d['items'] as List? ?? const []))
        if (i['status'] == 'stamped' && !('${i['slug']}'.endsWith('-country'))) MyStamp.fromJson((i as Map).cast())
    ];
  }

  @override
  Future<Map<String, DateTime>> myCountryStamps() async {
    if (!await signedIn()) return {'VN': DateTime.now()};
    final d = await _get('LIST_MY_STAMPS', {'scope': 'world', 'status': 'stamped'});
    return {
      for (final i in (d['items'] as List? ?? const []))
        if ('${i['slug']}'.endsWith('-country')) '${i['slug']}'.split('-').first.toUpperCase(): DateTime.tryParse('${i['stamped_at']}')?.toLocal() ?? DateTime.now()
    };
  }

  @override
  Future<List<ExtremePoint>> extremePoints(String country) async {
    if (!await signedIn()) {
      return [
        for (final p in await bundled.extremePoints(country)) ExtremePoint(code: p.code, name: p.name, province: p.province, touched: false)
      ];
    }
    final d = await _get('GET_EXTREME_POINTS', {'country': country});
    return [for (final p in (d['points'] as List? ?? const [])) ExtremePoint.fromJson((p as Map).cast())];
  }

  @override
  Future<List<VisitedGroup>> visitedPlaces() async {
    if (!await signedIn()) return const [];
    final d = await _get('LIST_VISITED_PLACES', {'limit': 100});
    return [for (final g in (d['groups'] as List? ?? const [])) VisitedGroup.fromJson((g as Map).cast())];
  }

  @override
  Future<List<Badge>> badges() async {
    if (!await signedIn()) return const [];
    final d = await _get('LIST_BADGES');
    return [for (final b in (d['badges'] as List? ?? const [])) Badge.fromJson((b as Map).cast())];
  }

  // ------------------------------------------------------------------ hành trình
  @override
  Future<List<Trip>> myTrips() async {
    if (!await signedIn()) return const [];
    final d = await _get('LIST_MY_TRIPS', {'status': 'finished', 'limit': 50});
    return [for (final t in (d['items'] as List? ?? const [])) Trip.fromApi((t as Map).cast())];
  }

  @override
  Future<Trip> trip(String id) async {
    await _requireLogin('hành trình');
    final d = await _get('GET_TRIP_DETAIL', {'trip_id': id, 'detail': 'replay'});
    return Trip.fromApiDetail((d['trip'] as Map).cast());
  }

  @override
  Future<List<Comment>> comments(String tripId) async {
    await _requireLogin('bình luận');
    final d = await _get('LIST_TRIP_COMMENTS', {'trip_id': tripId, 'limit': 50});
    return [for (final c in (d['items'] as List? ?? const [])) Comment.fromApi((c as Map).cast())];
  }

  // ------------------------------------------------------------------ khám phá
  @override
  Future<DestinationPage> destinationPage(String slug) async {
    await _requireLogin('trang điểm đến');
    final (page, places) = DestinationPage.fromApi(await _get('GET_DESTINATION_PAGE', {'destination_slug': slug, 'country': 'VN'}));
    for (final p in places) {
      _placeCache[p.id] = p;
    }
    return page;
  }

  @override
  Future<Place> place(String id) async {
    await _requireLogin('địa điểm');
    final p = Place.fromApi(await _get('GET_PLACE_DETAIL', {'place_id': id}));
    _placeCache[id] = p;
    return p;
  }

  @override
  Future<List<Place>> places(List<String> ids) async => [for (final id in ids) _placeCache[id] ?? await place(id)];

  Future<Json> _exploreHome() async {
    final hit = _mem['explore'] as (DateTime, Json)?;
    if (hit != null && DateTime.now().difference(hit.$1).inSeconds < 60) return hit.$2;
    await _requireLogin('gợi ý khám phá');
    final d = await _get('GET_EXPLORE_HOME', {'scope': 'country', 'country': 'VN'});
    _mem['explore'] = (DateTime.now(), d);
    return d;
  }

  @override
  Future<List<FeedItem>> featuredTrips() async => [for (final t in ((await _exploreHome())['featured_trips'] as List? ?? const [])) FeedItem.fromApi((t as Map).cast())];

  @override
  Future<List<({String slug, String name, bool visited, int visitors, int seed})>> popularDestinations() async => [
        for (final d in ((await _exploreHome())['popular_destinations'] as List? ?? const []))
          (slug: '${d['slug']}', name: '${d['name']}', visited: d['visited_by_me'] == true, visitors: (d['visitors_count'] as num?)?.toInt() ?? 0, seed: seedOf('${d['slug']}'))
      ];

  /// SEARCH
  @override
  Future<SearchResult> search(String q) async {
    await _requireLogin('kết quả tìm kiếm');
    final d = await _get('SEARCH', {'q': q, 'limit': 10});
    return (
      destinations: [for (final x in (d['destinations'] as List? ?? const [])) (slug: '${x['slug']}', name: '${x['name']}', visited: x['visited_by_me'] == true)],
      places: [for (final x in (d['places'] as List? ?? const [])) (id: '${x['place_id']}', name: '${x['name']}', type: '${x['type']}', province: '${x['province'] ?? ''}')],
      users: [for (final x in (d['users'] as List? ?? const [])) (id: '${x['user_id']}', name: '${x['display_name'] ?? x['username'] ?? ''}', username: '${x['username'] ?? ''}')],
    );
  }

  // ------------------------------------------------------------------ cộng đồng & hồ sơ
  @override
  Future<List<FeedItem>> feed() async {
    await _requireLogin('bảng tin cộng đồng');
    final d = await _get('GET_COMMUNITY_FEED', {'limit': 30});
    return [for (final f in (d['items'] as List? ?? const [])) FeedItem.fromApi((f as Map).cast())];
  }

  @override
  Future<List<AppNotification>> notifications() async {
    await _requireLogin('thông báo');
    final d = await _get('LIST_NOTIFICATIONS', {'limit': 50});
    return [for (final n in (d['items'] as List? ?? const [])) AppNotification.fromApi((n as Map).cast())];
  }

  @override
  Future<Profile> me() async {
    await _requireLogin('hồ sơ');
    return Profile.fromApi(await _get('GET_MY_PROFILE'));
  }

  @override
  Future<Profile> publicProfile(String userId) async {
    await _requireLogin('hồ sơ');
    return Profile.fromApi(await _get('GET_PUBLIC_PROFILE', {'user_id': userId}));
  }

  @override
  Future<({List<FollowUser> items, String? next})> follows(String userId, {required bool followers, String? cursor}) async {
    await _requireLogin('danh sách theo dõi');
    final d = await _get('LIST_FOLLOWS', {'user_id': userId, 'type': followers ? 'followers' : 'following', 'limit': 30, 'cursor': cursor});
    return (items: [for (final u in (d['items'] as List? ?? const [])) FollowUser.fromApi((u as Map).cast())], next: d['next_cursor'] as String?);
  }

  /// null = server chưa có con dấu này (đang chờ đồng bộ) hoặc đang ở chế độ khách.
  @override
  Future<StampDetail?> stampDetail(String country, String slug) async {
    if (!await signedIn()) return null;
    try {
      return StampDetail.fromApi(await _get('GET_STAMP_DETAIL', {'destination_slug': slug, 'country': country}));
    } on ApiException catch (e) {
      if (e.code == 'STAMPA_STAMP_NOT_FOUND') return null;
      rethrow;
    }
  }

  @override
  Future<MapOverview> mapOverview() async {
    if (!await signedIn()) return const MapOverview();
    return MapOverview.fromApi(await _get('GET_MAP_OVERVIEW', {'bbox': '-180,-90,180,90'})); // minLng,minLat,maxLng,maxLat
  }
}
