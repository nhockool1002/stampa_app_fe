import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stampa/core/theme.dart';
import 'package:stampa/data/api/api_client.dart';
import 'package:stampa/data/api/session_store.dart';
import 'package:stampa/data/local/offline_store.dart';
import 'package:stampa/data/providers.dart';
import 'package:stampa/features/onboarding/login_screen.dart';

class _Sessions implements SessionStore {
  Session? s;
  @override
  Future<Session?> load() async => s;
  @override
  Future<void> save(Session? v) async => s = v;
}

void main() {
  late List<(String, Map<String, dynamic>)> calls;
  late _Sessions sessions;

  Future<void> open(WidgetTester t, http.Response Function(String path) reply) async {
    calls = [];
    sessions = _Sessions();
    t.view.physicalSize = const Size(1290, 2796);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final client = MockClient((r) async {
      final path = r.url.path.replaceFirst('/api/v1/stampaapp', '');
      calls.add((path, r.body.isEmpty ? {} : jsonDecode(r.body)));
      return reply(path);
    });
    await t.pumpWidget(ProviderScope(
      overrides: [
        useApiProvider.overrideWithValue(true),
        deviceIdProvider.overrideWith((_) async => 'dev-12345678'),
        offlineStoreProvider.overrideWithValue(MemoryOfflineStore()),
        sessionStoreProvider.overrideWithValue(sessions),
        apiClientProvider.overrideWithValue(ApiClient(
            deviceId: 'dev-12345678', platform: 'ios', appVersion: 't', loadSession: sessions.load, saveSession: sessions.save, httpClient: client, appId: 'a', appSecret: 's',
            baseUrl: 'https://x.test/api/v1/stampaapp')),
      ],
      child: MaterialApp.router(
        theme: AppTheme.dark(),
        routerConfig: GoRouter(routes: [
          GoRoute(path: '/', builder: (_, _) => const LoginScreen()),
          GoRoute(path: '/passport', builder: (_, _) => const Text('HỘ CHIẾU')),
        ]),
      ),
    ));
    await t.pumpAndSettle();
  }

  http.Response json(int status, Map<String, Object?> b) => http.Response(jsonEncode(b), status, headers: {'content-type': 'application/json; charset=utf-8'});
  http.Response ok() => json(200, {'success': true, 'data': {'access_token': 'A', 'refresh_token': 'R', 'access_expires_in': 3600, 'is_new_user': true, 'user': {'user_id': 'u'}}});

  Future<void> done(WidgetTester t) async {
    await t.pumpAndSettle();
    await t.pump(const Duration(seconds: 3)); // hẹn giờ đồng bộ sau đăng nhập
  }

  testWidgets('Tạo tài khoản: kiểm tra dữ liệu, gọi /auth/register, vào Hộ chiếu', (t) async {
    await open(t, (_) => ok());
    expect(find.textContaining('Google'), findsNothing);
    expect(find.textContaining('Apple'), findsNothing);
    await t.tap(find.text('Tạo tài khoản'));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('login')), 'An Bình');
    await t.enterText(find.byKey(const Key('email')), 'sai');
    await t.enterText(find.byKey(const Key('password')), '1234567');
    await t.tap(find.widgetWithText(FilledButton, 'Tạo tài khoản'));
    await t.pumpAndSettle();
    expect(find.text('Tên người dùng chưa đúng định dạng.'), findsOneWidget);
    expect(find.text('Email chưa đúng định dạng.'), findsOneWidget);
    expect(find.text('Mật khẩu cần từ 8 đến 64 ký tự.'), findsOneWidget);
    expect(calls, isEmpty);

    await t.enterText(find.byKey(const Key('login')), 'An.Binh');
    await t.enterText(find.byKey(const Key('email')), 'an@example.com');
    await t.enterText(find.byKey(const Key('password')), ' mật khẩu 1 ');
    await t.tap(find.widgetWithText(FilledButton, 'Tạo tài khoản'));
    await done(t);
    expect(calls.first.$1, '/auth/register');
    expect(calls.first.$2, containsPair('username', 'an.binh'));
    expect(calls.first.$2, containsPair('password', ' mật khẩu 1 ')); // không cắt khoảng trắng
    expect(calls.first.$2, containsPair('device_id', 'dev-12345678'));
    expect(sessions.s?.accessToken, 'A');
    expect(find.text('HỘ CHIẾU'), findsOneWidget);
  });

  testWidgets('Đăng nhập: sai mật khẩu hiện lỗi server, đúng thì vào app', (t) async {
    var good = false;
    await open(t, (_) => good ? ok() : json(401, {'success': false, 'code': 'STAMPA_BAD_CREDENTIALS', 'message': 'Sai tên đăng nhập hoặc mật khẩu.'}));
    await t.tap(find.text('Đăng nhập'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('email')), findsNothing);
    await t.enterText(find.byKey(const Key('login')), 'an@example.com');
    await t.enterText(find.byKey(const Key('password')), 'sai');
    await t.tap(find.widgetWithText(FilledButton, 'Đăng nhập'));
    await t.pumpAndSettle();
    expect(find.text('Sai tên đăng nhập hoặc mật khẩu.'), findsOneWidget);
    expect(sessions.s, isNull);
    good = true;
    await t.tap(find.widgetWithText(FilledButton, 'Đăng nhập'));
    await done(t);
    expect(calls.map((c) => c.$1).take(2), ['/auth/login', '/auth/login']);
    expect(calls.first.$2, containsPair('login', 'an@example.com'));
    expect(find.text('HỘ CHIẾU'), findsOneWidget);
  });

  testWidgets('Server chưa có endpoint: báo rõ, không kẹt', (t) async {
    await open(t, (_) => json(404, {'success': false, 'code': 'WSP_ENDPOINT_NOT_FOUND', 'message': 'x'}));
    await t.tap(find.text('Đăng nhập'));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('login')), 'an');
    await t.enterText(find.byKey(const Key('password')), 'p');
    await t.tap(find.widgetWithText(FilledButton, 'Đăng nhập'));
    await t.pumpAndSettle();
    expect(find.textContaining('chưa hỗ trợ tài khoản thường'), findsOneWidget);
  });
}
