# Stampa — Define Screens Document (UI/UX & Component Specification)

> **Sản phẩm:** Stampa — Your E-Passport Memories  
> **Phiên bản tài liệu:** v1.0 (MVP Việt Nam + Nền tảng Mở rộng Quốc tế)  
> **Nền tảng:** iOS & Android (Flutter + Native GPS Module + Mapbox Maps SDK)  
> **Ngôn ngữ thiết kế:** Chế độ tối mặc định (*Night Atlas*) & Chế độ sáng (*Giấy Hộ chiếu*)  
> **Đối tượng sử dụng tài liệu:** Product Owner, UI/UX Designer (Figma), Mobile Dev (Flutter), QA

---

## 1. Kiến trúc Thông tin & Bản đồ Điều hướng (Information Architecture)

Ứng dụng giữ kiến trúc điều hướng gọn gàng gồm **4 Tab chính** ở thanh điều hướng đáy (*Bottom Tab Bar*), kết hợp **luồng Ghi hành trình (Active GPS Tracking)** có thể kích hoạt nhanh từ tab Bản đồ hoặc thanh trạng thái nổi (*Floating Pill*) khi đang di chuyển.

```text
Stampa App
├── [Pre-App] Onboarding & Auth
│   ├── SCR-01: Splash & Onboarding (3 bước + Xin quyền Vị trí nền)
│   └── SCR-02: Đăng nhập / Tạo Hộ chiếu (Apple, Google, Email)
│
├── [TAB 1] Hộ chiếu (Passport) ─────────────────────────────
│   ├── SCR-03: Tổng quan Hộ chiếu & Bản đồ phủ màu (VN / Thế giới)
│   ├── SCR-04: Lưới Con dấu (34 Tỉnh VN & Quốc tế — Màu / Đen trắng)
│   ├── SCR-05: Điểm cực, Huy hiệu & Danh sách Nơi đã đến
│   └── SCR-06: [Modal] Khoảnh khắc Đóng dấu (Animation 400ms)
│
├── [TAB 2] Bản đồ (Map) ────────────────────────────────────
│   ├── SCR-07: Bản đồ Hành trình Chính (Mapbox + Cụm ảnh + Thẻ ngày)
│   ├── SCR-08: [Sheet] Ghi Hành trình GPS Nền (Live / Offline)
│   ├── SCR-09: Phát lại Hành trình (3D Flyover) & Xuất Video 9:16
│   └── SCR-10: Chi tiết Chuyến đi (Timeline ngày, Ảnh, Nhập EXIF)
│
├── [TAB 3] Khám phá (Explore) ──────────────────────────────
│   ├── SCR-11: Khám phá (Hành trình nổi bật, Chủ đề, Vùng miền)
│   ├── SCR-12: Trang Tỉnh / Điểm đến (Hero, Mùa đẹp, Bản đồ cụm)
│   ├── SCR-13: Thông tin Tỉnh & Lịch trình Gợi ý (2 / 3–4 / 5+ ngày, FAQ)
│   └── SCR-14: Chi tiết Địa điểm (Loại, Toạ độ, Muốn đến, Check-in)
│
├── [TAB 4] Hoạt động (Activity) ────────────────────────────
│   ├── SCR-15: Hoạt động & Bảng tin Cộng đồng (Thích, Bình luận, Đi nhóm)
│   └── SCR-16: Hồ sơ Cá nhân & Hồ sơ Công khai
│
└── [Global Modals & System] ────────────────────────────────
    ├── SCR-17: Chia sẻ Mạng xã hội (Thẻ 9:16 Story & 1:1 Post)
    ├── SCR-18: Cài đặt, Quyền riêng tư Vị trí & Bản đồ Offline
    ├── SCR-19: Gói Stampa Pro (Paywall Freemium)
    └── SCR-20: Trạng thái Hệ thống (Empty, Offline, Lỗi GPS)
```

### Danh mục Toàn bộ Màn hình (Screen Inventory)

| Mã | Tên màn hình | Nhóm | Giai đoạn | Chế độ hiển thị |
| :--- | :--- | :--- | :---: | :--- |
| **SCR-01** | Splash & Onboarding | Khởi động | MVP | Fullscreen Dark/Light |
| **SCR-02** | Đăng nhập / Tạo Hộ chiếu | Xác thực | MVP | Fullscreen |
| **SCR-03** | Hộ chiếu — Tổng quan & Bản đồ phủ màu | Tab 1 | MVP | Tab Root |
| **SCR-04** | Hộ chiếu — Lưới Con dấu (Tỉnh / Quốc tế) | Tab 1 | MVP | Push / Sub-tab |
| **SCR-05** | Điểm cực, Huy hiệu & Nơi đã đến | Tab 1 | MVP + GĐ2 | Push |
| **SCR-06** | Khoảnh khắc Đóng dấu (Stamp Unlock) | Tab 1 / Global | MVP | Fullscreen Modal |
| **SCR-07** | Bản đồ Hành trình Chính | Tab 2 | MVP | Tab Root (Edge-to-edge) |
| **SCR-08** | Ghi Hành trình GPS Nền | Tab 2 | MVP | Draggable Bottom Sheet |
| **SCR-09** | Phát lại Hành trình & Xuất Video 9:16 | Tab 2 | MVP + GĐ2 | Fullscreen Overlay |
| **SCR-10** | Chi tiết Chuyến đi | Tab 2 | MVP | Push |
| **SCR-11** | Khám phá (Explore Hub) | Tab 3 | MVP | Tab Root |
| **SCR-12** | Trang Tỉnh / Điểm đến | Tab 3 | MVP | Push |
| **SCR-13** | Thông tin Tỉnh & Lịch trình Gợi ý | Tab 3 | MVP | Push / Sub-tab |
| **SCR-14** | Chi tiết Địa điểm | Tab 3 | MVP | Push / Sheet |
| **SCR-15** | Hoạt động & Cộng đồng | Tab 4 | MVP + GĐ2 | Tab Root |
| **SCR-16** | Hồ sơ Cá nhân / Công khai | Tab 4 | MVP | Push |
| **SCR-17** | Chia sẻ Mạng xã hội (9:16 & 1:1) | Global | MVP + GĐ2 | Modal |
| **SCR-18** | Cài đặt & Quyền riêng tư Vị trí | Global | MVP | Push |
| **SCR-19** | Gói Stampa Pro (Paywall) | Global | GĐ2 | Modal |
| **SCR-20** | Empty / Offline / Permission States | System | MVP | Inline / Banner / Modal |

