# Stampa — Your E-Passport Memories

> *"Đi đâu cũng có dấu."* · *"Collect the world."*

Ứng dụng hộ chiếu du lịch số cho **iOS & Android**: tự ghi hành trình bằng GPS nền, tự **đóng dấu** khi bạn bước vào tỉnh / quốc gia mới,
kể lại chuyến đi trên bản đồ và chia sẻ với cộng đồng.

| Thư mục | Nội dung |
| --- | --- |
| [`app/`](app/) | Ứng dụng Flutter (iOS + Android) — 20 màn hình theo tài liệu, chạy bằng dữ liệu giả (mock) |
| [`docs/`](docs/README.md) | Đặc tả màn hình, nhận diện thương hiệu, 67 API Order, bộ con dấu toàn thế giới |

## Tech stack

| Lớp | Lựa chọn |
| --- | --- |
| Framework | **Flutter 3.50** (Dart 3.10) — 1 mã nguồn cho iOS & Android, `material_ui` (Material tách khỏi SDK) |
| State | **Riverpod 3** (`flutter_riverpod`) — `Notifier` / `AsyncNotifier` / `FutureProvider.family` |
| Điều hướng | **go_router 18** — `StatefulShellRoute` 4 tab + route push / modal |
| Con dấu | `flutter_svg` — SVG từ bộ dấu Stampa, đổi màu mực theo vùng lúc chạy |
| Chữ | `google_fonts` — Be Vietnam Pro |
| Bản đồ | Đặc tả dùng **Mapbox Maps SDK** (`mapbox_maps_flutter`); bản mock dùng `RouteMap` tự vẽ để chạy không cần token |
| Backend | `dev1002-api-center` — workspace `stampaapp` (xem `docs/api/`) |

## Chạy thử

```bash
cd app
flutter pub get
flutter run            # iOS Simulator hoặc Android Emulator
```

Dữ liệu giả nằm ở `app/assets/mock/*.json` (sinh bằng `app/tool/gen_mock.py`), cùng hình dạng phần `data` của các API trong
`docs/api/stampaapp_api_orders_full.md`. Khi API thật sẵn sàng chỉ cần viết `ApiStampaRepository` thay cho `MockStampaRepository`
(`app/lib/data/repository.dart`) — màn hình không phải sửa.
