// Model khớp phần `data` của các API trong docs/api/stampaapp_api_orders_full.md (rút gọn cho bản mock).

typedef Json = Map<String, dynamic>;

DateTime? _dt(Object? v) => v == null || v == '' ? null : DateTime.tryParse(v as String)?.toLocal();
int _i(Object? v) => (v as num?)?.toInt() ?? 0;
double _d(Object? v) => (v as num?)?.toDouble() ?? 0;
String _s(Object? v) => v?.toString() ?? '';

/// URL ảnh từ API (presigned, hết hạn sau 1 giờ). Một số trường của server vẫn trả media id thô → coi như chưa có ảnh.
String? imageUrl(Object? v) => v is String && (v.startsWith('https://') || v.startsWith('http://')) ? v : null;

/// Seed ổn định từ id — dùng cho ảnh giữ chỗ khi không có ảnh hoặc ảnh tải lỗi.
int seedOf(String? id) => (id ?? '').codeUnits.fold(7, (a, c) => (a * 31 + c) & 0x7fffffff) % 50;

/// route_preview / polyline của API: mảng [[lat,lng],...] (bản import có thể là {"encoded":...}).
List<LatLng> routeOf(Object? v) => v is List ? [for (final p in v) if (p is List && p.length >= 2) LatLng.fromList(p)] : const [];

/// `route.segments`: các đoạn rời nhau, bị cắt ở chỗ tạm dừng hoặc vùng ẩn quanh nhà.
List<List<LatLng>> segmentsOf(Object? v) => v is List ? [for (final s in v.map(routeOf)) if (s.length > 1) s] : const [];

/// Cắt [track] (replay_track, một dải liền) tại các chỗ ngắt giữa [segments].
/// Không tìm được chỗ ngắt tương ứng (lệch quá ~1 km) thì trả thẳng [segments].
List<List<LatLng>> cutTrack(List<LatLng> track, List<List<LatLng>> segments) {
  if (segments.length < 2) return [track];
  double d(LatLng a, LatLng b) => (a.lat - b.lat).abs() + (a.lng - b.lng).abs();
  final out = <List<LatLng>>[];
  var from = 0;
  for (var s = 0; s + 1 < segments.length; s++) {
    final end = segments[s].last, next = segments[s + 1].first;
    var best = -1, gap = .01;
    for (var i = from; i + 1 < track.length; i++) {
      final g = d(track[i], end) + d(track[i + 1], next);
      if (g < gap) (best, gap) = (i, g);
    }
    if (best < 0) return segments;
    out.add(track.sublist(from, best + 1));
    from = best + 1;
  }
  return [...out, track.sublist(from)];
}

class LatLng {
  const LatLng(this.lat, this.lng);
  final double lat, lng;
  factory LatLng.fromList(List<dynamic> l) => LatLng((l[0] as num).toDouble(), (l[1] as num).toDouble());
}

/// Danh mục con dấu (assets/stamps/index.json ⇐ GET_DESTINATIONS / GET_REGIONS_CATALOG).
class Destination {
  const Destination({required this.slug, required this.name, required this.recommendedFrame, required this.icon, required this.landmarkVi, required this.landmarkEn, this.svg = const {}, this.mergedFrom = const [], this.center, this.radiusKm});
  final String slug, name, recommendedFrame, icon, landmarkVi, landmarkEn;

  /// Các tỉnh của bộ danh mục trước đã nhập vào tỉnh này (GET_DESTINATIONS `merged_from`).
  final List<String> mergedFrom;

  /// `centroid_lat` / `centroid_lng` / `bbox_radius_km` — null khi server chưa có.
  final LatLng? center;
  final double? radiusKm;

  Destination copyWith({String? name, String? landmarkVi, String? landmarkEn, List<String>? mergedFrom}) => Destination(
        slug: slug, name: name ?? this.name, recommendedFrame: recommendedFrame, icon: icon, landmarkVi: landmarkVi ?? this.landmarkVi, landmarkEn: landmarkEn ?? this.landmarkEn,
        svg: svg, mergedFrom: mergedFrom ?? this.mergedFrom, center: center, radiusKm: radiusKm);

