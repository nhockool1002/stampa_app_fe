# Bản web giả lập Stampa

Chạy app Flutter trong khung điện thoại trên trình duyệt, có nhật ký các lần gọi API. Dùng để kiểm tra, không phải bản phát hành.

## Deploy lên Vercel

1. Vercel → **Add New → Project** → chọn repo này. Giữ nguyên Root Directory (gốc repo); `vercel.json` đã khai báo lệnh build.
2. Thêm **Environment Variables** (Vercel không đọc GitHub Secrets):

   | Tên | Bắt buộc |
   | --- | --- |
   | `STAMPA_APP_ID` | Có |
   | `STAMPA_APP_SECRET` | Có, đánh dấu **Sensitive** |
   | `STAMPA_API_BASE` | Không, mặc định là máy chủ dev |

3. **Deploy**. Vercel tự tải Flutter 3.50.1 rồi build.

## Cách hoạt động

- `api/proxy.mjs`: ký App Sign ở máy chủ. Secret không xuống trình duyệt; `build.sh` dừng nếu phát hiện secret trong bản build.
- `api/cdn.mjs`: tải hộ con dấu và ảnh từ R2 vì kho chưa bật CORS.
- `?data=demo`: dùng dữ liệu mẫu, không gọi máy chủ.

Ai có link đều gọi được API qua trang này với quyền của app. Muốn giới hạn: Vercel → Settings → Deployment Protection.

Trên web chưa có: lưu phiên và dữ liệu offline sau khi tải lại trang, thêm ảnh từ máy, GPS nền.

## Chạy trên máy

```bash
bash web-preview/build.sh
node web-preview/dev.mjs   # http://localhost:5196, đọc app/env/dev.json
```
