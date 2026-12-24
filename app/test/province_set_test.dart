import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;
import 'package:stampa/data/local/database.dart';
import 'package:stampa/data/local/offline_store.dart';
import 'package:stampa/data/models.dart';
import 'package:stampa/data/province_set.dart';
import 'package:stampa/data/providers.dart';
import 'package:stampa/data/repository.dart';

ProviderContainer _app(OfflineStore store, String set) => ProviderContainer(overrides: [
      offlineStoreProvider.overrideWithValue(store),
      repoProvider.overrideWithValue(MockStampaRepository(provinceSet: set)),
      useApiProvider.overrideWithValue(false),
    ]);

List<String> _dump(List<MyStamp> l) => [for (final s in l) '${s.slug} ${s.stampedAt} ${s.frame} ${s.tripsCount}']..sort();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Bộ 34: đủ tỉnh, phủ hết 63 tỉnh cũ đúng một lần', () async {
    final old = await MockStampaRepository(provinceSet: 'VN-63').destinations('VN');
    final now = await MockStampaRepository(provinceSet: 'VN-34').destinations('VN');
    expect((old.length, now.length), (63, 34));
    final from = [for (final d in now) ...d.mergedFrom];
    expect(from.length, 63);
    expect(from.toSet(), {for (final d in old) d.slug});
    expect(now.firstWhere((d) => d.slug == 'thua-thien-hue').name, 'Huế');
  });

  for (final set in ['VN-63', 'VN-34']) {
    test('$set: tổng số, vùng, hộ chiếu đều đếm theo danh mục', () async {
      final c = _app(MemoryOfflineStore(), set);
      addTearDown(c.dispose);
      final cat = await c.read(provinceCatalogProvider.future);
      final regions = await c.read(vnRegionsProvider.future);
      final sum = await c.read(passportSummaryProvider(false).future);
      expect(cat.set, set);
      expect({for (final r in regions) for (final p in r.provinces) p.slug}, {for (final d in cat.destinations) d.slug});
      expect(sum.total, cat.destinations.length);
      expect(sum.stamped, (await c.read(myStampsProvider.future)).length);
      final own = archipelagoProvinces(set);
      expect(cat.contains(own.hoangSa) && cat.contains(own.truongSa), isTrue);
    });
  }

  test('63 → 34 → 63: không mất con dấu, dấu đóng ở bộ 34 vẫn còn', () async {
    final store = MemoryOfflineStore();
    var c = _app(store, 'VN-63');
    await c.read(myStampsProvider.future);
    await c.read(myStampsProvider.notifier).claim('yen-bai', 'Yên Bái', visitedOn: DateTime(2020, 3, 1));
    await c.read(myStampsProvider.notifier).claim('lao-cai', 'Lào Cai', visitedOn: DateTime(2021, 3, 1));
    await c.read(myStampsProvider.notifier).setFrame('yen-bai', 'O');
    final before = _dump(c.read(myStampsProvider).value!);
    c.dispose();

    c = _app(store, 'VN-34');
    final merged = (await c.read(myStampsProvider.future)).where((s) => s.slug == 'lao-cai').toList();
    expect(merged.length, 1);
    expect((merged.single.stampedAt.year, merged.single.frame, merged.single.sources.length), (2020, 'O', 2));
    final again = await c.read(myStampsProvider.notifier).claim('lao-cai', 'Lào Cai');
    expect(again.already, isTrue);
    await c.read(myStampsProvider.notifier).claim('ca-mau', 'Cà Mau', visitedOn: DateTime(2026, 1, 2));
    expect((await store.claims('VN')).firstWhere((s) => s.slug == 'ca-mau').provinceSet, 'VN-34');
    expect((await store.pending()).last.payload, contains('"province_set":"VN-34"'));
    c.dispose();

    c = _app(store, 'VN-63');
    addTearDown(c.dispose);
    final after = _dump(await c.read(myStampsProvider.future));
    expect(after.where((s) => !s.startsWith('ca-mau')), before.where((s) => !s.startsWith('ca-mau')));
    expect(after.any((s) => s.startsWith('ca-mau')), isTrue);
  });

  test('Bộ 34: sửa ngày / xoá dấu gộp tác động đúng dấu gốc', () async {
    final store = MemoryOfflineStore();
    var c = _app(store, 'VN-63');
    await c.read(myStampsProvider.future);
    await c.read(myStampsProvider.notifier).claim('yen-bai', 'Yên Bái', visitedOn: DateTime(2020, 3, 1));
    await c.read(myStampsProvider.notifier).claim('lao-cai', 'Lào Cai', visitedOn: DateTime(2021, 3, 1));
    c.dispose();
    c = _app(store, 'VN-34');
    addTearDown(c.dispose);
    await c.read(myStampsProvider.future);
    await c.read(myStampsProvider.notifier).setDate('lao-cai', DateTime(2019, 5, 5));
    expect((await store.claims('VN')).firstWhere((s) => s.slug == 'yen-bai').stampedAt.year, 2019);
    expect((await store.claims('VN')).firstWhere((s) => s.slug == 'lao-cai').stampedAt.year, 2021);
    await c.read(myStampsProvider.notifier).remove('lao-cai');
    expect(c.read(myStampsProvider).value!.any((s) => s.slug == 'lao-cai'), isFalse);
    expect((await store.claims('VN')).where((s) => const {'yen-bai', 'lao-cai'}.contains(s.slug)), isEmpty);
  });

  test('Trùng slug giữa hai bộ là hai tỉnh khác nhau', () {
    Destination d(String slug, [List<String> from = const []]) => Destination(slug: slug, name: slug, recommendedFrame: 'C', icon: '', landmarkVi: '', landmarkEn: '', mergedFrom: from);
    final cat = ProvinceCatalog('B', [d('x', ['y']), d('z', ['x', 'z'])]);
    expect(cat.resolve('x', 'A'), 'z'); // x cũ đã nhập vào z
    expect(cat.resolve('x', 'B'), 'x');
  });

  test('SQLite v1 → v2: giữ con dấu cũ, gán bộ VN-63, cho phép cùng slug ở bộ khác', () async {
    final raw = sqlite3.openInMemory();
    raw.execute('CREATE TABLE stamp_claims (client_claim_id TEXT NOT NULL, country TEXT NOT NULL, slug TEXT NOT NULL, stamped_at INTEGER NOT NULL, method TEXT NOT NULL, '
        "lat REAL NULL, lng REAL NULL, frame TEXT NOT NULL DEFAULT 'C', trip_id TEXT NULL, PRIMARY KEY (client_claim_id), UNIQUE (country, slug))");
    raw.execute("INSERT INTO stamp_claims VALUES ('a','VN','an-giang',1700000000,'past_visit',NULL,NULL,'O',NULL)");
    raw.execute('PRAGMA user_version = 1');
    final db = AppDatabase(NativeDatabase.opened(raw));
    addTearDown(db.close);
    final store = DriftOfflineStore(db);
    final one = (await store.claims('VN')).single;
    expect((one.slug, one.frame, one.provinceSet), ('an-giang', 'O', 'VN-63'));
    expect(await store.saveClaim(one.copyWith(clientClaimId: 'b')), isFalse);
    expect(await store.saveClaim(one.copyWith(clientClaimId: 'c', provinceSet: 'VN-34')), isTrue);
    await store.deleteClaim('VN', 'an-giang', set: 'VN-34');
    expect((await store.claims('VN')).single.clientClaimId, 'a');
  });
}