  /// Đường dẫn SVG trên R2 theo khuôn → biến thể (GET_DESTINATIONS `svg[frame][variant]`). Rỗng = dùng dấu đóng gói sẵn.
  final Map<String, Map<String, String>> svg;
  factory Destination.fromJson(Json j) => Destination(
      slug: j['slug'], name: j['name'], recommendedFrame: j['frame'], icon: j['icon'], landmarkVi: j['landmark_vi'], landmarkEn: j['landmark_en']);
  factory Destination.fromApi(Json j) => Destination(
        slug: _s(j['slug']),
        name: _s(j['name']),
        recommendedFrame: (j['recommended_frame'] ?? j['frame'] ?? 'C') as String,
        icon: _s(j['icon']),
        landmarkVi: _s(j['landmark_vi']),
        landmarkEn: _s(j['landmark_en']),
        svg: svgMap(j['svg']),
        mergedFrom: [for (final x in (j['merged_from'] as List? ?? const [])) '$x'],
        center: j['centroid_lat'] is num && j['centroid_lng'] is num ? LatLng(_d(j['centroid_lat']), _d(j['centroid_lng'])) : null,
        radiusKm: j['bbox_radius_km'] is num && j['bbox_radius_km'] > 0 ? _d(j['bbox_radius_km']) : null,
      );
  static Map<String, Map<String, String>> svgMap(Object? v) => v is Map
      ? {for (final f in v.entries) if (f.value is Map) '${f.key}': {for (final e in (f.value as Map).entries) '${e.key}': '${e.value}'}}
      : const {};
}

class CountryInfo {
  const CountryInfo({required this.iso, required this.name, required this.native, required this.region, required this.landmarkVi});
  final String iso, name, native, region, landmarkVi;
  factory CountryInfo.fromJson(Json j) =>
      CountryInfo(iso: j['iso'], name: j['name'], native: j['native'] ?? '', region: j['region'], landmarkVi: j['landmark_vi']);
}

class ProvincePoint {
  const ProvincePoint(this.slug, this.region, this.pos);
  final String slug, region;
  final LatLng pos;
}

class VnRegion {
  const VnRegion(this.code, this.name, this.provinces);
  final String code, name;
  final List<ProvincePoint> provinces;
}

/// LIST_MY_STAMPS → item
class MyStamp {
  /// Dấu GPS / từ ảnh ghi đúng lúc xảy ra → server khoá ngày (STAMPA_STAMP_DATE_LOCKED).
  bool get dateEditable => const {'past_visit', 'manual_checkin', 'manual', 'guest_import'}.contains(method);
  MyStamp copyWith({DateTime? stampedAt, String? frame}) =>
      MyStamp(slug: slug, stampedAt: stampedAt ?? this.stampedAt, method: method, frame: frame ?? this.frame, tripsCount: tripsCount, coverUrl: coverUrl, provinceSet: provinceSet, sources: sources);
  MyStamp merged({required String slug, required String provinceSet, required List<MyStamp> sources, int? tripsCount}) =>
      MyStamp(slug: slug, stampedAt: stampedAt, method: method, frame: frame, tripsCount: tripsCount ?? this.tripsCount, coverUrl: coverUrl, provinceSet: provinceSet, sources: sources);
  const MyStamp({required this.slug, required this.stampedAt, required this.method, required this.frame, required this.tripsCount, this.coverUrl, this.provinceSet = 'VN-63', this.sources = const []});

  /// Bộ danh mục mà [slug] thuộc về, và các con dấu gốc đã gộp thành dấu này (xem ProvinceCatalog.project).
  final String provinceSet;
  final List<MyStamp> sources;

  /// Con dấu gốc đang hiển thị ngày / khuôn.
  MyStamp get primary => sources.isEmpty ? this : sources.reduce((a, b) => b.stampedAt.isBefore(a.stampedAt) ? b : a);
  final String? coverUrl;
  final String slug, method, frame;
  final DateTime stampedAt;
  final int tripsCount;
  factory MyStamp.fromJson(Json j) =>
      MyStamp(slug: j['slug'], stampedAt: _dt(j['stamped_at']) ?? DateTime.now(), method: j['method'] ?? 'gps_auto', frame: j['frame'] ?? 'C', tripsCount: _i(j['trips_count']), coverUrl: imageUrl(j['cover_photo_url']), provinceSet: j['province_set'] is String ? j['province_set'] : 'VN-63');
}

