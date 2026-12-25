# Stampa — Bộ yêu cầu API (Order Format) đầy đủ

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

Tài liệu gồm **67 API**, khảo sát từ *Stampa — Define Screens Document v1.0* (20 màn hình SCR-01 → SCR-20) và bộ
nhận diện / bộ con dấu Stampa. Mỗi API bên dưới viết theo đúng mẫu `stampaapp_order_format.md` (mục 1–6).
Cột **GĐ** cho biết giai đoạn: **MVP** cần có khi ra mắt; **GĐ2** có thể làm sau (đã order sẵn để đội dev thiết kế DB một lần).

## Quy ước chung (áp dụng cho mọi API)

- **Envelope phản hồi:** `{ "success": true, "code": "OK", "data": {...}, "message": "" }` — mục 4 của từng API chỉ mô tả phần `data`.
- **Mã lỗi nghiệp vụ:** tiền tố `STAMPA_*` (ghi trong ngoặc ở cột Tình huống lỗi); `message` trả theo ngôn ngữ `Accept-Language` (vi/en).
- **Xác thực:** "App Sign" = chỉ chữ ký ứng dụng (HMAC-SHA256 như các app khác trên api-center); "App Sign + User JWT" = thêm
  access token lấy từ các API `AUTH_*`. Riêng 2 webhook store cần ngoại lệ xác thực (xem API tương ứng).
- **GET:** tham số truyền qua query string; mảng truyền dạng phân tách dấu phẩy.
- **Thời gian:** ISO-8601 có múi giờ; toạ độ WGS84 (lat/lng số thực, 6 chữ số thập phân).
- **Phân trang:** con trỏ `cursor` / `next_cursor` (null = hết dữ liệu).
- **Idempotent:** các API ghi dữ liệu từ hành trình nhận `client_*_id` (UUID do app sinh) vì app chạy offline-first và có thể gửi lại.
- **Quyền riêng tư vị trí:** điểm GPS gốc chỉ chủ chuyến xem được; mọi dữ liệu trả cho người khác phải đã cắt vùng ẩn quanh nhà,
  áp độ trễ đăng và xoá EXIF nhạy cảm theo `UPDATE_SETTINGS`. Việc phát hiện "vào tỉnh mới" chạy trên máy bằng `GET_BOUNDARY_PACK`,
  server chỉ nhận kết quả qua `CLAIM_STAMP` — không theo dõi vị trí liên tục.
- **Danh mục con dấu:** nguồn là bộ dấu Stampa đã sản xuất (238 quốc gia/vùng lãnh thổ, 3.459 tỉnh/vùng, 4 khuôn × 4 biến thể,
  file `manifest.json` + thư mục `svg/` trong `Stampa_Stamps_World.zip`) — đội dev import vào DB/CDN, không cần nhập tay.

## Danh mục API

| # | Mã API | Method | Đường dẫn | Xác thực | GĐ | Màn hình |
|---|---|---|---|---|---|---|
| 1 | `AUTH_LOGIN_APPLE` | POST | `/auth/apple` | App Sign | MVP | SCR-02 |
| 2 | `AUTH_LOGIN_GOOGLE` | POST | `/auth/google` | App Sign | MVP | SCR-02 |
| 3 | `AUTH_EMAIL_REQUEST_OTP` | POST | `/auth/email/otp` | App Sign | MVP | SCR-02 |
| 4 | `AUTH_EMAIL_VERIFY_OTP` | POST | `/auth/email/verify` | App Sign | MVP | SCR-02 |
| 5 | `AUTH_REFRESH_TOKEN` | POST | `/auth/refresh` | App Sign | MVP | Toàn app |
| 6 | `AUTH_LOGOUT` | POST | `/auth/logout` | App Sign + User JWT | MVP | SCR-18 |
| 7 | `IMPORT_GUEST_DATA` | POST | `/me/import-guest` | App Sign + User JWT | MVP | SCR-02, SCR-20 |
| 8 | `REQUEST_DATA_EXPORT` | POST | `/me/export` | App Sign + User JWT | MVP | SCR-18 |
| 9 | `GET_DATA_EXPORT_STATUS` | GET | `/me/export` | App Sign + User JWT | MVP | SCR-18 |
| 10 | `DELETE_ACCOUNT` | DELETE | `/me` | App Sign + User JWT | MVP | SCR-18 |
| 11 | `GET_MY_PROFILE` | GET | `/me` | App Sign + User JWT | MVP | SCR-16, SCR-18 |
| 12 | `UPDATE_MY_PROFILE` | PATCH | `/me` | App Sign + User JWT | MVP | SCR-16 |
| 13 | `GET_PUBLIC_PROFILE` | GET | `/users/profile` | App Sign + User JWT | MVP | SCR-16 |
| 14 | `FOLLOW_USER` | POST | `/users/follow` | App Sign + User JWT | MVP | SCR-16, SCR-15 |
| 15 | `UNFOLLOW_USER` | DELETE | `/users/follow` | App Sign + User JWT | MVP | SCR-16 |
| 16 | `LIST_FOLLOWS` | GET | `/users/follows` | App Sign + User JWT | MVP | SCR-16 |
| 17 | `BLOCK_USER` | POST | `/users/block` | App Sign + User JWT | MVP | SCR-15, SCR-16 |
| 18 | `REPORT_CONTENT` | POST | `/reports` | App Sign + User JWT | MVP | SCR-15, SCR-16, SCR-10 |
| 19 | `GET_SETTINGS` | GET | `/me/settings` | App Sign + User JWT | MVP | SCR-18 |
| 20 | `UPDATE_SETTINGS` | PATCH | `/me/settings` | App Sign + User JWT | MVP | SCR-18 |
| 21 | `REGISTER_PUSH_TOKEN` | POST | `/devices/push-token` | App Sign + User JWT | MVP | SCR-01, SCR-15 |
| 22 | `GET_APP_CONFIG` | GET | `/app/config` | App Sign | MVP | SCR-01, Toàn app |
| 23 | `GET_REGIONS_CATALOG` | GET | `/catalog/regions` | App Sign | MVP | SCR-03, SCR-04, SCR-11 |
| 24 | `GET_DESTINATIONS` | GET | `/catalog/destinations` | App Sign | MVP | SCR-04, SCR-11, SCR-12 |
| 25 | `GET_BOUNDARY_PACK` | GET | `/catalog/boundaries` | App Sign | MVP | SCR-08 (ngầm) |
| 26 | `GET_PLACE_TYPES` | GET | `/catalog/place-types` | App Sign | MVP | SCR-11, SCR-05, SCR-12 |
| 27 | `GET_PASSPORT_SUMMARY` | GET | `/passport/summary` | App Sign + User JWT | MVP | SCR-03, SCR-16 |
| 28 | `LIST_MY_STAMPS` | GET | `/passport/stamps` | App Sign + User JWT | MVP | SCR-04 |
| 29 | `CLAIM_STAMP` | POST | `/passport/stamps/claim` | App Sign + User JWT | MVP | SCR-06, SCR-08 |
| 30 | `GET_STAMP_DETAIL` | GET | `/passport/stamps/detail` | App Sign + User JWT | MVP | SCR-04 |
| 31 | `UPDATE_STAMP_STYLE` | PATCH | `/passport/stamps` | App Sign + User JWT | MVP | SCR-04 |
| 32 | `GET_EXTREME_POINTS` | GET | `/passport/extreme-points` | App Sign + User JWT | MVP | SCR-05, SCR-03 |
| 33 | `LIST_VISITED_PLACES` | GET | `/passport/places` | App Sign + User JWT | MVP | SCR-05 |
| 34 | `LIST_BADGES` | GET | `/passport/badges` | App Sign + User JWT | GĐ2 | SCR-05 |
| 35 | `START_TRIP` | POST | `/trips` | App Sign + User JWT | MVP | SCR-07, SCR-08 |
| 36 | `SYNC_TRIP_POINTS` | POST | `/trips/points` | App Sign + User JWT | MVP | SCR-08 |
| 37 | `UPDATE_TRIP` | PATCH | `/trips` | App Sign + User JWT | MVP | SCR-08, SCR-10 |
| 38 | `FINISH_TRIP` | POST | `/trips/finish` | App Sign + User JWT | MVP | SCR-08, SCR-10 |
| 39 | `LIST_MY_TRIPS` | GET | `/trips` | App Sign + User JWT | MVP | SCR-07, SCR-16 |
| 40 | `GET_TRIP_DETAIL` | GET | `/trips/detail` | App Sign + User JWT | MVP | SCR-10, SCR-09, SCR-15 |
| 41 | `DELETE_TRIP` | DELETE | `/trips` | App Sign + User JWT | MVP | SCR-10 |
| 42 | `GET_MAP_OVERVIEW` | GET | `/map/overview` | App Sign + User JWT | MVP | SCR-07 |
| 43 | `CREATE_CHECKIN` | POST | `/trips/checkins` | App Sign + User JWT | MVP | SCR-08, SCR-14 |
| 44 | `REQUEST_MEDIA_UPLOAD` | POST | `/media/upload-url` | App Sign + User JWT | MVP | SCR-08, SCR-10, SCR-16 |
| 45 | `ATTACH_TRIP_PHOTOS` | POST | `/trips/photos` | App Sign + User JWT | MVP | SCR-08, SCR-10 |
| 46 | `DELETE_TRIP_PHOTO` | DELETE | `/trips/photos` | App Sign + User JWT | MVP | SCR-10 |
| 47 | `IMPORT_TRIP_FROM_PHOTOS` | POST | `/trips/import` | App Sign + User JWT | GĐ2 | SCR-10 |
| 48 | `GET_EXPLORE_HOME` | GET | `/explore/home` | App Sign + User JWT | MVP | SCR-11 |
| 49 | `SEARCH` | GET | `/search` | App Sign + User JWT | MVP | SCR-11 |
| 50 | `GET_DESTINATION_PAGE` | GET | `/destinations/page` | App Sign + User JWT | MVP | SCR-12 |
| 51 | `GET_DESTINATION_GUIDE` | GET | `/destinations/guide` | App Sign | MVP | SCR-13 |
| 52 | `GET_PLACE_DETAIL` | GET | `/places/detail` | App Sign + User JWT | MVP | SCR-14 |
| 53 | `TOGGLE_WISHLIST` | POST | `/places/wishlist` | App Sign + User JWT | MVP | SCR-14, SCR-12, SCR-06 |
| 54 | `LIST_WISHLIST` | GET | `/places/wishlist` | App Sign + User JWT | MVP | SCR-16, SCR-11 |
| 55 | `GET_COMMUNITY_FEED` | GET | `/feed` | App Sign + User JWT | MVP | SCR-15 |
| 56 | `LIKE_TRIP` | POST | `/trips/like` | App Sign + User JWT | MVP | SCR-15, SCR-10 |
| 57 | `LIST_TRIP_COMMENTS` | GET | `/trips/comments` | App Sign + User JWT | MVP | SCR-15, SCR-10 |
| 58 | `ADD_TRIP_COMMENT` | POST | `/trips/comments` | App Sign + User JWT | MVP | SCR-15, SCR-10 |
| 59 | `DELETE_TRIP_COMMENT` | DELETE | `/trips/comments` | App Sign + User JWT | MVP | SCR-15, SCR-10 |
| 60 | `LIST_NOTIFICATIONS` | GET | `/notifications` | App Sign + User JWT | MVP | SCR-15 |
| 61 | `MARK_NOTIFICATIONS_READ` | POST | `/notifications/read` | App Sign + User JWT | MVP | SCR-15 |
| 62 | `LOG_SHARE_EVENT` | POST | `/analytics/share` | App Sign + User JWT | MVP | SCR-17, SCR-06 |
| 63 | `GET_PRO_PLANS` | GET | `/pro/plans` | App Sign | GĐ2 | SCR-19 |
| 64 | `VERIFY_PURCHASE` | POST | `/pro/verify` | App Sign + User JWT | GĐ2 | SCR-19 |
| 65 | `GET_MY_SUBSCRIPTION` | GET | `/pro/subscription` | App Sign + User JWT | GĐ2 | SCR-18, SCR-19 |
| 66 | `STORE_WEBHOOK_APPLE` | POST | `/pro/webhook/apple` | App Sign | GĐ2 | (Máy chủ Apple gọi) |
| 67 | `STORE_WEBHOOK_GOOGLE` | POST | `/pro/webhook/google` | App Sign | GĐ2 | (Google Pub/Sub gọi) |


---

# NHÓM: Xác thực & Tài khoản

---

## 1. `AUTH_LOGIN_APPLE` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `AUTH_LOGIN_APPLE`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/auth/apple`
- **Mức xác thực cần dùng** (chọn 1):
  - [x] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [ ] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-02 · Giai đoạn: MVP

