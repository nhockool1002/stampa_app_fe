import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform, debugPrint;

import '../core/map/boundaries.dart';
import '../core/tokens.dart';
import 'api/api_client.dart';
import 'api/api_repository.dart';
import 'api/session_store.dart';
import 'local/database.dart';
import 'local/offline_store.dart';
import 'models.dart';
import 'media/media_upload.dart';
import 'media/photo_prep.dart';
import 'app_config.dart';
import 'province_set.dart';
import 'repository.dart';
import '../core/map/map_style_loader.dart';
import 'trip_actions.dart';

/// Phiên bản app gửi kèm header X-App-Version (đồng bộ với pubspec).
const appVersion = '0.3.0';
String get apiPlatform => defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';

/// true khi build có cấu hình api-center (`--dart-define-from-file=env/dev.json`).
final useApiProvider = Provider<bool>((ref) => ApiConfig.configured);

final sessionStoreProvider = Provider<SessionStore>((ref) => SessionStore(ref.watch(offlineStoreProvider)));

/// device_id cố định cho máy (dùng cho refresh token, push, rate-limit).
final deviceIdProvider = FutureProvider<String>((ref) async {
  final kv = ref.watch(offlineStoreProvider);
  final v = await kv.kvGet('device_id');
  if (v != null && v.isNotEmpty) return v;
  final id = newClientId();
  await kv.kvSet('device_id', id);
  return id;
});

final apiClientProvider = Provider<ApiClient>((ref) {
  final sessions = ref.watch(sessionStoreProvider);
  final c = ApiClient(
    deviceId: '',
    platform: apiPlatform,
    appVersion: appVersion,
    loadSession: sessions.load,
    saveSession: sessions.save,
  );
  c.deviceIdOf = () => ref.read(deviceIdProvider.future);
  c.onSessionExpired = () => ref.invalidate(authProvider);
  return c;
});

/// Nguồn dữ liệu: API thật khi có cấu hình, ngược lại dữ liệu mẫu đóng gói.
final repoProvider = Provider<StampaRepository>((ref) {
  final bundled = MockStampaRepository();
  if (!ref.watch(useApiProvider)) return bundled;
  final sessions = ref.watch(sessionStoreProvider);
  ref.watch(authProvider.select((a) => a.value?.signedIn)); // đăng nhập/đăng xuất → tạo lại repo, mọi màn tải lại
  return ApiStampaRepository(ref.watch(apiClientProvider), ref.watch(offlineStoreProvider), bundled, signedIn: () async => await sessions.load() != null);
});

// ---------- Đăng nhập ----------
class AuthState {
  const AuthState({this.signedIn = false, this.user});
  final bool signedIn;
  final Map<String, dynamic>? user;
}

class AuthNotifier extends AsyncNotifier<AuthState> {
  @override
  Future<AuthState> build() async {
    if (!ref.read(useApiProvider)) return const AuthState(signedIn: true); // bản demo: coi như đã đăng nhập
    final s = await ref.read(sessionStoreProvider).load();
    final raw = await ref.read(offlineStoreProvider).kvGet('auth_user');
    return AuthState(signedIn: s != null, user: s == null || raw == null || raw.isEmpty ? null : jsonDecode(raw) as Map<String, dynamic>);
  }

  ApiClient get _api => ref.read(apiClientProvider);
  Future<String> get _device => ref.read(deviceIdProvider.future);

  /// AUTH_REGISTER — tạo tài khoản thường, server trả token luôn.
  Future<bool> register({required String username, required String email, required String password}) =>
      _login('/auth/register', {'username': username.trim().toLowerCase(), 'email': email.trim(), 'password': password});

  /// AUTH_LOGIN_PASSWORD — [login] là tên người dùng hoặc email.
  Future<bool> loginPassword(String login, String password) => _login('/auth/login', {'login': login.trim(), 'password': password});

  /// AUTH_EMAIL_REQUEST_OTP — trả về số giây phải chờ trước khi gửi lại.
  Future<int> requestOtp(String email) async {
    final d = await _api.post('/auth/email/otp', auth: false, body: {'email': email.trim(), 'locale': 'vi', 'device_id': await _device}) as Map;
    return (d['resend_after'] as num?)?.toInt() ?? 60;
  }

  /// AUTH_EMAIL_VERIFY_OTP
  Future<bool> verifyOtp(String email, String otp) => _login('/auth/email/verify', {'email': email.trim(), 'otp': otp.trim()});

  /// AUTH_LOGIN_GOOGLE (id_token từ Google Sign-In) / AUTH_LOGIN_APPLE (identity_token từ Sign in with Apple).
  Future<bool> loginGoogle(String idToken) => _login('/auth/google', {'id_token': idToken});
  Future<bool> loginApple(String identityToken, {String? fullName}) => _login('/auth/apple', {'identity_token': identityToken, 'full_name': ?fullName});

  Future<bool> _login(String path, Map<String, Object?> body) async {
    final d = await _api.post(path, auth: false, body: {...body, 'device_id': await _device, 'platform': apiPlatform, 'app_version': appVersion, 'locale': 'vi'}) as Map<String, dynamic>;
    await ref.read(sessionStoreProvider).save(Session.fromAuthData(d));
    final user = (d['user'] as Map?)?.cast<String, dynamic>();
    await ref.read(offlineStoreProvider).kvSet('auth_user', user == null ? '' : jsonEncode(user));
    state = AsyncData(AuthState(signedIn: true, user: user));
    await ref.read(syncProvider.notifier).importGuestData();
    unawaited(ref.read(syncProvider.notifier).syncNow()); // đẩy dữ liệu ghi khi chưa đăng nhập lên tài khoản
    return d['is_new_user'] == true;
  }

  /// AUTH_LOGOUT — thu hồi refresh token của máy này; xoá phiên kể cả khi mất mạng.
  Future<void> logout() async {
    try {
      await _api.post('/auth/logout', body: {'device_id': await _device});
    } on ApiException catch (e) {
      debugPrint('logout: $e');
    }
    await ref.read(sessionStoreProvider).save(null);
    final store = ref.read(offlineStoreProvider);
    await store.kvSet('auth_user', '');
    // Lệnh xoá / sửa dấu chưa gửi là của tài khoản này — không để áp vào tài khoản đăng nhập sau.
    for (final q in await store.pending(limit: 100000)) {
      if (q.endpoint == 'DELETE_STAMP' || q.endpoint == 'UPDATE_STAMP_STYLE') await store.markSynced(q.id);
    }
    await clearImageCache();
    state = const AsyncData(AuthState());
  }

