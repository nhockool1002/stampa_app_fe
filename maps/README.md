# Bản đồ nền Stampa

Dựng gói bản đồ tự host cho app: dữ liệu PMTiles, 2 style (`light` = Giấy Hộ chiếu, `dark` = Night Atlas), sprite, glyph.
Schema: **Protomaps v4**. Dữ liệu © OpenStreetMap (ODbL), nên app phải luôn hiện dòng ghi công.

## Dựng

```bash
maps/build.sh 20261223 https://stampa-maps.nhutnm.id.vn
```

Cần `pmtiles`, `node`, `python3`. Lần đầu tải khoảng 370 MB vào `maps/work`; kết quả ở `maps/dist` (cả hai đều không commit).
Bản mới lấy ngày ở <https://maps.protomaps.com/builds>. Script dừng với lỗi nếu ở hai quần đảo còn nhãn, điểm hoặc ranh giới.

| Đường dẫn trong `dist/` | Nội dung |
|---|---|
| `tiles/<ngày>/world.pmtiles` | Thế giới, zoom 0–6 |
| `tiles/<ngày>/vn.pmtiles` | Việt Nam, Hoàng Sa, Trường Sa, zoom 7–14 |
| `styles/v1/{light,dark}.json` | Style, đã ghi sẵn URL tuyệt đối |
| `fonts/v1/`, `sprites/v1/` | Noto Sans (OFL), biểu tượng Protomaps |
| `SHA256SUMS` | Để kiểm tra sau khi tải lên |

## Backend đưa lên R2

1. Tải nguyên cây `dist/` lên gốc của `https://stampa-maps.nhutnm.id.vn`, giữ nguyên đường dẫn.
2. `GET` có `Range` phải trả `206` kèm `Content-Range`. Không nén (gzip/br) tệp `.pmtiles`.
3. CORS: cho `GET, HEAD`; `Access-Control-Allow-Headers: Range`; `Access-Control-Expose-Headers: ETag, Content-Range, Content-Length`.
4. Content-Type: `.json` → `application/json`, `.png` → `image/png`, `.pbf` → `application/x-protobuf`, `.pmtiles` → `application/octet-stream`.
5. Cache: `tiles/`, `fonts/`, `sprites/` → `public, max-age=31536000, immutable`; `styles/` → `public, max-age=3600`.
6. Trong `app_configs`: `map_styles.light` và `.dark` = `…/styles/v1/light.json` và `…/dark.json`; `map_attribution` = `Protomaps © OpenStreetMap`.

Cập nhật dữ liệu: tải thư mục `tiles/<ngày mới>` lên trước, rồi thay `styles/v1`; giữ bản cũ ít nhất 1 tháng.

## Hoàng Sa, Trường Sa

- `archipelagos.json`: hai vùng, trùng với `vnArchipelagos` trong app (có test đối chiếu).
- `clean.py` bỏ mọi điểm, tên và ranh giới trong hai vùng; `scan.py` quét lại mọi ô ở mọi mức zoom.
- Style lọc thêm một lần nữa, và app lọc lần thứ ba.
- Tên từng đảo (`approved_labels`): nguyên văn theo Danh mục kèm Thông tư 33/2024/TT-BTNMT, hiện từ zoom 8. Chỉ ghi nơi có hình trên bản đồ và một số đá có trong danh mục PM duyệt. Không lấy tên từ nguồn mở.
- Chỉ đổi tên thì không cần dựng lại dữ liệu: chạy `node style.mjs https://stampa-maps.nhutnm.id.vn . 20261223`, commit 2 tệp trong `maps/styles/v1` rồi backend chép đè lên `styles/v1` ở R2.

## Xem thử trên máy

```bash
maps/build.sh 20261223 http://localhost:5198 && python3 maps/serve.py 5198
```

Chạy app với `--dart-define=STAMPA_MAP_BASE=http://localhost:5198`. Dựng lại gói thì phải khởi động lại `serve.py`.

## Ranh giới tỉnh

`boundaries.py` dựng gói ranh giới đóng sẵn trong app từ tệp của `GET_BOUNDARY_PACK` (nguồn [geoBoundaries](https://www.geoboundaries.org/), bắt buộc ghi nguồn). Gói gốc đặt lệch các đảo ở Hoàng Sa và thiếu phần lớn Trường Sa, nên script thay bằng vùng bán kính 3 km quanh 62 đảo, đá đã duyệt trong `archipelagos.json`.

```bash
python3 maps/boundaries.py VN.geojson.gz app/assets/map/vn_boundaries.geojson.gz
```

Khi dựng từ bản mới của server, sửa `BoundaryPack.bundledVersion` cho khớp `boundaries_version`.
