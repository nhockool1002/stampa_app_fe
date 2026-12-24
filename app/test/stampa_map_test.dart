import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stampa/core/theme.dart';
import 'package:stampa/data/local/offline_store.dart';
import 'package:stampa/data/models.dart';
import 'package:stampa/data/providers.dart';
import 'package:stampa/data/repository.dart';
import 'package:stampa/widgets/route_map.dart';
import 'package:stampa/widgets/stampa_map.dart';

void main() {
  testWidgets('Mất mạng: về bản đồ vẽ sẵn, cụm ảnh bấm đúng, có nút tải lại', (t) async {
    var calls = 0;
    int? tapped;
    await t.pumpWidget(ProviderScope(
      overrides: [
        offlineStoreProvider.overrideWithValue(MemoryOfflineStore()),
        repoProvider.overrideWithValue(MockStampaRepository()),
        mapHttpProvider.overrideWithValue(MockClient((_) async {
          calls++;
          throw http.ClientException('offline');
        })),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        home: StampaMap(
          routes: const [[LatLng(10, 106), LatLng(12, 108)]],
          clusters: const [(pos: LatLng(10, 106), count: 2, seed: 1), (pos: LatLng(12, 108), count: 5, seed: 2)],
          onClusterTap: (i) => tapped = i,
        ),
      ),
    ));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(t.takeException(), isNull);
    expect(find.byType(RouteMap), findsOneWidget);
    await t.tap(find.text('5'));
    expect(tapped, 1);
    final before = calls;
    await t.tap(find.text('Tải lại bản đồ'));
    await t.pump(const Duration(milliseconds: 100));
    expect(calls, greaterThan(before));
  });
}