  /// DELETE_ACCOUNT — xoá sau 30 ngày; đăng xuất ngay.
  Future<DateTime?> deleteAccount(String confirmText) async {
    final d = await ref.read(repoProvider).send('DELETE_ACCOUNT', {'confirm_text': confirmText}) as Map?;
    await ref.read(sessionStoreProvider).save(null);
    await clearImageCache();
    state = const AsyncData(AuthState());
    return DateTime.tryParse('${d?['delete_after']}');
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

/// Lưu trữ trên máy (SQLite/drift). Web preview dùng bản trong bộ nhớ.
final offlineStoreProvider = Provider<OfflineStore>((ref) {
  if (kIsWeb) return MemoryOfflineStore();
  final db = AppDatabase();
  ref.onDispose(db.close);
  return DriftOfflineStore(db);
});

String newClientId() {
  final r = Random.secure();
  String h(int n) => List.generate(n, (_) => r.nextInt(16).toRadixString(16)).join();
  return '${h(8)}-${h(4)}-4${h(3)}-${(8 + r.nextInt(4)).toRadixString(16)}${h(3)}-${h(12)}';
}

// ---------- Giao diện ----------
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    ref.read(offlineStoreProvider).kvGet('theme_mode').then((v) {
      final m = ThemeMode.values.where((e) => e.name == v).firstOrNull;
      if (m != null && m != state) state = m;
    });
    return ThemeMode.dark; // Night Atlas mặc định
  }

  void set(ThemeMode m) {
    state = m;
    ref.read(offlineStoreProvider).kvSet('theme_mode', m.name);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

/// Phạm vi Hộ chiếu: false = Việt Nam, true = Thế giới.
class WorldScopeNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool v) => state = v;
}

final worldScopeProvider = NotifierProvider<WorldScopeNotifier, bool>(WorldScopeNotifier.new);

// ---------- Dữ liệu (mock) ----------
final meProvider = FutureProvider((ref) => ref.watch(repoProvider).me());
final passportSummaryProvider = FutureProvider.family<PassportSummary, bool>((ref, world) => ref.watch(repoProvider).passportSummary(world: world));
final destinationsProvider = FutureProvider.family<List<Destination>, String>((ref, c) => ref.watch(repoProvider).destinations(c));
final countriesProvider = FutureProvider((ref) => ref.watch(repoProvider).countries());
/// Vùng → tỉnh của bộ danh mục đang dùng; toạ độ tâm lấy của server nếu có, chưa có thì dùng bản đóng gói.
final vnRegionsProvider = FutureProvider<List<VnRegion>>((ref) async {
  final repo = ref.watch(repoProvider);
  final own = {for (final d in await ref.watch(destinationsProvider('VN').future)) d.slug: d};
  return [
    for (final r in await repo.vnRegions())
      VnRegion(r.code, r.name, [
        for (final p in r.provinces)
          if (own[p.slug] case final d?) ProvincePoint(p.slug, p.region, d.center ?? p.pos),
      ]),
  ];
});

/// GET_APP_CONFIG; lỗi mạng thì dùng mặc định, không chặn màn hình nào.
final appConfigProvider = FutureProvider<AppConfig>((ref) async {
  try {
    return AppConfig.fromJson(await ref.watch(repoProvider).appConfig());
  } catch (_) {
    return const AppConfig();
  }
});

/// Danh mục tỉnh Việt Nam đang dùng (63 hoặc 34 — do server quyết định).
final provinceCatalogProvider = FutureProvider<ProvinceCatalog>(
    (ref) async => ProvinceCatalog((await ref.watch(appConfigProvider.future)).provinceSet, await ref.watch(destinationsProvider('VN').future)));

/// Vùng hiển thị của một tỉnh trên bản đồ; null = chưa biết, hiện toàn Việt Nam.
final provinceFocusProvider = FutureProvider.family<({LatLng pos, double radiusKm})?, String>((ref, slug) async {
  final d = (await ref.watch(destinationsProvider('VN').future)).where((d) => d.slug == slug).firstOrNull;
  final p = d?.center ?? (await ref.watch(vnRegionsProvider.future)).expand((r) => r.provinces).where((p) => p.slug == slug).firstOrNull?.pos;
  return p == null ? null : (pos: p, radiusKm: d?.radiusKm ?? 45);
});

final mapHttpProvider = Provider<http.Client>((ref) {
  final c = http.Client();
  ref.onDispose(c.close);
  return c;
});

final boundariesProvider = FutureProvider<BoundaryPack>((ref) => ref.watch(repoProvider).boundaries());

/// Tỉnh đã có con dấu, tô theo màu vùng như bản đồ ở Hộ chiếu. Gói ranh giới của bộ danh mục khác thì không tô.
final visitedAreasProvider = FutureProvider<List<MapArea>>((ref) async {
  final stamped = {for (final s in await ref.watch(myStampsProvider.future)) s.slug};
  if (stamped.isEmpty) return const [];
  final pack = await ref.watch(boundariesProvider.future);
  if (pack.provinceSet != (await ref.watch(provinceCatalogProvider.future)).set) return const [];
  return [
    for (final r in await ref.watch(vnRegionsProvider.future))
      if ([for (final p in r.provinces) if (stamped.contains(p.slug)) ...?pack.shapes[p.slug]] case final shapes when shapes.isNotEmpty)
        (color: RegionColors.forVnRegion(r.code), shapes: shapes),
  ];
});

/// Bản đồ chờ GET_APP_CONFIG tối đa chừng này.
const mapConfigWait = Duration(seconds: 4);

/// Cấu hình server trả ở lần mở app trước (ApiStampaRepository lưu lại).
Future<AppConfig> savedAppConfig(OfflineStore store) async {
  try {
    final raw = await store.kvGet('api:app_config');
    if (raw != null && raw.isNotEmpty) return AppConfig.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  } catch (_) {} // bản lưu hỏng → mặc định
  return const AppConfig();
}

