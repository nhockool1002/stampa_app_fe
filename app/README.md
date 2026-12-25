# Stampa — ứng dụng Flutter

## Cấu trúc

```
lib/
  main.dart, router.dart, shell.dart     # app, bản đồ điều hướng (docs/screens §1), Bottom Tab Bar §4.1
  core/      tokens.dart (semantic color tokens Night Atlas / Giấy Hộ chiếu, màu vùng, mực con dấu), theme.dart, format.dart
  data/      models.dart (khớp API order), repository.dart (Mock ↔ API), providers.dart (Riverpod)
  data/local database.dart (drift/SQLite: LocalTrips, TrackPoints, StampClaims, WishlistItems, SyncQueue, KvCache), offline_store.dart
  widgets/   StampView, StampaMap (bản đồ MapLibre dùng chung), RouteMap (bản vẽ sẵn khi không tải được bản đồ), VnDotMap, TripCard, StatTile, PillSegment, TopicChip, PhotoBox…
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

## Kết nối API (dev1002-api-center)

Workspace `stampaapp` có 63 endpoint (bảng mã → path ở `lib/data/api/endpoints.dart`), app đang dùng **57**. Còn 6 mã chưa dùng:

| Mã | Lý do |
| --- | --- |
| `AUTH_EMAIL_REQUEST_OTP`, `AUTH_EMAIL_VERIFY_OTP` | Đã nối, tạm ẩn: ưu tiên tài khoản thường trước |
| `AUTH_LOGIN_APPLE` | Tài khoản Apple Developer, bật Sign in with Apple |
| `AUTH_LOGIN_GOOGLE` | OAuth Client ID cho iOS / Android |
| `REGISTER_PUSH_TOKEN` | Dự án Firebase (FCM) + khoá APNs |
| `GET_BOUNDARY_PACK` | Server chưa có gói ranh giới (`STAMPA_BOUNDARY_NOT_AVAILABLE`) và GPS nền thật |

```bash
cp env/example.json env/dev.json   # điền STAMPA_APP_ID / STAMPA_APP_SECRET từ Admin Dashboard
flutter run --dart-define-from-file=env/dev.json
```

- `env/*.json` **không bao giờ commit** (đã chặn trong `.gitignore`). Build không có file này sẽ chạy bản demo, dùng `MockStampaRepository`.
- **Ký request** (`lib/data/api/api_client.dart`):
  - `X-Signature = HMAC_SHA256(secret, METHOD\nPATH\nSORTED_QUERY\nTIMESTAMP\nNONCE\nSHA256(body))`.
  - Query được mã hoá theo RFC 3986; test đối chiếu từng byte với bản đã gọi server thật.
- **Phiên đăng nhập:**
  - Bearer JWT 1 giờ, lưu trong Keychain / Keystore (`flutter_secure_storage`).
  - Khi gần hết hạn hoặc gặp `AUTH_USER_TOKEN_INVALID`, app tự gọi `AUTH_REFRESH_TOKEN` (xoay vòng refresh token) rồi gửi lại request.
- **Đăng nhập:** tài khoản thường (`AUTH_REGISTER`, `AUTH_LOGIN_PASSWORD`). Server đếm độ dài theo byte UTF-8, xem `lib/core/byte_limit.dart`.
  Apple, Google và mã OTP qua Email tạm ẩn; bật lại bằng `--dart-define=STAMPA_ALT_LOGIN=true`.
- **Khách** (chưa đăng nhập):
  - Hộ chiếu, hành trình và dấu được lưu trên máy.
  - Màn cộng đồng, hồ sơ, khám phá hiện nút “Đăng nhập”.
  - Hàng đợi chỉ được đẩy lên tài khoản sau khi đăng nhập.
- **Danh mục:**
  - `GET_DESTINATIONS` và `GET_REGIONS_CATALOG` được cache theo `catalog_version`: app gửi `?version=`, server trả `unchanged: true` nếu không đổi.
  - Khi server chưa có dữ liệu thì app dùng bộ dấu đóng gói sẵn.
- **Ảnh con dấu:**
  - URL = `stamp_cdn_base + svg[frame][variant]`, ảnh nằm trên R2 và được cache trên máy.
  - Biến thể do client chọn: `unvisited`, `dark` hoặc `primary`.
  - Ngày đóng được thay vào `#stamp-date`. Lỗi tải thì dùng template đóng gói.
- **Đồng bộ:**
  - `SyncQueue` gửi tuần tự, tự chạy 2 giây sau mỗi thay đổi.
  - `client_trip_id` được ánh xạ sang `trip_id` do server cấp.
  - Yêu cầu bị từ chối vĩnh viễn (4xx) sẽ bị bỏ để không chặn cả hàng đợi.
- **Loading:** mọi màn đều dùng skeleton shimmer (`lib/widgets/skeleton.dart`) đúng hình nội dung thật, có tôn trọng Giảm chuyển động. Lỗi hiện `ErrorState` kèm nút Thử lại hoặc Đăng nhập.
- **Kiểm thử với server thật** (chỉ gọi các endpoint App Sign, chỉ đọc):

  ```bash
  flutter test test/live_api_test.dart --dart-define-from-file=env/dev.json
  flutter test test/live_catalog_test.dart --dart-define-from-file=env/dev.json   # danh mục + SVG trên R2
  flutter test test/live_account_test.dart --dart-define-from-file=env/dev.json --dart-define=STAMPA_LIVE_WRITE=true   # CÓ GHI DỮ LIỆU: tạo rồi yêu cầu xoá 2 tài khoản thử
  ```

## Phần còn giả lập / chờ backend

- **Ranh giới tỉnh:** app đóng sẵn `assets/map/vn_boundaries.geojson.gz` (dựng bằng `maps/boundaries.py`) để tô màu tỉnh đã đến; server có bản mới hơn (`GET_BOUNDARY_PACK`) thì tải ngầm, dùng từ lần mở sau. Chưa dùng để nhận tỉnh khi check-in.
- **GPS nền:** điểm GPS giả, nhưng lưu thật vào SQLite và đồng bộ thật. Bước tiếp: module native lấy vị trí nền.
- **Ảnh:** ảnh thêm từ máy được xoay, thu nhỏ, **xoá EXIF** rồi vào hàng đợi (`UPLOAD_TRIP_PHOTO` = `REQUEST_MEDIA_UPLOAD` → PUT → `ATTACH_TRIP_PHOTOS`).
  Ảnh từ server là URL presigned hết hạn sau 1 giờ; `cached_network_image` lưu theo đường dẫn (bỏ chữ ký) và bị xoá khi đăng xuất. Ảnh trên máy được ưu tiên, tải lỗi thì vẽ ảnh giữ chỗ.
- **Dữ liệu khách:** khi đăng nhập, `IMPORT_GUEST_DATA` gộp con dấu + Muốn đến; chuyến đi và check-in đi qua hàng đợi để giữ điểm GPS.
- **Chưa có trên backend:**
  - `VERIFY_PURCHASE` / webhook store: "Khôi phục mua hàng" chỉ đọc `GET_MY_SUBSCRIPTION`.
  - `IMPORT_TRIP_FROM_PHOTOS`.
- **Push:** `REGISTER_PUSH_TOKEN` đã nằm trong bảng endpoint, nhưng app chờ tích hợp FCM / APNs.
- **Web preview:** dùng `MemoryOfflineStore`.

## Tài nguyên thương hiệu

- Font **Be Vietnam Pro** nhúng tại `assets/fonts/` (giấy phép `OFL.txt`) — không tải font qua mạng.
- Icon & splash native sinh từ `assets/branding/*.png`: `dart run flutter_launcher_icons` và `dart run flutter_native_splash:create`.
- Splash hoạt cảnh: `lib/features/splash/splash_screen.dart` (con dấu ấn xuống + mực loang, chữ ánh kim có vệt sáng; giảm chuyển động → chỉ fade).
- Sinh lại mã drift sau khi sửa bảng: `dart run build_runner build --delete-conflicting-outputs`.
