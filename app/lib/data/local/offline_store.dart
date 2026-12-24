import 'dart:convert';

import 'package:drift/drift.dart';

import 'database.dart';

/// Lớp lưu trữ trên máy mà phần còn lại của app dùng.
/// - [DriftOfflineStore]: SQLite thật (iOS / Android / test).
/// - [MemoryOfflineStore]: bản trong bộ nhớ cho web preview (drift trên web cần thêm sqlite3.wasm).
abstract class OfflineStore {
  // Chuyến đi
  Future<void> startTrip({required String id, required String title, required DateTime startedAt});
  Future<void> appendPoints(String tripId, int seq, List<({DateTime t, double lat, double lng, double? alt})> points);
  Future<void> updateTrip(String id, {String? status, double? distanceM, int? movingSeconds, double? altitudeM, int? photos, DateTime? endedAt, int? lastSeq});
  Future<({LocalTrip trip, List<TrackPoint> points})?> activeTrip();
  Future<List<({LocalTrip trip, List<TrackPoint> points})>> finishedTrips();
  Future<void> deleteTrip(String id);

  // Con dấu
  Future<List<StampClaim>> claims(String country);
  Future<bool> saveClaim(StampClaim claim); // false nếu tỉnh đã có dấu
  Future<void> setFrame(String country, String slug, String frame, {String set = 'VN-63'});
  Future<void> setStampDate(String country, String slug, DateTime date, {String set = 'VN-63'});
  Future<void> deleteClaim(String country, String slug, {String set = 'VN-63'});

  // Muốn đến
  Future<Set<String>?> wishlist(); // null = chưa khởi tạo lần nào
  Future<void> setWishlisted(String id, bool on);
  Future<void> seedWishlist(Set<String> ids);

  // Hàng đợi đồng bộ
  Future<void> enqueue(String endpoint, Map<String, Object?> payload);
  Future<List<SyncQueueData>> pending({int limit = 50});
  Future<int> pendingCount();
  Future<void> markSynced(int id);
  Future<void> markFailed(int id, String error);

  // Khoá–giá trị
  Future<String?> kvGet(String key);
  Future<void> kvSet(String key, String value);
}

class DriftOfflineStore implements OfflineStore {
  DriftOfflineStore(this.db);
  final AppDatabase db;

  @override
  Future<void> startTrip({required String id, required String title, required DateTime startedAt}) =>
      db.into(db.localTrips).insertOnConflictUpdate(LocalTripsCompanion.insert(id: id, title: title, startedAt: startedAt, status: 'recording'));

  @override
  Future<void> appendPoints(String tripId, int seq, List<({DateTime t, double lat, double lng, double? alt})> points) => db.batch((b) {
        b.insertAll(db.trackPoints, [
          for (final p in points) TrackPointsCompanion.insert(tripId: tripId, seq: seq, t: p.t, lat: p.lat, lng: p.lng, altM: Value(p.alt)),
        ]);
      });

  @override
  Future<void> updateTrip(String id, {String? status, double? distanceM, int? movingSeconds, double? altitudeM, int? photos, DateTime? endedAt, int? lastSeq}) =>
      (db.update(db.localTrips)..where((t) => t.id.equals(id))).write(LocalTripsCompanion(
        status: status == null ? const Value.absent() : Value(status),
        distanceM: distanceM == null ? const Value.absent() : Value(distanceM),
        movingSeconds: movingSeconds == null ? const Value.absent() : Value(movingSeconds),
        altitudeM: altitudeM == null ? const Value.absent() : Value(altitudeM),
        photos: photos == null ? const Value.absent() : Value(photos),
        endedAt: endedAt == null ? const Value.absent() : Value(endedAt),
        lastSeq: lastSeq == null ? const Value.absent() : Value(lastSeq),
      ));

  Future<List<TrackPoint>> _points(String tripId) =>
      (db.select(db.trackPoints)..where((p) => p.tripId.equals(tripId))..orderBy([(p) => OrderingTerm(expression: p.t)])).get();

  @override
  Future<({LocalTrip trip, List<TrackPoint> points})?> activeTrip() async {
    final t = await (db.select(db.localTrips)..where((t) => t.status.isNotValue('finished'))..limit(1)).getSingleOrNull();
    return t == null ? null : (trip: t, points: await _points(t.id));
  }