---

## 2. Hệ thống Theme: Dark Mode (Night Atlas) & Light Mode (Giấy Hộ chiếu)

Stampa hỗ trợ đầy đủ **2 chế độ giao diện** theo thiết lập hệ điều hành hoặc tuỳ chỉnh thủ công trong Cài đặt. Mọi thành phần giao diện sử dụng **Semantic Token** để tự động chuyển đổi mà không làm lệch nhận diện thương hiệu.

### 2.1. Bảng ánh xạ Semantic Color Tokens

| Semantic Token | Dark Mode (*Night Atlas* — Mặc định) | Light Mode (*Giấy Hộ chiếu*) | Vai trò & Quy tắc sử dụng |
| :--- | :--- | :--- | :--- |
| `bg.canvas` | `#121412` (`night-atlas`) | `#F4EFE4` (`paper`) | Nền chính toàn màn hình |
| `bg.surface` | `#1E211F` (`surface`) | `#FBF8F1` (`paper-card`) | Thẻ (Card), Bottom Sheet, Stat Tile |
| `bg.surface.elevated` | `#262A27` | `#EFE8D9` | Ô nhập liệu, Chip chưa chọn, Tab bar nổi |
| `border.subtle` | `rgba(242, 242, 238, 0.10)` | `rgba(24, 28, 25, 0.12)` | Viền thẻ, đường kẻ phân cách |
| `text.primary` | `#F2F2EE` | `#181C19` | Tiêu đề, nội dung chính, số liệu lớn |
| `text.secondary` | `#9DA39E` | `#5A625C` | Nhãn, metadata, thời gian, mô tả phụ |
| `brand.primary` | `#1F4D36` (`forest-stamp`) | `#1F4D36` (`forest-stamp`) | Nút chính, tab đang chọn (Light), App Icon |
| `brand.accent` | `#7CC49A` (`mint-trail`) | `#1F4D36` (`forest-stamp`) | Tuyến đường, số liệu nổi bật, icon đang chọn |
| `brand.celebrate` | `#D9553F` (`ink-red`) | `#D9553F` (`ink-red`) | **Tối đa 1 chỗ/màn hình:** Dấu mới, ăn mừng, CTA ghi hình |
| `state.unvisited` | `#3A3F3B` + Grayscale 100% | `#C9C3B6` + Grayscale 100% | Tỉnh/quốc gia/ảnh chưa đến |
| `map.route.stroke` | `#7CC49A` (dày 4pt, viền `#121412`) | `#1F4D36` (dày 4pt, viền `#F4EFE4`) | Tuyến đường GPS trên bản đồ Mapbox |
| `map.region.fill` | Màu vùng Pastel (Opacity `60%`) | Màu vùng Pastel (Opacity `55%`) | Tô màu vùng/tỉnh/châu lục đã đến |
| `scrim.overlay` | `rgba(12, 14, 12, 0.72)` | `rgba(24, 28, 25, 0.48)` | Lớp phủ nền phía sau Modal / Bottom Sheet |

### 2.2. Bảng màu 8 Vùng / Châu lục (Giữ đồng nhất độ sáng ở cả 2 Mode)

| Màu | Mã Hex | Áp dụng tại Việt Nam | Áp dụng cấp Thế giới |
| :--- | :---: | :--- | :--- |
| Xanh dương | `#7DAAD6` | Đồng bằng sông Hồng | Châu Âu |
| Xanh lá | `#86C798` | Tây Nguyên / Đông Nam Bộ | Đông Nam Á |
| Vàng đất | `#D6BE76` | Trung du & Miền núi Bắc Bộ | Châu Phi |
| Cam đất | `#DF9B74` | Bắc Trung Bộ | Tây Á / Nam Mỹ |
| Nâu hồng | `#CFA0A2` | Duyên hải Nam Trung Bộ | Đông Á |
| Tím | `#B19CD9` | Đồng bằng sông Cửu Long | Bắc Mỹ |
| Xanh ngọc | `#76C7C0` | Quần đảo / Biển đảo | Trung Á / Châu Đại Dương |
| Hồng san hô | `#E38F8B` | Di sản / Điểm đặc biệt | Nam Á |

### 2.3. Quy chuẩn Typography, Lưới & Tương phản

- **Font chính:** `Be Vietnam Pro` (dự phòng đa ngôn ngữ: `Noto Sans` cho Thai, CJK, Arabic, Devanagari).
- **Thang chữ chuẩn:**
  - `Display`: `40/48 pt`, Bold, bật `tabular-nums` (dùng cho `29%`, `2.586 km`, `10/34`).
  - `H1`: `28/36 pt`, SemiBold (tiêu đề màn hình).
  - `H2`: `22/30 pt`, SemiBold (tiêu đề mục).
  - `Body`: `16/24 pt`, Regular (nội dung, `line-height` tối thiểu $\ge 1.3\times$ để không cắt dấu tiếng Việt như *ể, ỹ*).
  - `Caption`: `13/18 pt`, Medium (nhãn, metadata).