Đăng nhập / tạo Hộ chiếu bằng Sign in with Apple (bắt buộc có trên iOS theo App Store Review 4.8).
App gửi identity_token Apple trả về; server xác minh chữ ký JWS với khoá công khai Apple (aud = bundle id),
lấy sub làm định danh. Nếu sub chưa tồn tại → tạo user mới + hộ chiếu trống (is_new_user = true).
Apple chỉ gửi họ tên/email ở LẦN ĐẦU, nên app gửi kèm full_name nếu có. Email có thể là email ẩn danh
@privaterelay.appleid.com — vẫn lưu bình thường.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| identity_token | string | Có | JWT Apple, ≤ 4096 ký tự | Token Apple trả về sau khi user đồng ý |
| authorization_code | string | Không | ≤ 512 ký tự | Dùng để server đổi refresh token Apple (phục vụ thu hồi khi xoá tài khoản) |
| full_name | string | Không | ≤ 80 ký tự | Họ tên Apple cung cấp ở lần đăng nhập đầu |
| device_id | string | Có | 8–64 ký tự | ID cài đặt ứng dụng (UUID sinh trên máy) |
| platform | string | Có | ios \| android | Nền tảng |
| app_version | string | Có | semver, VD 1.0.3 | Phiên bản app |
| locale | string | Không | vi \| en | Ngôn ngữ giao diện hiện tại |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "access_token": "eyJhbGciOi...",
  "access_expires_in": 3600,
  "refresh_token": "rft_8f2c...",
  "refresh_expires_in": 2592000,
  "is_new_user": true,
  "user": {
    "user_id": "usr_01JF2K9X7Q",
    "display_name": "Nhựt",
    "avatar_url": null,
    "email": "abc@privaterelay.appleid.com",
    "auth_providers": ["apple"],
    "is_pro": false,
    "created_at": "2026-12-13T08:00:00Z"
  }
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Token Apple sai chữ ký / hết hạn / sai audience (STAMPA_APPLE_TOKEN_INVALID) | 401 | "Không xác thực được tài khoản Apple. Vui lòng thử lại." |
| Tài khoản đã bị khoá (STAMPA_ACCOUNT_LOCKED) | 403 | "Tài khoản này đã bị khoá. Liên hệ hỗ trợ để biết thêm." |
| Tài khoản đang trong 30 ngày chờ xoá (STAMPA_ACCOUNT_PENDING_DELETE) | 409 | "Tài khoản đang chờ xoá. Đăng nhập lại để huỷ yêu cầu xoá?" |

### 6. Ghi chú thêm

```
Access token (JWT) dùng chung cho mọi API cần User JWT. Nếu hệ thống api-center đã có cơ chế Login chung, chỉ cần bổ sung provider Apple cho workspace stampaapp.
```

---

## 2. `AUTH_LOGIN_GOOGLE` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `AUTH_LOGIN_GOOGLE`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/auth/google`
- **Mức xác thực cần dùng** (chọn 1):
  - [x] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [ ] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-02 · Giai đoạn: MVP

Đăng nhập / tạo Hộ chiếu bằng Google. App gửi id_token từ Google Sign-In; server xác minh với
khoá công khai Google (aud = OAuth client id iOS/Android/Web của Stampa), lấy sub + email + tên + ảnh.
Nếu email trùng tài khoản Email/Apple đã có và email đã xác minh → liên kết vào cùng user (không tạo trùng).
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| id_token | string | Có | JWT Google, ≤ 4096 ký tự | Token Google Sign-In |
| device_id | string | Có | 8–64 ký tự | ID cài đặt ứng dụng |
| platform | string | Có | ios \| android | Nền tảng |
| app_version | string | Có | semver | Phiên bản app |
| locale | string | Không | vi \| en | Ngôn ngữ giao diện |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "access_token": "eyJhbGciOi...",
  "access_expires_in": 3600,
  "refresh_token": "rft_91ab...",
  "refresh_expires_in": 2592000,
  "is_new_user": false,
  "user": { "user_id": "usr_01JF2K9X7Q", "display_name": "Nhựt Nguyễn", "avatar_url": "https://.../a.jpg",
            "email": "user@gmail.com", "auth_providers": ["google","apple"], "is_pro": false,
            "created_at": "2026-12-01T03:12:00Z" }
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Token Google không hợp lệ / hết hạn (STAMPA_GOOGLE_TOKEN_INVALID) | 401 | "Không xác thực được tài khoản Google. Vui lòng thử lại." |
| Tài khoản đã bị khoá (STAMPA_ACCOUNT_LOCKED) | 403 | "Tài khoản này đã bị khoá. Liên hệ hỗ trợ để biết thêm." |

### 6. Ghi chú thêm

```
Cùng định dạng phản hồi với AUTH_LOGIN_APPLE để app dùng chung 1 model.
```

---

## 3. `AUTH_EMAIL_REQUEST_OTP` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `AUTH_EMAIL_REQUEST_OTP`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/auth/email/otp`
- **Mức xác thực cần dùng** (chọn 1):
  - [x] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [ ] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-02 · Giai đoạn: MVP

Bước 1 của "Tiếp tục bằng Email" (không mật khẩu): user nhập email, server gửi mã OTP 6 số
(hiệu lực 10 phút) qua email theo template Stampa (VI/EN theo locale). Luôn trả thành công kể cả khi email
chưa đăng ký (để không lộ email nào đã có tài khoản). Giới hạn: 1 mã / 60 giây / email, tối đa 5 mã / giờ.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| email | string | Có | Định dạng email hợp lệ, ≤ 254 ký tự | Email người dùng |
| locale | string | Không | vi \| en, mặc định vi | Ngôn ngữ của email OTP |
| device_id | string | Có | 8–64 ký tự | ID cài đặt ứng dụng |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "otp_sent": true,
  "expires_in": 600,
  "resend_after": 60
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Gửi lại quá sớm (STAMPA_OTP_TOO_SOON) | 429 | "Vui lòng đợi {resend_after} giây rồi gửi lại mã." |
| Vượt 5 mã/giờ (STAMPA_OTP_LIMIT) | 429 | "Bạn đã yêu cầu quá nhiều mã. Thử lại sau 1 giờ." |

### 6. Ghi chú thêm

```
Mã OTP lưu dạng hash, mỗi mã sai tối đa 5 lần là huỷ.
```

---

## 4. `AUTH_EMAIL_VERIFY_OTP` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `AUTH_EMAIL_VERIFY_OTP`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/auth/email/verify`
- **Mức xác thực cần dùng** (chọn 1):
  - [x] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [ ] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-02 · Giai đoạn: MVP

Bước 2 của đăng nhập Email: user nhập mã OTP. Đúng mã → đăng nhập (tạo user mới nếu email chưa có,
is_new_user = true) và trả token giống AUTH_LOGIN_APPLE.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| email | string | Có | Định dạng email | Email đã yêu cầu OTP |
| otp | string | Có | Đúng 6 chữ số | Mã OTP trong email |
| device_id | string | Có | 8–64 ký tự | ID cài đặt ứng dụng |
| platform | string | Có | ios \| android | Nền tảng |
| app_version | string | Có | semver | Phiên bản app |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "access_token": "eyJhbGciOi...",
  "access_expires_in": 3600,
  "refresh_token": "rft_77cd...",
  "refresh_expires_in": 2592000,
  "is_new_user": true,
  "user": { "user_id": "usr_01JF3A1B2C", "display_name": null, "avatar_url": null, "email": "user@gmail.com",
            "auth_providers": ["email"], "is_pro": false, "created_at": "2026-12-13T08:05:00Z" }
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Mã OTP sai (STAMPA_OTP_INVALID) | 400 | "Mã xác nhận không đúng. Bạn còn {remaining} lần thử." |
| Mã OTP hết hạn hoặc đã bị huỷ do nhập sai quá 5 lần (STAMPA_OTP_EXPIRED) | 410 | "Mã xác nhận đã hết hạn. Vui lòng gửi lại mã mới." |
| Tài khoản đã bị khoá (STAMPA_ACCOUNT_LOCKED) | 403 | "Tài khoản này đã bị khoá. Liên hệ hỗ trợ để biết thêm." |

### 6. Ghi chú thêm

```
—
```

---

## 5. `AUTH_REFRESH_TOKEN` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `AUTH_REFRESH_TOKEN`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/auth/refresh`
- **Mức xác thực cần dùng** (chọn 1):
  - [x] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [ ] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: Toàn app · Giai đoạn: MVP

Gia hạn phiên đăng nhập khi access token hết hạn (app gọi ngầm, user không thấy). Refresh token
xoay vòng: mỗi lần gọi trả refresh token MỚI và vô hiệu cái cũ. Dùng lại refresh token cũ (dấu hiệu bị đánh cắp)
→ thu hồi toàn bộ phiên của thiết bị đó.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| refresh_token | string | Có | ≤ 512 ký tự | Refresh token hiện tại |
| device_id | string | Có | 8–64 ký tự | Phải trùng thiết bị đã cấp token |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "access_token": "eyJhbGciOi...",
  "access_expires_in": 3600,
  "refresh_token": "rft_new...",
  "refresh_expires_in": 2592000
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Refresh token sai / hết hạn / đã bị thu hồi (STAMPA_REFRESH_INVALID) | 401 | "Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại." |

### 6. Ghi chú thêm

```
—
```

---

## 6. `AUTH_LOGOUT` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `AUTH_LOGOUT`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/auth/logout`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-18 · Giai đoạn: MVP

Đăng xuất khỏi thiết bị hiện tại: thu hồi refresh token của device_id và gỡ push token của thiết bị đó
(để không còn nhận thông báo).
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| device_id | string | Có | 8–64 ký tự | Thiết bị cần đăng xuất |
| all_devices | boolean | Không | Mặc định false | true = đăng xuất khỏi mọi thiết bị |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{ "logged_out": true }
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

Không có lỗi riêng (chỉ dùng lỗi hệ thống chung).

### 6. Ghi chú thêm

```
—
```

---

## 7. `IMPORT_GUEST_DATA` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `IMPORT_GUEST_DATA`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/me/import-guest`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-02, SCR-20 · Giai đoạn: MVP

Người dùng dùng "chế độ khách (lưu trên máy)" rồi mới đăng nhập: app đẩy toàn bộ dữ liệu khách
(con dấu đã nhận, chuyến đi + điểm GPS rút gọn, check-in, danh sách Muốn đến) lên tài khoản vừa đăng nhập.
Server gộp vào hộ chiếu hiện có, bỏ qua bản ghi trùng (theo client_id), giữ ngày đóng dấu SỚM NHẤT nếu cùng 1 tỉnh.
Có thể gọi nhiều lần (idempotent theo client_id).
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| stamps | array<object> | Không | ≤ 500 phần tử; mỗi phần tử {client_id, destination_slug, stamped_at, method, lat, lng} | Con dấu nhận khi là khách |
| trips | array<object> | Không | ≤ 50 chuyến; mỗi chuyến {client_id, title, started_at, ended_at, distance_m, duration_s, polyline (encoded, ≤ 200 KB)} | Chuyến đi đã ghi khi là khách |
| checkins | array<object> | Không | ≤ 1000; {client_id, place_id?, lat, lng, at} | Check-in thủ công |
| wishlist_place_ids | array<string> | Không | ≤ 500 | Địa điểm đã lưu Muốn đến |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "imported": { "stamps": 7, "trips": 2, "checkins": 14, "wishlist": 5 },
  "skipped_duplicates": { "stamps": 1, "trips": 0, "checkins": 0, "wishlist": 0 },
  "passport": { "stamped_count": 10, "total_count": 34 }
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Gói dữ liệu vượt giới hạn kích thước 5 MB (STAMPA_IMPORT_TOO_LARGE) | 413 | "Dữ liệu quá lớn để đồng bộ một lần. App sẽ tự chia nhỏ và thử lại." |
| destination_slug không tồn tại trong danh mục (STAMPA_DESTINATION_UNKNOWN) | 422 | "Một số con dấu không hợp lệ đã được bỏ qua." |

### 6. Ghi chú thêm

```
Ảnh của chuyến đi khách được tải riêng qua REQUEST_MEDIA_UPLOAD + ATTACH_TRIP_PHOTOS sau khi import xong.
```

---

## 8. `REQUEST_DATA_EXPORT` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `REQUEST_DATA_EXPORT`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/me/export`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-18 · Giai đoạn: MVP

Xuất dữ liệu cá nhân (yêu cầu GDPR / PDPA / Nghị định 13/2023): tạo job đóng gói toàn bộ dữ liệu
của user (hồ sơ, con dấu, chuyến đi + GPX, ảnh gốc, bình luận) thành file ZIP; khi xong gửi email chứa link tải
(hết hạn sau 7 ngày) và trả trạng thái qua GET_DATA_EXPORT_STATUS.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| format | string | Không | zip_json \| zip_gpx, mặc định zip_json | Định dạng dữ liệu chuyến đi trong gói |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{ "export_id": "exp_01JF4", "status": "queued", "estimated_minutes": 10 }
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Đã có yêu cầu xuất đang xử lý (STAMPA_EXPORT_IN_PROGRESS) | 409 | "Yêu cầu xuất dữ liệu trước đó đang được xử lý." |
| Quá 1 lần / 24 giờ (STAMPA_EXPORT_LIMIT) | 429 | "Bạn chỉ có thể xuất dữ liệu 1 lần mỗi ngày." |

### 6. Ghi chú thêm

```
—
```

---

## 9. `GET_DATA_EXPORT_STATUS` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `GET_DATA_EXPORT_STATUS`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/me/export`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-18 · Giai đoạn: MVP

Xem trạng thái yêu cầu xuất dữ liệu gần nhất để hiển thị trong Cài đặt (đang xử lý / sẵn sàng tải).
```

### 3. Tham số Đầu vào (Request Body)

Không có tham số.

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "export_id": "exp_01JF4",
  "status": "ready",
  "download_url": "https://cdn.../exports/exp_01JF4.zip?sig=...",
  "expires_at": "2026-12-20T08:00:00Z",
  "size_bytes": 48211234
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Chưa từng yêu cầu xuất dữ liệu (STAMPA_EXPORT_NOT_FOUND) | 404 | "Bạn chưa có yêu cầu xuất dữ liệu nào." |

### 6. Ghi chú thêm

```
status: queued | processing | ready | expired | failed.
```

---

## 10. `DELETE_ACCOUNT` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `DELETE_ACCOUNT`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [x] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/me`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-18 · Giai đoạn: MVP

Xoá tài khoản ngay trong app (bắt buộc theo App Store 5.1.1(v) và Google Play). Tài khoản chuyển sang
trạng thái chờ xoá 30 ngày (ẩn khỏi cộng đồng ngay lập tức); đăng nhập lại trong 30 ngày = huỷ xoá. Hết 30 ngày
server xoá vĩnh viễn dữ liệu, ảnh, và thu hồi token Apple (Sign in with Apple REST revoke).
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| confirm_text | string | Có | Phải đúng chuỗi "XOA" hoặc "DELETE" | Xác nhận chủ động của user |
| reason | string | Không | ≤ 300 ký tự | Lý do rời đi (khảo sát) |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{ "status": "pending_delete", "delete_after": "2027-01-12T08:00:00Z" }
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| confirm_text không đúng (STAMPA_DELETE_CONFIRM_MISMATCH) | 400 | "Vui lòng nhập đúng chữ XOA để xác nhận." |