  @override
  Future<List<({LocalTrip trip, List<TrackPoint> points})>> finishedTrips() async {
    final ts = await (db.select(db.localTrips)..where((t) => t.status.equals('finished'))..orderBy([(t) => OrderingTerm.desc(t.startedAt)])).get();
    return [for (final t in ts) (trip: t, points: await _points(t.id))];
  }

  @override
  Future<void> deleteTrip(String id) => (db.delete(db.localTrips)..where((t) => t.id.equals(id))).go();

  @override
  Future<List<StampClaim>> claims(String country) => (db.select(db.stampClaims)..where((c) => c.country.equals(country))).get();

  @override
  Future<bool> saveClaim(StampClaim claim) async {
    final id = await db.into(db.stampClaims).insert(claim, mode: InsertMode.insertOrIgnore);
    return id != 0 && await (db.select(db.stampClaims)..where((c) => c.clientClaimId.equals(claim.clientClaimId))).getSingleOrNull() != null;
  }

  @override
  Future<void> setFrame(String country, String slug, String frame, {String set = 'VN-63'}) =>
      (db.update(db.stampClaims)..where((c) => c.country.equals(country) & c.slug.equals(slug) & c.provinceSet.equals(set))).write(StampClaimsCompanion(frame: Value(frame)));

  @override
  Future<void> setStampDate(String country, String slug, DateTime date, {String set = 'VN-63'}) =>
      (db.update(db.stampClaims)..where((c) => c.country.equals(country) & c.slug.equals(slug) & c.provinceSet.equals(set))).write(StampClaimsCompanion(stampedAt: Value(date)));

  @override
  Future<void> deleteClaim(String country, String slug, {String set = 'VN-63'}) => (db.delete(db.stampClaims)..where((c) => c.country.equals(country) & c.slug.equals(slug) & c.provinceSet.equals(set))).go();

  @override
  Future<Set<String>?> wishlist() async {
    if (await kvGet('wishlist_seeded') == null) return null;
    return {for (final w in await db.select(db.wishlistItems).get()) w.targetId};
  }

  @override
  Future<void> setWishlisted(String id, bool on) => on
      ? db.into(db.wishlistItems).insertOnConflictUpdate(WishlistItemsCompanion.insert(targetId: id, savedAt: DateTime.now()))
      : (db.delete(db.wishlistItems)..where((w) => w.targetId.equals(id))).go();

  @override
  Future<void> seedWishlist(Set<String> ids) async {
    for (final id in ids) {
      await setWishlisted(id, true);
    }
    await kvSet('wishlist_seeded', '1');
  }

  @override
  Future<void> enqueue(String endpoint, Map<String, Object?> payload) =>
      db.into(db.syncQueue).insert(SyncQueueCompanion.insert(endpoint: endpoint, payload: jsonEncode(payload), createdAt: DateTime.now()));

  @override
  Future<List<SyncQueueData>> pending({int limit = 50}) => (db.select(db.syncQueue)..orderBy([(q) => OrderingTerm(expression: q.id)])..limit(limit)).get();

  @override
  Future<int> pendingCount() async => (await db.customSelect('SELECT COUNT(*) AS n FROM sync_queue').getSingle()).read<int>('n');

  @override
  Future<void> markSynced(int id) => (db.delete(db.syncQueue)..where((q) => q.id.equals(id))).go();

  @override
  Future<void> markFailed(int id, String error) =>
      db.customUpdate('UPDATE sync_queue SET attempts = attempts + 1, last_error = ? WHERE id = ?', variables: [Variable(error), Variable(id)], updates: {db.syncQueue});

  @override
  Future<String?> kvGet(String key) async => (await (db.select(db.kvCache)..where((k) => k.key.equals(key))).getSingleOrNull())?.value;

  @override
  Future<void> kvSet(String key, String value) =>
      db.into(db.kvCache).insertOnConflictUpdate(KvCacheCompanion.insert(key: key, value: value, updatedAt: DateTime.now()));
}

/// Bản trong bộ nhớ — cùng hành vi, mất dữ liệu khi tải lại trang (chỉ dùng cho web preview).
class MemoryOfflineStore implements OfflineStore {
  final _trips = <String, LocalTrip>{};
  final _points = <String, List<TrackPoint>>{};
  final _claims = <StampClaim>[];
  Set<String>? _wish;
  final _queue = <SyncQueueData>[];
  final _kv = <String, String>{};
  var _qid = 0, _pid = 0;