/// GET_PASSPORT_SUMMARY
class PassportSummary {
  const PassportSummary(
      {required this.stamped, required this.total, required this.percent, required this.distanceKm, required this.movingSeconds, required this.tripsCount, required this.landmarks, required this.likes, required this.extremeTouched, required this.extremeTotal});
  final int stamped, total, tripsCount, landmarks, likes, movingSeconds, extremeTouched, extremeTotal;
  final double percent, distanceKm;
  factory PassportSummary.fromJson(Json j) => PassportSummary(
        stamped: _i(j['headline']?['stamped']),
        total: _i(j['headline']?['total']),
        percent: _d(j['headline']?['percent']),
        distanceKm: _d(j['stats']?['distance_km']),
        movingSeconds: _i(j['stats']?['moving_seconds']),
        tripsCount: _i(j['stats']?['trips_count']),
        landmarks: _i(j['stats']?['landmarks_count']),
        likes: _i(j['stats']?['likes_received']),
        extremeTouched: _i(j['quick']?['extreme_points']?['touched']),
        extremeTotal: _i(j['quick']?['extreme_points']?['total']),
      );
}

class ExtremePoint {
  const ExtremePoint({required this.code, required this.name, required this.province, required this.touched, this.touchedAt});
  final String code, name, province;
  final bool touched;
  final DateTime? touchedAt;
  factory ExtremePoint.fromJson(Json j) =>
      ExtremePoint(code: _s(j['code']), name: _s(j['name']), province: _s(j['province'] ?? j['province_slug']), touched: j['touched'] == true, touchedAt: _dt(j['touched_at']));
}

class PlaceType {
  const PlaceType(this.code, this.name, this.color);
  final String code, name;
  final int color;
  factory PlaceType.fromJson(Json j) =>
      PlaceType(_s(j['code']), _s(j['name']), j['color'] is String && (j['color'] as String).length == 7 ? int.parse('FF${(j['color'] as String).substring(1)}', radix: 16) : 0xFF7FB89A);
}

class VisitedGroup {
  const VisitedGroup(this.type, this.typeName, this.items);
  final String type, typeName;
  final List<({String id, String name, String province, int visits})> items;
  factory VisitedGroup.fromJson(Json j) => VisitedGroup(j['type'], j['type_name'], [
        for (final i in j['items'] as List) (id: _s(i['place_id']), name: _s(i['name']), province: _s(i['province']), visits: _i(i['visits']))
      ]);
}

class Badge {
  const Badge(this.code, this.name, this.progress, this.target);
  final String code, name;
  final int progress, target;
  factory Badge.fromJson(Json j) => Badge(_s(j['code']), _s(j['name']), _i(j['progress']), _i(j['target']));
}

class Photo {
  const Photo(this.id, this.seed, this.caption, {this.file, this.path, this.pos, this.url});
  final String id, caption;

  /// Ảnh thêm từ máy này: tên tệp trong PhotoFiles + đường dẫn đầy đủ.
  final String? file, path;
  final String? url; // ảnh trên server
  final LatLng? pos;
  final int seed; // mock: ảnh giả bằng gradient theo seed
  factory Photo.fromJson(Json j) => Photo(j['photo_id'], j['seed'], j['caption'] ?? '');
}

class TripDay {
  const TripDay(this.day, this.date, this.distanceKm, this.places, this.photos);
  final int day;
  final DateTime date;
  final double distanceKm;
  final List<({String id, String name, String at})> places;
  final List<Photo> photos;
  factory TripDay.fromJson(Json j) => TripDay(j['day'], DateTime.parse(j['date']), (j['distance_km'] as num).toDouble(), [
        for (final p in j['places'] as List) (id: p['place_id'] as String, name: p['name'] as String, at: p['arrived_at'] as String)
      ], [
        for (final p in j['photos'] as List) Photo.fromJson(p)
      ]);
}

/// LIST_MY_TRIPS / GET_TRIP_DETAIL
class Trip {
  const Trip(
      {required this.id, required this.title, required this.visibility, required this.startedAt, required this.endedAt, required this.days, required this.distanceKm, required this.movingSeconds, required this.stamps, required this.likes, required this.comments, required this.route, required this.dayDetails, required this.photosCount, required this.coverSeed, this.isMine = true, this.isLocal = false, this.coverUrl, this._parts});
  final String? coverUrl;
  final String id, title, visibility;
  final bool isMine; // chuyến của tài khoản đang đăng nhập
  final bool isLocal; // ghi trên máy này (id = client_trip_id)
  final DateTime startedAt, endedAt;
  final int days, movingSeconds, likes, comments, photosCount, coverSeed;
  final double distanceKm;
  final List<String> stamps;
  final List<LatLng> route;
  final List<List<LatLng>>? _parts;

  /// [route] chia thành các đoạn rời để vẽ; nối lại thì đúng bằng [route].
  List<List<LatLng>> get parts => _parts ?? [route];
  final List<TripDay> dayDetails;