/// Style bản đồ sáng / tối đã chuẩn hoá (nhãn Hoàng Sa, Trường Sa). null = không tải được → dùng bản đồ vẽ sẵn.
final mapStyleProvider = FutureProvider.family<String?, bool>((ref, dark) async {
  final store = ref.watch(offlineStoreProvider);
  // API treo thì không bắt bản đồ chờ theo: dùng cấu hình đã lưu lần trước, chưa có thì dùng mặc định.
  final cfg = await ref.watch(appConfigProvider.future).timeout(mapConfigWait, onTimeout: () => savedAppConfig(store));
  return loadMapStyle(ref.watch(mapHttpProvider), store, cfg.stylesFor(dark: dark), dark: dark);
});
final myCountryStampsProvider = FutureProvider((ref) => ref.watch(repoProvider).myCountryStamps());
final extremePointsProvider = FutureProvider.family<List<ExtremePoint>, String>((ref, c) => ref.watch(repoProvider).extremePoints(c));
final visitedPlacesProvider = FutureProvider((ref) => ref.watch(repoProvider).visitedPlaces());
final badgesProvider = FutureProvider((ref) => ref.watch(repoProvider).badges());
final placeTypesProvider = FutureProvider((ref) => ref.watch(repoProvider).placeTypes());
final myTripsProvider = FutureProvider<List<Trip>>((ref) async {
  final store = ref.watch(offlineStoreProvider);
  final local = await store.finishedTrips();
  final server = await ref.watch(repoProvider).myTrips();
  // Chuyến ghi trên máy đã đồng bộ thì server có bản trùng (trip_id do server cấp) → chỉ giữ bản trên máy.
  final synced = <String>{for (final l in local) (await store.kvGet('trip_map:${l.trip.id}')) ?? ''};
  final mine = <Trip>[];
  for (final l in local) {
    final raw = await store.kvGet('trip_meta:${l.trip.id}');
    mine.add(await withLocalPhotos(store, _tripFromLocal(l.trip, l.points, raw == null || raw.isEmpty ? const {} : jsonDecode(raw) as Map)));
  }
  return [...mine, ...server.where((t) => !synced.contains(t.id))];
});

/// Chuyển chuyến ghi trên máy (SQLite) sang model Trip để các màn hình dùng chung.
Trip _tripFromLocal(LocalTrip t, List<TrackPoint> pts, Map meta) {
  final route = [for (final p in pts) LatLng(p.lat, p.lng)];
  final end = t.endedAt ?? t.startedAt;
  final days = <DateTime, List<TrackPoint>>{};
  for (final p in pts) {
    days.putIfAbsent(DateTime(p.t.year, p.t.month, p.t.day), () => []).add(p);
  }
  if (days.isEmpty) days[DateTime(t.startedAt.year, t.startedAt.month, t.startedAt.day)] = [];
  final keys = days.keys.toList()..sort();
  return Trip(
    id: t.id,
    title: '${meta['title'] ?? t.title}',
    visibility: '${meta['visibility'] ?? 'private'}',
    isLocal: true,
    startedAt: t.startedAt,
    endedAt: end,
    days: keys.length,
    distanceKm: t.distanceM / 1000,
    movingSeconds: t.movingSeconds,
    stamps: const [],
    likes: 0,
    comments: 0,
    route: route,
    dayDetails: [
      for (var i = 0; i < keys.length; i++) TripDay(i + 1, keys[i], t.distanceM / 1000 / keys.length, const [], const []),
    ],
    photosCount: t.photos,
    coverSeed: t.id.hashCode % 50,
  );
}
final tripProvider = FutureProvider.family<Trip, String>((ref, id) async {
  final hit = (await ref.watch(myTripsProvider.future)).where((t) => t.id == id).firstOrNull;
  if (hit != null && (hit.dayDetails.isNotEmpty || !ref.watch(useApiProvider))) return hit;
  return withLocalPhotos(ref.watch(offlineStoreProvider), await ref.watch(repoProvider).trip(id)); // GET_TRIP_DETAIL (chuyến của mình hoặc từ bảng tin)
});
final commentsProvider = FutureProvider.family<List<Comment>, String>((ref, id) async {
  final sid = await serverTripId(ref.watch(offlineStoreProvider), id);
  return sid == null ? const [] : ref.watch(repoProvider).comments(sid); // chuyến chưa đồng bộ thì chưa có bình luận
});
/// GET_MAP_OVERVIEW — bỏ các chuyến đã có bản ghi trên máy (cùng chuyến, khác id) để không vẽ trùng.
final mapOverviewProvider = FutureProvider<MapOverview>((ref) async {
  final store = ref.watch(offlineStoreProvider);
  final o = await ref.watch(repoProvider).mapOverview();
  final dup = <String>{for (final l in await store.finishedTrips()) (await store.kvGet('trip_map:${l.trip.id}')) ?? ''};
  return MapOverview(
    routes: {for (final e in o.routes.entries) if (!dup.contains(e.key)) e.key: e.value},
    clusters: [for (final c in o.clusters) if (!dup.contains(c.tripId)) c],
  );
});
final stampDetailProvider = FutureProvider.autoDispose.family<StampDetail?, String>((ref, slug) => ref.watch(repoProvider).stampDetail('VN', slug));
final destinationPageProvider = FutureProvider.family<DestinationPage, String>((ref, s) => ref.watch(repoProvider).destinationPage(s));
final guideProvider = FutureProvider.family<Guide, String>((ref, s) => ref.watch(repoProvider).guide(s));
final placeProvider = FutureProvider.family<Place, String>((ref, id) => ref.watch(repoProvider).place(id));
final placesProvider = FutureProvider.family<List<Place>, String>((ref, slug) async {
  final page = await ref.watch(destinationPageProvider(slug).future);
  return ref.watch(repoProvider).places(page.placeIds);
});
final featuredTripsProvider = FutureProvider((ref) => ref.watch(repoProvider).featuredTrips());
final popularDestinationsProvider = FutureProvider((ref) => ref.watch(repoProvider).popularDestinations());
final notificationsProvider = FutureProvider((ref) => ref.watch(repoProvider).notifications());
final proPlansProvider = FutureProvider((ref) => ref.watch(repoProvider).proPlans());
final stampSvgProvider = FutureProvider.family<StampSvg, ({String country, String slug, String frame, String variant})>(
    (ref, k) => ref.watch(repoProvider).stampSvg(country: k.country, slug: k.slug, frame: k.frame, variant: k.variant));
final searchProvider = FutureProvider.family<SearchResult, String>((ref, q) => ref.watch(repoProvider).search(q));
final publicProfileProvider = FutureProvider.family<Profile, String>((ref, id) => ref.watch(repoProvider).publicProfile(id));

typedef _StampKey = (String slug, String set);

/// Con dấu của user = dữ liệu server (mock) + con dấu đóng trên máy (SQLite), khuôn user chọn lưu tại máy.
class MyStampsNotifier extends AsyncNotifier<List<MyStamp>> {
  OfflineStore get _store => ref.read(offlineStoreProvider);

