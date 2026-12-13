// Model khớp phần `data` của các API trong docs/api/stampaapp_api_orders_full.md (rút gọn cho bản mock).

typedef Json = Map<String, dynamic>;

DateTime? _dt(Object? v) => v == null ? null : DateTime.parse(v as String);

class LatLng {
  const LatLng(this.lat, this.lng);
  final double lat, lng;
  factory LatLng.fromList(List<dynamic> l) => LatLng((l[0] as num).toDouble(), (l[1] as num).toDouble());
}

/// Danh mục con dấu (assets/stamps/index.json ⇐ GET_DESTINATIONS / GET_REGIONS_CATALOG).
class Destination {
  const Destination({required this.slug, required this.name, required this.recommendedFrame, required this.icon, required this.landmarkVi, required this.landmarkEn});
  final String slug, name, recommendedFrame, icon, landmarkVi, landmarkEn;
  factory Destination.fromJson(Json j) => Destination(
      slug: j['slug'], name: j['name'], recommendedFrame: j['frame'], icon: j['icon'], landmarkVi: j['landmark_vi'], landmarkEn: j['landmark_en']);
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
  const MyStamp({required this.slug, required this.stampedAt, required this.method, required this.frame, required this.tripsCount});
  final String slug, method, frame;
  final DateTime stampedAt;
  final int tripsCount;
  factory MyStamp.fromJson(Json j) =>
      MyStamp(slug: j['slug'], stampedAt: _dt(j['stamped_at'])!, method: j['method'], frame: j['frame'], tripsCount: j['trips_count'] ?? 0);
}

/// GET_PASSPORT_SUMMARY
class PassportSummary {
  const PassportSummary(
      {required this.stamped, required this.total, required this.percent, required this.distanceKm, required this.movingSeconds, required this.tripsCount, required this.landmarks, required this.likes, required this.extremeTouched, required this.extremeTotal});
  final int stamped, total, tripsCount, landmarks, likes, movingSeconds, extremeTouched, extremeTotal;
  final double percent, distanceKm;
  factory PassportSummary.fromJson(Json j) => PassportSummary(
        stamped: j['headline']['stamped'],
        total: j['headline']['total'],
        percent: (j['headline']['percent'] as num).toDouble(),
        distanceKm: (j['stats']['distance_km'] as num).toDouble(),
        movingSeconds: j['stats']['moving_seconds'],
        tripsCount: j['stats']['trips_count'],
        landmarks: j['stats']['landmarks_count'],
        likes: j['stats']['likes_received'],
        extremeTouched: j['quick']['extreme_points']['touched'],
        extremeTotal: j['quick']['extreme_points']['total'],
      );
}

class ExtremePoint {
  const ExtremePoint({required this.code, required this.name, required this.province, required this.touched, this.touchedAt});
  final String code, name, province;
  final bool touched;
  final DateTime? touchedAt;
  factory ExtremePoint.fromJson(Json j) =>
      ExtremePoint(code: j['code'], name: j['name'], province: j['province'], touched: j['touched'], touchedAt: _dt(j['touched_at']));
}

class PlaceType {
  const PlaceType(this.code, this.name, this.color);
  final String code, name;
  final int color;
  factory PlaceType.fromJson(Json j) => PlaceType(j['code'], j['name'], int.parse('FF${(j['color'] as String).substring(1)}', radix: 16));
}

class VisitedGroup {
  const VisitedGroup(this.type, this.typeName, this.items);
  final String type, typeName;
  final List<({String id, String name, String province, int visits})> items;
  factory VisitedGroup.fromJson(Json j) => VisitedGroup(j['type'], j['type_name'], [
        for (final i in j['items'] as List) (id: i['place_id'] as String, name: i['name'] as String, province: i['province'] as String, visits: i['visits'] as int)
      ]);
}