  Trip copyWith({List<TripDay>? dayDetails, int? photosCount}) => Trip(
      id: id, title: title, visibility: visibility, startedAt: startedAt, endedAt: endedAt, days: days, distanceKm: distanceKm, movingSeconds: movingSeconds,
      stamps: stamps, likes: likes, comments: comments, route: route, dayDetails: dayDetails ?? this.dayDetails, photosCount: photosCount ?? this.photosCount,
      coverSeed: coverSeed, isMine: isMine, isLocal: isLocal, coverUrl: coverUrl, parts: _parts);

  factory Trip.fromJson(Json j) => Trip(
        id: j['trip_id'],
        title: j['title'],
        visibility: j['visibility'],
        startedAt: _dt(j['started_at'])!,
        endedAt: _dt(j['ended_at'])!,
        days: j['days'],
        distanceKm: (j['distance_km'] as num).toDouble(),
        movingSeconds: j['moving_seconds'],
        stamps: List<String>.from(j['stamps']),
        likes: j['likes_count'],
        comments: j['comments_count'],
        route: [for (final p in j['route'] as List) LatLng.fromList(p)],
        dayDetails: [for (final d in j['days_detail'] as List) TripDay.fromJson(d)],
        photosCount: j['photos_count'],
        coverSeed: j['cover_seed'],
      );

  /// LIST_MY_TRIPS item.
  factory Trip.fromApi(Json j) {
    final start = _dt(j['started_at']) ?? DateTime.now();
    return Trip(
      id: _s(j['trip_id']),
      title: _s(j['title']).isEmpty ? 'Hành trình' : _s(j['title']),
      visibility: _s(j['visibility']),
      startedAt: start,
      endedAt: _dt(j['ended_at']) ?? start,
      days: _i(j['days']),
      distanceKm: _d(j['distance_km']),
      movingSeconds: _i(j['moving_seconds']),
      stamps: [for (final s in (j['stamps'] as List? ?? const [])) s is Map ? _s(s['slug']) : '$s'],
      likes: _i(j['likes_count']),
      comments: _i(j['comments_count']),
      route: routeOf(j['route_preview']),
      dayDetails: const [],
      photosCount: _i(j['photos_count']),
      coverSeed: seedOf(j['trip_id']),
      coverUrl: imageUrl(j['cover_url']),
    );
  }

  /// GET_TRIP_DETAIL `data.trip`.
  factory Trip.fromApiDetail(Json j) {
    final start = _dt(j['started_at']) ?? DateTime.now();
    final route = j['route'] as Map? ?? const {};
    final replay = j['replay_track'];
    final days = j['days'] as List? ?? const [];
    final track = [if (replay is List) for (final p in replay) if (p is List && p.length >= 3) LatLng(_d(p[1]), _d(p[2]))];
    final segments = segmentsOf(route['segments']);
    final parts = segments.isEmpty
        ? [track.isNotEmpty ? track : routeOf(route['z14'] ?? route['z10'] ?? route['z6'])]
        : track.isEmpty
            ? segments
            : cutTrack(track, segments);
    return Trip(
      id: _s(j['trip_id']),
      title: _s(j['title']).isEmpty ? 'Hành trình' : _s(j['title']),
      visibility: _s(j['visibility']),
      startedAt: start,
      endedAt: _dt(j['ended_at']) ?? start,
      days: days.isEmpty ? 1 : days.length,
      distanceKm: _d(j['stats']?['distance_km']),
      movingSeconds: _i(j['stats']?['moving_seconds']),
      stamps: [for (final s in (j['stamps'] as List? ?? const [])) s is Map ? _s(s['slug']) : '$s'],
      likes: _i(j['likes_count']),
      comments: _i(j['comments_count']),
      route: parts.length == 1 ? parts.single : [for (final p in parts) ...p],
      parts: parts,
      dayDetails: [
        for (final d in days)
          TripDay(_i(d['day']), _dt(d['date']) ?? start, _d(d['distance_km']), [
            for (final p in (d['places'] as List? ?? const [])) (id: _s(p['place_id']), name: _s(p['name']), at: _s(p['arrived_at']))
          ], [
            for (final c in (d['photo_clusters'] as List? ?? const []))
              ..._clusterPhotos(c as Map)
          ]),
      ],
      photosCount: _i(j['stats']?['photos']),
      coverSeed: seedOf(j['trip_id']),
      isMine: j['is_mine'] == true,
    );
  }
}