- **Lưới & Khoảng cách:** Bội số `4 pt`, lề màn hình `20 pt`, khoảng cách giữa các thẻ `12–16 pt`.
- **Bo góc:** Thẻ lớn `24 pt`, thẻ nhỏ `16 pt`, chip & nút dạng viên thuốc (`9999 pt`).
- **Tương phản WCAG AA:** Chữ thường $\ge 4.5:1$, chữ lớn $\ge 3:1$; không bao giờ dùng màu làm tín hiệu duy nhất (luôn đi kèm icon hoặc nhãn chữ).

---

## 3. Đặc tả Chi tiết Từng Màn hình (Screen-by-Screen Specifications)

### Nhóm A: Khởi động & Xác thực

#### `SCR-01`: Splash & Onboarding
- **Mục tiêu:** Giới thiệu ẩn dụ *"con dấu trên trang hộ chiếu"* trong dưới 15 giây và giải thích minh bạch lý do xin quyền vị trí nền.
- **Bố cục (3 trang trượt ngang):**
  1. *Slide 1 — Hộ chiếu số:* Minh hoạ con dấu rơi xuống trang giấy hộ chiếu. Tiêu đề: *"Đi đâu cũng có dấu."*
  2. *Slide 2 — Tự ghi hành trình:* Minh hoạ tuyến đường `mint-trail` chạy trên bản đồ kèm cụm ảnh tròn. Tiêu đề: *"Tự động ghi lại mọi cung đường."*
  3. *Slide 3 — Quyền vị trí & Riêng tư:* Giải thích rõ cơ chế kiểm tra vùng ngay trên máy (offline-first, ẩn vị trí quanh nhà) trước khi gọi hộp thoại xin quyền `"Always" Location` (đáp ứng yêu cầu duyệt App Store & Google Play).
- **Light / Dark Mode:**
  - *Dark:* Nền `#121412`, minh hoạ con dấu phát sáng nhẹ bằng `mint-trail`, nút chính `forest-stamp`.
  - *Light:* Nền giấy `#F4EFE4` có hoa văn chấm mờ kiểu hộ chiếu thật, con dấu mực `forest-stamp` + `ink-red`.
- **Hành động:** Nút `Bắt đầu` (`forest-stamp`), nút `Bỏ qua` ở góc trên phải.

#### `SCR-02`: Đăng nhập / Tạo Hộ chiếu
- **Mục tiêu:** Đăng nhập nhanh, đồng bộ dữ liệu đám mây và tuân thủ quy định nền tảng.
- **Thành phần:**
  - Logo dọc **Stampa — Your E-Passport Memories**.
  - Nút `Tiếp tục với Apple` (**bắt buộc đứng đầu hoặc ngang hàng trên iOS**).
  - Nút `Tiếp tục với Google`.
  - Nút `Tiếp tục bằng Email`.
  - Liên kết nhỏ: *"Trải nghiệm chế độ khách (lưu trên máy)"* & Chính sách dữ liệu vị trí (GDPR / PDPA / Nghị định 13/2023).
- **Light / Dark Mode:** Nút Apple tuân chuẩn Apple HIG (nền trắng chữ đen ở Dark Mode; nền đen chữ trắng ở Light Mode).

---

### Nhóm B: Tab 1 — Hộ chiếu (Passport)

#### `SCR-03`: Hộ chiếu — Tổng quan & Bản đồ phủ màu *(Tab Root)*
- **Mục tiêu:** Mang lại cảm giác *"phủ bản đồ"* và động lực đi tiếp ngay khi mở ứng dụng.
- **Cấu trúc từ trên xuống:**
  1. **Top Bar:** Tiêu đề `Hộ chiếu` (`H1`), bộ chuyển đổi phạm vi dạng viên thuốc (`Việt Nam` | `Thế giới`), nút `Chia sẻ` (mở `SCR-17`) và nút `Cài đặt` (mở `SCR-18`).
  2. **Hero Map Card (`24 pt` radius):**
     - Chỉ số lớn (`Display 40/48`, `tabular-nums`): `10 tỉnh` • `29% Việt Nam` (hoặc `6 quốc gia` • `3% Thế giới`).
     - Bản đồ vector tối giản tô màu theo 6 vùng Việt Nam (hoặc châu lục). **Bắt buộc hiển thị đầy đủ quần đảo Hoàng Sa và Trường Sa** ở chế độ Việt Nam; dùng `worldview` pháp lý khi ra quốc tế.
     - Vùng chưa đến hiển thị xám nhạt (`state.unvisited`).
  3. **Khối Thống kê Tổng cộng (Lưới 2×2 Stat Tiles):**
     - `Quãng đường`: `2.586 km`
     - `Thời gian di chuyển`: `1 ngày 23 giờ`
     - `Hành trình`: `3 chuyến`
     - `Dấu mốc & Yêu thích`: `16 dấu mốc` / `15 thích`
  4. **Thanh lối tắt (Quick Access Cards):**
     - Thẻ `Bộ sưu tập 34 Tỉnh` (`10/34` — nhấn mở `SCR-04`).
     - Thẻ `4 Điểm cực Việt Nam` (`1/4 đã chạm` — nhấn mở `SCR-05`).
- **Light / Dark Mode:**
  - *Dark:* Bản đồ nằm trên thẻ `#1E211F`, số liệu lớn dùng `#7CC49A`, chữ `#F2F2EE`.
  - *Light:* Bản đồ nằm trên nền giấy `#FBF8F1` có viền đường nét đứt tinh tế giống bìa trong hộ chiếu, số liệu dùng `#1F4D36`.