  /// Dữ liệu gốc: server + SQLite, mỗi dấu giữ nguyên slug và bộ danh mục lúc đóng.
  @override
  Future<List<MyStamp>> build() async {
    final catalog = await ref.watch(provinceCatalogProvider.future);
    final server = [...await ref.watch(repoProvider).myStamps('VN')];
    final local = await _store.claims('VN');
    final frames = <_StampKey, String>{for (final c in local) (c.slug, c.provinceSet): c.frame};
    for (final s in server) {
      final f = await _store.kvGet(_frameKey(s.slug, s.provinceSet));
      if (f != null && f.isNotEmpty) frames[_key(s)] = f;
    }
    // Xoá / sửa ngày chưa kịp đồng bộ: server còn dữ liệu cũ → ưu tiên thay đổi trên máy.
    final deleted = <_StampKey>{};
    final dates = <_StampKey, DateTime>{};
    for (final (:q, :p) in await _pendingFor()) {
      final k = ('${p['destination_slug']}', provinceSetOf(p['province_set']));
      if (q.endpoint == 'DELETE_STAMP') {
        deleted.add(k);
        dates.remove(k);
      } else if (q.endpoint == 'UPDATE_STAMP_STYLE' && p['stamped_at'] != null) {
        dates[k] = DateTime.parse('${p['stamped_at']}').toLocal();
      }
    }
    server.removeWhere((s) => deleted.contains(_key(s)));
    final have = {for (final s in server) _key(s)};
    return catalog.project([
      for (final s in server) s.copyWith(frame: frames[_key(s)], stampedAt: dates[_key(s)]),
      for (final c in local)
        if (!have.contains((c.slug, c.provinceSet)))
          MyStamp(slug: c.slug, stampedAt: c.stampedAt, method: c.method, frame: c.frame, tripsCount: c.tripId == null ? 0 : 1, provinceSet: c.provinceSet),
    ]);
  }

  static _StampKey _key(MyStamp s) => (s.slug, s.provinceSet);
  static String _frameKey(String slug, String set) => set == defaultProvinceSet ? 'frame:VN:$slug' : 'frame:VN:$set:$slug';

  /// Mã bộ chỉ gửi kèm khi khác mặc định (thống nhất với backend: không có = VN-63).
  static Map<String, Object?> _ident(MyStamp s) => _identOf(s.slug, s.provinceSet);
  static Map<String, Object?> _identOf(String slug, String set) => {'destination_slug': slug, 'country': 'VN', if (set != defaultProvinceSet) 'province_set': set};

  /// Sửa trên các dấu gốc rồi gộp lại theo danh mục.
  Future<void> _edit(MyStamp? Function(MyStamp raw) f) async {
    final catalog = await ref.read(provinceCatalogProvider.future);
    final raw = [for (final s in state.value ?? await future) ...s.sources];
    state = AsyncData(catalog.project([for (final s in raw) ?f(s)]));
  }

  /// Các dấu gốc của một tỉnh đang hiển thị, dấu quyết định ngày / khuôn đứng đầu.
  /// Dấu có thể chỉ còn trong hàng đợi (chưa có trong danh sách) → vẫn phải sửa / xoá được.
  Future<List<MyStamp>> _sourcesOf(String slug) async {
    final set = (await ref.read(provinceCatalogProvider.future)).set;
    final s = (state.value ?? await future).where((s) => s.slug == slug).firstOrNull;
    if (s == null) return [MyStamp(slug: slug, stampedAt: DateTime.now(), method: 'manual_checkin', frame: 'C', tripsCount: 0, provinceSet: set)];
    return [s.primary, for (final x in s.sources) if (!identical(x, s.primary)) x];
  }

  /// Các yêu cầu về con dấu đang chờ gửi (của 1 dấu gốc, hoặc tất cả).
  Future<List<({SyncQueueData q, Map<String, Object?> p})>> _pendingFor([MyStamp? of]) async => [
        for (final q in await _store.pending(limit: 100000))
          if (const {'CLAIM_STAMP', 'UPDATE_STAMP_STYLE', 'DELETE_STAMP'}.contains(q.endpoint))
            if ((jsonDecode(q.payload) as Map).cast<String, Object?>() case final p
                when p['country'] == 'VN' && (of == null || (p['destination_slug'] == of.slug && provinceSetOf(p['province_set']) == of.provinceSet)))
              (q: q, p: p),
      ];

  bool get _signedIn => ref.read(authProvider).value?.signedIn ?? false;

  /// Chỉ biết ngày → ghi 12:00 trưa (giờ máy), không vượt quá hiện tại.
  static DateTime _atNoon(DateTime day) {
    final now = DateTime.now(), noon = DateTime(day.year, day.month, day.day, 12);
    return noon.isAfter(now) ? now : noon;
  }

  /// UPDATE_STAMP_STYLE.stamped_at — đổi ngày của dấu không đóng bằng GPS / ảnh.
  Future<void> setDate(String slug, DateTime day) async {
    final src = (await _sourcesOf(slug)).first;
    final date = _atNoon(day), iso = date.toUtc().toIso8601String();
    await _edit((s) => _key(s) == _key(src) ? s.copyWith(stampedAt: date) : s);
    await _store.setStampDate('VN', src.slug, date, set: src.provinceSet);
    // Dấu chưa gửi: gửi thẳng ngày mới.
    for (final (:q, :p) in await _pendingFor(src)) {
      if (q.endpoint != 'CLAIM_STAMP') continue;
      await _store.markSynced(q.id);
      await _store.enqueue('CLAIM_STAMP', {...p, 'stamped_at': iso});
    }
    if (_signedIn) await _store.enqueue('UPDATE_STAMP_STYLE', {..._ident(src), 'stamped_at': iso});
    ref.invalidate(stampDetailProvider(slug));
    ref.invalidate(syncProvider);
  }

  /// DELETE_STAMP — xoá dấu đóng nhầm; chuyến đi, ảnh, check-in giữ nguyên.
  Future<void> remove(String slug) async {
    final sources = await _sourcesOf(slug);
    // Dấu gộp từ nhiều tỉnh cũ: xoá hết các dấu gốc của nó.
    final keys = {for (final s in sources) _key(s)};
    await _edit((s) => keys.contains(_key(s)) ? null : s);
    for (final s in sources) {
      await _store.deleteClaim('VN', s.slug, set: s.provinceSet);
      await _store.kvSet(_frameKey(s.slug, s.provinceSet), '');
      for (final (:q, p: _) in await _pendingFor(s)) {
        await _store.markSynced(q.id);
      }
      // Khách: không xếp hàng lệnh xoá — nếu không sẽ xoá nhầm dấu thật của tài khoản đăng nhập sau đó.
      if (_signedIn) await _store.enqueue('DELETE_STAMP', _ident(s));
    }
    ref.invalidate(syncProvider);
  }

