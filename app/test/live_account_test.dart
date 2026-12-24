// Luồng đầy đủ trên server THẬT, chạy qua đúng code của app. CÓ GHI DỮ LIỆU: tạo 2 tài khoản thử
// (email @example.com, mật khẩu ngẫu nhiên không lưu lại), rồi xoá chuyến và yêu cầu xoá cả 2 tài khoản.
//   flutter test test/live_account_test.dart --dart-define-from-file=env/dev.json --dart-define=STAMPA_LIVE_WRITE=true
import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:stampa/data/api/api_client.dart';
import 'package:stampa/data/api/session_store.dart';
import 'package:stampa/data/local/offline_store.dart';
import 'package:stampa/data/media/photo_prep.dart';
import 'package:stampa/data/providers.dart';
import 'package:stampa/data/trip_actions.dart';

const _write = bool.fromEnvironment('STAMPA_LIVE_WRITE');

class _MemorySession implements SessionStore {
  Session? s;
  @override
  Future<Session?> load() async => s;
  @override
  Future<void> save(Session? v) async => s = v;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _User {
  _User(this.name) {
    c = ProviderContainer(retry: (_, _) => null, overrides: [
      offlineStoreProvider.overrideWithValue(store),
      sessionStoreProvider.overrideWithValue(session),
    ]);
  }
  final String name;
  final store = MemoryOfflineStore();
  final session = _MemorySession();
  late final ProviderContainer c;
  late final password = '${newClientId()}aA1';
  String get email => '$name@example.com';
  String get id => '${c.read(authProvider).value!.user!['user_id']}';
  AuthNotifier get auth => c.read(authProvider.notifier);
  Future<dynamic> send(String code, [Map<String, Object?> p = const {}]) => c.read(repoProvider).send(code, p);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = null;

  test('Đăng ký → ghi chuyến → đóng dấu → ảnh → bạn bè → đăng nhập lại → xoá', () async {
    final tag = Random.secure().nextInt(1 << 32).toRadixString(36);
    final a = _User('test_a_$tag'), b = _User('test_b_$tag');
    final tmp = Directory.systemTemp.createTempSync('stampa_live');
    PhotoFiles.useDir(tmp);
    // Đăng xuất có xoá cache ảnh: trỏ path_provider vào thư mục tạm.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => tmp.path);
    final created = <_User>[];
    final trip = newClientId();
    var tripDeleted = false;
    void step(String s) => print('✓ $s'); // ignore: avoid_print
    try {
      for (final u in [a, b]) {
        await u.c.read(deviceIdProvider.future);
        await u.auth.register(username: u.name, email: u.email, password: u.password);
        created.add(u);
        expect((await u.c.read(meProvider.future)).username, u.name);
      }
      step('đăng ký 2 tài khoản, /me trả đúng username');

      await expectLater(b.auth.register(username: a.name, email: 'x${a.email}', password: b.password), throwsA(isA<ApiException>().having((e) => e.code, 'code', 'STAMPA_USERNAME_TAKEN')));
      await expectLater(b.auth.register(username: 'x_$tag', email: a.email, password: b.password), throwsA(isA<ApiException>().having((e) => e.code, 'code', 'STAMPA_EMAIL_TAKEN')));
      step('trùng username / email bị từ chối');

      // Chuyến ghi trên máy → hàng đợi → server.
      final t0 = DateTime.now().subtract(const Duration(hours: 3));
      final pts = [for (var i = 0; i < 20; i++) (t: t0.add(Duration(minutes: i)), lat: 11.94 + i * .002, lng: 108.44 + i * .002, alt: 1500.0)];
      await a.store.startTrip(id: trip, title: 'Chuyến thử', startedAt: t0);
      await a.store.appendPoints(trip, 1, pts);
      await a.store.updateTrip(trip, status: 'finished', endedAt: pts.last.t, distanceM: 6000);
      await a.store.enqueue('START_TRIP', {'client_trip_id': trip, 'started_at': t0.toUtc().toIso8601String(), 'transport': 'motorbike'});
      await a.store.enqueue('SYNC_TRIP_POINTS', {'trip_id': trip, 'seq': 1, 'points': [for (final p in pts) {'t': p.t.millisecondsSinceEpoch, 'lat': p.lat, 'lng': p.lng, 'alt_m': p.alt, 'acc_m': 12}]});
      await a.store.enqueue('CLAIM_STAMP', {
        'client_claim_id': newClientId(), 'destination_slug': 'lam-dong', 'country': 'VN', 'stamped_at': pts.last.t.toUtc().toIso8601String(),
        'lat': pts.last.lat, 'lng': pts.last.lng, 'accuracy_m': 20, 'method': 'gps_auto', 'trip_id': trip,
      });
      await a.c.read(tripActionsProvider).addPhoto(trip, (jpeg: img.encodeJpg(img.Image(width: 64, height: 48)), takenAt: pts[5].t, lat: pts[5].lat, lng: pts[5].lng));
      await a.store.enqueue('FINISH_TRIP', {'trip_id': trip, 'ended_at': pts.last.t.toUtc().toIso8601String(), 'last_seq': 1, 'timezone': 'Asia/Ho_Chi_Minh'});
      await a.store.enqueue('UPDATE_TRIP', {'trip_id': trip, 'title': 'Đà Lạt thử nghiệm', 'visibility': 'public'});
      await a.c.read(syncProvider.notifier).syncNow();
      expect([for (final q in await a.store.pending()) '${q.endpoint}: ${q.payload}'], isEmpty, reason: 'hàng đợi phải gửi hết');
      final sid = await serverTripId(a.store, trip);
      expect(sid, isNotNull);
      step('đồng bộ chuyến đi');

      final repo = a.c.read(repoProvider);
      final photo = (await repo.trip(sid!)).dayDetails.expand((d) => d.photos).firstOrNull;
      expect(photo?.url, isNotNull, reason: 'chi tiết chuyến phải có URL ảnh');
      expect((await http.get(Uri.parse(photo!.url!))).statusCode, 200);
      step('ảnh tải lên và mở được bằng URL server trả');

      expect([for (final s in await repo.myStamps('VN')) s.slug], contains('lam-dong'));
      step('con dấu Lâm Đồng có trong hộ chiếu');

      // Nơi đã đi trước đây: đóng dấu → sửa ngày → xoá → đóng lại.
      final stamps = a.c.read(myStampsProvider.notifier);
      Future<DateTime?> serverDate() async => [for (final s in await repo.myStamps('VN')) if (s.slug == 'ca-mau') s.stampedAt].firstOrNull;
      Future<void> flush() async {
        await a.c.read(syncProvider.notifier).syncNow();
        expect(await a.store.pending(), isEmpty);
      }
      await stamps.claim('ca-mau', 'Cà Mau', visitedOn: DateTime(2019, 12, 1));
      await flush();
      expect(await serverDate(), DateTime(2019, 12, 1, 12));
      await stamps.setDate('ca-mau', DateTime(2018, 3, 4));
      await flush();
      expect(await serverDate(), DateTime(2018, 3, 4, 12));
      await stamps.remove('ca-mau');
      await flush();
      expect(await serverDate(), null);
      await stamps.claim('ca-mau', 'Cà Mau', visitedOn: DateTime(2020, 1, 1));
      await flush();
      expect(await serverDate(), DateTime(2020, 1, 1, 12));
      step('dấu ngày cũ: đóng, sửa ngày, xoá, đóng lại');

      await b.send('FOLLOW_USER', {'user_id': a.id});
      await b.send('LIKE_TRIP', {'trip_id': sid, 'liked': true});
      await b.send('ADD_TRIP_COMMENT', {'trip_id': sid, 'text': 'Đẹp quá!', 'client_comment_id': newClientId()});
      expect([for (final x in await repo.comments(sid)) x.text], contains('Đẹp quá!'));
      expect(await repo.notifications(), isNotEmpty);
      step('theo dõi, thích, bình luận, thông báo');

      final old = a.session.s!.refreshToken;
      await a.c.read(apiClientProvider).refresh();
      expect(a.session.s!.refreshToken, isNot(old));
      await a.auth.logout();
      expect(a.session.s, isNull);
      await a.auth.loginPassword(a.name.toUpperCase(), a.password);
      await a.auth.logout();
      await a.auth.loginPassword(a.email.toUpperCase(), a.password);
      step('làm mới phiên, đăng xuất, đăng nhập bằng username và email');

      await a.send('DELETE_TRIP', {'trip_id': sid, 'keep_stamps': false});
      tripDeleted = true;
      step('xoá chuyến');
    } finally {
      try {
        final sid = await serverTripId(a.store, trip);
        if (!tripDeleted && sid != null) {
          if (a.session.s == null) await a.auth.loginPassword(a.name, a.password);
          await a.send('DELETE_TRIP', {'trip_id': sid, 'keep_stamps': false});
        }
      } catch (e) {
        print('✗ CHƯA XOÁ CHUYẾN $trip: $e'); // ignore: avoid_print
      }
      for (final u in created) {
        try {
          if (u.session.s == null) await u.auth.loginPassword(u.name, u.password);
          await u.send('DELETE_ACCOUNT', {'confirm_text': 'XOA'});
          step('yêu cầu xoá ${u.name}');
        } catch (e) {
          print('✗ CHƯA XOÁ ${u.name}: $e'); // ignore: avoid_print
        }
      }
      tmp.deleteSync(recursive: true);
    }
  }, skip: !ApiConfig.configured || !_write ? 'Cần env/dev.json và STAMPA_LIVE_WRITE=true' : false, timeout: const Timeout(Duration(minutes: 2)));
}
