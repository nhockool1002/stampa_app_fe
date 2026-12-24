import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api/api_client.dart';
import 'local/offline_store.dart';
import 'media/photo_prep.dart';
import 'models.dart';
import 'providers.dart';

/// Ảnh thêm từ máy này, lưu theo chuyến ở kv `trip_photos:<tripId>`.
/// `photoId` có giá trị sau khi ATTACH_TRIP_PHOTOS thành công.
class LocalPhoto {
  const LocalPhoto({required this.file, required this.takenAt, this.lat, this.lng, this.photoId});
  final String file; // tên tệp trong PhotoFiles
  final DateTime takenAt;
  final double? lat, lng;
  final String? photoId;

  factory LocalPhoto.fromJson(Map<String, dynamic> j) => LocalPhoto(
      file: j['file'] as String,
      takenAt: DateTime.fromMillisecondsSinceEpoch(j['t'] as int),
      lat: (j['lat'] as num?)?.toDouble(),
      lng: (j['lng'] as num?)?.toDouble(),
      photoId: j['photo_id'] as String?);
  Map<String, Object?> toJson() => {'file': file, 't': takenAt.millisecondsSinceEpoch, 'lat': lat, 'lng': lng, 'photo_id': photoId};
  LocalPhoto withId(String id) => LocalPhoto(file: file, takenAt: takenAt, lat: lat, lng: lng, photoId: id);
}

/// Đọc / ghi danh sách ảnh của chuyến. Các lần ghi chạy nối tiếp để không ghi đè lẫn nhau.
class TripPhotoStore {
  TripPhotoStore(this.store);
  final OfflineStore store;
  static Future<void> _tail = Future.value();

  Future<List<LocalPhoto>> list(String tripId) async {
    final raw = await store.kvGet('trip_photos:$tripId');
    return raw == null || raw.isEmpty ? const [] : [for (final j in jsonDecode(raw) as List) LocalPhoto.fromJson((j as Map).cast())];
  }

  Future<void> edit(String tripId, List<LocalPhoto> Function(List<LocalPhoto>) f) {
    final next = _tail.then((_) async {
      final l = f([...await list(tripId)]);
      await store.kvSet('trip_photos:$tripId', l.isEmpty ? '' : jsonEncode([for (final p in l) p.toJson()]));
    });
    _tail = next.catchError((_) {});
    return next;
  }
}

/// Thao tác trên chuyến đi của mình: UPDATE_TRIP, DELETE_TRIP, REQUEST_MEDIA_UPLOAD + ATTACH_TRIP_PHOTOS, DELETE_TRIP_PHOTO.
class TripActions {
  TripActions(this.ref);
  final Ref ref;

  OfflineStore get _store => ref.read(offlineStoreProvider);
  TripPhotoStore get photos => TripPhotoStore(_store);

  void _refresh(String tripId) {
    ref.invalidate(myTripsProvider);
    ref.invalidate(tripProvider(tripId));
    ref.invalidate(mapOverviewProvider);
    ref.invalidate(syncProvider);
  }

  /// Đổi tên / quyền xem. Chuyến ghi trên máy chưa đồng bộ: lưu tại máy và xếp hàng gửi sau.
  Future<void> update(Trip t, {String? title, String? visibility}) async {
    final body = {'title': ?title, 'visibility': ?visibility};
    if (t.isLocal) {
      final sid = await serverTripId(_store, t.id);
      if (sid != null && ref.read(useApiProvider)) {
        await ref.read(repoProvider).send('UPDATE_TRIP', {'trip_id': sid, ...body});
      } else {
        await _store.enqueue('UPDATE_TRIP', {'trip_id': t.id, ...body});
      }
      final raw = await _store.kvGet('trip_meta:${t.id}');
      await _store.kvSet('trip_meta:${t.id}', jsonEncode({...?(raw == null || raw.isEmpty ? null : jsonDecode(raw) as Map), ...body}));
    } else {
      await ref.read(repoProvider).send('UPDATE_TRIP', {'trip_id': t.id, ...body});
    }
    _refresh(t.id);
    if (visibility != null) ref.invalidate(feedProvider);
  }

  /// Xoá chuyến; con dấu đã nhận được giữ lại (`keep_stamps: true`).
  Future<void> delete(Trip t) async {
    final sid = await serverTripId(_store, t.id);
    if (sid != null && ref.read(useApiProvider)) {
      try {
        await ref.read(repoProvider).send('DELETE_TRIP', {'trip_id': sid, 'keep_stamps': true});
      } on ApiException catch (e) {
        if (e.code != 'STAMPA_TRIP_NOT_FOUND') rethrow; // server đã xoá từ trước → chỉ cần dọn trên máy
      }
    }
    // Bỏ các yêu cầu đang chờ của chuyến này (giữ CLAIM_STAMP: con dấu không mất theo chuyến).
    for (final q in await _store.pending(limit: 100000)) {
      if (q.endpoint == 'CLAIM_STAMP') continue;
      final p = jsonDecode(q.payload) as Map;
      if (p['trip_id'] == t.id || p['client_trip_id'] == t.id) await _store.markSynced(q.id);
    }
    for (final p in await photos.list(t.id)) {
      await PhotoFiles.delete(p.file);
    }
    await photos.edit(t.id, (_) => const []);
    if (t.isLocal) await _store.deleteTrip(t.id);
    _refresh(t.id);
    ref.invalidate(feedProvider);
  }