  /// CLAIM_STAMP: ghi vào SQLite trước (chạy cả khi offline) rồi xếp hàng đồng bộ.
  Future<({bool already, String microcopy, int remaining})> claim(String slug, String name, {double? lat, double? lng, DateTime? visitedOn}) async {
    final method = visitedOn != null ? 'past_visit' : 'manual_checkin';
    final list = state.value ?? await future;
    final catalog = await ref.read(provinceCatalogProvider.future);
    final total = catalog.destinations.length;
    if (list.any((s) => s.slug == slug)) {
      return (already: true, microcopy: '$name đã có trong hộ chiếu của bạn.', remaining: total - list.length);
    }
    // visitedOn: nơi đã đi trước đây — không có vị trí, không gắn vào chuyến đang ghi.
    final now = visitedOn == null ? DateTime.now() : _atNoon(visitedOn);
    final id = newClientId();
    final tripId = visitedOn == null ? ref.read(trackingProvider).tripId : null;
    if (visitedOn == null && (lat == null || lng == null)) {
      // Đóng dấu thủ công không có GPS: dùng toạ độ trung tâm tỉnh (CLAIM_STAMP bắt buộc lat/lng).
      final p = (await ref.read(vnRegionsProvider.future)).expand((r) => r.provinces).where((p) => p.slug == slug).firstOrNull;
      lat = p?.pos.lat;
      lng = p?.pos.lng;
    }
    await _store.saveClaim(StampClaim(clientClaimId: id, country: 'VN', slug: slug, stampedAt: now, method: method, lat: lat, lng: lng, frame: 'C', tripId: tripId, provinceSet: catalog.set));
    await _store.enqueue('CLAIM_STAMP', {
      'client_claim_id': id, ..._identOf(slug, catalog.set), 'stamped_at': now.toUtc().toIso8601String(),
      if (visitedOn == null) ...{'lat': lat ?? 16.0, 'lng': lng ?? 107.5, 'accuracy_m': 500},
      'method': method, 'trip_id': ?tripId,
    });
    ref.invalidate(syncProvider);
    state = AsyncData(catalog.project([
      for (final s in list) ...s.sources,
      MyStamp(slug: slug, stampedAt: now, method: method, frame: 'C', tripsCount: tripId == null ? 0 : 1, provinceSet: catalog.set),
    ]));
    final remaining = total - list.length - 1;
    return (already: false, microcopy: 'Đã đóng dấu $name. Còn $remaining tỉnh nữa!', remaining: remaining);
  }

  /// UPDATE_STAMP_STYLE
  Future<void> setFrame(String slug, String frame) async {
    final src = (await _sourcesOf(slug)).first;
    await _edit((s) => _key(s) == _key(src) ? s.copyWith(frame: frame) : s);
    await _store.setFrame('VN', src.slug, frame, set: src.provinceSet);
    await _store.kvSet(_frameKey(src.slug, src.provinceSet), frame);
    await _store.enqueue('UPDATE_STAMP_STYLE', {..._ident(src), 'frame': frame});
    ref.invalidate(syncProvider);
  }
}

final myStampsProvider = AsyncNotifierProvider<MyStampsNotifier, List<MyStamp>>(MyStampsNotifier.new);

/// Bảng tin (cho phép thích / bỏ thích).
class FeedNotifier extends AsyncNotifier<List<FeedItem>> {
  @override
  Future<List<FeedItem>> build() => ref.watch(repoProvider).feed();
  /// LIKE_TRIP — cập nhật ngay trên giao diện, hoàn tác nếu server từ chối.
  Future<void> toggleLike(String tripId) async {
    final before = state.value ?? <FeedItem>[];
    final f = before.where((f) => f.tripId == tripId).firstOrNull;
    if (f == null) return;
    state = AsyncData([for (final x in before) x.tripId == tripId ? x.toggleLike() : x]);
    try {
      final d = await ref.read(repoProvider).send('LIKE_TRIP', {'trip_id': tripId, 'liked': !f.likedByMe});
      if (d is Map) {
        state = AsyncData([for (final x in state.value ?? before) x.tripId == tripId ? x.withLike(d['liked'] == true, (d['likes_count'] as num?)?.toInt() ?? x.likes) : x]);
      }
    } catch (_) {
      state = AsyncData(before);
    }
  }
}

final feedProvider = AsyncNotifierProvider<FeedNotifier, List<FeedItem>>(FeedNotifier.new);

/// Danh sách Muốn đến (TOGGLE_WISHLIST mock).
class WishlistNotifier extends Notifier<Set<String>> {
  static const _seed = {'plc_tuyenlam', 'plc_tadung'}; // dữ liệu server (mock) cho lần chạy đầu

  @override
  Set<String> build() {
    final store = ref.read(offlineStoreProvider);
    final api = ref.watch(useApiProvider);
    final signedIn = ref.watch(authProvider.select((a) => a.value?.signedIn ?? false));
    store.wishlist().then((saved) async {
      if (saved == null) {
        await store.seedWishlist(api ? const {} : _seed);
      } else {
        state = saved;
      }
      if (api && signedIn) {
        // LIST_WISHLIST — server là nguồn chuẩn khi đã đăng nhập.
        try {
          final d = await ref.read(repoProvider).send('LIST_WISHLIST', {'limit': 50}) as Map;
          final ids = {for (final i in (d['items'] as List? ?? const [])) '${i['place_id']}'};
          for (final id in ids.difference(state)) {
            await store.setWishlisted(id, true);
          }
          state = {...state, ...ids};
        } catch (_) {}
      }
    });
    return api ? const {} : _seed;
  }

  Future<void> toggle(String id) async {
    final on = !state.contains(id);
    state = on ? {...state, id} : ({...state}..remove(id));
    final store = ref.read(offlineStoreProvider);
    await store.setWishlisted(id, on);
    await store.enqueue('TOGGLE_WISHLIST', {'target_type': 'place', 'target_id': id, 'wishlisted': on});
    ref.invalidate(syncProvider);
  }
}

final wishlistProvider = NotifierProvider<WishlistNotifier, Set<String>>(WishlistNotifier.new);

/// Cài đặt (GET/UPDATE_SETTINGS mock).
class SettingsState {
  const SettingsState({this.homeZone = true, this.homeRadius = 1000, this.publishDelay = 24, this.stripExif = true, this.sound = true, this.haptic = true, this.reduceMotion = false, this.language = 'vi'});
  final bool homeZone, stripExif, sound, haptic, reduceMotion;
  final int homeRadius, publishDelay;
  final String language;
  SettingsState copyWith({bool? homeZone, int? homeRadius, int? publishDelay, bool? stripExif, bool? sound, bool? haptic, bool? reduceMotion, String? language}) =>
      SettingsState(
          homeZone: homeZone ?? this.homeZone,
          homeRadius: homeRadius ?? this.homeRadius,
          publishDelay: publishDelay ?? this.publishDelay,
          stripExif: stripExif ?? this.stripExif,
          sound: sound ?? this.sound,
          haptic: haptic ?? this.haptic,
          reduceMotion: reduceMotion ?? this.reduceMotion,
          language: language ?? this.language);
}