/// `photo_clusters[]`: có `photos` (URL từng ảnh) thì dùng, server cũ chỉ có `photo_ids`.
List<Photo> _clusterPhotos(Map c) {
  LatLng? pos(Object? lat, Object? lng) => lat is num && lng is num ? LatLng(lat.toDouble(), lng.toDouble()) : null;
  final at = pos(c['lat'], c['lng']);
  final photos = c['photos'];
  if (photos is List && photos.isNotEmpty) {
    return [for (final p in photos) Photo(_s(p['photo_id']), seedOf(_s(p['photo_id'])), _s(p['caption']), pos: pos(p['lat'], p['lng']) ?? at, url: imageUrl(p['url']))];
  }
  return [for (final id in (c['photo_ids'] as List? ?? const [])) Photo('$id', seedOf('$id'), '', pos: at)];
}

/// GET_PLACE_DETAIL
class Place {
  const Place(
      {required this.id, required this.name, required this.type, required this.typeName, required this.summary, required this.lat, required this.lng, required this.elevationM, required this.visited, required this.visits, required this.wishlisted, required this.visitorsCount, required this.seed, required this.provinceName, this.photoUrls = const []});
  final List<String> photoUrls; // ảnh công khai của cộng đồng
  final String id, name, type, typeName, summary, provinceName;
  final double lat, lng;
  final int elevationM, visits, visitorsCount, seed;
  final bool visited, wishlisted;
  factory Place.fromJson(Json j) => Place(
        id: j['place_id'],
        name: j['name'],
        type: j['type'],
        typeName: j['type_name'],
        summary: j['summary'],
        lat: (j['lat'] as num).toDouble(),
        lng: (j['lng'] as num).toDouble(),
        elevationM: j['elevation_m'],
        visited: j['visited'],
        visits: j['visits'],
        wishlisted: j['wishlisted'],
        visitorsCount: j['visitors_count'],
        seed: j['seed'],
        provinceName: j['province']['name'],
      );
  /// GET_PLACE_DETAIL.
  factory Place.fromApi(Json j) => Place(
        id: _s(j['place_id']),
        name: _s(j['name']),
        type: _s(j['type']),
        typeName: _s(j['type_name']),
        summary: _s(j['summary']),
        lat: _d(j['lat']),
        lng: _d(j['lng']),
        elevationM: _i(j['elevation_m']),
        visited: j['my_state']?['visited'] == true,
        visits: _i(j['my_state']?['visits']),
        wishlisted: j['my_state']?['wishlisted'] == true,
        visitorsCount: _i(j['visitors_count']),
        seed: seedOf(j['place_id']),
        provinceName: _s(j['province']?['name']),
        photoUrls: [for (final p in (j['photos'] as List? ?? const [])) ?imageUrl(p['url'])],
      );

  Place copyWith({bool? wishlisted, bool? visited}) => Place(
      id: id, name: name, type: type, typeName: typeName, summary: summary, lat: lat, lng: lng, elevationM: elevationM, visited: visited ?? this.visited,
      visits: visits, wishlisted: wishlisted ?? this.wishlisted, visitorsCount: visitorsCount, seed: seed, provinceName: provinceName, photoUrls: photoUrls);
}

/// GET_DESTINATION_PAGE
class DestinationPage {
  const DestinationPage(
      {required this.slug, required this.name, required this.regionName, required this.heroSeed, required this.stamped, this.stampedAt, required this.seasonText, required this.placesCount, required this.myVisits, required this.typesCount, required this.placeIds, this.heroUrl});
  final String? heroUrl;
  final String slug, name, regionName, seasonText;
  final int heroSeed, placesCount, myVisits, typesCount;
  final bool stamped;
  final DateTime? stampedAt;
  final List<String> placeIds;
  factory DestinationPage.fromJson(Json j) => DestinationPage(
        slug: j['slug'],
        name: j['name'],
        regionName: j['region_name'],
        heroSeed: j['hero_seed'],
        stamped: j['my_status']['stamped'],
        stampedAt: _dt(j['my_status']['stamped_at']),
        seasonText: j['best_season']['text'],
        placesCount: j['stats']['places_count'],
        myVisits: j['stats']['my_visits'],
        typesCount: j['stats']['types_count'],
        placeIds: List<String>.from(j['place_ids']),
      );