#### `SCR-04`: Hộ chiếu — Lưới Con dấu (Tỉnh / Quốc tế)
- **Mục tiêu:** Thoả mãn tâm lý sưu tầm bộ sưu tập (*collection*) qua hệ thống con dấu minh hoạ nét mảnh.
- **Thành phần:**
  - Thanh lọc ngang (Pill Chips): `Tất cả (34)`, `Đã đóng dấu (10)`, `Chưa đến (24)`, và bộ lọc theo vùng/châu lục.
  - Chế độ xem chuyển đổi (Toggle): `Con dấu` (minh hoạ SVG) | `Ảnh đại diện` (ảnh tròn kiểu con dấu).
  - **Lưới 3 cột (`Stamp Grid Tile`):**
    - *Đã đến:* Hiển thị con dấu có màu mực vùng + ngày đóng dấu (`17 FEB 2026`), viền rõ.
    - *Chưa đến:* Hiển thị bản phác thảo đen trắng/mờ (`opacity 35%`), nhãn `"Chưa đến"`.
- **Tương tác:** Nhấn vào tỉnh đã đến mở chi tiết con dấu + các chuyến đi tại tỉnh đó; nhấn tỉnh chưa đến mở trang khám phá tỉnh (`SCR-12`).

#### `SCR-05`: Điểm cực, Huy hiệu & Nơi đã đến
- **Mục tiêu:** Tạo mục tiêu dài hạn và nhật ký địa điểm rõ ràng.
- **Thành phần:**
  1. **Mục 4 Điểm cực Việt Nam:** 4 thẻ lớn (Lũng Cú, A Pa Chải, Mũi Đôi, Mũi Cà Mau) với trạng thái `Đã chạm` (màu + ngày) hoặc `Chưa đến` (đen trắng). Khi mở rộng quốc tế, hiển thị điểm cực theo từng quốc gia.
  2. **Mục Huy hiệu (GĐ2):** Thanh tiến độ ngang (`100 đèo`, `28 tỉnh ven biển`, `Di sản UNESCO`).
  3. **Danh sách Nơi đã đến:** Nhóm theo loại địa điểm, mỗi dòng hiển thị: Icon loại địa điểm (màu cố định) + Tên địa điểm + Tỉnh/Quốc gia + Badge số lần ghé (`×3`).

#### `SCR-06`: Khoảnh khắc Đóng dấu (Stamp Unlock Modal)
- **Mục tiêu:** Tạo khoảnh khắc ăn mừng đáng nhớ nhất của sản phẩm khi GPS xác nhận người dùng bước vào tỉnh/quốc gia mới.
- **Bố cục:**
  - Nền phủ mờ (`scrim.overlay`), chính giữa là **Trang giấy hộ chiếu (`#F4EFE4`)** dù app đang ở Dark hay Light Mode để làm nổi bật màu mực con dấu.
  - **Animation 400ms (Lottie/Rive):** Con dấu rơi từ trên xuống, nảy nhẹ, vết mực `ink-red` loang nhẹ, kèm rung haptic nhẹ và âm thanh `"cộp"` (có nút tắt nhanh). Tôn trọng thiết lập *Giảm chuyển động* của OS.
  - **Microcopy chuẩn Stampa:** *"Đã đóng dấu Lâm Đồng. Còn 24 tỉnh nữa!"*
  - **CTA:** 1 nút chính `Chia sẻ khoảnh khắc` (dùng **`ink-red #D9553F`** — điểm nhấn duy nhất trên màn hình) và nút phụ `Xem hộ chiếu`.

---

### Nhóm C: Tab 2 — Bản đồ & Ghi hành trình

#### `SCR-07`: Bản đồ Hành trình Chính *(Tab Root)*
- **Mục tiêu:** Kể lại các chuyến đi bằng hình ảnh trực quan ngay trên bản đồ vệ tinh/địa hình.
- **Thành phần (Full-bleed Mapbox):**
  - **Bản đồ Mapbox tuỳ biến:** Tự động đổi giữa *Mapbox Dark Atlas Style* (Dark Mode) và *Mapbox Paper Topo Style* (Light Mode).
  - **Tuyến đường:** Đường vẽ `mint-trail` (`#7CC49A` trên tối, `#1F4D36` trên sáng) dày `4 pt` có viền tương phản.
  - **Cụm ảnh tròn (`Map Photo Cluster Pin`):** Ảnh cắt tròn `48×48 pt`, viền nổi, kèm badge số đếm ảnh ở góc trên phải.
  - **Cụm điều khiển nổi (Floating Controls — góc phải):**
    - Chọn lớp bản đồ (Vệ tinh / Địa hình / Tối giản).
    - Nút định vị vị trí hiện tại.
    - Nút `Phát lại` (Play — mở `SCR-09`).
  - **Thanh lọc chuyến đi (Trên cùng):** Chọn xem `Tất cả hành trình` hoặc 1 chuyến đi cụ thể.
  - **Bottom Sheet kéo được (`SCR-08` / Thẻ theo ngày):**
    - Hiển thị các thẻ ngày: *"Bắt đầu hành trình 17/02/2026"*, *"Ngày 1"*, *"Ngày 2"*.
    - Nút FAB `Ghi hành trình` (dùng `forest-stamp`, khi đang ghi chuyển thành viên thuốc nhỏ nhấp nháy nhẹ màu `ink-red`).