class SettingsNotifier extends Notifier<SettingsState> {
  @override
  SettingsState build() {
    ref.read(offlineStoreProvider).kvGet('settings').then((v) {
      if (v == null) return;
      final j = jsonDecode(v) as Map<String, dynamic>;
      state = SettingsState(
          homeZone: j['homeZone'], homeRadius: j['homeRadius'], publishDelay: j['publishDelay'], stripExif: j['stripExif'],
          sound: j['sound'], haptic: j['haptic'], reduceMotion: j['reduceMotion'], language: j['language']);
    });
    if (ref.watch(useApiProvider) && ref.watch(authProvider.select((a) => a.value?.signedIn ?? false))) _pull();
    return const SettingsState();
  }

  /// GET_SETTINGS — lấy cài đặt đã lưu trên tài khoản (khi không còn thay đổi chờ gửi).
  Future<void> _pull() async {
    try {
      final d = await ref.read(repoProvider).send('GET_SETTINGS') as Map;
      final p = d['privacy'] as Map? ?? const {}, a = d['appearance'] as Map? ?? const {};
      state = SettingsState(
        homeZone: p['home_zone_enabled'] ?? state.homeZone,
        homeRadius: (p['home_zone_radius_m'] as num?)?.toInt() ?? state.homeRadius,
        publishDelay: (p['publish_delay_hours'] as num?)?.toInt() ?? state.publishDelay,
        stripExif: p['strip_exif_on_public'] ?? state.stripExif,
        sound: a['stamp_sound'] ?? state.sound,
        haptic: a['haptic'] ?? state.haptic,
        reduceMotion: a['reduce_motion'] ?? state.reduceMotion,
        language: '${a['language'] ?? state.language}',
      );
    } catch (_) {}
  }

  /// UPDATE_SETTINGS: lưu máy + xếp hàng đồng bộ.
  void update(SettingsState Function(SettingsState) f) {
    state = f(state);
    final j = {
      'homeZone': state.homeZone, 'homeRadius': state.homeRadius, 'publishDelay': state.publishDelay, 'stripExif': state.stripExif,
      'sound': state.sound, 'haptic': state.haptic, 'reduceMotion': state.reduceMotion, 'language': state.language,
    };
    final store = ref.read(offlineStoreProvider);
    store.kvSet('settings', jsonEncode(j));
    store.enqueue('UPDATE_SETTINGS', {
      'privacy': {
        'home_zone_enabled': state.homeZone,
        'home_zone_radius_m': state.homeRadius,
        'publish_delay_hours': state.publishDelay,
        'strip_exif_on_public': state.stripExif,
      },
      'appearance': {'language': state.language, 'stamp_sound': state.sound, 'haptic': state.haptic, 'reduce_motion': state.reduceMotion},
    }).then((_) => ref.invalidate(syncProvider));
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(SettingsNotifier.new);

/// Trạng thái mạng giả lập (SCR-20 Offline banner) — bật/tắt trong Cài đặt › Trạng thái hệ thống.
class OfflineNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool v) => state = v;
}

final offlineProvider = NotifierProvider<OfflineNotifier, bool>(OfflineNotifier.new);

// ---------- Ghi hành trình GPS (SCR-08) — mô phỏng GPS, lưu thật vào SQLite ----------
enum TrackingStatus { idle, recording, paused }

class TrackingState {
  const TrackingState({this.status = TrackingStatus.idle, this.tripId, this.distanceM = 0, this.elapsed = Duration.zero, this.altitudeM = 1480, this.points = const [], this.photos = 0, this.restored = false});
  final TrackingStatus status;
  final String? tripId; // client_trip_id trong SQLite
  final double distanceM;
  final Duration elapsed;
  final double altitudeM;
  final List<LatLng> points;
  final int photos;
  final bool restored; // khôi phục từ SQLite sau khi app bị tắt giữa chừng
  double get avgKmh => elapsed.inSeconds == 0 ? 0 : distanceM / elapsed.inSeconds * 3.6;
  TrackingState copyWith({TrackingStatus? status, double? distanceM, Duration? elapsed, double? altitudeM, List<LatLng>? points, int? photos}) => TrackingState(
      status: status ?? this.status,
      tripId: tripId,
      distanceM: distanceM ?? this.distanceM,
      elapsed: elapsed ?? this.elapsed,
      altitudeM: altitudeM ?? this.altitudeM,
      points: points ?? this.points,
      photos: photos ?? this.photos,
      restored: restored);
}

class TrackingNotifier extends Notifier<TrackingState> {
  Timer? _timer;
  final _rnd = Random(3);
  final _buffer = <({DateTime t, double lat, double lng, double? alt})>[];
  int _seq = -1;
  static const _batch = 10; // gom 10 điểm / lô SYNC_TRIP_POINTS

  OfflineStore get _store => ref.read(offlineStoreProvider);

  @override
  TrackingState build() {
    ref.onDispose(() => _timer?.cancel());
    _restore();
    return const TrackingState();
  }

  /// Nếu app bị tắt khi đang ghi: lấy lại chuyến từ SQLite, để ở trạng thái Tạm dừng.
  Future<void> _restore() async {
    final a = await _store.activeTrip();
    if (a == null) return;
    _seq = a.trip.lastSeq;
    state = TrackingState(
      status: TrackingStatus.paused,
      tripId: a.trip.id,
      distanceM: a.trip.distanceM,
      elapsed: Duration(seconds: a.trip.movingSeconds),
      altitudeM: a.trip.altitudeM == 0 ? 1480 : a.trip.altitudeM,
      points: [for (final p in a.points) LatLng(p.lat, p.lng)],
      photos: a.trip.photos,
      restored: true,
    );
  }

  /// START_TRIP
  Future<void> start() async {
    final id = newClientId();
    final now = DateTime.now();
    _seq = -1;
    _buffer.clear();
    const first = LatLng(11.9404, 108.4583);
    state = TrackingState(status: TrackingStatus.recording, tripId: id, points: const [first]);
    await _store.startTrip(id: id, title: 'Hành trình ${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}', startedAt: now);
    _buffer.add((t: now, lat: first.lat, lng: first.lng, alt: state.altitudeM));
    await _store.enqueue('START_TRIP', {'client_trip_id': id, 'started_at': now.toUtc().toIso8601String(), 'transport': 'motorbike'});
    ref.invalidate(syncProvider);
    _tick();
  }

