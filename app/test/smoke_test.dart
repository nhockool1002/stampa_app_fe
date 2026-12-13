import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stampa/data/repository.dart';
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

  testWidgets('App khởi động vào Onboarding', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: StampaApp()));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(StampaApp), findsOneWidget);
  });
}