### 6. Ghi chú thêm

```
Gói Pro đang chạy KHÔNG tự huỷ qua store — app phải nhắc user huỷ gia hạn trong App Store / Google Play trước khi xoá.
```


---

# NHÓM: Hồ sơ & Theo dõi

---

## 11. `GET_MY_PROFILE` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `GET_MY_PROFILE`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/me`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-16, SCR-18 · Giai đoạn: MVP

Lấy hồ sơ của chính user đang đăng nhập (màn Hồ sơ cá nhân, Cài đặt), kèm tóm tắt hộ chiếu và số theo dõi.
```

### 3. Tham số Đầu vào (Request Body)

Không có tham số.

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "user_id": "usr_01JF2K9X7Q",
  "username": "nhut.travel",
  "display_name": "Nhựt Nguyễn",
  "bio": "Đi để kể.",
  "avatar_url": "https://cdn.../avatars/usr_01JF2K9X7Q.jpg",
  "home_country": "VN",
  "followers_count": 128,
  "following_count": 64,
  "is_pro": false,
  "passport_mini": { "vn_stamped": 10, "vn_total": 63, "countries_stamped": 6, "total_distance_km": 2586 },
  "created_at": "2026-12-01T03:12:00Z"
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

Không có lỗi riêng (chỉ dùng lỗi hệ thống chung).

### 6. Ghi chú thêm

```
—
```

---

## 12. `UPDATE_MY_PROFILE` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `UPDATE_MY_PROFILE`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [x] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/me`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-16 · Giai đoạn: MVP

Sửa hồ sơ: tên hiển thị, username, bio, ảnh đại diện (media_id lấy từ REQUEST_MEDIA_UPLOAD), quốc gia gốc. Chỉ cập nhật trường được gửi.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| display_name | string | Không | 1–50 ký tự | Tên hiển thị |
| username | string | Không | 3–30 ký tự, a-z 0-9 . _, không trùng | Tên định danh công khai (@username) |
| bio | string | Không | ≤ 160 ký tự | Giới thiệu ngắn |
| avatar_media_id | string | Không | media_id đã tải lên, loại image | Ảnh đại diện mới |
| home_country | string | Không | Mã ISO-2 | Quốc gia gốc (mặc định phạm vi Hộ chiếu) |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{ "user": { "...": "giống GET_MY_PROFILE" } }
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Username đã có người dùng (STAMPA_USERNAME_TAKEN) | 409 | "Tên định danh này đã có người dùng." |
| Username / bio chứa từ ngữ bị cấm (STAMPA_CONTENT_REJECTED) | 422 | "Nội dung chứa từ ngữ không phù hợp." |
| Đổi username quá 1 lần / 30 ngày (STAMPA_USERNAME_CHANGE_LIMIT) | 429 | "Bạn chỉ có thể đổi tên định danh 1 lần mỗi 30 ngày." |

### 6. Ghi chú thêm

```
—
```

---

## 13. `GET_PUBLIC_PROFILE` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `GET_PUBLIC_PROFILE`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/users/profile`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-16 · Giai đoạn: MVP

Xem hồ sơ công khai của người khác (bấm avatar trong bảng tin / thẻ hành trình). Trả trạng thái đang theo dõi
của người xem. Danh sách chuyến đi chỉ gồm chuyến có quyền xem (Công khai, hoặc Bạn bè nếu theo dõi lẫn nhau).
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua query string._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| user_id | string | Có | Hoặc truyền username thay thế | Người cần xem |
| username | string | Không | 3–30 ký tự | Dùng khi mở từ link @username |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "user_id": "usr_01JF9", "username": "linh.dalat", "display_name": "Linh", "bio": "Săn mây.",
  "avatar_url": "https://...", "followers_count": 980, "following_count": 210,
  "is_following": true, "follows_me": false, "is_blocked": false,
  "passport_mini": { "vn_stamped": 41, "vn_total": 63, "countries_stamped": 12, "total_distance_km": 18420 },
  "recent_trips": [ { "trip_id": "trp_01", "title": "Đà Lạt mùa dã quỳ", "cover_url": "https://...", "days": 3, "distance_km": 284, "likes_count": 120 } ]
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| User không tồn tại / đã xoá (STAMPA_USER_NOT_FOUND) | 404 | "Không tìm thấy người dùng này." |
| Một trong hai bên đã chặn nhau (STAMPA_USER_BLOCKED) | 403 | "Bạn không thể xem hồ sơ này." |

### 6. Ghi chú thêm

```
—
```

---

## 14. `FOLLOW_USER` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `FOLLOW_USER`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/users/follow`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-16, SCR-15 · Giai đoạn: MVP

Theo dõi một người dùng để thấy hành trình của họ trong bảng tin Cộng đồng. Gọi lặp lại không lỗi (idempotent). Tạo thông báo cho người được theo dõi.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| user_id | string | Có | Khác chính mình | Người cần theo dõi |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{ "is_following": true, "followers_count": 981 }
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Tự theo dõi chính mình (STAMPA_FOLLOW_SELF) | 400 | "Bạn không thể tự theo dõi mình." |
| Bị chặn (STAMPA_USER_BLOCKED) | 403 | "Bạn không thể theo dõi người này." |
| Vượt 5.000 người đang theo dõi (STAMPA_FOLLOW_LIMIT) | 429 | "Bạn đã theo dõi số người tối đa." |

### 6. Ghi chú thêm

```
—
```

---

## 15. `UNFOLLOW_USER` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `UNFOLLOW_USER`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [x] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/users/follow`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-16 · Giai đoạn: MVP

Bỏ theo dõi một người dùng. Idempotent.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| user_id | string | Có |  | Người cần bỏ theo dõi |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{ "is_following": false, "followers_count": 980 }
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

Không có lỗi riêng (chỉ dùng lỗi hệ thống chung).

### 6. Ghi chú thêm

```
—
```

---

## 16. `LIST_FOLLOWS` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `LIST_FOLLOWS`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/users/follows`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-16 · Giai đoạn: MVP

Danh sách người theo dõi / đang theo dõi của một user (phân trang con trỏ).
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua query string._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| user_id | string | Có |  | Chủ hồ sơ |
| type | string | Có | followers \| following | Loại danh sách |
| cursor | string | Không |  | Con trỏ trang tiếp |
| limit | number | Không | 1–50, mặc định 20 | Số dòng mỗi trang |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "items": [ { "user_id": "usr_01JF9", "username": "linh.dalat", "display_name": "Linh", "avatar_url": "https://...", "is_following": true } ],
  "next_cursor": "c_20"
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| User không tồn tại (STAMPA_USER_NOT_FOUND) | 404 | "Không tìm thấy người dùng này." |

### 6. Ghi chú thêm

```
—
```

---

## 17. `BLOCK_USER` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `BLOCK_USER`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/users/block`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-15, SCR-16 · Giai đoạn: MVP

Chặn / bỏ chặn một người dùng (bắt buộc cho app có nội dung người dùng tạo — App Store 1.2). Khi chặn:
tự huỷ theo dõi 2 chiều, ẩn nội dung của nhau trong bảng tin, bình luận, tìm kiếm.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| user_id | string | Có | Khác chính mình | Người cần chặn / bỏ chặn |
| blocked | boolean | Có | true = chặn, false = bỏ chặn | Hành động |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{ "user_id": "usr_01JF9", "blocked": true }
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Tự chặn chính mình (STAMPA_BLOCK_SELF) | 400 | "Bạn không thể tự chặn mình." |

### 6. Ghi chú thêm

```
—
```

---

## 18. `REPORT_CONTENT` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `REPORT_CONTENT`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/reports`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-15, SCR-16, SCR-10 · Giai đoạn: MVP

Báo cáo nội dung vi phạm (hành trình, ảnh, bình luận, hồ sơ) — bắt buộc cho UGC theo App Store 1.2.
Nội dung bị báo cáo ≥ 3 lần bởi 3 người khác nhau tự ẩn tạm chờ kiểm duyệt.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| target_type | string | Có | trip \| photo \| comment \| user | Loại nội dung |
| target_id | string | Có |  | ID nội dung |
| reason | string | Có | spam \| inappropriate \| harassment \| privacy \| other | Lý do |
| detail | string | Không | ≤ 500 ký tự | Mô tả thêm |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{ "report_id": "rpt_01JF5", "status": "received" }
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Nội dung không tồn tại (STAMPA_TARGET_NOT_FOUND) | 404 | "Nội dung này không còn tồn tại." |
| Đã báo cáo nội dung này rồi (STAMPA_REPORT_DUPLICATE) | 409 | "Bạn đã báo cáo nội dung này. Cảm ơn bạn!" |

### 6. Ghi chú thêm

```
—
```


---

# NHÓM: Cài đặt & Quyền riêng tư

---

## 19. `GET_SETTINGS` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `GET_SETTINGS`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/me/settings`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-18 · Giai đoạn: MVP

Lấy cài đặt đồng bộ đám mây của user (quyền riêng tư vị trí + giao diện) để app khôi phục khi cài lại / đổi máy.
```

### 3. Tham số Đầu vào (Request Body)

Không có tham số.

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "privacy": {
    "home_zone_enabled": true,
    "home_zone_center": { "lat": 10.7769, "lng": 106.7009 },
    "home_zone_radius_m": 1000,
    "publish_delay_hours": 24,
    "strip_exif_on_public": true,
    "default_trip_visibility": "private",
    "profile_visibility": "public"
  },
  "appearance": { "theme": "system", "language": "vi", "stamp_sound": true, "haptic": true, "reduce_motion": false },
  "notifications": { "likes": true, "comments": true, "new_followers": true, "milestones": true }
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

Không có lỗi riêng (chỉ dùng lỗi hệ thống chung).

### 6. Ghi chú thêm

```
Toạ độ tâm vùng ẩn quanh nhà là dữ liệu nhạy cảm: lưu mã hoá, không bao giờ trả về trong API công khai.
```

---

## 20. `UPDATE_SETTINGS` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `UPDATE_SETTINGS`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [x] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/me/settings`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-18 · Giai đoạn: MVP

Cập nhật một phần cài đặt (chỉ gửi trường thay đổi). Thay đổi vùng ẩn quanh nhà hoặc quyền mặc định sẽ
được server áp dụng lại cho MỌI tuyến đường công khai đã có (cắt lại đoạn nằm trong vùng ẩn).
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| privacy.home_zone_enabled | boolean | Không |  | Bật/tắt vùng ẩn quanh nhà |
| privacy.home_zone_center | object | Không | {lat −90..90, lng −180..180} | Tâm vùng ẩn |
| privacy.home_zone_radius_m | number | Không | 500 \| 1000 \| 1500 \| 2000 | Bán kính vùng ẩn |
| privacy.publish_delay_hours | number | Không | 0 \| 6 \| 24 \| 72 | Độ trễ đăng hành trình công khai |
| privacy.strip_exif_on_public | boolean | Không |  | Tự xoá EXIF nhạy cảm khi công khai |
| privacy.default_trip_visibility | string | Không | private \| friends \| public | Quyền mặc định chuyến mới |
| privacy.profile_visibility | string | Không | public \| followers | Ai xem được hồ sơ |
| appearance.theme | string | Không | system \| dark \| light | Chế độ màu (Night Atlas / Giấy sáng) |
| appearance.language | string | Không | vi \| en | Ngôn ngữ |
| appearance.stamp_sound | boolean | Không |  | Âm "cộp" khi đóng dấu |
| appearance.haptic | boolean | Không |  | Rung haptic |
| appearance.reduce_motion | boolean | Không |  | Giảm chuyển động |
| notifications.* | boolean | Không | likes \| comments \| new_followers \| milestones | Bật/tắt từng loại thông báo |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{ "settings": { "...": "giống GET_SETTINGS" } }
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Bán kính / độ trễ ngoài danh sách cho phép (STAMPA_SETTING_INVALID) | 422 | "Giá trị cài đặt không hợp lệ." |

### 6. Ghi chú thêm

```
—
```

---

## 21. `REGISTER_PUSH_TOKEN` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `REGISTER_PUSH_TOKEN`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/devices/push-token`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-01, SCR-15 · Giai đoạn: MVP

Đăng ký / cập nhật token thông báo đẩy (APNs qua FCM) của thiết bị để nhận thông báo thích, bình luận, theo dõi, mốc thành tích.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| device_id | string | Có | 8–64 ký tự | ID cài đặt ứng dụng |
| push_token | string | Có | ≤ 512 ký tự | FCM registration token |
| platform | string | Có | ios \| android | Nền tảng |
| locale | string | Không | vi \| en | Ngôn ngữ nội dung thông báo |
| timezone | string | Không | IANA, VD Asia/Ho_Chi_Minh | Để không gửi thông báo lúc nửa đêm |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{ "registered": true }
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

Không có lỗi riêng (chỉ dùng lỗi hệ thống chung).

### 6. Ghi chú thêm

```
—
```


---

# NHÓM: Cấu hình & Danh mục địa lý

---

## 22. `GET_APP_CONFIG` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `GET_APP_CONFIG`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/app/config`
- **Mức xác thực cần dùng** (chọn 1):
  - [x] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [ ] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-01, Toàn app · Giai đoạn: MVP