  void _tick() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.status != TrackingStatus.recording) return;
      final last = state.points.last;
      final next = LatLng(last.lat + 0.0009 + _rnd.nextDouble() * 0.0006, last.lng - 0.0004 + _rnd.nextDouble() * 0.0008);
      state = state.copyWith(
        distanceM: state.distanceM + 140 + _rnd.nextDouble() * 60,
        elapsed: state.elapsed + const Duration(seconds: 16),
        altitudeM: (state.altitudeM + (_rnd.nextDouble() - .45) * 12).clamp(1300, 2167),
        points: [...state.points, next],
      );
      _buffer.add((t: DateTime.now(), lat: next.lat, lng: next.lng, alt: state.altitudeM));
      if (_buffer.length >= _batch) _flush();
    });
  }

  /// Ghi lô điểm vào SQLite + xếp hàng SYNC_TRIP_POINTS.
  Future<void> _flush() async {
    final id = state.tripId;
    if (id == null || _buffer.isEmpty) return;
    final pts = [..._buffer];
    _buffer.clear();
    final seq = ++_seq;
    await _store.appendPoints(id, seq, pts);
    await _store.updateTrip(id, distanceM: state.distanceM, movingSeconds: state.elapsed.inSeconds, altitudeM: state.altitudeM, photos: state.photos, lastSeq: seq);
    await _store.enqueue('SYNC_TRIP_POINTS', {
      'trip_id': id,
      'seq': seq,
      'points': [for (final p in pts) {'t': p.t.millisecondsSinceEpoch, 'lat': p.lat, 'lng': p.lng, 'alt_m': p.alt, 'acc_m': 12}],
    });
    ref.invalidate(syncProvider);
  }

  Future<void> pause() async {
    state = state.copyWith(status: TrackingStatus.paused);
    await _flush();
    if (state.tripId != null) await _store.updateTrip(state.tripId!, status: 'paused');
  }

  Future<void> resume() async {
    state = state.copyWith(status: TrackingStatus.recording);
    if (state.tripId != null) await _store.updateTrip(state.tripId!, status: 'recording');
    if (_timer == null || !_timer!.isActive) _tick();
  }

  void addPhoto([int n = 1]) => state = state.copyWith(photos: state.photos + n);

  /// FINISH_TRIP — chốt chuyến trong SQLite, chuyến xuất hiện ngay trong danh sách hành trình.
  TrackingState finish() {
    _timer?.cancel();
    final s = state;
    state = const TrackingState();
    () async {
      final id = s.tripId;
      if (id == null) return;
      if (_buffer.isNotEmpty) {
        final pts = [..._buffer];
        _buffer.clear();
        await _store.appendPoints(id, ++_seq, pts);
      }
      final end = DateTime.now();
      await _store.updateTrip(id,
          status: 'finished', endedAt: end, distanceM: s.distanceM, movingSeconds: s.elapsed.inSeconds, altitudeM: s.altitudeM, photos: s.photos, lastSeq: _seq);
      await _store.enqueue('FINISH_TRIP', {'trip_id': id, 'ended_at': end.toUtc().toIso8601String(), 'last_seq': _seq, 'timezone': 'Asia/Ho_Chi_Minh'});
      ref.invalidate(myTripsProvider);
      ref.invalidate(syncProvider);
    }();
    return s;
  }
}

final trackingProvider = NotifierProvider<TrackingNotifier, TrackingState>(TrackingNotifier.new);

// ---------- Đồng bộ (hàng đợi SyncQueue → api-center) ----------
class SyncStatus {
  const SyncStatus({this.pending = 0, this.syncing = false, this.lastSyncAt});
  final int pending;
  final bool syncing;
  final DateTime? lastSyncAt;
}

/// Đẩy hàng đợi lên server khi có mạng (bản demo: "gửi" giả lập 150 ms / yêu cầu).
class SyncNotifier extends AsyncNotifier<SyncStatus> {
  static DateTime? _last;
  Timer? _auto;

  @override
  Future<SyncStatus> build() async {
    ref.onDispose(() => _auto?.cancel());
    final n = await ref.read(offlineStoreProvider).pendingCount();
    // API thật: tự gửi hàng đợi ngay sau khi có thay đổi (gom các thay đổi liên tiếp trong 2 giây).
    if (n > 0 && ref.read(useApiProvider)) _auto = Timer(const Duration(seconds: 2), syncNow);
    return SyncStatus(pending: n, lastSyncAt: _last);
  }

  static bool _running = false;

  /// IMPORT_GUEST_DATA — gộp con dấu + Muốn đến ghi ở chế độ khách vào tài khoản trong 1 lần gọi
  /// (đi qua CLAIM_STAMP từng cái sẽ vướng giới hạn 10 lần thủ công / ngày).
  /// Chuyến đi và check-in vẫn đi qua hàng đợi: import làm mất điểm GPS, và check-in tự đóng dấu ở server.
  /// Lỗi thì giữ nguyên hàng đợi — các mục vẫn được gửi theo cách thường.
  Future<void> importGuestData() async {
    if (!ref.read(useApiProvider) || _running) return;
    final store = ref.read(offlineStoreProvider);
    final stamps = <({int id, Map<String, Object?> body})>[];
    final wish = <String, bool>{};
    final wishIds = <int>[];
    for (final q in await store.pending(limit: 100000)) {
      final p = (jsonDecode(q.payload) as Map).cast<String, Object?>();
      // past_visit đi qua hàng đợi: import đổi nó thành guest_import và lưu toạ độ (0, 0).
      if (q.endpoint == 'CLAIM_STAMP' && p['trip_id'] == null && p['method'] != 'past_visit') {
        stamps.add((id: q.id, body: {
          'client_id': p['client_claim_id'], 'destination_slug': p['destination_slug'], 'country': p['country'], 'province_set': ?p['province_set'],
          'stamped_at': p['stamped_at'], 'lat': p['lat'], 'lng': p['lng'],
        }));
      } else if (q.endpoint == 'TOGGLE_WISHLIST' && p['target_type'] == 'place') {
        wish['${p['target_id']}'] = p['wishlisted'] == true;
        wishIds.add(q.id);
      }
    }
    // Có mục bị bỏ khỏi Muốn đến → để hàng đợi gửi đúng thứ tự thêm / bỏ.
    final saved = wish.values.every((v) => v) ? wish.keys.toList() : const <String>[];
    if (stamps.isEmpty && saved.isEmpty) return;
    try {
      final d = await ref.read(repoProvider).send('IMPORT_GUEST_DATA', {
        if (stamps.isNotEmpty) 'stamps': [for (final s in stamps) s.body],
        if (saved.isNotEmpty) 'wishlist_place_ids': saved,
      });
      int n(String group, String k) => d is Map ? ((d[group] as Map?)?[k] as num?)?.toInt() ?? 0 : 0;
      // Server bỏ qua êm tỉnh chưa có trong danh mục → chỉ xoá khỏi hàng đợi khi nhận đủ.
      if (stamps.isNotEmpty && n('imported', 'stamps') + n('skipped_duplicates', 'stamps') >= stamps.length) {
        for (final s in stamps) {
          await store.markSynced(s.id);
        }
      }
      if (saved.isNotEmpty) {
        for (final id in wishIds) {
          await store.markSynced(id);
        }
      }
    } on ApiException catch (e) {
      debugPrint('import guest: $e');
    }
  }