  /// GET_DESTINATION_PAGE — kèm danh sách địa điểm rút gọn (places_by_type) để khỏi gọi chi tiết từng nơi.
  static (DestinationPage, List<Place>) fromApi(Json j) {
    final pts = {for (final p in (j['map_points'] as List? ?? const [])) _s(p['place_id']): p};
    final places = <Place>[
      for (final g in (j['places_by_type'] as List? ?? const []))
        for (final i in (g['items'] as List? ?? const []))
          Place(
            id: _s(i['place_id']),
            name: _s(i['name']),
            type: _s(g['type']),
            typeName: _s(g['type_name']),
            summary: _s(i['summary']),
            lat: _d(pts[i['place_id']]?['lat']),
            lng: _d(pts[i['place_id']]?['lng']),
            elevationM: 0,
            visited: i['visited_by_me'] == true,
            visits: 0,
            wishlisted: i['wishlisted'] == true,
            visitorsCount: 0,
            seed: seedOf(i['place_id']),
            provinceName: _s(j['name']),
          ),
    ];
    final page = DestinationPage(
      slug: _s(j['slug']),
      name: _s(j['name']),
      regionName: _s(j['region_name']),
      heroSeed: seedOf(j['slug']),
      heroUrl: imageUrl(j['hero_url']),
      stamped: j['my_status']?['stamped'] == true,
      stampedAt: _dt(j['my_status']?['stamped_at']),
      seasonText: _s(j['best_season']?['text']),
      placesCount: _i(j['stats']?['places_count']),
      myVisits: _i(j['stats']?['my_visits']),
      typesCount: _i(j['stats']?['types_count']),
      placeIds: [for (final p in places) p.id],
    );
    return (page, places);
  }
}

/// GET_DESTINATION_GUIDE
class Guide {
  const Guide(this.durations, this.faq);
  final Map<String, List<({int day, int distanceKm, List<({String part, List<String> items})> slots})>> durations;
  final List<({String question, String answer})> faq;
  factory Guide.fromJson(Json j) => Guide({
        for (final e in (j['durations'] as Json).entries)
          e.key: [
            for (final d in e.value as List)
              (
                day: d['day'] as int,
                distanceKm: d['distance_km'] as int,
                slots: [for (final s in d['slots'] as List) (part: s['part'] as String, items: List<String>.from(s['items']))]
              )
          ]
      }, [
        for (final f in j['faq'] as List) (question: f['question'] as String, answer: f['answer'] as String)
      ]);
}

/// GET_COMMUNITY_FEED / GET_EXPLORE_HOME → featured
class FeedItem {
  const FeedItem(
      {required this.tripId, this.authorId = '', required this.author, required this.authorSeed, required this.title, required this.coverSeed, required this.days, required this.distanceKm, required this.photos, required this.newStamps, required this.likes, required this.comments, required this.likedByMe, required this.place, required this.route, required this.publishedAt, this.coverUrl, this.authorAvatar});
  final String? coverUrl, authorAvatar;
  final String tripId, author, title, place;

  /// user_id (UUID) của tác giả — rỗng với dữ liệu mẫu.
  final String authorId;
  final int authorSeed, coverSeed, days, photos, likes, comments;
  final double distanceKm;
  final List<String> newStamps;
  final bool likedByMe;
  final List<LatLng> route;
  final DateTime publishedAt;
  factory FeedItem.fromJson(Json j) => FeedItem(
        tripId: j['trip_id'],
        author: j['author']['display_name'],
        authorSeed: j['author']['seed'],
        title: j['title'],
        coverSeed: j['cover_seed'],
        days: j['days'],
        distanceKm: (j['distance_km'] as num).toDouble(),
        photos: j['photos_count'],
        newStamps: List<String>.from(j['new_stamps']),
        likes: j['likes_count'],
        comments: j['comments_count'],
        likedByMe: j['liked_by_me'],
        place: j['place'],
        route: [for (final p in j['route'] as List) LatLng.fromList(p)],
        publishedAt: _dt(j['published_at'])!,
      );
  /// GET_COMMUNITY_FEED item / GET_EXPLORE_HOME.featured_trips item.
  factory FeedItem.fromApi(Json j) => FeedItem(
        tripId: _s(j['trip_id']),
        authorId: _s(j['author']?['user_id']),
        author: _s(j['author']?['display_name']).isEmpty ? 'Lữ khách' : _s(j['author']?['display_name']),
        authorSeed: seedOf(j['author']?['user_id']),
        title: _s(j['title']).isEmpty ? 'Hành trình' : _s(j['title']),
        coverSeed: seedOf(j['trip_id']),
        coverUrl: imageUrl(j['cover_url']),
        authorAvatar: imageUrl(j['author']?['avatar_url']),
        days: _i(j['days']),
        distanceKm: _d(j['distance_km']),
        photos: _i(j['photos_count']),
        newStamps: [for (final s in (j['new_stamps'] as List? ?? const [])) '$s'],
        likes: _i(j['likes_count']),
        comments: _i(j['comments_count']),
        likedByMe: j['liked_by_me'] == true,
        place: '',
        route: routeOf(j['route_preview']),
        publishedAt: _dt(j['published_at']) ?? DateTime.now(),
      );

