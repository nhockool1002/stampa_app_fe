import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stampa/data/local/database.dart';
import 'package:stampa/data/local/offline_store.dart';

/// Kiểm tra lưu trữ offline trên SQLite thật (in-memory).
void main() {
  late AppDatabase db;
  late DriftOfflineStore store;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = DriftOfflineStore(db);
  });
  tearDown(() => db.close());

  test('Ghi hành trình: tạo chuyến, thêm lô điểm, khôi phục chuyến đang ghi, kết thúc', () async {
    final t0 = DateTime(2026, 2, 17, 6, 30);
    await store.startTrip(id: 'trip-1', title: 'Đà Lạt', startedAt: t0);
    await store.appendPoints('trip-1', 0, [
      for (var i = 0; i < 10; i++) (t: t0.add(Duration(seconds: i)), lat: 11.94 + i / 1000, lng: 108.45, alt: 1500.0),
    ]);
    await store.updateTrip('trip-1', distanceM: 1500, movingSeconds: 160, lastSeq: 0);

    final active = await store.activeTrip();
    expect(active!.trip.id, 'trip-1');
    expect(active.points.length, 10);
    expect(active.trip.lastSeq, 0);

    await store.updateTrip('trip-1', status: 'finished', endedAt: t0.add(const Duration(hours: 2)));
    expect(await store.activeTrip(), isNull);
    final done = await store.finishedTrips();
    expect(done.single.trip.distanceM, 1500);
    expect(done.single.points.length, 10);
  });

  test('Đóng dấu: mỗi tỉnh chỉ 1 dấu, đổi khuôn được lưu', () async {
    StampClaim claim(String id) =>
        StampClaim(clientClaimId: id, country: 'VN', slug: 'dak-nong', stampedAt: DateTime(2026, 3, 1), method: 'manual_checkin', frame: 'C', provinceSet: 'VN-63');
    expect(await store.saveClaim(claim('a')), isTrue);
    expect(await store.saveClaim(claim('b')), isFalse);
    await store.setFrame('VN', 'dak-nong', 'O');
    final list = await store.claims('VN');
    expect(list.single.frame, 'O');
  });

  test('Muốn đến + hàng đợi đồng bộ giữ đúng thứ tự', () async {
    expect(await store.wishlist(), isNull);
    await store.seedWishlist({'plc_tadung'});
    await store.setWishlisted('plc_pongour', true);
    await store.setWishlisted('plc_tadung', false);
    expect(await store.wishlist(), {'plc_pongour'});

    await store.enqueue('START_TRIP', {'client_trip_id': 'trip-1'});
    await store.enqueue('CLAIM_STAMP', {'destination_slug': 'dak-nong'});
    expect(await store.pendingCount(), 2);
    final q = await store.pending();
    expect(q.map((e) => e.endpoint), ['START_TRIP', 'CLAIM_STAMP']);
    expect(jsonDecode(q.last.payload)['destination_slug'], 'dak-nong');
    await store.markFailed(q.first.id, 'timeout');
    await store.markSynced(q.last.id);
    final left = await store.pending();
    expect(left.single.attempts, 1);
    expect(left.single.lastError, 'timeout');
  });

  test('Cài đặt lưu dạng khoá–giá trị', () async {
    await store.kvSet('theme_mode', 'light');
    await store.kvSet('theme_mode', 'dark');
    expect(await store.kvGet('theme_mode'), 'dark');
    expect(await store.kvGet('missing'), isNull);
  });
}
