import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stampa/data/local/offline_store.dart';
import 'package:stampa/data/providers.dart';
import 'package:stampa/data/repository.dart';
import 'package:stampa/features/splash/splash_screen.dart';
import 'package:stampa/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Mock repository đọc đủ dữ liệu giả', () async {
    final r = MockStampaRepository();
    expect((await r.destinations('VN')).length, 63);
    expect((await r.myStamps('VN')).length, 10);
    expect((await r.myTrips()).length, 3);
    expect((await r.countries()).length, greaterThan(200));
    expect((await r.stampSvgTemplate('VN', 'lam-dong', 'C')), contains('§INK§'));
  });

  testWidgets('Splash hoạt cảnh rồi vào Onboarding ở lần chạy đầu', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [offlineStoreProvider.overrideWithValue(MemoryOfflineStore())],
      child: const StampaApp(),
    ));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('Stampa'), findsWidgets);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(SplashScreen), findsNothing);
  });
}