  FeedItem withLike(bool liked, int likes) => FeedItem(
      tripId: tripId, authorId: authorId, author: author, authorSeed: authorSeed, title: title, coverSeed: coverSeed, days: days, distanceKm: distanceKm, photos: photos,
      newStamps: newStamps, likes: likes, comments: comments, likedByMe: liked, place: place, route: route, publishedAt: publishedAt, coverUrl: coverUrl, authorAvatar: authorAvatar);

  FeedItem toggleLike() => FeedItem(
      tripId: tripId, authorId: authorId, author: author, authorSeed: authorSeed, title: title, coverSeed: coverSeed, days: days, distanceKm: distanceKm, photos: photos,
      newStamps: newStamps, likes: likes + (likedByMe ? -1 : 1), comments: comments, likedByMe: !likedByMe, place: place, route: route, publishedAt: publishedAt, coverUrl: coverUrl, authorAvatar: authorAvatar);
}

class AppNotification {
  const AppNotification(this.id, this.type, this.text, this.seed, this.at, this.read, {this.avatar});
  final String? avatar;
  final String id, type, text;
  final int seed;
  final DateTime at;
  final bool read;
  factory AppNotification.fromJson(Json j) => AppNotification(j['id'], j['type'], j['text'], j['seed'], _dt(j['at'])!, j['read']);

  /// LIST_NOTIFICATIONS item — server có thể không trả `text`: tự dựng câu từ type + actor.
  factory AppNotification.fromApi(Json j) {
    final who = _s(j['actor']?['display_name']).isEmpty ? 'Một lữ khách' : _s(j['actor']?['display_name']);
    final type = _s(j['type']);
    final text = _s(j['text']).isNotEmpty
        ? _s(j['text'])
        : switch (type) {
            'like' => '$who đã thích hành trình của bạn.',
            'comment' => '$who đã bình luận hành trình của bạn.',
            'follow' => '$who bắt đầu theo dõi bạn.',
            'milestone' => 'Bạn vừa đạt một cột mốc mới!',
            _ => 'Bạn có thông báo mới.',
          };
    return AppNotification(_s(j['notification_id']), type, text, seedOf(j['actor']?['user_id'] ?? j['notification_id']), _dt(j['created_at']) ?? DateTime.now(), j['read'] == true,
        avatar: imageUrl(j['actor']?['avatar_url']));
  }
}

class Comment {
  const Comment(this.id, this.author, this.seed, this.text, this.at, {this.mine = false, this.avatar});
  final String? avatar;
  final bool mine;
  final String id, author, text;
  final int seed;
  final DateTime at;
  factory Comment.fromJson(Json j) => Comment(j['id'], j['author'], j['seed'], j['text'], _dt(j['at'])!);
  factory Comment.fromApi(Json j) => Comment(_s(j['comment_id']), _s(j['author']?['display_name']).isEmpty ? 'Lữ khách' : _s(j['author']?['display_name']),
      seedOf(j['author']?['user_id']), _s(j['text']), _dt(j['created_at']) ?? DateTime.now(), mine: j['is_mine'] == true, avatar: imageUrl(j['author']?['avatar_url']));
}

/// GET_MY_PROFILE
class Profile {
  const Profile(
      {required this.userId, required this.username, required this.displayName, required this.bio, required this.avatarSeed, required this.followers, required this.following, required this.isPro, required this.vnStamped, required this.vnTotal, required this.countries, required this.distanceKm, this.isFollowing = false, this.recentTrips = const [], this.avatarUrl});
  final String? avatarUrl;

  /// Tối đa 5 chuyến gần nhất mà người xem được phép thấy (GET_PUBLIC_PROFILE).
  final List<FeedItem> recentTrips;
  final String userId, username, displayName, bio;
  final bool isFollowing;
  final int avatarSeed, followers, following, vnStamped, vnTotal, countries, distanceKm;
  final bool isPro;
  factory Profile.fromJson(Json j) => Profile(
        userId: j['user_id'],
        username: j['username'],
        displayName: j['display_name'],
        bio: j['bio'],
        avatarSeed: j['avatar_seed'],
        followers: j['followers_count'],
        following: j['following_count'],
        isPro: j['is_pro'],
        vnStamped: j['passport_mini']['vn_stamped'],
        vnTotal: j['passport_mini']['vn_total'],
        countries: j['passport_mini']['countries_stamped'],
        distanceKm: j['passport_mini']['total_distance_km'],
      );