App gọi khi khởi động (trước cả đăng nhập): phiên bản tối thiểu (buộc cập nhật), cờ tính năng theo giai đoạn
(MVP / GĐ2), phiên bản danh mục con dấu & gói ranh giới để app biết khi nào tải lại, ID style Mapbox, link chính sách.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua query string._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| platform | string | Có | ios \| android | Nền tảng |
| app_version | string | Có | semver | Phiên bản app đang chạy |
| locale | string | Không | vi \| en | Ngôn ngữ |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "min_app_version": "1.0.0",
  "latest_app_version": "1.0.4",
  "force_update": false,
  "features": { "community_feed": true, "group_trip": false, "badges": false, "exif_import": false, "pro": true, "world_scope": true },
  "catalog_version": "2026.12.13",
  "boundaries_version": "2026.12.13",
  "map_styles": { "dark": "https://stampa-maps.nhutnm.id.vn/styles/v1/dark.json", "light": "https://stampa-maps.nhutnm.id.vn/styles/v1/light.json" },
  "stamp_cdn_base": "https://cdn.stampa.app/stamps/2026.12.13/",
  "legal": { "terms_url": "https://stampa.app/terms", "privacy_url": "https://stampa.app/privacy", "location_policy_url": "https://stampa.app/location" },
  "support_email": "support@stampa.app"
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

Không có lỗi riêng (chỉ dùng lỗi hệ thống chung).

### 6. Ghi chú thêm

```
Nên cache ở CDN 5 phút. Toàn bộ link/ID ở trên chỉ là ví dụ — đội dev điền giá trị thật.
```

---

## 23. `GET_REGIONS_CATALOG` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `GET_REGIONS_CATALOG`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/catalog/regions`
- **Mức xác thực cần dùng** (chọn 1):
  - [x] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [ ] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-03, SCR-04, SCR-11 · Giai đoạn: MVP

Cây địa lý dùng cho bộ lọc & bản đồ phủ màu: châu lục → tiểu vùng → quốc gia/vùng lãnh thổ (249 mã ISO + Kosovo
+ Bắc Cực), kèm số tỉnh của mỗi nước, màu mực con dấu theo khu vực và màu pastel bản đồ (bảng 8 màu vùng). Với
Việt Nam trả thêm 6 vùng kinh tế để tô bản đồ chế độ Việt Nam. Dữ liệu ít thay đổi — app cache theo catalog_version.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua query string._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| locale | string | Không | vi \| en, mặc định vi | Ngôn ngữ tên |
| version | string | Không | catalog_version app đang có | Trả 304/không đổi nếu trùng |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "catalog_version": "2026.12.13",
  "continents": [
    { "code": "AS", "name": "Châu Á", "subregions": [
      { "code": "SEA", "name": "Đông Nam Á", "map_color": "#86C798", "ink": { "primary": "#1F4D36", "alt": "#2B6448", "dark": "#7CC49A" },
        "countries": [ { "iso": "VN", "name": "Việt Nam", "native": "Việt Nam", "destinations_count": 63, "has_extreme_points": true } ] } ] } ],
  "vn_regions": [ { "code": "VN-RRD", "name": "Đồng bằng sông Hồng", "map_color": "#7DAAD6", "province_slugs": ["ha-noi","hai-phong"] } ]
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

Không có lỗi riêng (chỉ dùng lỗi hệ thống chung).

### 6. Ghi chú thêm

```
Nguồn dữ liệu: bộ dấu Stampa (manifest.json — 238 nước/vùng, 3.459 tỉnh/vùng). Đội dev import 1 lần, cập nhật khi có catalog_version mới.
```

---

## 24. `GET_DESTINATIONS` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `GET_DESTINATIONS`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/catalog/destinations`
- **Mức xác thực cần dùng** (chọn 1):
  - [x] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [ ] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-04, SCR-11, SCR-12 · Giai đoạn: MVP

Danh sách tỉnh/bang/vùng (điểm đến có con dấu) của 1 quốc gia, kèm metadata con dấu: tên, chữ bản gốc,
khuôn đề xuất, biểu tượng, địa danh VI/EN, microcopy VI/EN và đường dẫn SVG cho 4 khuôn × 4 biến thể (CDN).
Dùng cho lưới con dấu khi chưa đăng nhập / chế độ khách và làm danh mục offline trên máy.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua query string._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| country | string | Có | Mã ISO-2 (hoặc ARC) | Quốc gia cần lấy |
| locale | string | Không | vi \| en | Ngôn ngữ |
| version | string | Không | catalog_version | Trả 304/không đổi nếu trùng |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "country": { "iso": "VN", "name": "Việt Nam", "native": "", "region": "SEA",
               "country_stamp": { "slug": "vn-country", "icon": "lotus", "svg": { "C": { "primary": "svg/primary/VN/_country--tron.svg" } } } },
  "destinations": [
    { "slug": "lam-dong", "name": "Lâm Đồng", "native": "", "vn_region": "VN-TN",
      "recommended_frame": "C", "frame_reason": "thành phố / thiên nhiên", "icon": "pine_hills",
      "landmark_vi": "Đồi thông & hồ Xuân Hương", "landmark_en": "the pine hills of Đà Lạt",
      "microcopy_vi": "Đã đóng dấu Lâm Đồng — ...", "microcopy_en": "Lâm Đồng stamped — ...",
      "svg": { "C": { "primary": "svg/primary/VN/lam-dong--tron.svg", "alt": "...", "dark": "...", "unvisited": "..." },
               "R": { "...": "..." }, "O": { "...": "..." }, "G": { "...": "..." } } }
  ]
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Mã quốc gia không có trong danh mục (STAMPA_COUNTRY_UNKNOWN) | 404 | "Không tìm thấy quốc gia này." |

### 6. Ghi chú thêm

```
Đường dẫn svg ghép với stamp_cdn_base của GET_APP_CONFIG. SVG có id stamp-date để app thay ngày đóng dấu thật.
```

---

## 25. `GET_BOUNDARY_PACK` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `GET_BOUNDARY_PACK`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/catalog/boundaries`
- **Mức xác thực cần dùng** (chọn 1):
  - [x] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [ ] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-08 (ngầm) · Giai đoạn: MVP

Trả link tải gói ranh giới hành chính ĐÃ GIẢN LƯỢC (GeoJSON/FlatGeobuf nén) của 1 quốc gia để app kiểm tra
"đã bước vào tỉnh mới chưa" NGAY TRÊN MÁY (offline-first, không gửi vị trí liên tục lên server — đúng cam kết
quyền riêng tư ở SCR-01). Gói Việt Nam phải thể hiện đầy đủ Hoàng Sa (Đà Nẵng) và Trường Sa (Khánh Hoà).
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua query string._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| country | string | Có | Mã ISO-2 | Quốc gia |
| version | string | Không | boundaries_version app đang có | Trả không đổi nếu trùng |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "country": "VN",
  "boundaries_version": "2026.12.13",
  "format": "geojson.gz",
  "download_url": "https://cdn.stampa.app/boundaries/2026.12.13/VN.geojson.gz",
  "size_bytes": 812345,
  "sha256": "9f2c...",
  "destinations_count": 63,
  "tolerance_m": 50
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Chưa có gói ranh giới cho nước này (STAMPA_BOUNDARY_NOT_AVAILABLE) | 404 | "Chưa hỗ trợ tự động đóng dấu ở quốc gia này — bạn có thể check-in thủ công." |

### 6. Ghi chú thêm

```
Mỗi feature có thuộc tính destination_slug khớp GET_DESTINATIONS. Gói thế giới cấp quốc gia (country-level) có thể dùng country = WORLD.
```

---

## 26. `GET_PLACE_TYPES` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `GET_PLACE_TYPES`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/catalog/place-types`
- **Mức xác thực cần dùng** (chọn 1):
  - [x] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [ ] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-11, SCR-05, SCR-12 · Giai đoạn: MVP

Danh sách loại địa điểm cho Topic Chip & nhóm Nơi đã đến: Đèo dốc, Hải đăng, Đảo, Đỉnh núi, Thác, Hang động, Điểm cực, Hồ & sông, Mốc biên giới, Bãi biển… mỗi loại có icon và màu cố định.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua query string._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| locale | string | Không | vi \| en | Ngôn ngữ |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "types": [ { "code": "pass", "name": "Đèo dốc", "icon": "ic_pass", "color": "#DF9B74" },
             { "code": "lighthouse", "name": "Hải đăng", "icon": "ic_lighthouse", "color": "#76C7C0" } ]
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

Không có lỗi riêng (chỉ dùng lỗi hệ thống chung).

### 6. Ghi chú thêm

```
—
```


---

# NHÓM: Hộ chiếu & Con dấu

---

## 27. `GET_PASSPORT_SUMMARY` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `GET_PASSPORT_SUMMARY`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/passport/summary`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-03, SCR-16 · Giai đoạn: MVP

Dữ liệu màn Tổng quan Hộ chiếu (tab gốc): chỉ số lớn (số tỉnh / % Việt Nam hoặc số quốc gia / % thế giới),
danh sách vùng đã phủ để tô bản đồ, 4 ô thống kê (quãng đường, thời gian di chuyển, số hành trình, dấu mốc & yêu thích)
và 2 thẻ lối tắt (Bộ sưu tập tỉnh, Điểm cực).
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua query string._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| scope | string | Có | country \| world | Phạm vi: 1 quốc gia hoặc thế giới |
| country | string | Không | ISO-2, mặc định home_country | Bắt buộc khi scope = country |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "scope": "country",
  "country": "VN",
  "headline": { "stamped": 10, "total": 63, "percent": 15.9, "label": "10 tỉnh" },
  "covered_regions": [ { "code": "VN-TN", "stamped": 3, "total": 6 } ],
  "stamped_slugs": ["ha-noi","lam-dong","da-nang"],
  "stats": { "distance_km": 2586.4, "moving_seconds": 169200, "trips_count": 3, "landmarks_count": 16, "likes_received": 15 },
  "quick": { "collection": { "stamped": 10, "total": 63 }, "extreme_points": { "touched": 1, "total": 4 } },
  "last_stamp": { "slug": "lam-dong", "stamped_at": "2026-02-17T09:12:00+07:00" }
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Thiếu country khi scope = country và user chưa đặt quốc gia gốc (STAMPA_COUNTRY_REQUIRED) | 400 | "Vui lòng chọn quốc gia." |

### 6. Ghi chú thêm

```
Ghi chú: tài liệu màn hình ghi "34 tỉnh" (sau sáp nhập), còn bộ dấu hiện tại làm theo 63 tỉnh cũ — total lấy theo danh mục thực tế đang dùng, không hard-code.
```

---

## 28. `LIST_MY_STAMPS` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `LIST_MY_STAMPS`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/passport/stamps`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-04 · Giai đoạn: MVP

Lưới con dấu của user cho 1 quốc gia (hoặc danh sách quốc gia ở chế độ thế giới): mỗi ô có trạng thái
đã đóng / chưa đến, ngày đóng, khuôn user chọn, ảnh đại diện (cho chế độ xem "Ảnh đại diện"). Hỗ trợ lọc
Tất cả / Đã đóng dấu / Chưa đến và theo vùng.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua query string._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| scope | string | Có | country \| world | country = các tỉnh của 1 nước; world = các quốc gia |
| country | string | Không | ISO-2 | Bắt buộc khi scope = country |
| status | string | Không | all \| stamped \| unvisited, mặc định all | Bộ lọc trạng thái |
| region | string | Không | Mã vùng / tiểu vùng | Bộ lọc vùng |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "counts": { "all": 63, "stamped": 10, "unvisited": 53 },
  "items": [
    { "slug": "lam-dong", "name": "Lâm Đồng", "status": "stamped", "stamped_at": "2026-02-17T09:12:00+07:00",
      "frame": "C", "variant": "primary", "cover_photo_url": "https://...", "trips_count": 2 },
    { "slug": "ha-giang", "name": "Hà Giang", "status": "unvisited", "stamped_at": null, "frame": "R", "variant": "unvisited", "cover_photo_url": null, "trips_count": 0 }
  ]
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

Không có lỗi riêng (chỉ dùng lỗi hệ thống chung).

### 6. Ghi chú thêm

```
SVG lấy theo slug + frame + variant từ CDN (GET_DESTINATIONS); API này chỉ trả trạng thái.
```

---

## 29. `CLAIM_STAMP` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `CLAIM_STAMP`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/passport/stamps/claim`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-06, SCR-08 · Giai đoạn: MVP

Ghi nhận ĐÓNG DẤU khi app (kiểm tra vùng trên máy) xác định user vừa bước vào tỉnh / quốc gia mới, hoặc khi
user check-in thủ công / nhập từ ảnh. Server kiểm tra hợp lệ (toạ độ nằm trong ranh giới slug, độ chính xác GPS,
chống giả lập vị trí cơ bản: tốc độ di chuyển phi lý giữa 2 lần claim). Idempotent theo client_claim_id; nếu tỉnh
đã được đóng trước đó thì trả already_stamped = true (app không bật hoạt cảnh 400ms). Trả về microcopy cho
modal "Khoảnh khắc Đóng dấu" và số tỉnh còn lại.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| client_claim_id | string | Có | UUID | Chống gửi trùng khi mạng chập chờn |
| destination_slug | string | Có | Có trong danh mục | Tỉnh/vùng được đóng dấu |
| country | string | Có | ISO-2 | Quốc gia của slug |
| stamped_at | string | Có | ISO-8601 có múi giờ, không ở tương lai | Thời điểm bước vào (giờ trên máy, có thể là lúc offline) |
| lat | number | Có | −90..90 | Vĩ độ lúc đóng dấu |
| lng | number | Có | −180..180 | Kinh độ |
| accuracy_m | number | Có | 0–5000 | Độ chính xác GPS |
| method | string | Có | gps_auto \| manual_checkin \| photo_import | Cách đóng dấu |
| trip_id | string | Không | trip thuộc user | Chuyến đi đang ghi (nếu có) |
| is_mock_location | boolean | Không |  | Cờ hệ điều hành báo vị trí giả lập (Android) |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "stamp": { "slug": "lam-dong", "country": "VN", "stamped_at": "2026-02-17T09:12:00+07:00", "frame": "C", "method": "gps_auto" },
  "already_stamped": false,
  "is_new_country": false,
  "remaining_in_country": 53,
  "microcopy": "Đã đóng dấu Lâm Đồng. Còn 53 tỉnh nữa!",
  "share_card_hint": { "headline": "10 tỉnh", "distance_km": 2586 },
  "unlocked_badges": []
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Toạ độ không nằm trong ranh giới tỉnh được claim (STAMPA_STAMP_OUT_OF_BOUNDS) | 422 | "Vị trí hiện tại chưa nằm trong {tỉnh}. Hãy thử lại khi bạn đã vào địa phận." |
| Độ chính xác GPS quá thấp (> 1.000 m) với gps_auto (STAMPA_GPS_INACCURATE) | 422 | "Tín hiệu GPS chưa đủ chính xác để đóng dấu. Thử lại ở nơi thoáng hơn." |
| Nghi vị trí giả lập / di chuyển phi lý (STAMPA_LOCATION_SUSPICIOUS) | 403 | "Không thể xác nhận vị trí. Hãy tắt ứng dụng giả lập vị trí rồi thử lại." |
| Vượt giới hạn check-in thủ công 10 lần/ngày (STAMPA_MANUAL_CHECKIN_LIMIT) | 429 | "Bạn đã check-in thủ công quá nhiều lần hôm nay." |

