import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stampa/data/local/offline_store.dart';
import 'package:stampa/data/providers.dart';
import 'package:stampa/data/repository.dart';

class _Hanging extends MockStampaRepository {
  @override
  Future<Map<String, dynamic>> appConfig() => Completer<Map<String, dynamic>>().future;
}

void main() {
  Future<List<String>> requested(WidgetTester t, OfflineStore store) async {
    final urls = <String>[];
    final c = ProviderContainer(overrides: [
      offlineStoreProvider.overrideWithValue(store),
      repoProvider.overrideWithValue(_Hanging()),
      mapHttpProvider.overrideWithValue(MockClient((r) async {
        urls.add('${r.url}');
        throw http.ClientException('dừng ở đây');
      })),
    ]);
    addTearDown(c.dispose);
    c.listen(mapStyleProvider(true), (_, _) {});
    await t.pump(mapConfigWait - const Duration(milliseconds: 100));
    expect(urls, isEmpty);
    await t.pump(const Duration(milliseconds: 200));
    await t.pump();
    return urls;
  }

  testWidgets('TC-208: API treo → sau 4 giây dùng cấu hình đã lưu; chưa có thì dùng mặc định', (t) async {
    final store = MemoryOfflineStore();
    expect((await requested(t, store)).first, contains('openfreemap'));
    await store.kvSet('api:app_config', jsonEncode({'map_styles': {'dark': 'https://maps.example/dark.json'}}));
    expect((await requested(t, store)).first, 'https://maps.example/dark.json');
    await store.kvSet('api:app_config', '{hỏng');
    expect((await requested(t, store)).first, contains('openfreemap'));
  });
}