  /// GET_MY_PROFILE / GET_PUBLIC_PROFILE.
  factory Profile.fromApi(Json j) => Profile(
        userId: _s(j['user_id']),
        username: _s(j['username']),
        displayName: _s(j['display_name']).isEmpty ? 'Lữ khách Stampa' : _s(j['display_name']),
        bio: _s(j['bio']),
        avatarSeed: seedOf(j['user_id']),
        avatarUrl: imageUrl(j['avatar_url']),
        followers: _i(j['followers_count']),
        following: _i(j['following_count']),
        isPro: j['is_pro'] == true,
        vnStamped: _i(j['passport_mini']?['vn_stamped']),
        vnTotal: _i(j['passport_mini']?['vn_total']),
        countries: _i(j['passport_mini']?['countries_stamped']),
        distanceKm: _d(j['passport_mini']?['total_distance_km']).round(),
        isFollowing: j['is_following'] == true,
        recentTrips: [for (final t in (j['recent_trips'] as List? ?? const [])) FeedItem.fromApi((t as Map).cast())],
      );
}

class ProPlan {
  const ProPlan(this.plan, this.label, this.price, this.per, this.badge, this.trialDays);
  final String plan, label, price, per;
  final String? badge;
  final int trialDays;
  factory ProPlan.fromJson(Json j) => ProPlan(j['plan'], j['label'], j['price'], j['per'], j['badge'], j['trial_days']);

  /// GET_PRO_PLANS — giá thật đến từ App Store / Google Play (chưa tích hợp), tạm hiển thị giá niêm yết.
  factory ProPlan.fromApi(Json j) {
    final yearly = _s(j['plan']).contains('year');
    return ProPlan(_s(j['plan']), yearly ? 'Năm' : 'Tháng', yearly ? '419.000 ₫' : '59.000 ₫', yearly ? '/năm' : '/tháng', j['badge'] as String?, _i(j['trial_days']));
  }
}

/// LIST_FOLLOWS → item
class FollowUser {
  const FollowUser({required this.userId, required this.name, required this.username, required this.isFollowing, this.avatar});
  final String? avatar;
  final String userId, name, username;
  final bool isFollowing;
  int get seed => seedOf(userId);
  factory FollowUser.fromApi(Json j) => FollowUser(
        userId: _s(j['user_id']),
        name: _s(j['display_name']).isEmpty ? 'Lữ khách Stampa' : _s(j['display_name']),
        username: _s(j['username']),
        isFollowing: j['is_following'] == true,
        avatar: imageUrl(j['avatar_url']),
      );
}

/// GET_STAMP_DETAIL
class StampDetail {
  const StampDetail({required this.method, required this.stampedAt, required this.visits, required this.trips});
  final String method;
  final DateTime? stampedAt;
  final int visits;
  final List<({String id, String title, DateTime? startedAt, int days, double distanceKm, String? coverUrl})> trips;
  factory StampDetail.fromApi(Json j) => StampDetail(
        method: _s(j['method']),
        stampedAt: _dt(j['stamped_at']),
        visits: _i(j['visits_count']),
        trips: [
          for (final t in (j['trips'] as List? ?? const []))
            (id: _s(t['trip_id']), title: _s(t['title']), startedAt: _dt(t['started_at']), days: _i(t['days']), distanceKm: _d(t['distance_km']), coverUrl: imageUrl(t['cover_url']))
        ],
      );
}

/// GET_MAP_OVERVIEW
class MapOverview {
  const MapOverview({this.routes = const {}, this.clusters = const []});
  final Map<String, List<LatLng>> routes; // trip_id → tuyến rút gọn
  final List<({String tripId, LatLng pos, int count})> clusters;
  factory MapOverview.fromApi(Json j) => MapOverview(
        routes: {for (final r in (j['routes'] as List? ?? const [])) _s(r['trip_id']): routeOf(r['polyline'])},
        clusters: [for (final c in (j['photo_clusters'] as List? ?? const [])) (tripId: _s(c['trip_id']), pos: LatLng(_d(c['lat']), _d(c['lng'])), count: _i(c['count']))],
      );
}
