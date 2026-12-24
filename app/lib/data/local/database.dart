import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// CSDL trên máy (SQLite qua drift) — offline-first: mọi thứ ghi ở đây trước,
/// rồi được đẩy lên api-center qua [SyncQueue] khi có mạng.

/// Chuyến đi ghi trên máy (START_TRIP / UPDATE_TRIP / FINISH_TRIP).
class LocalTrips extends Table {
  TextColumn get id => text()(); // client_trip_id (UUID do app sinh)
  TextColumn get serverId => text().nullable()(); // trip_id trả về từ server sau khi đồng bộ
  TextColumn get title => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  TextColumn get status => text()(); // recording | paused | finished
  RealColumn get distanceM => real().withDefault(const Constant(0))();
  IntColumn get movingSeconds => integer().withDefault(const Constant(0))();
  RealColumn get altitudeM => real().withDefault(const Constant(0))();
  IntColumn get photos => integer().withDefault(const Constant(0))();
  IntColumn get lastSeq => integer().withDefault(const Constant(-1))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Điểm GPS (SYNC_TRIP_POINTS) — lưu theo lô `seq`.
class TrackPoints extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get tripId => text().references(LocalTrips, #id, onDelete: KeyAction.cascade)();
  IntColumn get seq => integer()();
  DateTimeColumn get t => dateTime()();
  RealColumn get lat => real()();
  RealColumn get lng => real()();
  RealColumn get altM => real().nullable()();
  RealColumn get accM => real().nullable()();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();
}

/// Con dấu đóng trên máy (CLAIM_STAMP) + khuôn user chọn (UPDATE_STAMP_STYLE).
class StampClaims extends Table {
  TextColumn get clientClaimId => text()();
  TextColumn get country => text()();
  TextColumn get slug => text()();
  DateTimeColumn get stampedAt => dateTime()();
  TextColumn get method => text()(); // gps_auto | manual_checkin | photo_import | past_visit
  RealColumn get lat => real().nullable()();
  RealColumn get lng => real().nullable()();
  TextColumn get frame => text().withDefault(const Constant('C'))();
  TextColumn get tripId => text().nullable()();

  /// Bộ danh mục tỉnh lúc đóng dấu (VN-63, VN-34…): cùng slug ở hai bộ là hai tỉnh khác địa giới.
  TextColumn get provinceSet => text().withDefault(const Constant('VN-63'))();

  @override
  Set<Column> get primaryKey => {clientClaimId};

  @override
  List<Set<Column>> get uniqueKeys => [
        {country, slug, provinceSet},
      ];
}

/// Danh sách Muốn đến (TOGGLE_WISHLIST).
class WishlistItems extends Table {
  TextColumn get targetId => text()();
  DateTimeColumn get savedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {targetId};
}

/// Hàng đợi đồng bộ: mỗi dòng = 1 lần gọi API chờ gửi (giữ đúng thứ tự).
class SyncQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get endpoint => text()(); // VD CLAIM_STAMP, SYNC_TRIP_POINTS (mã API trong docs/api)
  TextColumn get payload => text()(); // JSON body
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
}

/// Bộ đệm khoá–giá trị: cài đặt, chế độ màu, phản hồi API để xem lại khi offline.
class KvCache extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [LocalTrips, TrackPoints, StampClaims, WishlistItems, SyncQueue, KvCache])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _open());

  static QueryExecutor _open() => driftDatabase(name: 'stampa');

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          // v2: con dấu có mã bộ danh mục; dấu cũ thuộc VN-63.
          if (from < 2) await m.alterTable(TableMigration(stampClaims, newColumns: [stampClaims.provinceSet]));
        },
        beforeOpen: (details) async => customStatement('PRAGMA foreign_keys = ON'),
      );
}