### 6. Ghi chú thêm

```
Đây là API quan trọng nhất của sản phẩm. Với method = manual_checkin vẫn yêu cầu toạ độ (lấy được GPS foreground) — chỉ nới lỏng accuracy_m ≤ 3.000.
```

---

## 30. `GET_STAMP_DETAIL` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `GET_STAMP_DETAIL`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/passport/stamps/detail`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-04 · Giai đoạn: MVP

Chi tiết 1 con dấu đã đóng (bấm ô trong lưới): ngày đóng, cách đóng, khuôn đang chọn, và các chuyến đi của user đã đi qua tỉnh đó.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua query string._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| destination_slug | string | Có |  | Tỉnh/vùng |
| country | string | Có | ISO-2 | Quốc gia |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "slug": "lam-dong", "name": "Lâm Đồng", "stamped_at": "2026-02-17T09:12:00+07:00", "method": "gps_auto",
  "frame": "C", "variant": "primary", "cover_photo_url": "https://...",
  "landmark_vi": "Đồi thông & hồ Xuân Hương",
  "trips": [ { "trip_id": "trp_01", "title": "Đà Lạt mùa dã quỳ", "started_at": "2026-02-17", "days": 3, "distance_km": 284, "cover_url": "https://..." } ],
  "visits_count": 2
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Tỉnh chưa được đóng dấu (STAMPA_STAMP_NOT_FOUND) | 404 | "Bạn chưa đóng dấu nơi này." |

### 6. Ghi chú thêm

```
—
```

---

## 31. `UPDATE_STAMP_STYLE` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `UPDATE_STAMP_STYLE`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [x] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/passport/stamps`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-04 · Giai đoạn: MVP

User đổi khuôn con dấu (tròn / chữ nhật / oval / bát giác — bộ dấu có đủ 4 khuôn cho mọi tỉnh) hoặc chọn
ảnh đại diện cho ô tỉnh (chế độ xem "Ảnh đại diện"). Gửi frame = "rec" để quay về khuôn đề xuất.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| destination_slug | string | Có | Đã đóng dấu | Tỉnh/vùng |
| country | string | Có | ISO-2 | Quốc gia |
| frame | string | Không | rec \| C \| R \| O \| G | Khuôn |
| cover_photo_id | string | Không | photo của user chụp trong tỉnh đó; null để bỏ | Ảnh đại diện |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{ "slug": "lam-dong", "frame": "O", "cover_photo_url": "https://..." }
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Tỉnh chưa được đóng dấu (STAMPA_STAMP_NOT_FOUND) | 404 | "Bạn chưa đóng dấu nơi này." |
| Ảnh không thuộc user (STAMPA_PHOTO_NOT_OWNED) | 403 | "Ảnh này không thuộc hộ chiếu của bạn." |

### 6. Ghi chú thêm

```
—
```

---

## 32. `GET_EXTREME_POINTS` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `GET_EXTREME_POINTS`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/passport/extreme-points`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-05, SCR-03 · Giai đoạn: MVP

4 điểm cực của quốc gia (VN: Lũng Cú, A Pa Chải, Mũi Đôi, Mũi Cà Mau) kèm trạng thái Đã chạm (ngày) / Chưa đến của user. Điểm cực được tính là đã chạm khi có check-in/GPS trong bán kính 300 m.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua query string._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| country | string | Có | ISO-2 | Quốc gia |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "country": "VN",
  "points": [ { "code": "north", "name": "Cột cờ Lũng Cú", "province_slug": "ha-giang", "lat": 23.3638, "lng": 105.3164,
                "touched": true, "touched_at": "2025-10-02T07:40:00+07:00", "photo_url": "https://..." },
              { "code": "south", "name": "Mũi Cà Mau", "province_slug": "ca-mau", "lat": 8.6111, "lng": 104.7247, "touched": false, "touched_at": null, "photo_url": null } ],
  "touched": 1, "total": 4
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Chưa có dữ liệu điểm cực cho nước này (STAMPA_EXTREME_NOT_AVAILABLE) | 404 | "Chưa có dữ liệu điểm cực cho quốc gia này." |

### 6. Ghi chú thêm

```
—
```

---

## 33. `LIST_VISITED_PLACES` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `LIST_VISITED_PLACES`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/passport/places`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-05 · Giai đoạn: MVP

Danh sách Nơi đã đến của user, nhóm theo loại địa điểm, mỗi dòng có tên, tỉnh/quốc gia và số lần ghé (×3).
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua query string._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| country | string | Không | ISO-2 | Lọc quốc gia |
| type | string | Không | Mã loại địa điểm | Lọc loại |
| cursor | string | Không |  |  |
| limit | number | Không | 1–100, mặc định 50 |  |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "groups": [ { "type": "lighthouse", "type_name": "Hải đăng", "items": [
      { "place_id": "plc_kega", "name": "Hải đăng Kê Gà", "province": "Bình Thuận", "country": "VN", "visits": 3, "last_visit_at": "2026-04-30" } ] } ],
  "next_cursor": null
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

Không có lỗi riêng (chỉ dùng lỗi hệ thống chung).

### 6. Ghi chú thêm

```
—
```

---

## 34. `LIST_BADGES` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `LIST_BADGES`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/passport/badges`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-05 · Giai đoạn: GĐ2

Huy hiệu dài hạn và tiến độ (100 đèo, 28 tỉnh ven biển, Di sản UNESCO…).
```

### 3. Tham số Đầu vào (Request Body)

Không có tham số.

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "badges": [ { "code": "passes_100", "name": "100 con đèo", "progress": 12, "target": 100, "unlocked": false, "unlocked_at": null, "icon_url": "https://..." } ]
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

Không có lỗi riêng (chỉ dùng lỗi hệ thống chung).

### 6. Ghi chú thêm

```
Giai đoạn 2 — có thể triển khai sau MVP.
```


---

# NHÓM: Hành trình & GPS

---

## 35. `START_TRIP` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `START_TRIP`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/trips`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-07, SCR-08 · Giai đoạn: MVP

Bắt đầu ghi một chuyến đi (bấm FAB "Ghi hành trình"). App tạo trip ngay trên máy (offline-first) với client_trip_id
rồi gọi API này khi có mạng — có thể gọi muộn (sau khi chuyến đã chạy). Idempotent theo client_trip_id.
Mỗi user chỉ có tối đa 1 chuyến ở trạng thái recording.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| client_trip_id | string | Có | UUID | ID chuyến do app sinh |
| title | string | Không | ≤ 80 ký tự | Tên chuyến (mặc định: "Hành trình dd/MM/yyyy") |
| started_at | string | Có | ISO-8601 có múi giờ | Thời điểm bắt đầu |
| visibility | string | Không | private \| friends \| public, mặc định theo cài đặt | Quyền xem |
| transport | string | Không | motorbike \| car \| walk \| bike \| mixed | Phương tiện (để ước tính & thống kê) |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{ "trip_id": "trp_01JF6", "client_trip_id": "8c1e...", "status": "recording", "started_at": "2026-02-17T06:30:00+07:00" }
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Đang có chuyến khác chưa kết thúc (STAMPA_TRIP_ALREADY_RECORDING) | 409 | "Bạn đang ghi một hành trình khác. Kết thúc chuyến đó trước nhé." |

### 6. Ghi chú thêm

```
—
```

---

## 36. `SYNC_TRIP_POINTS` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `SYNC_TRIP_POINTS`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/trips/points`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-08 · Giai đoạn: MVP

Đồng bộ điểm GPS theo lô từ SQLite trên máy lên server (gọi định kỳ khi có mạng, hoặc dồn lại sau khi đi qua vùng
mất sóng). Mỗi lô có seq tăng dần; server bỏ qua lô trùng seq (idempotent) và chấp nhận lô đến trễ/không theo thứ tự.
Server lọc nhiễu (điểm nhảy xa bất thường), cộng dồn quãng đường/thời gian di chuyển, và áp vùng ẩn quanh nhà khi
xuất bản công khai (dữ liệu gốc vẫn chỉ chủ chuyến xem được).
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| trip_id | string | Có | trip của user, chưa kết thúc quá 24h | Chuyến đi |
| seq | number | Có | ≥ 0, tăng dần | Số thứ tự lô |
| points | array<object> | Có | 1–2.000 điểm/lô; mỗi điểm {t: epoch ms, lat, lng, alt_m?, acc_m, speed_mps?} | Điểm GPS |
| is_paused_segment | boolean | Không |  | Lô thuộc đoạn tạm dừng (không tính quãng đường) |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "trip_id": "trp_01JF6",
  "accepted_points": 1980,
  "dropped_points": 20,
  "last_seq": 14,
  "totals": { "distance_m": 48210, "moving_seconds": 6130, "max_alt_m": 1520, "avg_speed_kmh": 28.3 }
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Chuyến không tồn tại / không thuộc user (STAMPA_TRIP_NOT_FOUND) | 404 | "Không tìm thấy hành trình." |
| Chuyến đã kết thúc quá 24 giờ, không nhận thêm điểm (STAMPA_TRIP_CLOSED) | 409 | "Hành trình này đã đóng, không thể thêm dữ liệu." |
| Lô quá lớn (> 2.000 điểm hoặc > 1 MB) (STAMPA_POINTS_TOO_LARGE) | 413 | "Dữ liệu quá lớn, app sẽ chia nhỏ và gửi lại." |

### 6. Ghi chú thêm

```
Khuyến nghị app nén điểm (delta-encoding / polyline) trước khi gửi để tiết kiệm 3G/4G vùng núi.
```

---

## 37. `UPDATE_TRIP` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `UPDATE_TRIP`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [x] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/trips`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-08, SCR-10 · Giai đoạn: MVP

Cập nhật chuyến đi: đổi tên, mô tả, quyền xem (Chỉ mình tôi / Bạn bè / Công khai), ảnh bìa, tạm dừng / tiếp tục ghi.
Khi đổi sang Công khai: server áp vùng ẩn quanh nhà + độ trễ đăng (publish_delay) + xoá EXIF nhạy cảm theo cài đặt.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| trip_id | string | Có |  | Chuyến đi |
| title | string | Không | 1–80 ký tự | Tên chuyến |
| description | string | Không | ≤ 2.000 ký tự | Ghi chú / nhật ký |
| visibility | string | Không | private \| friends \| public | Quyền xem |
| cover_photo_id | string | Không | ảnh thuộc chuyến | Ảnh bìa |
| status | string | Không | recording \| paused | Tạm dừng / tiếp tục (kết thúc dùng FINISH_TRIP) |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{ "trip": { "trip_id": "trp_01JF6", "title": "Đà Lạt mùa dã quỳ", "visibility": "public", "status": "finished",
             "publish_at": "2026-02-21T09:00:00+07:00" } }
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Chuyến không tồn tại / không thuộc user (STAMPA_TRIP_NOT_FOUND) | 404 | "Không tìm thấy hành trình." |
| Tên/mô tả chứa nội dung bị cấm (STAMPA_CONTENT_REJECTED) | 422 | "Nội dung chứa từ ngữ không phù hợp." |

### 6. Ghi chú thêm

```
publish_at = thời điểm chuyến thực sự hiện ra với người khác (sau độ trễ).
```

---

## 38. `FINISH_TRIP` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `FINISH_TRIP`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/trips/finish`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-08, SCR-10 · Giai đoạn: MVP

Kết thúc chuyến đi. Server chốt số liệu (quãng đường, thời gian, độ cao), tạo tuyến đường giản lược nhiều mức zoom
cho bản đồ/phát lại, chia ngày (Day Timeline) theo múi giờ của user, gom cụm ảnh theo vị trí, liệt kê các con dấu đã nhận
trong chuyến. App gửi tổng số lô đã đồng bộ để server biết còn thiếu lô nào (trả missing_seqs để app gửi bù).
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| trip_id | string | Có |  | Chuyến đi |
| ended_at | string | Có | ISO-8601, ≥ started_at | Thời điểm kết thúc |
| last_seq | number | Có | seq lớn nhất app đã tạo | Để server đối chiếu lô thiếu |
| timezone | string | Có | IANA | Chia ngày theo giờ địa phương |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "trip_id": "trp_01JF6",
  "status": "finished",
  "missing_seqs": [],
  "summary": { "distance_km": 284.6, "moving_seconds": 41200, "days": 3, "provinces": ["lam-dong","khanh-hoa"], "new_stamps": ["lam-dong"], "photos": 12 }
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Chuyến không tồn tại (STAMPA_TRIP_NOT_FOUND) | 404 | "Không tìm thấy hành trình." |
| Chuyến đã kết thúc trước đó (STAMPA_TRIP_ALREADY_FINISHED) | 409 | "Hành trình này đã kết thúc." |

