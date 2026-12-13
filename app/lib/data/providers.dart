import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models.dart';
import 'repository.dart';

final repoProvider = Provider<MockStampaRepository>((ref) => MockStampaRepository());

// ---------- Giao diện ----------
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.dark; // Night Atlas mặc định
  void set(ThemeMode m) => state = m;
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
final vnRegionsProvider = FutureProvider((ref) => ref.watch(repoProvider).vnRegions());
final myCountryStampsProvider = FutureProvider((ref) => ref.watch(repoProvider).myCountryStamps());
final extremePointsProvider = FutureProvider.family<List<ExtremePoint>, String>((ref, c) => ref.watch(repoProvider).extremePoints(c));
final visitedPlacesProvider = FutureProvider((ref) => ref.watch(repoProvider).visitedPlaces());
final badgesProvider = FutureProvider((ref) => ref.watch(repoProvider).badges());
final placeTypesProvider = FutureProvider((ref) => ref.watch(repoProvider).placeTypes());
final myTripsProvider = FutureProvider((ref) => ref.watch(repoProvider).myTrips());
final tripProvider = FutureProvider.family<Trip, String>((ref, id) => ref.watch(repoProvider).trip(id));
final commentsProvider = FutureProvider.family<List<Comment>, String>((ref, id) => ref.watch(repoProvider).comments(id));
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
final stampSvgProvider = FutureProvider.family<String, ({String country, String slug, String frame})>(
    (ref, k) => ref.watch(repoProvider).stampSvgTemplate(k.country, k.slug, k.frame));

/// Con dấu của user (cho phép thêm mới khi đóng dấu trong phiên mock).
class MyStampsNotifier extends AsyncNotifier<List<MyStamp>> {
  @override
  Future<List<MyStamp>> build() => ref.watch(repoProvider).myStamps('VN');

  /// CLAIM_STAMP (mock): trả microcopy cho modal.
  Future<({bool already, String microcopy, int remaining})> claim(String slug, String name) async {
    final list = [...(state.value ?? <MyStamp>[])];
    final total = (await ref.read(destinationsProvider('VN').future)).length;
    if (list.any((s) => s.slug == slug)) {
      return (already: true, microcopy: '$name đã có trong hộ chiếu của bạn.', remaining: total - list.length);
    }
    list.add(MyStamp(slug: slug, stampedAt: DateTime.now(), method: 'gps_auto', frame: 'C', tripsCount: 1));
    state = AsyncData(list);
    final remaining = total - list.length;
    return (already: false, microcopy: 'Đã đóng dấu $name. Còn $remaining tỉnh nữa!', remaining: remaining);
  }

  void setFrame(String slug, String frame) {
    state = AsyncData([
      for (final s in state.value ?? <MyStamp>[])
        s.slug == slug ? MyStamp(slug: s.slug, stampedAt: s.stampedAt, method: s.method, frame: frame, tripsCount: s.tripsCount) : s
    ]);
  }
}

final myStampsProvider = AsyncNotifierProvider<MyStampsNotifier, List<MyStamp>>(MyStampsNotifier.new);

/// Bảng tin (cho phép thích / bỏ thích).
class FeedNotifier extends AsyncNotifier<List<FeedItem>> {
  @override
  Future<List<FeedItem>> build() => ref.watch(repoProvider).feed();
  void toggleLike(String tripId) =>
      state = AsyncData([for (final f in state.value ?? <FeedItem>[]) f.tripId == tripId ? f.toggleLike() : f]);
}

final feedProvider = AsyncNotifierProvider<FeedNotifier, List<FeedItem>>(FeedNotifier.new);

/// Danh sách Muốn đến (TOGGLE_WISHLIST mock).
class WishlistNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {'plc_tuyenlam', 'plc_tadung'};
  void toggle(String id) => state = state.contains(id) ? ({...state}..remove(id)) : {...state, id};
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
  SettingsState build() => const SettingsState();
  void update(SettingsState Function(SettingsState) f) => state = f(state);
}

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(SettingsNotifier.new);

/// Trạng thái mạng giả lập (SCR-20 Offline banner) — bật/tắt trong Cài đặt › Trạng thái hệ thống.
class OfflineNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool v) => state = v;
}

final offlineProvider = NotifierProvider<OfflineNotifier, bool>(OfflineNotifier.new);

// ---------- Ghi hành trình GPS (SCR-08) — mô phỏng ----------
enum TrackingStatus { idle, recording, paused }

class TrackingState {
  const TrackingState({this.status = TrackingStatus.idle, this.distanceM = 0, this.elapsed = Duration.zero, this.altitudeM = 1480, this.points = const [], this.photos = 0});
  final TrackingStatus status;
  final double distanceM;
  final Duration elapsed;
  final double altitudeM;
  final List<LatLng> points;
  final int photos;
  double get avgKmh => elapsed.inSeconds == 0 ? 0 : distanceM / elapsed.inSeconds * 3.6;
  TrackingState copyWith({TrackingStatus? status, double? distanceM, Duration? elapsed, double? altitudeM, List<LatLng>? points, int? photos}) => TrackingState(
      status: status ?? this.status,
      distanceM: distanceM ?? this.distanceM,
      elapsed: elapsed ?? this.elapsed,
      altitudeM: altitudeM ?? this.altitudeM,
      points: points ?? this.points,
      photos: photos ?? this.photos);
}

class TrackingNotifier extends Notifier<TrackingState> {
  Timer? _timer;
  final _rnd = Random(3);

  @override
  TrackingState build() {
    ref.onDispose(() => _timer?.cancel());
    return const TrackingState();
  }

  /// START_TRIP + SYNC_TRIP_POINTS (mock): mỗi giây giả lập ~16 giây di chuyển xe máy.
  void start() {
    state = const TrackingState(status: TrackingStatus.recording, points: [LatLng(11.9404, 108.4583)]);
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
    });
  }

  void pause() => state = state.copyWith(status: TrackingStatus.paused);
  void resume() => state = state.copyWith(status: TrackingStatus.recording);
  void addPhoto() => state = state.copyWith(photos: state.photos + 1);

  /// FINISH_TRIP (mock)
  TrackingState finish() {
    _timer?.cancel();
    final s = state;
    state = const TrackingState();
    return s;
  }
}

final trackingProvider = NotifierProvider<TrackingNotifier, TrackingState>(TrackingNotifier.new);