#### `SCR-08`: Ghi Hành trình GPS Nền (Active Tracking Sheet)
- **Mục tiêu:** Theo dõi chuyến đi thực tế tiết kiệm pin, hoạt động mượt cả khi đi vùng núi/đèo mất sóng.
- **Thành phần trong Bottom Sheet (3 mức kéo: Peek / Half / Full):**
  - **Trạng thái kết nối:** Nếu mất sóng, hiện banner dịu mắt: *"Không có sóng? Không sao, hành trình vẫn được lưu."* (SQLite offline-first).
  - **3 Chỉ số trực tiếp (`tabular-nums`):** Quãng đường (`48,2 km`), Thời gian (`01:42:10`), Độ cao / Tốc độ TB.
  - **Thao tác nhanh:**
    - `Chụp / Thêm ảnh` (tự gắn toạ độ GPS).
    - `Check-in thủ công` (phòng trường hợp Android tắt GPS nền).
    - `Tạm dừng` / `Kết thúc chuyến đi`.
- **Light / Dark Mode:** Ở Dark Mode nền sheet `#1E211F` giúp tiết kiệm pin màn hình OLED khi phượt đường dài.

#### `SCR-09`: Phát lại Hành trình & Xuất Video 9:16
- **Mục tiêu:** Biến chuyến đi thành câu chuyện chuyển động dễ chia sẻ lên TikTok / Reels / Stories.
- **Thành phần:**
  - Camera Mapbox 3D tự động bay dọc theo tuyến đường `mint-trail`.
  - Khi đi qua các cụm ảnh, ảnh bật lên (pop-up) tại đúng vị trí trên bản đồ kèm tên địa danh & số km tăng dần theo thời gian thực.
  - Thanh điều khiển dưới cùng: Nút Play/Pause, tốc độ (`1×` / `2×`), chọn tỷ lệ xuất (`9:16 Dọc` | `1:1 Vuông`), nút `Xuất Video` (gắn watermark con dấu Stampa).

#### `SCR-10`: Chi tiết Chuyến đi
- **Mục tiêu:** Xem lại, chỉnh sửa và hoàn thiện nhật ký một chuyến đi đã kết thúc.
- **Thành phần:**
  - Bản đồ thu nhỏ tuyến đi (nhấn để mở rộng).
  - Tiêu đề chuyến đi, ngày tháng, các con dấu tỉnh/quốc gia đã nhận trong chuyến.
  - **Dòng thời gian theo ngày (Day Timeline):** Mỗi ngày liệt kê địa điểm đã qua và lưới ảnh gom theo vị trí.
  - Nút `Nhập ảnh cũ từ thư viện` (đọc EXIF để dựng lại chuyến đi đã qua — GĐ2).
  - Tuỳ chọn quyền riêng tư chuyến đi: `Chỉ mình tôi` (mặc định) / `Bạn bè` / `Công khai` (tự động xoá EXIF nhạy cảm và ẩn vùng quanh nhà khi công khai).

---

### Nhóm D: Tab 3 — Khám phá & Lập kế hoạch

#### `SCR-11`: Khám phá (Explore Hub) *(Tab Root)*
- **Mục tiêu:** Truyền cảm hứng đi tiếp qua hành trình thực tế của cộng đồng và bộ sưu tập điểm đến tuyển chọn.
- **Thành phần:**
  1. **Thanh tìm kiếm:** Tìm tỉnh, quốc gia, địa danh, hoặc người dùng.
  2. **Chip Chủ đề (Cuộn ngang):** Đèo dốc, Hải đăng, Đảo, Đỉnh núi, Thác, Hang động, Điểm cực, Hồ & sông, Mốc biên giới, Bãi biển... (mỗi loại 1 icon nét `1.5 pt` + màu cố định).
  3. **Hành trình nổi bật (Carousel ngang):** Thẻ hành trình của người dùng khác (ảnh tự nhiên, tên tác giả, số km, số ngày, lượt thích).
  4. **Tỉnh phổ biến & Được ghé nhiều nhất:** Lưới thẻ ảnh lớn có nhãn trạng thái (ảnh đen trắng nếu bạn chưa đến, có màu nếu đã đến).
  5. **Khám phá theo Vùng / Châu lục:** Các thẻ màu pastel nhẹ tương ứng bảng màu vùng.

#### `SCR-12`: Trang Tỉnh / Điểm đến (VD: Lâm Đồng)
- **Mục tiêu:** Cẩm nang điểm đến gọn gàng, giàu cảm hứng, nhìn nhanh biết đã khám phá bao nhiêu phần trăm tỉnh này.
- **Thành phần:**
  - **Ảnh Hero lớn (tràn viền trên):** Tên tỉnh (`H1`), tên vùng, badge trạng thái `Đã đóng dấu` (màu `mint-trail`) hoặc `Chưa đến`.
  - **Thẻ "Mùa đẹp":** Gợi ý tháng lý tưởng (VD: *Tháng 11 – Tháng 3: Mùa hoa dã quỳ & nắng hanh*).
  - **Thanh số liệu 3 cột:** `31 địa điểm` | `11 lượt đã tới` | `10 loại`.
  - **Bản đồ cụm thu nhỏ:** Hiển thị các điểm nổi bật của tỉnh.
  - **Danh sách địa điểm phân theo loại:** Mỗi mục có ảnh vuông bo góc `16 pt`, tên địa điểm, mô tả đúng 1 dòng súc tích, và dấu tick nếu bạn đã ghé.
  - **Nút chuyển nhanh:** `Thông tin & Lịch trình gợi ý` (mở `SCR-13`).