  /// REQUEST_MEDIA_UPLOAD → PUT → ATTACH_TRIP_PHOTOS cho 1 ảnh trong hàng đợi.
  Future<void> _uploadPhoto(OfflineStore store, StampaRepository repo, Map<String, Object?> p) async {
    final file = '${p['file']}', localTrip = '${p['local_trip_id']}';
    final bytes = await PhotoFiles.read(file);
    if (bytes == null) return; // ảnh đã bị xoá trên máy
    final mediaId = await uploadMedia(repo, ref.read(uploadClientProvider), bytes, purpose: 'trip_photo');
    final d = await repo.send('ATTACH_TRIP_PHOTOS', {
      'trip_id': p['trip_id'],
      'photos': [
        {'media_id': mediaId, 'taken_at': p['taken_at'], if (p['lat'] != null) 'lat': p['lat'], if (p['lng'] != null) 'lng': p['lng']}
      ],
    });
    final attached = d is Map ? d['attached'] as List? : null;
    final photoId = attached == null || attached.isEmpty ? null : (attached.first as Map)['photo_id'];
    if (photoId == null) {
      final failed = d is Map ? d['failed'] as List? : null;
      if (failed != null && failed.isNotEmpty && (failed.first as Map)['reason'] == 'STAMPA_MEDIA_NOT_READY') {
        throw ApiException(503, 'STAMPA_MEDIA_NOT_READY', 'Ảnh chưa sẵn sàng trên máy chủ.'); // server chưa thấy tệp → giữ lại, tải lại lần đồng bộ sau
      }
      debugPrint('sync: ảnh $file không gắn được — ${d is Map ? d['failed'] : d}'); // hết hạn mức gói miễn phí: ảnh vẫn còn trên máy
      return;
    }
    await TripPhotoStore(store).edit(localTrip, (l) => [for (final x in l) x.file == file ? x.withId('$photoId') : x]);
    ref.invalidate(tripProvider(localTrip));
    ref.invalidate(mapOverviewProvider);
  }

  /// Gửi lần lượt từng yêu cầu trong hàng đợi (đúng thứ tự). Dừng khi mất mạng / chưa đăng nhập,
  /// bỏ yêu cầu bị server từ chối vĩnh viễn (4xx nghiệp vụ) để không chặn cả hàng đợi.
  Future<void> syncNow() async {
    if (_running || ref.read(offlineProvider)) return; // offline: giữ nguyên hàng đợi
    if (ref.read(useApiProvider) && !(ref.read(authProvider).value?.signedIn ?? false)) return; // khách: giữ trên máy tới khi đăng nhập
    _running = true;
    final store = ref.read(offlineStoreProvider);
    final repo = ref.read(repoProvider);
    state = AsyncData(SyncStatus(pending: state.value?.pending ?? 0, syncing: true, lastSyncAt: _last));
    var manualLimit = false; // hết lượt đóng dấu thủ công hôm nay: giữ các dấu còn lại, vẫn gửi chuyến đi, ảnh…
    try {
      for (final q in await store.pending(limit: 200)) {
        final raw = (jsonDecode(q.payload) as Map).cast<String, Object?>();
        final manual = q.endpoint == 'CREATE_CHECKIN' || (q.endpoint == 'CLAIM_STAMP' && raw['method'] == 'manual_checkin');
        if (manual && manualLimit) continue;
        final body = await _translate(store, q.endpoint, raw);
        try {
          if (q.endpoint == uploadPhotoTask) {
            if (body != null && ref.read(useApiProvider)) await _uploadPhoto(store, repo, body);
            await store.markSynced(q.id);
            continue;
          }
          final d = body == null ? null : await repo.send(q.endpoint, body);
          if (q.endpoint == 'START_TRIP' && d is Map && d['trip_id'] != null) {
            await store.kvSet('trip_map:${body!['client_trip_id']}', '${d['trip_id']}');
          }
          await store.markSynced(q.id);
        } on ApiException catch (e) {
          // Danh mục trên server chưa có tỉnh này: giữ con dấu lại để gửi khi danh mục được nạp, không chặn mục sau.
          // Ảnh lỗi phía kho lưu trữ cũng vậy — thử lại lần đồng bộ sau.
          final keep = (q.endpoint == 'CLAIM_STAMP' && e.code == 'STAMPA_DESTINATION_UNKNOWN') ||
              (manual && q.endpoint == 'CLAIM_STAMP' && e.code == 'STAMPA_LOCATION_SUSPICIOUS') || // hai nơi xa nhau cùng ngày: không bỏ dấu âm thầm
               (q.endpoint == uploadPhotoTask && e.status >= 500);
          if (manual && e.code == 'STAMPA_MANUAL_CHECKIN_LIMIT') {
            manualLimit = true; // 10 lần / ngày → lần đồng bộ sau gửi tiếp
            await store.markFailed(q.id, e.toString());
            continue;
          }
          if (keep) {
            await store.markFailed(q.id, e.toString());
            continue;
          }
          if (e.isPermanent) {
            debugPrint('sync: bỏ ${q.endpoint} — $e');
            await store.markSynced(q.id);
            continue;
          }
          await store.markFailed(q.id, e.toString());
          break; // mạng / phiên / rate-limit: thử lại lần sau, giữ thứ tự
        }
      }
      _last = DateTime.now();
    } finally {
      _running = false;
      state = AsyncData(SyncStatus(pending: await store.pendingCount(), lastSyncAt: _last));
    }
  }

  /// Đổi id chuyến trên máy (client_trip_id) sang trip_id server đã cấp. null = chưa thể gửi.
  Future<Map<String, Object?>?> _translate(OfflineStore store, String endpoint, Map<String, Object?> p) async {
    final local = p['trip_id'];
    if (endpoint == 'START_TRIP' || local == null) return p;
    final server = await store.kvGet('trip_map:$local');
    if (server != null && server.isNotEmpty) return {...p, 'trip_id': server};
    if (endpoint == 'CLAIM_STAMP') return {...p}..remove('trip_id');
    return p; // chưa có ánh xạ (START_TRIP lỗi) → server trả 404, yêu cầu bị bỏ
  }
}

/// Xoá ảnh riêng tư đã lưu trên máy khi đăng xuất / xoá tài khoản.
Future<void> clearImageCache() async {
  try {
    await DefaultCacheManager().emptyCache();
  } catch (e) {
    debugPrint('image cache: $e');
  }
}

/// Client dùng để PUT ảnh lên kho lưu trữ (tách riêng để test thay được).
final uploadClientProvider = Provider<http.Client>((ref) {
  final c = http.Client();
  ref.onDispose(c.close);
  return c;
});

final syncProvider = AsyncNotifierProvider<SyncNotifier, SyncStatus>(SyncNotifier.new);