### 6. Ghi chú thêm

```
Nếu missing_seqs khác rỗng, app gửi bù qua SYNC_TRIP_POINTS (được phép trong 24h sau khi kết thúc).
```

---

## 39. `LIST_MY_TRIPS` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `LIST_MY_TRIPS`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/trips`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-07, SCR-16 · Giai đoạn: MVP

Danh sách chuyến đi của chính user (bộ lọc trên bản đồ "Tất cả hành trình" / chọn 1 chuyến, và danh sách trong hồ sơ).
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua query string._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| status | string | Không | all \| recording \| finished, mặc định all |  |
| country | string | Không | ISO-2 | Lọc chuyến đi qua quốc gia |
| cursor | string | Không |  |  |
| limit | number | Không | 1–50, mặc định 20 |  |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "items": [ { "trip_id": "trp_01JF6", "title": "Đà Lạt mùa dã quỳ", "status": "finished", "visibility": "public",
               "started_at": "2026-02-17T06:30:00+07:00", "ended_at": "2026-02-19T18:00:00+07:00",
               "days": 3, "distance_km": 284.6, "photos_count": 12, "cover_url": "https://...",
               "route_preview": "encoded_polyline_zoom8...", "stamps": ["lam-dong"], "likes_count": 15, "comments_count": 3 } ],
  "next_cursor": null
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

Không có lỗi riêng (chỉ dùng lỗi hệ thống chung).

### 6. Ghi chú thêm

```
route_preview là polyline đã giản lược mạnh (≤ 200 điểm) để vẽ bản đồ mini trên Trip Card.
```

---

## 40. `GET_TRIP_DETAIL` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `GET_TRIP_DETAIL`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/trips/detail`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-10, SCR-09, SCR-15 · Giai đoạn: MVP

Chi tiết 1 chuyến đi: tuyến đường (polyline theo mức zoom), dòng thời gian theo ngày (địa điểm + lưới ảnh gom theo
vị trí), con dấu nhận trong chuyến, số liệu. Dùng cho Chi tiết chuyến, Phát lại 3D (cần timestamp từng đoạn để camera bay
theo thời gian) và xem chuyến của người khác (server kiểm tra quyền: chủ chuyến / bạn bè / công khai; với người khác
luôn trả tuyến ĐÃ cắt vùng ẩn quanh nhà và ảnh đã xoá EXIF).
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua query string._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| trip_id | string | Có |  |  |
| detail | string | Không | full \| replay, mặc định full | replay = trả thêm track có timestamp cho phát lại |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "trip": { "trip_id": "trp_01JF6", "owner": { "user_id": "usr_01JF2K9X7Q", "display_name": "Nhựt", "avatar_url": "https://..." },
            "title": "Đà Lạt mùa dã quỳ", "description": "...", "visibility": "public", "status": "finished",
            "started_at": "2026-02-17T06:30:00+07:00", "ended_at": "2026-02-19T18:00:00+07:00",
            "stats": { "distance_km": 284.6, "moving_seconds": 41200, "max_alt_m": 1520, "photos": 12 },
            "stamps": [ { "slug": "lam-dong", "country": "VN", "stamped_at": "2026-02-17T09:12:00+07:00" } ],
            "route": { "z6": "...", "z10": "...", "z14": "..." },
            "replay_track": [ [1739755800000, 11.94, 108.44, 1500] ],
            "days": [ { "day": 1, "date": "2026-02-17", "distance_km": 120.2,
                        "places": [ { "place_id": "plc_langbiang", "name": "Đỉnh Langbiang", "arrived_at": "10:20" } ],
                        "photo_clusters": [ { "lat": 12.04, "lng": 108.44, "count": 5, "cover_url": "https://...", "photo_ids": ["pho_1","pho_2"] } ] } ],
            "likes_count": 15, "comments_count": 3, "liked_by_me": false, "is_mine": true }
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Chuyến không tồn tại / đã xoá (STAMPA_TRIP_NOT_FOUND) | 404 | "Không tìm thấy hành trình." |
| Không có quyền xem (STAMPA_TRIP_FORBIDDEN) | 403 | "Hành trình này ở chế độ riêng tư." |

### 6. Ghi chú thêm

```
replay_track chỉ trả khi detail = replay; dạng [epoch_ms, lat, lng, alt]. Video 9:16 / 1:1 do app tự dựng trên máy (Mapbox + watermark), không cần API render.
```

---

## 41. `DELETE_TRIP` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `DELETE_TRIP`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [x] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/trips`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-10 · Giai đoạn: MVP

Xoá chuyến đi (kèm điểm GPS, ảnh, lượt thích, bình luận). Con dấu đã nhận trong chuyến được GIỮ nếu user chọn
keep_stamps = true (mặc định), hoặc gỡ những con dấu chỉ có duy nhất bằng chứng từ chuyến này.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| trip_id | string | Có |  |  |
| keep_stamps | boolean | Không | Mặc định true | Giữ con dấu đã nhận |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{ "deleted": true, "removed_stamps": [] }
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Chuyến không tồn tại / không thuộc user (STAMPA_TRIP_NOT_FOUND) | 404 | "Không tìm thấy hành trình." |

### 6. Ghi chú thêm

```
—
```

---

## 42. `GET_MAP_OVERVIEW` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `GET_MAP_OVERVIEW`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/map/overview`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-07 · Giai đoạn: MVP

Dữ liệu cho Bản đồ Hành trình chính khi chọn "Tất cả hành trình": các tuyến đường giản lược theo khung nhìn (bbox)
và mức zoom, cùng các cụm ảnh tròn (Map Photo Cluster Pin) đã gom phía server.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua query string._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| bbox | string | Có | minLng,minLat,maxLng,maxLat | Khung nhìn bản đồ |
| zoom | number | Có | 2–18 | Mức zoom hiện tại |
| trip_id | string | Không |  | Chỉ 1 chuyến (nếu đang lọc) |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "routes": [ { "trip_id": "trp_01JF6", "polyline": "encoded...", "color_hint": "mint-trail" } ],
  "photo_clusters": [ { "lat": 12.04, "lng": 108.44, "count": 5, "cover_url": "https://...", "trip_id": "trp_01JF6" } ]
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| bbox sai định dạng (STAMPA_BBOX_INVALID) | 400 | "Khung bản đồ không hợp lệ." |

### 6. Ghi chú thêm

```
—
```

---

## 43. `CREATE_CHECKIN` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `CREATE_CHECKIN`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/trips/checkins`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-08, SCR-14 · Giai đoạn: MVP

