# Stampa — ứng dụng Flutter

## Cấu trúc

```
lib/
  main.dart, router.dart, shell.dart     # app, bản đồ điều hướng (docs/screens §1), Bottom Tab Bar §4.1
  core/      tokens.dart (semantic color tokens Night Atlas / Giấy Hộ chiếu, màu vùng, mực con dấu), theme.dart, format.dart
  data/      models.dart (khớp API order), repository.dart (Mock ↔ API), providers.dart (Riverpod)
  data/local database.dart (drift/SQLite: LocalTrips, TrackPoints, StampClaims, WishlistItems, SyncQueue, KvCache), offline_store.dart
  widgets/   StampView, RouteMap (bản đồ giả thay Mapbox), VnDotMap, TripCard, StatTile, PillSegment, TopicChip, PhotoBox…
  features/  onboarding · passport · map · explore · activity · settings · share · pro · system
assets/
  stamps/    con dấu SVG mẫu (63 tỉnh VN × 4 khuôn + 238 dấu quốc gia) — template §INK§ §ACC§ §DATE§
  mock/      dữ liệu giả (tool/gen_mock.py)
```

## Màn hình

| Mã | Màn hình | File |
| --- | --- | --- |
| SCR-01 | Splash & Onboarding | `features/onboarding/onboarding_screen.dart` |
| SCR-02 | Đăng nhập / Tạo Hộ chiếu | `features/onboarding/login_screen.dart` |
| SCR-03 | Hộ chiếu — Tổng quan & bản đồ phủ màu | `features/passport/passport_screen.dart` |
| SCR-04 | Lưới con dấu | `features/passport/stamp_grid_screen.dart` |
| SCR-05 | Điểm cực, huy hiệu & nơi đã đến | `features/passport/extremes_screen.dart` |
| SCR-06 | Khoảnh khắc đóng dấu (400 ms) | `features/passport/stamp_unlock.dart` |
| SCR-07/08 | Bản đồ hành trình + Ghi hành trình GPS | `features/map/map_screen.dart` |
| SCR-09 | Phát lại & xuất video 9:16 | `features/map/replay_screen.dart` |
| SCR-10 | Chi tiết chuyến đi | `features/map/trip_detail_screen.dart` |
| SCR-11 | Khám phá | `features/explore/explore_screen.dart` |
| SCR-12 | Trang tỉnh / điểm đến | `features/explore/destination_screen.dart` |
| SCR-13 | Thông tin tỉnh & lịch trình gợi ý | `features/explore/guide_screen.dart` |
| SCR-14 | Chi tiết địa điểm | `features/explore/place_detail_screen.dart` |
| SCR-15 | Hoạt động & cộng đồng | `features/activity/activity_screen.dart` |
| SCR-16 | Hồ sơ cá nhân / công khai | `features/activity/profile_screen.dart` |
| SCR-17 | Chia sẻ mạng xã hội | `features/share/share_sheet.dart` |
| SCR-18 | Cài đặt & quyền riêng tư vị trí | `features/settings/settings_screen.dart` |
| SCR-19 | Stampa Pro | `features/pro/paywall_screen.dart` |
| SCR-20 | Empty / Offline / GPS states | `features/system/system_states_screen.dart` |

## Phần đang giả lập (mock)

- **Bản đồ:** `RouteMap` tự vẽ. Bước tiếp: thêm `mapbox_maps_flutter` + access token, 2 style `stampa-dark-atlas` / `stampa-light-paper` (đủ Hoàng Sa, Trường Sa).
- **GPS nền:** `trackingProvider` sinh điểm giả mỗi giây nhưng **lưu thật vào SQLite** (lô 10 điểm, khôi phục chuyến khi app bị tắt giữa chừng). Bước tiếp: module native (iOS Core Location / Android Fused Location + foreground service).
- **Đồng bộ:** mọi thay đổi (START_TRIP, SYNC_TRIP_POINTS, FINISH_TRIP, CLAIM_STAMP, UPDATE_STAMP_STYLE, TOGGLE_WISHLIST, UPDATE_SETTINGS) vào bảng `SyncQueue` theo đúng thứ tự; `SyncNotifier` gửi khi có mạng (hiện giả lập, chờ `ApiStampaRepository`). Trạng thái hiển thị ở Cài đặt › Dữ liệu trên máy.
- **Web preview:** dùng `MemoryOfflineStore` (drift trên web cần thêm sqlite3.wasm).
- **Đăng nhập, mua Pro, chia sẻ, xuất video:** giao diện đầy đủ, hành động hiện SnackBar.
- **Ảnh:** `PhotoBox` vẽ ảnh giả theo seed (không tải ảnh mạng).

## Tài nguyên thương hiệu

- Font **Be Vietnam Pro** nhúng tại `assets/fonts/` (giấy phép `OFL.txt`) — không tải font qua mạng.
- Icon & splash native sinh từ `assets/branding/*.png`: `dart run flutter_launcher_icons` và `dart run flutter_native_splash:create`.
- Splash hoạt cảnh: `lib/features/splash/splash_screen.dart` (con dấu ấn xuống + mực loang, chữ ánh kim có vệt sáng; giảm chuyển động → chỉ fade).
- Sinh lại mã drift sau khi sửa bảng: `dart run build_runner build --delete-conflicting-outputs`.