#### `SCR-13`: Thông tin Tỉnh & Lịch trình Gợi ý
- **Mục tiêu:** Hỗ trợ người dùng lập kế hoạch nhanh trong 1 phút.
- **Thành phần:**
  - **Bộ chọn thời gian (Segmented Pill):** `Ở bao lâu?` → `2 ngày` | `3–4 ngày` | `5+ ngày`.
  - **Lịch trình gợi ý tương ứng:** Hiển thị tuyến đi theo từng ngày (Sáng / Chiều / Tối), ước tính quãng đường (GĐ2: hỗ trợ lưu thành kế hoạch cá nhân).
  - **Accordion FAQ (5 mục chuẩn):**
    1. Không khí & Thời tiết
    2. Chỗ ngủ gợi ý
    3. Mẹo của dân địa phương
    4. Mùa đẹp nhất
    5. Đường đi & Lưu ý xe máy/ô tô

#### `SCR-14`: Chi tiết Địa điểm
- **Mục tiêu:** Cung cấp thông tin thực địa gọn nhẹ cho một điểm đến cụ thể.
- **Thành phần:** Bộ ảnh cộng đồng (ảnh ánh sáng tự nhiên), Badge loại địa điểm, mô tả ngắn, toạ độ GPS, nút `Mở chỉ đường` (Google Maps / Apple Maps), nút `Lưu "Muốn đến"`, nút `Đánh dấu đã ghé`.

---

### Nhóm E: Tab 4 — Hoạt động & Cộng đồng

#### `SCR-15`: Hoạt động & Bảng tin Cộng đồng *(Tab Root)*
- **Mục tiêu:** Kết nối cộng đồng phượt và du lịch tự túc mà không biến thành mạng xã hội ồn ào.
- **Thành phần:**
  - 2 Sub-tab: `Cộng đồng` | `Thông báo`.
  - **Sub-tab Cộng đồng:** Danh sách `Trip Card` từ người bạn theo dõi (tuyến bản đồ mini, ảnh nổi bật, con dấu mới nhận, nút Thích & Bình luận).
  - **Giai đoạn 2:** Thẻ nổi bật `Chuyến đi nhóm đang diễn ra` (chia sẻ vị trí trực tiếp cho đoàn xe máy) và `Thử thách theo mùa`.
  - **Sub-tab Thông báo:** Lượt thích, bình luận, người theo dõi mới, và nhắc mốc thành tích.

#### `SCR-16`: Hồ sơ Cá nhân & Hồ sơ Công khai
- **Mục tiêu:** Tấm danh thiếp du lịch của từng người dùng.
- **Thành phần:** Ảnh đại diện, tên, bio ngắn, số người theo dõi / đang theo dõi, nút `Theo dõi` (khi xem người khác), **Tóm tắt Hộ chiếu thu nhỏ** (`10/34 tỉnh`, `2.586 km`), và danh sách các hành trình công khai.

---

### Nhóm F: Chia sẻ, Cài đặt & Doanh thu

#### `SCR-17`: Chia sẻ Mạng xã hội (9:16 & 1:1)
- **Mục tiêu:** Tối ưu tỷ lệ chia sẻ tự nhiên ($\ge 15\%$ sau chuyến đi).
- **Thành phần:**
  - Khung xem trước trực tiếp chuyển đổi giữa `9:16 (Story/Reels)` và `1:1 (Post)`.
  - 3 mẫu nền chọn nhanh: `Giấy Hộ chiếu (#F4EFE4)`, `Night Atlas (#121412)`, và `Ảnh chuyến đi + lớp phủ mờ`.
  - Nội dung trên thẻ: Tuyến đường hoặc Con dấu mới + Số liệu lớn (`2.586 km`, `10 tỉnh`) + Watermark con dấu **Stampa**.
  - Nút hành động: `Lưu ảnh`, `Chia sẻ Instagram / Facebook / TikTok`.

#### `SCR-18`: Cài đặt & Quyền riêng tư Vị trí
- **Mục tiêu:** Tạo niềm tin tuyệt đối về quyền riêng tư dữ liệu vị trí và cá nhân hoá trải nghiệm.
- **Nhóm cài đặt:**
  1. **Quyền riêng tư Vị trí (Nổi bật đầu trang):**
     - `Vùng ẩn quanh nhà` (chọn bán kính 500m – 2km tự động cắt khỏi mọi tuyến đi công khai).
     - `Độ trễ đăng hành trình` (tránh lộ vị trí thời gian thực).
     - `Tự động xoá EXIF nhạy cảm` khi chia sẻ công khai.
  2. **Giao diện & Trải nghiệm:** Chế độ màu (`Hệ thống` / `Night Atlas` / `Giấy sáng`), Ngôn ngữ (`Tiếng Việt` / `English`), Âm thanh `"cộp"` khi đóng dấu, Rung Haptic, Giảm chuyển động.
  3. **GPS & Ngoại tuyến:** Hướng dẫn tắt tối ưu pin theo hãng máy Android (Samsung, Xiaomi, Oppo), Quản lý bản đồ Offline (Pro).
  4. **Tài khoản & Pháp lý:** Xuất dữ liệu cá nhân, Xoá tài khoản, Điều khoản & Chính sách bảo mật.

#### `SCR-19`: Gói Stampa Pro (Paywall Freemium)
- **Mục tiêu:** Chuyển đổi $\ge 2\%$ người dùng hoạt động sang gói trả phí mà không làm phiền bằng quảng cáo banner.
- **Thành phần:**
  - Tiêu đề: *"Mở rộng cuốn hộ chiếu của bạn."*
  - Bảng so sánh rõ ràng: Miễn phí (ghi hành trình, đóng dấu không giới hạn) vs. **Pro** (Bản đồ offline vùng núi/đèo, Xuất video hành trình 9:16 HD, Thống kê nâng cao, Bộ con dấu đặc biệt, Không giới hạn ảnh).
  - Chọn gói Tháng / Năm (nhấn mạnh tiết kiệm bằng badge `mint-trail`), nút `Dùng thử 7 ngày miễn phí`, nút `Khôi phục giao dịch`.