Check-in thủ công tại vị trí hiện tại hoặc tại một địa điểm (phòng khi Android tắt GPS nền, hoặc bấm "Đánh dấu đã
ghé"). Nếu vị trí thuộc tỉnh chưa có dấu, server tự đóng dấu (method = manual_checkin) và trả kết quả như CLAIM_STAMP.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| client_checkin_id | string | Có | UUID | Chống gửi trùng |
| trip_id | string | Không |  | Gắn vào chuyến đang ghi |
| place_id | string | Không |  | Địa điểm trong danh mục (nếu chọn) |
| lat | number | Có | −90..90 |  |
| lng | number | Có | −180..180 |  |
| accuracy_m | number | Có | 0–5000 |  |
| at | string | Có | ISO-8601 | Thời điểm check-in |
| note | string | Không | ≤ 280 ký tự | Ghi chú |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "checkin_id": "chk_01JF7",
  "place": { "place_id": "plc_langbiang", "name": "Đỉnh Langbiang", "visits": 2 },
  "stamp_result": { "stamped": true, "slug": "lam-dong", "already_stamped": false, "microcopy": "Đã đóng dấu Lâm Đồng. Còn 53 tỉnh nữa!" }
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Đứng cách địa điểm đã chọn quá 1 km (STAMPA_CHECKIN_TOO_FAR) | 422 | "Bạn đang ở khá xa {địa điểm}. Hãy lại gần hơn để check-in." |
| Vượt 10 check-in thủ công/ngày (STAMPA_MANUAL_CHECKIN_LIMIT) | 429 | "Bạn đã check-in thủ công quá nhiều lần hôm nay." |

### 6. Ghi chú thêm

```
—
```


---

# NHÓM: Ảnh & Media

---

## 44. `REQUEST_MEDIA_UPLOAD` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `REQUEST_MEDIA_UPLOAD`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/media/upload-url`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-08, SCR-10, SCR-16 · Giai đoạn: MVP

Xin URL tải lên trực tiếp (presigned PUT tới object storage, hết hạn 15 phút) cho ảnh chuyến đi / ảnh đại diện,
để app không gửi file nặng qua API center. App tải xong thì gọi ATTACH_TRIP_PHOTOS (ảnh chuyến) hoặc UPDATE_MY_PROFILE
(avatar). Server tạo thumbnail 3 cỡ và (nếu cài đặt bật) bản đã xoá EXIF cho chia sẻ công khai.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| purpose | string | Có | trip_photo \| avatar | Mục đích |
| content_type | string | Có | image/jpeg \| image/heic \| image/png \| image/webp | Định dạng |
| size_bytes | number | Có | ≤ 20 MB (Pro) / ≤ 12 MB (miễn phí) | Dung lượng |
| sha256 | string | Không | 64 ký tự hex | Kiểm tra toàn vẹn & chống tải trùng |
| count | number | Không | 1–50, mặc định 1 | Xin nhiều URL một lần |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "uploads": [ { "media_id": "med_01JF8", "upload_url": "https://storage.../med_01JF8?X-Amz-Signature=...", "method": "PUT",
                 "headers": { "Content-Type": "image/jpeg" }, "expires_in": 900 } ]
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| File vượt dung lượng cho phép (STAMPA_MEDIA_TOO_LARGE) | 413 | "Ảnh quá lớn (tối đa {n} MB)." |
| Định dạng không hỗ trợ (STAMPA_MEDIA_TYPE_UNSUPPORTED) | 415 | "Định dạng ảnh chưa được hỗ trợ." |
| Gói miễn phí vượt hạn mức ảnh / chuyến (STAMPA_PHOTO_QUOTA) | 402 | "Gói miễn phí lưu tối đa {n} ảnh mỗi chuyến. Nâng cấp Stampa Pro để không giới hạn ảnh." |

### 6. Ghi chú thêm

```
Hạn mức ảnh gói miễn phí do Product chốt (gợi ý 50 ảnh/chuyến); Pro không giới hạn (SCR-19).
```

---

## 45. `ATTACH_TRIP_PHOTOS` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `ATTACH_TRIP_PHOTOS`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/trips/photos`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-08, SCR-10 · Giai đoạn: MVP

Gắn ảnh đã tải lên vào chuyến đi, kèm toạ độ & thời điểm chụp (app đọc từ GPS lúc chụp hoặc EXIF). Server gom ảnh
vào ngày và cụm vị trí tương ứng. Ảnh không có toạ độ được đặt theo điểm GPS gần nhất về thời gian.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| trip_id | string | Có |  |  |
| photos | array<object> | Có | 1–50; mỗi ảnh {media_id, taken_at, lat?, lng?, caption? ≤ 200 ký tự} | Ảnh cần gắn |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "attached": [ { "photo_id": "pho_01JF9", "media_id": "med_01JF8", "thumb_url": "https://...", "day": 1, "lat": 12.04, "lng": 108.44, "located_by": "exif" } ],
  "failed": []
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| media_id chưa tải xong / không thuộc user (STAMPA_MEDIA_NOT_READY) | 409 | "Ảnh chưa tải lên xong, vui lòng thử lại." |
| Chuyến không tồn tại (STAMPA_TRIP_NOT_FOUND) | 404 | "Không tìm thấy hành trình." |

### 6. Ghi chú thêm

```
located_by: device_gps | exif | nearest_track | none.
```

---

## 46. `DELETE_TRIP_PHOTO` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `DELETE_TRIP_PHOTO`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [x] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/trips/photos`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-10 · Giai đoạn: MVP

Xoá 1 hoặc nhiều ảnh khỏi chuyến đi (xoá cả file gốc và thumbnail).
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| trip_id | string | Có |  |  |
| photo_ids | array<string> | Có | 1–50 | Ảnh cần xoá |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{ "deleted": ["pho_01JF9"] }
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Ảnh không thuộc user (STAMPA_PHOTO_NOT_OWNED) | 403 | "Bạn không thể xoá ảnh này." |

### 6. Ghi chú thêm

```
—
```

---

## 47. `IMPORT_TRIP_FROM_PHOTOS` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `IMPORT_TRIP_FROM_PHOTOS`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/trips/import`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-10 · Giai đoạn: GĐ2

Dựng lại chuyến đi cũ từ ảnh trong thư viện: app đọc EXIF (thời gian + toạ độ) của các ảnh user chọn và gửi danh sách
metadata (chưa cần tải ảnh). Server sắp xếp theo thời gian, nối thành tuyến ước lượng, chia ngày, xác định tỉnh đi qua và
trả bản NHÁP để user xem trước; user xác nhận thì mới tạo chuyến + đóng dấu (method = photo_import, ngày đóng = ngày chụp).
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| photos | array<object> | Có | 2–2.000; {local_id, taken_at, lat, lng} | Metadata EXIF |
| title | string | Không | ≤ 80 ký tự | Tên chuyến |
| confirm | boolean | Không | false = chỉ xem trước (mặc định), true = tạo chuyến | Bước xác nhận |
| draft_id | string | Không | Bắt buộc khi confirm = true | Bản nháp đã xem trước |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "draft_id": "drf_01JFA",
  "trip_preview": { "started_at": "2025-04-28", "ended_at": "2025-05-01", "days": 4, "distance_km_estimated": 610,
                    "provinces": ["binh-thuan","ninh-thuan"], "would_stamp": ["ninh-thuan"], "photos_located": 186 },
  "trip_id": null
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Ảnh không có toạ độ GPS (< 2 ảnh có toạ độ) (STAMPA_IMPORT_NO_GPS) | 422 | "Ảnh đã chọn không có thông tin vị trí để dựng hành trình." |
| Bản nháp hết hạn (> 24h) (STAMPA_DRAFT_EXPIRED) | 410 | "Bản xem trước đã hết hạn, vui lòng chọn lại ảnh." |

### 6. Ghi chú thêm

```
Giai đoạn 2. Sau khi confirm, app tải các ảnh cần lưu qua REQUEST_MEDIA_UPLOAD + ATTACH_TRIP_PHOTOS.
```


---

# NHÓM: Khám phá & Địa điểm

---

## 48. `GET_EXPLORE_HOME` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `GET_EXPLORE_HOME`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/explore/home`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-11 · Giai đoạn: MVP

Dữ liệu tab Khám phá: hành trình nổi bật của cộng đồng (carousel), tỉnh/điểm đến phổ biến kèm trạng thái đã đến /
chưa đến của user (ảnh màu / đen trắng), danh sách chủ đề và thẻ vùng/châu lục màu pastel.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua query string._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| scope | string | Không | country \| world, mặc định country |  |
| country | string | Không | ISO-2, mặc định home_country |  |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "featured_trips": [ { "trip_id": "trp_x1", "title": "Hà Giang mùa tam giác mạch", "cover_url": "https://...", "author": { "user_id": "usr_a", "display_name": "Minh", "avatar_url": "https://..." },
                        "distance_km": 412, "days": 4, "likes_count": 892 } ],
  "popular_destinations": [ { "slug": "lam-dong", "country": "VN", "name": "Lâm Đồng", "photo_url": "https://...", "visited_by_me": true, "visitors_count": 15230 } ],
  "topics": [ { "code": "pass", "name": "Đèo dốc", "icon": "ic_pass", "color": "#DF9B74" } ],
  "regions": [ { "code": "VN-TN", "name": "Tây Nguyên", "map_color": "#86C798", "stamped": 3, "total": 6 } ]
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

Không có lỗi riêng (chỉ dùng lỗi hệ thống chung).

### 6. Ghi chú thêm

```
Hành trình nổi bật chỉ lấy chuyến công khai đã qua publish_at, không chứa nội dung của người user đã chặn.
```

---

## 49. `SEARCH` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `SEARCH`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/search`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-11 · Giai đoạn: MVP

Tìm kiếm chung: tỉnh/quốc gia, địa danh, người dùng (không dấu vẫn ra kết quả, VD "da lat" → Đà Lạt / Lâm Đồng).
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua query string._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| q | string | Có | 2–100 ký tự | Từ khoá |
| types | string | Không | destination,place,user,trip (phân tách dấu phẩy), mặc định tất cả | Loại kết quả |
| country | string | Không | ISO-2 | Ưu tiên quốc gia |
| limit | number | Không | 1–30, mặc định 10/loại |  |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "destinations": [ { "slug": "lam-dong", "country": "VN", "name": "Lâm Đồng", "visited_by_me": true } ],
  "places": [ { "place_id": "plc_langbiang", "name": "Đỉnh Langbiang", "type": "peak", "province": "Lâm Đồng" } ],
  "users": [ { "user_id": "usr_01JF9", "username": "linh.dalat", "display_name": "Linh", "avatar_url": "https://..." } ],
  "trips": []
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Từ khoá quá ngắn (STAMPA_QUERY_TOO_SHORT) | 400 | "Nhập ít nhất 2 ký tự để tìm kiếm." |

### 6. Ghi chú thêm

```
—
```

---

## 50. `GET_DESTINATION_PAGE` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `GET_DESTINATION_PAGE`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/destinations/page`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-12 · Giai đoạn: MVP

Trang Tỉnh / Điểm đến (VD Lâm Đồng): ảnh hero, vùng, trạng thái Đã đóng dấu / Chưa đến của user, thẻ Mùa đẹp,
thanh số liệu 3 cột (số địa điểm · số lượt user đã tới · số loại), điểm cho bản đồ cụm và danh sách địa điểm nhóm theo loại
(đánh dấu tick nơi user đã ghé).
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua query string._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| destination_slug | string | Có |  |  |
| country | string | Có | ISO-2 |  |
| locale | string | Không | vi \| en |  |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "slug": "lam-dong", "name": "Lâm Đồng", "region_name": "Tây Nguyên", "hero_url": "https://...",
  "my_status": { "stamped": true, "stamped_at": "2026-02-17T09:12:00+07:00" },
  "best_season": { "months": [11,12,1,2,3], "text": "Tháng 11 – Tháng 3: Mùa hoa dã quỳ & nắng hanh" },
  "stats": { "places_count": 31, "my_visits": 11, "types_count": 10 },
  "map_points": [ { "place_id": "plc_langbiang", "lat": 12.04, "lng": 108.44, "type": "peak", "visited_by_me": true } ],
  "places_by_type": [ { "type": "peak", "type_name": "Đỉnh núi", "items": [
      { "place_id": "plc_langbiang", "name": "Đỉnh Langbiang", "photo_url": "https://...", "summary": "Nóc nhà Đà Lạt, săn mây buổi sớm.", "visited_by_me": true, "wishlisted": false } ] } ],
  "stamp": { "recommended_frame": "C", "icon": "pine_hills" }
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Không tìm thấy điểm đến (STAMPA_DESTINATION_NOT_FOUND) | 404 | "Không tìm thấy điểm đến này." |

### 6. Ghi chú thêm

```
Nội dung cẩm nang (hero, mùa đẹp, địa điểm) do đội nội dung nhập qua Admin; tỉnh chưa có nội dung vẫn trả slug/tên/trạng thái + places_by_type rỗng.
```

---

## 51. `GET_DESTINATION_GUIDE` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `GET_DESTINATION_GUIDE`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/destinations/guide`
- **Mức xác thực cần dùng** (chọn 1):
  - [x] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [ ] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-13 · Giai đoạn: MVP

Thông tin tỉnh & lịch trình gợi ý theo thời lượng (2 ngày | 3–4 ngày | 5+ ngày), mỗi ngày chia Sáng / Chiều / Tối
kèm quãng đường ước tính, và 5 mục FAQ chuẩn (Không khí & thời tiết, Chỗ ngủ, Mẹo dân địa phương, Mùa đẹp nhất,
Đường đi & lưu ý xe máy/ô tô). Nội dung tĩnh, không phụ thuộc user nên chỉ cần App Sign (cache CDN được).
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua query string._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| destination_slug | string | Có |  |  |
| country | string | Có | ISO-2 |  |
| duration | string | Không | 2d \| 3-4d \| 5d+, mặc định 2d | Thời lượng |
| locale | string | Không | vi \| en |  |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "duration": "2d",
  "itinerary": [ { "day": 1, "distance_km": 42,
                   "slots": [ { "part": "morning", "items": [ { "place_id": "plc_langbiang", "name": "Đỉnh Langbiang", "note": "Đi sớm để săn mây" } ] },
                              { "part": "afternoon", "items": [] }, { "part": "evening", "items": [] } ] } ],
  "faq": [ { "key": "weather", "question": "Không khí & Thời tiết", "answer": "..." },
           { "key": "stay", "question": "Chỗ ngủ gợi ý", "answer": "..." },
           { "key": "local_tips", "question": "Mẹo của dân địa phương", "answer": "..." },
           { "key": "best_season", "question": "Mùa đẹp nhất", "answer": "..." },
           { "key": "transport", "question": "Đường đi & Lưu ý xe máy/ô tô", "answer": "..." } ]
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Chưa có cẩm nang cho tỉnh này (STAMPA_GUIDE_NOT_AVAILABLE) | 404 | "Cẩm nang cho nơi này đang được biên soạn." |

### 6. Ghi chú thêm

```
GĐ2: lưu lịch trình thành kế hoạch cá nhân (API riêng sẽ order sau).
```

---

## 52. `GET_PLACE_DETAIL` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `GET_PLACE_DETAIL`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/places/detail`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-14 · Giai đoạn: MVP

Chi tiết 1 địa điểm: bộ ảnh cộng đồng (chỉ ảnh công khai, đã xoá EXIF), loại, mô tả ngắn, toạ độ GPS (để mở Google
Maps / Apple Maps), trạng thái Muốn đến & Đã ghé của user.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua query string._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| place_id | string | Có |  |  |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "place_id": "plc_langbiang", "name": "Đỉnh Langbiang", "type": "peak", "type_name": "Đỉnh núi",
  "province": { "slug": "lam-dong", "name": "Lâm Đồng", "country": "VN" },
  "summary": "Nóc nhà Đà Lạt, săn mây buổi sớm.", "lat": 12.0469, "lng": 108.4414, "elevation_m": 2167,
  "photos": [ { "photo_id": "pho_c1", "url": "https://...", "author": { "user_id": "usr_a", "display_name": "Minh" } } ],
  "my_state": { "wishlisted": false, "visited": true, "visits": 2, "last_visit_at": "2026-02-17" },
  "visitors_count": 5230
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Địa điểm không tồn tại (STAMPA_PLACE_NOT_FOUND) | 404 | "Không tìm thấy địa điểm này." |

### 6. Ghi chú thêm

```
—
```

---

## 53. `TOGGLE_WISHLIST` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `TOGGLE_WISHLIST`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/places/wishlist`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-14, SCR-12, SCR-06 · Giai đoạn: MVP

Lưu / bỏ lưu địa điểm hoặc tỉnh vào danh sách "Muốn đến" (nút bookmark trên Place Card).
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| target_type | string | Có | place \| destination |  |
| target_id | string | Có | place_id hoặc destination_slug |  |
| country | string | Không | ISO-2, bắt buộc khi target_type = destination |  |
| wishlisted | boolean | Có | true = lưu, false = bỏ |  |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{ "target_type": "place", "target_id": "plc_langbiang", "wishlisted": true, "wishlist_count": 24 }
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Đối tượng không tồn tại (STAMPA_TARGET_NOT_FOUND) | 404 | "Không tìm thấy địa điểm này." |
| Vượt 1.000 mục Muốn đến (STAMPA_WISHLIST_LIMIT) | 429 | "Danh sách Muốn đến đã đầy." |

### 6. Ghi chú thêm

```
—
```

---

## 54. `LIST_WISHLIST` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `LIST_WISHLIST`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/places/wishlist`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-16, SCR-11 · Giai đoạn: MVP

Danh sách Muốn đến của user (địa điểm + tỉnh), có thể lọc theo quốc gia.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua query string._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| country | string | Không | ISO-2 |  |
| cursor | string | Không |  |  |
| limit | number | Không | 1–50, mặc định 20 |  |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "items": [ { "target_type": "place", "place_id": "plc_kega", "name": "Hải đăng Kê Gà", "province": "Bình Thuận", "photo_url": "https://...", "visited_by_me": false, "saved_at": "2026-11-02" } ],
  "next_cursor": null
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

Không có lỗi riêng (chỉ dùng lỗi hệ thống chung).

### 6. Ghi chú thêm

```
—
```


---

# NHÓM: Cộng đồng & Thông báo

---

## 55. `GET_COMMUNITY_FEED` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `GET_COMMUNITY_FEED`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/feed`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-15 · Giai đoạn: MVP

Sub-tab Cộng đồng: Trip Card từ người user theo dõi (tuyến bản đồ mini, ảnh nổi bật, con dấu mới nhận, số thích /
bình luận). Chỉ gồm chuyến có quyền xem và đã qua publish_at; loại nội dung của người đã chặn / bị ẩn do báo cáo.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua query string._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| cursor | string | Không |  |  |
| limit | number | Không | 1–30, mặc định 10 |  |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "items": [ { "type": "trip", "trip_id": "trp_x1", "author": { "user_id": "usr_a", "display_name": "Minh", "avatar_url": "https://..." },
               "title": "Hà Giang mùa tam giác mạch", "cover_url": "https://...", "route_preview": "encoded...",
               "days": 4, "distance_km": 412, "photos_count": 36, "new_stamps": ["ha-giang"],
               "likes_count": 892, "comments_count": 41, "liked_by_me": false, "published_at": "2026-12-10T12:00:00+07:00" } ],
  "next_cursor": "c_10"
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

Không có lỗi riêng (chỉ dùng lỗi hệ thống chung).

### 6. Ghi chú thêm

```
GĐ2 sẽ có thêm loại thẻ group_trip_live và seasonal_challenge (order riêng).
```

---

## 56. `LIKE_TRIP` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `LIKE_TRIP`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/trips/like`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-15, SCR-10 · Giai đoạn: MVP

Thích / bỏ thích một chuyến đi. Idempotent. Lần thích đầu tạo thông báo cho chủ chuyến.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| trip_id | string | Có |  |  |
| liked | boolean | Có | true = thích, false = bỏ thích |  |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{ "trip_id": "trp_x1", "liked": true, "likes_count": 893 }
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Chuyến không tồn tại / không có quyền xem (STAMPA_TRIP_NOT_FOUND) | 404 | "Không tìm thấy hành trình." |

### 6. Ghi chú thêm

```
—
```

---

## 57. `LIST_TRIP_COMMENTS` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `LIST_TRIP_COMMENTS`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/trips/comments`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-15, SCR-10 · Giai đoạn: MVP

Danh sách bình luận của một chuyến đi (cũ → mới, phân trang).
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua query string._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| trip_id | string | Có |  |  |
| cursor | string | Không |  |  |
| limit | number | Không | 1–50, mặc định 20 |  |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "items": [ { "comment_id": "cmt_01", "author": { "user_id": "usr_b", "display_name": "Hà", "avatar_url": "https://..." },
               "text": "Đẹp quá! Đường lên Mã Pí Lèng có khó đi không?", "created_at": "2026-12-11T08:00:00+07:00", "is_mine": false } ],
  "next_cursor": null
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Chuyến không tồn tại / không có quyền xem (STAMPA_TRIP_NOT_FOUND) | 404 | "Không tìm thấy hành trình." |

### 6. Ghi chú thêm

```
—
```

---

## 58. `ADD_TRIP_COMMENT` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `ADD_TRIP_COMMENT`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/trips/comments`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-15, SCR-10 · Giai đoạn: MVP

Viết bình luận vào chuyến đi (có lọc từ ngữ thô tục VI/EN). Tạo thông báo cho chủ chuyến.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| trip_id | string | Có |  |  |
| text | string | Có | 1–500 ký tự | Nội dung |
| client_comment_id | string | Có | UUID | Chống gửi trùng |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{ "comment": { "comment_id": "cmt_02", "text": "...", "created_at": "2026-12-13T09:00:00+07:00", "is_mine": true }, "comments_count": 42 }
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Nội dung bị bộ lọc từ chối (STAMPA_CONTENT_REJECTED) | 422 | "Bình luận chứa từ ngữ không phù hợp." |
| Chủ chuyến đã tắt bình luận / đã chặn (STAMPA_COMMENT_NOT_ALLOWED) | 403 | "Bạn không thể bình luận hành trình này." |
| Bình luận quá nhanh (> 5 bình luận / phút) (STAMPA_COMMENT_RATE) | 429 | "Bạn bình luận quá nhanh, hãy chậm lại một chút." |

### 6. Ghi chú thêm

```
—
```

---

## 59. `DELETE_TRIP_COMMENT` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `DELETE_TRIP_COMMENT`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [x] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/trips/comments`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-15, SCR-10 · Giai đoạn: MVP

Xoá bình luận: người viết xoá bình luận của mình, chủ chuyến xoá được mọi bình luận trong chuyến của mình.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| comment_id | string | Có |  |  |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{ "deleted": true, "comments_count": 41 }
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Không có quyền xoá (STAMPA_COMMENT_FORBIDDEN) | 403 | "Bạn không thể xoá bình luận này." |

### 6. Ghi chú thêm

```
—
```

---

## 60. `LIST_NOTIFICATIONS` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `LIST_NOTIFICATIONS`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/notifications`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-15 · Giai đoạn: MVP

Sub-tab Thông báo: lượt thích, bình luận, người theo dõi mới, nhắc mốc thành tích (VD "Bạn đã đi 3.000 km!"), kèm số chưa đọc cho badge tab.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua query string._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| cursor | string | Không |  |  |
| limit | number | Không | 1–50, mặc định 20 |  |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "unread_count": 3,
  "items": [ { "notification_id": "ntf_01", "type": "like", "actor": { "user_id": "usr_b", "display_name": "Hà", "avatar_url": "https://..." },
               "target": { "type": "trip", "id": "trp_01JF6", "title": "Đà Lạt mùa dã quỳ" }, "text": "Hà đã thích hành trình của bạn",
               "created_at": "2026-12-13T08:30:00+07:00", "read": false } ],
  "next_cursor": null
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

Không có lỗi riêng (chỉ dùng lỗi hệ thống chung).

### 6. Ghi chú thêm

```
type: like | comment | follow | milestone | stamp_reminder | system.
```

---

## 61. `MARK_NOTIFICATIONS_READ` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `MARK_NOTIFICATIONS_READ`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/notifications/read`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-15 · Giai đoạn: MVP

Đánh dấu đã đọc một số thông báo hoặc tất cả.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| notification_ids | array<string> | Không | ≤ 100; bỏ trống khi all = true |  |
| all | boolean | Không | Mặc định false |  |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{ "unread_count": 0 }
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

Không có lỗi riêng (chỉ dùng lỗi hệ thống chung).

### 6. Ghi chú thêm

```
—
```

---

## 62. `LOG_SHARE_EVENT` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `LOG_SHARE_EVENT`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/analytics/share`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-17, SCR-06 · Giai đoạn: MVP

Ghi nhận mỗi lần user chia sẻ thẻ mạng xã hội (Story 9:16 / Post 1:1) để đo KPI tỷ lệ chia sẻ sau chuyến đi
(mục tiêu ≥ 15%). Thẻ chia sẻ do app tự dựng trên máy — API chỉ ghi sự kiện, không nhận ảnh.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| source | string | Có | stamp_unlock \| trip \| passport | Nơi bấm chia sẻ |
| format | string | Có | story_9_16 \| post_1_1 \| video_9_16 \| video_1_1 |  |
| template | string | Có | paper \| night_atlas \| photo_overlay | Mẫu nền |
| channel | string | Có | save_image \| instagram \| facebook \| tiktok \| other |  |
| trip_id | string | Không |  |  |
| destination_slug | string | Không |  |  |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{ "logged": true }
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

Không có lỗi riêng (chỉ dùng lỗi hệ thống chung).

### 6. Ghi chú thêm

```
Có thể gom chung vào hệ thống analytics sẵn có của api-center nếu đã có.
```


---

# NHÓM: Stampa Pro (Gói trả phí)

---

## 63. `GET_PRO_PLANS` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `GET_PRO_PLANS`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/pro/plans`
- **Mức xác thực cần dùng** (chọn 1):
  - [x] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [ ] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-19 · Giai đoạn: GĐ2

Thông tin paywall: danh sách gói Tháng / Năm (product id App Store & Google Play), % tiết kiệm gói năm (badge mint-trail),
thời gian dùng thử 7 ngày, bảng so sánh Miễn phí vs Pro. Giá hiển thị cuối cùng app lấy từ StoreKit / Play Billing theo
quốc gia; API trả product id + nội dung.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua query string._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| platform | string | Có | ios \| android |  |
| locale | string | Không | vi \| en |  |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "headline": "Mở rộng cuốn hộ chiếu của bạn.",
  "plans": [ { "plan": "monthly", "store_product_id": "stampa.pro.monthly", "trial_days": 7, "badge": null },
             { "plan": "yearly", "store_product_id": "stampa.pro.yearly", "trial_days": 7, "badge": "Tiết kiệm 40%" } ],
  "compare": [ { "feature": "Ghi hành trình & đóng dấu", "free": "Không giới hạn", "pro": "Không giới hạn" },
               { "feature": "Bản đồ offline vùng núi / đèo", "free": false, "pro": true },
               { "feature": "Xuất video hành trình 9:16 HD", "free": false, "pro": true },
               { "feature": "Thống kê nâng cao", "free": false, "pro": true },
               { "feature": "Bộ con dấu đặc biệt", "free": false, "pro": true },
               { "feature": "Ảnh mỗi chuyến", "free": "50", "pro": "Không giới hạn" } ]
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

Không có lỗi riêng (chỉ dùng lỗi hệ thống chung).

### 6. Ghi chú thêm

```
—
```

---

## 64. `VERIFY_PURCHASE` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `VERIFY_PURCHASE`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/pro/verify`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-19 · Giai đoạn: GĐ2

Sau khi mua / dùng thử trên store, app gửi bằng chứng giao dịch để server xác minh trực tiếp với Apple (App Store Server API,
signedTransactionInfo) hoặc Google (Play Developer API, purchaseToken), rồi bật quyền Pro cho user. Cũng dùng cho nút
"Khôi phục giao dịch" (restore = true): server tìm mọi giao dịch còn hiệu lực của Apple ID / Google account và gắn vào user.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| platform | string | Có | ios \| android |  |
| store_product_id | string | Có | Có trong GET_PRO_PLANS |  |
| signed_transaction | string | Không | Bắt buộc với iOS (JWS StoreKit 2) |  |
| purchase_token | string | Không | Bắt buộc với Android |  |
| restore | boolean | Không | Mặc định false | Khôi phục giao dịch |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{
  "is_pro": true,
  "subscription": { "plan": "yearly", "status": "trial", "started_at": "2026-12-13T09:00:00Z", "expires_at": "2026-12-20T09:00:00Z",
                    "auto_renew": true, "platform": "ios" }
}
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Giao dịch không hợp lệ / bị hoàn tiền (STAMPA_PURCHASE_INVALID) | 422 | "Không xác minh được giao dịch. Vui lòng thử lại hoặc liên hệ hỗ trợ." |
| Giao dịch đã gắn với tài khoản Stampa khác (STAMPA_PURCHASE_OWNED_BY_OTHER) | 409 | "Gói này đang được dùng bởi một tài khoản Stampa khác." |
| Không tìm thấy giao dịch để khôi phục (STAMPA_NOTHING_TO_RESTORE) | 404 | "Không tìm thấy gói Pro nào để khôi phục." |

### 6. Ghi chú thêm

```
—
```

---

## 65. `GET_MY_SUBSCRIPTION` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `GET_MY_SUBSCRIPTION`
- **HTTP Method** (chọn 1): [x] GET&nbsp;&nbsp; [ ] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/pro/subscription`
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [x] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: SCR-18, SCR-19 · Giai đoạn: GĐ2

Trạng thái gói Pro hiện tại của user (hiển thị trong Cài đặt, mở khoá tính năng Pro trong app).
```

### 3. Tham số Đầu vào (Request Body)

Không có tham số.

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{ "is_pro": true, "subscription": { "plan": "yearly", "status": "active", "expires_at": "2027-12-13T09:00:00Z", "auto_renew": true, "platform": "ios" } }
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

Không có lỗi riêng (chỉ dùng lỗi hệ thống chung).

### 6. Ghi chú thêm

```
status: none | trial | active | grace_period | expired | revoked.
```

---

## 66. `STORE_WEBHOOK_APPLE` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `STORE_WEBHOOK_APPLE`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/pro/webhook/apple`
- **Mức xác thực cần dùng** (chọn 1):
  - [x] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [ ] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: (Máy chủ Apple gọi) · Giai đoạn: GĐ2

Nhận App Store Server Notifications V2 (gia hạn, huỷ gia hạn, hết hạn, hoàn tiền, grace period) để cập nhật trạng thái Pro
mà không cần app mở. LƯU Ý: request đến từ máy chủ Apple nên KHÔNG có App Sign — đề nghị đội dev cấu hình ngoại lệ xác thực
cho endpoint này bằng cách kiểm tra chữ ký JWS signedPayload theo chứng chỉ Apple.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| signedPayload | string | Có | JWS do Apple ký | Nội dung thông báo |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{ "received": true }
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Chữ ký JWS không hợp lệ (STAMPA_WEBHOOK_INVALID) | 401 | "(không hiển thị cho user)" |

### 6. Ghi chú thêm

```
Ô xác thực đánh dấu App Sign vì mẫu chỉ có 2 lựa chọn — xem mô tả về ngoại lệ.
```

---

## 67. `STORE_WEBHOOK_GOOGLE` — Order Format

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | Nhut Nguyen |
| Ngày yêu cầu | 13/12/2026 |

### 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code): `STORE_WEBHOOK_GOOGLE`
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp; [x] POST&nbsp;&nbsp; [ ] PUT&nbsp;&nbsp; [ ] DELETE&nbsp;&nbsp; [ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`): `/pro/webhook/google`
- **Mức xác thực cần dùng** (chọn 1):
  - [x] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [ ] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi.

### 2. Mô tả nghiệp vụ

```
Màn hình: (Google Pub/Sub gọi) · Giai đoạn: GĐ2

Nhận Real-time Developer Notifications của Google Play qua Pub/Sub push (gia hạn, huỷ, hết hạn, hoàn tiền). Giống webhook Apple:
không có App Sign — xác thực bằng OIDC token của Pub/Sub push subscription, sau đó gọi Play Developer API để lấy trạng thái thật.
```

### 3. Tham số Đầu vào (Request Body)

_Truyền qua request body._

| Tên trường | Kiểu dữ liệu | Bắt buộc? | Ràng buộc | Mô tả |
|---|---|---|---|---|
| message | object | Có | {data: base64, messageId, publishTime} | Gói tin Pub/Sub |
| subscription | string | Có |  | Tên subscription |

### 4. Dữ liệu Trả về khi Thành công (Response)

```json
{ "received": true }
```

### 5. Các Trường hợp Lỗi Nghiệp vụ Riêng

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| Token Pub/Sub không hợp lệ (STAMPA_WEBHOOK_INVALID) | 401 | "(không hiển thị cho user)" |

### 6. Ghi chú thêm

```
Ô xác thực đánh dấu App Sign vì mẫu chỉ có 2 lựa chọn — xem mô tả về ngoại lệ.
```

---

# Ghi chú chung cho đội dev1002-api-center

```
1. Thứ tự ưu tiên triển khai (để chạy được luồng chính Onboarding → Bản đồ → Ghi hành trình → Đóng dấu → Hộ chiếu):
   AUTH_* → GET_APP_CONFIG → GET_REGIONS_CATALOG / GET_DESTINATIONS / GET_BOUNDARY_PACK → START_TRIP / SYNC_TRIP_POINTS /
   FINISH_TRIP → CLAIM_STAMP → GET_PASSPORT_SUMMARY / LIST_MY_STAMPS → phần còn lại của MVP → nhóm GĐ2.
2. Không cần API cho: dựng thẻ chia sẻ & video 9:16 (app tự render), bản đồ offline (Mapbox SDK tự tải gói), hoạt cảnh đóng dấu.
3. API sẽ order ở đợt sau (GĐ2+): Chuyến đi nhóm & chia sẻ vị trí trực tiếp, Thử thách theo mùa, Lưu lịch trình thành kế hoạch
   cá nhân, Admin nhập nội dung cẩm nang tỉnh/địa điểm.
4. Lưu ý số tỉnh VN: tài liệu màn hình ghi 34 tỉnh (sau sáp nhập 2025) nhưng bộ con dấu hiện có làm theo 63 tỉnh cũ —
   mọi API trả tổng số theo danh mục thực tế, không hard-code; khi có bộ dấu 34 tỉnh chỉ cần nạp catalog_version mới.
5. Bản đồ & gói ranh giới cho thị trường Việt Nam bắt buộc thể hiện đầy đủ quần đảo Hoàng Sa và Trường Sa.
```