  @override
  Future<void> startTrip({required String id, required String title, required DateTime startedAt}) async =>
      _trips[id] = LocalTrip(id: id, title: title, startedAt: startedAt, status: 'recording', distanceM: 0, movingSeconds: 0, altitudeM: 0, photos: 0, lastSeq: -1);

  @override
  Future<void> appendPoints(String tripId, int seq, List<({DateTime t, double lat, double lng, double? alt})> points) async => (_points[tripId] ??= [])
      .addAll([for (final p in points) TrackPoint(id: ++_pid, tripId: tripId, seq: seq, t: p.t, lat: p.lat, lng: p.lng, altM: p.alt, synced: false)]);

  @override
  Future<void> updateTrip(String id, {String? status, double? distanceM, int? movingSeconds, double? altitudeM, int? photos, DateTime? endedAt, int? lastSeq}) async {
    final t = _trips[id];
    if (t == null) return;
    _trips[id] = t.copyWith(
        status: status, distanceM: distanceM, movingSeconds: movingSeconds, altitudeM: altitudeM, photos: photos, endedAt: endedAt == null ? const Value.absent() : Value(endedAt), lastSeq: lastSeq);
  }

  @override
  Future<({LocalTrip trip, List<TrackPoint> points})?> activeTrip() async {
    final t = _trips.values.where((t) => t.status != 'finished').firstOrNull;
    return t == null ? null : (trip: t, points: [...?_points[t.id]]);
  }

  @override
  Future<List<({LocalTrip trip, List<TrackPoint> points})>> finishedTrips() async =>
      [for (final t in _trips.values.where((t) => t.status == 'finished')) (trip: t, points: [...?_points[t.id]])];

  @override
  Future<void> deleteTrip(String id) async {
    _trips.remove(id);
    _points.remove(id);
  }

  @override
  Future<List<StampClaim>> claims(String country) async => _claims.where((c) => c.country == country).toList();

  @override
  Future<bool> saveClaim(StampClaim claim) async {
    if (_claims.any((c) => c.country == claim.country && c.slug == claim.slug && c.provinceSet == claim.provinceSet)) return false;
    _claims.add(claim);
    return true;
  }

  @override
  Future<void> setFrame(String country, String slug, String frame, {String set = 'VN-63'}) async {
    final i = _claims.indexWhere((c) => c.country == country && c.slug == slug && c.provinceSet == set);
    if (i >= 0) _claims[i] = _claims[i].copyWith(frame: frame);
  }

  @override
  Future<void> setStampDate(String country, String slug, DateTime date, {String set = 'VN-63'}) async {
    final i = _claims.indexWhere((c) => c.country == country && c.slug == slug && c.provinceSet == set);
    if (i >= 0) _claims[i] = _claims[i].copyWith(stampedAt: date);
  }

  @override
  Future<void> deleteClaim(String country, String slug, {String set = 'VN-63'}) async => _claims.removeWhere((c) => c.country == country && c.slug == slug && c.provinceSet == set);

  @override
  Future<Set<String>?> wishlist() async => _wish == null ? null : {..._wish!};
  @override
  Future<void> setWishlisted(String id, bool on) async => on ? (_wish ??= {}).add(id) : _wish?.remove(id);
  @override
  Future<void> seedWishlist(Set<String> ids) async => _wish = {...ids};

  @override
  Future<void> enqueue(String endpoint, Map<String, Object?> payload) async =>
      _queue.add(SyncQueueData(id: ++_qid, endpoint: endpoint, payload: jsonEncode(payload), createdAt: DateTime.now(), attempts: 0));
  @override
  Future<List<SyncQueueData>> pending({int limit = 50}) async => _queue.take(limit).toList();
  @override
  Future<int> pendingCount() async => _queue.length;
  @override
  Future<void> markSynced(int id) async => _queue.removeWhere((q) => q.id == id);
  @override
  Future<void> markFailed(int id, String error) async {
    final i = _queue.indexWhere((q) => q.id == id);
    if (i >= 0) _queue[i] = _queue[i].copyWith(attempts: _queue[i].attempts + 1, lastError: Value(error));
  }

  @override
  Future<String?> kvGet(String key) async => _kv[key];
  @override
  Future<void> kvSet(String key, String value) async => _kv[key] = value;
}