---

### Nhóm G: Trạng thái Hệ thống

#### `SCR-20`: Empty, Offline & Error States
- **Trang hộ chiếu trống (Người dùng mới):** Minh hoạ trang giấy hộ chiếu chưa có dấu + Microcopy: *"Trang hộ chiếu này còn trống. Chuyến đi đầu tiên sẽ là gì?"* + CTA `Bắt đầu ghi hành trình`.
- **Mất kết nối mạng (Offline Banner):** Thanh trạng thái mảnh phía trên cùng (màu nền `surface.elevated`, không dùng màu đỏ gây lo lắng): *"Không có sóng? Không sao, hành trình vẫn được lưu."*
- **GPS bị hạn chế / Tắt:** Hộp thoại hướng dẫn trực quan 2 bước mở lại quyền vị trí hoặc chuyển sang `Check-in thủ công`.

---

## 4. Thư viện Thành phần Giao diện Chi tiết (Component Specifications)

Tất cả các component tuân thủ lưới `4 pt`, icon nét `1.5 pt` đầu bo tròn trên lưới `24×24 pt`, và tự động ánh xạ màu giữa **Dark Mode** và **Light Mode**.

### 4.1. `Bottom Tab Bar`
- **Cấu trúc:** 4 mục cố định (`Hộ chiếu`, `Bản đồ`, `Khám phá`, `Hoạt động`), chiều cao `64 pt` + Safe Area đáy.
- **Trạng thái:**
  - *Active:* Icon đặc/nổi + nhãn chữ `Caption 11–12 pt SemiBold`. Dark Mode dùng màu `#7CC49A` (`mint-trail`); Light Mode dùng màu `#1F4D36` (`forest-stamp`).
  - *Inactive:* Icon nét mảnh `1.5 pt`, màu `text.secondary`.
- **Nền:** Dark Mode `#121412` (blur `90%`), viền trên `rgba(242,242,238,0.08)`; Light Mode `#F4EFE4` (blur `92%`), viền trên `rgba(24,28,25,0.10)`.

### 4.2. `Stat Tile` (Thẻ Thống kê)
- **Cấu trúc:** Hình chữ nhật bo góc `16 pt`, padding `16 pt`, chứa Icon nhỏ (góc trên phải), Số liệu lớn (`Display 32–40 pt Bold`, bật `tabular-nums`), và Nhãn ngắn tối đa 2–3 từ (`Caption 13 pt`).
- **Quy tắc:** Tuyệt đối không viết câu dài trong thẻ thống kê.
- **Dark / Light:** Nền `bg.surface`, viền `1 pt border.subtle`. Số liệu chính dùng `text.primary` (hoặc `brand.accent` cho chỉ số nổi bật nhất).

### 4.3. `Stamp Grid Tile` (Ô Con dấu Bộ sưu tập)
- **Cấu trúc:** Thẻ vuông bo góc `16 pt`, hiển thị Con dấu SVG (`1:1`) ở giữa và tên tỉnh/quốc gia phía dưới.
- **Biến thể:**
  - *Đã đến (`Stamped`):* Nền giấy nhạt `#F4EFE4` (trong cả Dark & Light Mode, ở Dark Mode giảm nhẹ độ sáng viền để hài hoà) giúp mực con dấu nổi bật như đóng trên hộ chiếu thật; hiển thị ngày đóng.
  - *Chưa đến (`Unvisited`):* Nền `bg.surface`, con dấu chuyển đen trắng `opacity 30%`, nhãn `text.secondary`.

### 4.4. `Trip Card` (Thẻ Hành trình)
- **Cấu trúc:** Bo góc `24 pt`, gồm 3 phần:
  1. *Header ảnh (tỷ lệ 16:10):* Ảnh tự nhiên (không chồng nhiều lớp gradient nặng), góc trên trái gắn pill số ngày (`3 ngày`), góc dưới phải gắn bản đồ tuyến đường mini trong suốt.
  2. *Body (padding 16 pt):* Tiêu đề hành trình (`H2 18–20 pt`), dòng metadata có icon (`284 km • 12 ảnh • Lâm Đồng`).
  3. *Footer (chế độ cộng đồng):* Avatar tác giả + tên + nút Thích & Bình luận.
- **Dark / Light:** Nền `bg.surface`, viền `1 pt border.subtle`, không dùng bóng đổ nặng ở Dark Mode; ở Light Mode dùng bóng đổ rất nhẹ (`0 8px 24px rgba(31,77,54,0.06)`).

### 4.5. `Topic Chip` (Chip Chủ đề Địa điểm)
- **Cấu trúc:** Hình viên thuốc (`border-radius: 9999 pt`), chiều cao `36 pt`, padding ngang `14 pt`, gồm Icon loại địa điểm `16 pt` + Nhãn chữ `13 pt Medium`.
- **Trạng thái:**
  - *Unselected:* Nền `bg.surface`, viền `border.subtle`, icon mang màu cố định của loại địa điểm.
  - *Selected:* Nền `brand.primary` (`#1F4D36`), chữ & icon màu `#F2F2EE`.

### 4.6. `Place Card` (Thẻ Địa điểm)
- **Cấu trúc:** Bo góc `16 pt`, bố cục ngang gồm ảnh vuông `72×72 pt` (bo góc `12 pt`, **đen trắng nếu chưa đến, có màu nếu đã đến**), bên phải gồm: Tên địa điểm (`16 pt SemiBold`), Badge loại + Tỉnh, và đúng 1 dòng mô tả cắt gọn (`ellipsis`).
- **Hành động phụ:** Nút đánh dấu `Muốn đến` (bookmark) ở góc phải.