class Badge {
  const Badge(this.code, this.name, this.progress, this.target);
  final String code, name;
  final int progress, target;
  factory Badge.fromJson(Json j) => Badge(j['code'], j['name'], j['progress'], j['target']);
}

class Photo {
  const Photo(this.id, this.seed, this.caption);
  final String id, caption;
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
      {required this.id, required this.title, required this.visibility, required this.startedAt, required this.endedAt, required this.days, required this.distanceKm, required this.movingSeconds, required this.stamps, required this.likes, required this.comments, required this.route, required this.dayDetails, required this.photosCount, required this.coverSeed});
  final String id, title, visibility;
  final DateTime startedAt, endedAt;
  final int days, movingSeconds, likes, comments, photosCount, coverSeed;
  final double distanceKm;
  final List<String> stamps;
  final List<LatLng> route;
  final List<TripDay> dayDetails;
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
}

/// GET_PLACE_DETAIL
class Place {
  const Place(
      {required this.id, required this.name, required this.type, required this.typeName, required this.summary, required this.lat, required this.lng, required this.elevationM, required this.visited, required this.visits, required this.wishlisted, required this.visitorsCount, required this.seed, required this.provinceName});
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
  Place copyWith({bool? wishlisted, bool? visited}) => Place(
      id: id, name: name, type: type, typeName: typeName, summary: summary, lat: lat, lng: lng, elevationM: elevationM, visited: visited ?? this.visited,
      visits: visits, wishlisted: wishlisted ?? this.wishlisted, visitorsCount: visitorsCount, seed: seed, provinceName: provinceName);
}

/// GET_DESTINATION_PAGE
class DestinationPage {
  const DestinationPage(
      {required this.slug, required this.name, required this.regionName, required this.heroSeed, required this.stamped, this.stampedAt, required this.seasonText, required this.placesCount, required this.myVisits, required this.typesCount, required this.placeIds});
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
      {required this.tripId, required this.author, required this.authorSeed, required this.title, required this.coverSeed, required this.days, required this.distanceKm, required this.photos, required this.newStamps, required this.likes, required this.comments, required this.likedByMe, required this.place, required this.route, required this.publishedAt});
  final String tripId, author, title, place;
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
  FeedItem toggleLike() => FeedItem(
      tripId: tripId, author: author, authorSeed: authorSeed, title: title, coverSeed: coverSeed, days: days, distanceKm: distanceKm, photos: photos,
      newStamps: newStamps, likes: likes + (likedByMe ? -1 : 1), comments: comments, likedByMe: !likedByMe, place: place, route: route, publishedAt: publishedAt);
}

class AppNotification {
  const AppNotification(this.id, this.type, this.text, this.seed, this.at, this.read);
  final String id, type, text;
  final int seed;
  final DateTime at;
  final bool read;
  factory AppNotification.fromJson(Json j) => AppNotification(j['id'], j['type'], j['text'], j['seed'], _dt(j['at'])!, j['read']);
}

class Comment {
  const Comment(this.id, this.author, this.seed, this.text, this.at);
  final String id, author, text;
  final int seed;
  final DateTime at;
  factory Comment.fromJson(Json j) => Comment(j['id'], j['author'], j['seed'], j['text'], _dt(j['at'])!);
}

/// GET_MY_PROFILE
class Profile {
  const Profile(
      {required this.userId, required this.username, required this.displayName, required this.bio, required this.avatarSeed, required this.followers, required this.following, required this.isPro, required this.vnStamped, required this.vnTotal, required this.countries, required this.distanceKm});
  final String userId, username, displayName, bio;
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
}

class ProPlan {
  const ProPlan(this.plan, this.label, this.price, this.per, this.badge, this.trialDays);
  final String plan, label, price, per;
  final String? badge;
  final int trialDays;
  factory ProPlan.fromJson(Json j) => ProPlan(j['plan'], j['label'], j['price'], j['per'], j['badge'], j['trial_days']);
}