  /// Lưu ảnh đã xử lý vào máy rồi xếp hàng tải lên (chạy cả khi mất mạng).
  /// [endedAt]: ảnh không có giờ chụp được đặt trong khoảng thời gian của chuyến.
  Future<void> addPhoto(String tripId, PreparedPhoto p, {DateTime? endedAt, double? lat, double? lng}) async {
    final now = DateTime.now();
    final taken = p.takenAt ?? (endedAt != null && endedAt.isBefore(now) ? endedAt : now);
    final item = LocalPhoto(file: '${newClientId()}.jpg', takenAt: taken, lat: p.lat ?? lat, lng: p.lng ?? lng);
    await PhotoFiles.save(item.file, p.jpeg);
    await photos.edit(tripId, (l) => [...l, item]);
    await _store.enqueue(uploadPhotoTask, {
      'trip_id': tripId,
      'local_trip_id': tripId,
      'file': item.file,
      'taken_at': taken.toUtc().toIso8601String(),
      'lat': ?item.lat,
      'lng': ?item.lng,
    });
    _refresh(tripId);
  }

  Future<void> deletePhoto(Trip t, Photo p) async {
    final local = (await photos.list(t.id)).where((l) => l.file == p.file || (l.photoId != null && l.photoId == p.id)).firstOrNull;
    final photoId = local == null ? p.id : local.photoId;
    if (photoId != null) {
      final sid = await serverTripId(_store, t.id);
      await ref.read(repoProvider).send('DELETE_TRIP_PHOTO', {
        'trip_id': sid ?? t.id,
        'photo_ids': [photoId]
      });
    }
    if (local != null) {
      for (final q in await _store.pending(limit: 100000)) {
        if (q.endpoint == uploadPhotoTask && (jsonDecode(q.payload) as Map)['file'] == local.file) await _store.markSynced(q.id);
      }
      await photos.edit(t.id, (l) => l.where((x) => x.file != local.file).toList());
      await PhotoFiles.delete(local.file);
    }
    _refresh(t.id);
  }
}

/// Việc trong hàng đợi (không phải mã API): tải 1 ảnh lên rồi gắn vào chuyến.
const uploadPhotoTask = 'UPLOAD_TRIP_PHOTO';

final tripActionsProvider = Provider<TripActions>(TripActions.new);

/// trip_id phía server của một chuyến. null = chuyến ghi trên máy, chưa đồng bộ.
Future<String?> serverTripId(OfflineStore store, String id) async {
  final m = await store.kvGet('trip_map:$id');
  if (m != null && m.isNotEmpty) return m;
  if ((await store.activeTrip())?.trip.id == id) return null;
  return (await store.finishedTrips()).any((t) => t.trip.id == id) ? null : id;
}

/// Ghép ảnh lưu trên máy vào chuyến: ảnh server có bản gốc trên máy → hiện ảnh thật; ảnh chờ tải / không có toạ độ → thêm vào đúng ngày.
Future<Trip> withLocalPhotos(OfflineStore store, Trip t) async {
  final mine = await TripPhotoStore(store).list(t.id);
  if (mine.isEmpty || t.dayDetails.isEmpty) return t;
  final byId = {for (final l in mine) if (l.photoId != null) l.photoId!: l};
  final shown = <String>{for (final d in t.dayDetails) for (final p in d.photos) p.id};
  Future<Photo> toPhoto(LocalPhoto l) async => Photo(l.photoId ?? l.file, seedOf(l.file), '',
      file: l.file, path: await PhotoFiles.path(l.file), pos: l.lat == null || l.lng == null ? null : LatLng(l.lat!, l.lng!));
  final days = <TripDay>[];
  for (var i = 0; i < t.dayDetails.length; i++) {
    final d = t.dayDetails[i];
    final next = i + 1 < t.dayDetails.length ? t.dayDetails[i + 1].date : null;
    days.add(TripDay(d.day, d.date, d.distanceKm, d.places, [
      for (final p in d.photos) byId[p.id] == null ? p : await toPhoto(byId[p.id]!),
      for (final l in mine)
        if (!shown.contains(l.photoId) && (i == 0 || !_dayOf(l.takenAt).isBefore(_dayOf(d.date))) && (next == null || _dayOf(l.takenAt).isBefore(_dayOf(next)))) await toPhoto(l),
    ]));
  }
  final extra = mine.where((l) => !shown.contains(l.photoId)).length;
  return t.copyWith(dayDetails: days, photosCount: t.isLocal ? mine.length : t.photosCount + mine.where((l) => l.photoId == null).length.clamp(0, extra));
}

DateTime _dayOf(DateTime t) => DateTime(t.year, t.month, t.day);