### 4.7. `Map Photo Cluster Pin` (Cụm ảnh Bản đồ)
- **Cấu trúc:** Hình tròn đường kính `44–52 pt` chứa ảnh đại diện, viền dày `3 pt` (màu `#F2F2EE` ở Dark Mode, `#FFFFFF` ở Light Mode), kèm badge số đếm hình tròn nhỏ (`20 pt`, nền `forest-stamp`, chữ `#F2F2EE`, `tabular-nums`) ở góc trên phải.
- **Trạng thái chọn:** Phóng to `1.15×`, viền chuyển sang `mint-trail` (`#7CC49A`).

### 4.8. `Draggable Bottom Sheet`
- **Cấu trúc:** Bo góc trên `24 pt`, có thanh kéo (`grab handle` `36×4 pt`, màu `border.subtle`) chính giữa phía trên.
- **3 điểm dừng (Detents):** `Peek (18%)`, `Half (50%)`, `Full (90%)`.
- **Dark / Light:** Nền `bg.surface` với viền trên `1 pt border.subtle` để tách biệt rõ khỏi bản đồ Mapbox phía dưới.

### 4.9. `FAQ Accordion`
- **Cấu trúc:** Danh sách thẻ bo góc `16 pt`, mỗi mục gồm câu hỏi (`15 pt SemiBold`) + icon mũi tên xoay `180°` trong `200 ms` khi mở, phần trả lời dùng `Body 15–16 pt` màu `text.secondary`.

### 4.10. `Button System`
- **Primary Button:** Nền `#1F4D36`, chữ `#F2F2EE`, cao `48 pt`, bo tròn viên thuốc.
- **Celebration Button (Giới hạn 1/màn hình):** Nền `#D9553F` (`ink-red`), chữ `#FFFFFF`, dùng riêng cho hành động ăn mừng (Đóng dấu, Chia sẻ dấu mới, Ghi hành trình).
- **Secondary / Ghost Button:** Nền `bg.surface.elevated`, viền `border.subtle`, chữ `text.primary`.
- **Disabled:** Giảm độ mờ `40%`, không đổi màu sang sắc thái gây nhầm lẫn.

### 4.11. `Social Share Card (9:16 & 1:1)`
- **Cấu trúc:** Canvas cố định tỷ lệ `1080×1920 px` (9:16) hoặc `1080×1080 px` (1:1), lề an toàn `80 px`, hiển thị Con dấu / Tuyến đường ở tâm, 2–3 chỉ số lớn bên dưới, và dấu tròn **Stampa** ở góc dưới cùng.

---

## 5. Quy chuẩn Đa ngôn ngữ, Khả năng Tiếp cận & Bàn giao Kỹ thuật

### 5.1. Đa ngôn ngữ (i18n) & Quốc tế hoá (RTL)
- **Dự phòng độ dài chuỗi:** Mọi nút bấm, nhãn tab, tiêu đề thẻ phải chừa sẵn **30–40% không gian trống** (cho tiếng Đức, Pháp dài hơn tiếng Việt/Anh).
- **Không nhúng chữ vào ảnh:** Toàn bộ nhãn trên thẻ, banner, con dấu đều render bằng text/SVG động từ hệ thống quản lý bản dịch.
- **Tên địa danh:** Giữ tên bản gốc kèm phiên âm/mã ISO-2 khi cần (VD: `京都 • Kyoto • JP`).
- **Hỗ trợ RTL:** Sử dụng thuộc tính bố cục logic trong Flutter (`EdgeInsetsDirectional`, `AlignmentDirectional`) để sẵn sàng lật phải-sang-trái cho tiếng Ả Rập / Do Thái ở Giai đoạn 4.

### 5.2. Khả năng Tiếp cận (Accessibility)
- Hỗ trợ **Dynamic Type (iOS)** và **Font Scale (Android)** lên tới `200%` (các thẻ Stat Tile và hàng nút tự động chuyển từ 2 cột sang 1 cột khi chữ phóng lớn).
- Tôn trọng cờ hệ thống `MediaQuery.disableAnimations` (*Giảm chuyển động*): tắt hiệu ứng rơi-nảy 400ms của con dấu và chuyển sang `fade-in 150ms`.
- Vùng chạm tối thiểu cho mọi nút/icon tương tác là `44×44 pt` (iOS) / `48×48 dp` (Android).

### 5.3. Checklist Bàn giao sang Figma & Flutter
- [ ] Xuất đủ 2 bộ **Figma Variables** (`Dark / Night Atlas` và `Light / Paper`) đồng bộ tên token sang file `theme_tokens.dart`.
- [ ] Thiết kế đầy đủ **20 màn hình** ở cả 2 chế độ Sáng / Tối kèm các trạng thái Empty & Offline.
- [ ] Đóng gói file **Lottie / Rive** cho animation đóng dấu `400 ms` và âm thanh `.wav/.ogg` tiếng `"cộp"`.
- [ ] Cấu hình 2 style bản đồ trên **Mapbox Studio** (`stampa-dark-atlas` và `stampa-light-paper`) với đầy đủ Hoàng Sa & Trường Sa cho thị trường Việt Nam.
- [ ] Dựng Prototype bấm được cho luồng chính (`Onboarding → Bản đồ → Ghi hành trình → Đóng dấu → Hộ chiếu`) để kiểm thử với 20 người dùng ở Giai đoạn 0 (mục tiêu $\ge 70\%$ hiểu ngay ẩn dụ con dấu).