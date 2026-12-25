# Testcase nghiệm thu bản đồ Stampa (issue #9)

Ngày chạy: 25/12/2026. 49 ca.

✅ đạt · ❓ cần thử trên điện thoại thật · – chưa chạy trên nền tảng này

## 1 · Cấu hình và máy chủ

| TC | Luồng | Web | Android |
| --- | --- | :-: | :-: |
| 101 | App đọc cấu hình thật, tải bản đồ từ `stampa-maps`, không gọi OpenFreeMap | ✅ | ✅ |
| 102 | Ghi công `Protomaps © OpenStreetMap` | ✅ | ✅ |
| 103 | Giao diện sáng dùng `light.json`, tối dùng `dark.json` | ✅ | ✅ |
| 104 | SHA-256: 2 style và **toàn bộ** 2 tệp `.pmtiles` tải từ R2 khớp bản gốc | ✅ | – |
| 105 | Quét dữ liệu zoom 0–14 trong vùng Hoàng Sa, Trường Sa: không có nhãn, ranh giới lạ | ✅ | – |

| Web 101 | Android 101 | Web 103 | Android 103 |
| :-: | :-: | :-: | :-: |
| <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-101.jpg" width="190" alt="TC 101"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/and-101.jpg" width="190" alt="TC 101"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-103.jpg" width="190" alt="TC 103"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/and-103.jpg" width="190" alt="TC 103"> |

## 2 · Dự phòng

| TC | Luồng | Web | Android |
| --- | --- | :-: | :-: |
| 201 | Không có cấu hình → OpenFreeMap | ✅ | – |
| 202 | Máy chủ bản đồ hỏng → tự chuyển OpenFreeMap, ghi công đổi theo | ✅ | – |
| 203 | Mất mạng, chưa có bản lưu → bản đồ vẽ sẵn, có nút Tải lại | ✅ | ✅ |
| 204 | Có mạng lại, bấm Tải lại → bản đồ thật | ✅ | ✅ |
| 205 | Thiếu mảnh bản đồ → tuyến, ảnh, tên quần đảo vẫn hiện | ✅ | – |
| 206 | Đang tải → khung chờ | ✅ | – |
| 207 | Mất mạng, đã xem trước đó → vẫn có bản đồ | – | ✅ |
| 208 | API treo → chờ tối đa 4 giây rồi dùng cấu hình đã lưu, chưa có thì OpenFreeMap | ✅ | – |

| Web 201 | Web 202 | Web 203 | Android 203 |
| :-: | :-: | :-: | :-: |
| <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-201.jpg" width="190" alt="TC 201"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-202.jpg" width="190" alt="TC 202"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-203.jpg" width="190" alt="TC 203"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/and-203.jpg" width="190" alt="TC 203"> |

| Web 204 | Android 204 | Web 205 | Web 206 |
| :-: | :-: | :-: | :-: |
| <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-204.jpg" width="190" alt="TC 204"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/and-204.jpg" width="190" alt="TC 204"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-205.jpg" width="190" alt="TC 205"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-206.jpg" width="190" alt="TC 206"> |

| Android 207 | Web 208 |
| :-: | :-: |
| <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/and-207.jpg" width="190" alt="TC 207"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-208.jpg" width="190" alt="TC 208"> |

## 3 · Hoàng Sa, Trường Sa

| TC | Luồng | Web | Android |
| --- | --- | :-: | :-: |
| 301 | Tên 2 quần đảo ở mức toàn Việt Nam | ✅ | ✅ |
| 302 | Phóng gần: vẫn chỉ có tên Việt Nam | ✅ | ✅ |
| 303 | Tên từng đảo ở Hoàng Sa | ✅ | – |
| 304 | Tên từng đảo, đá ở Trường Sa | – | ✅ |
| 305 | 62 tên trong style thật khớp danh sách đã duyệt | ✅ | – |

| Web 302 | Android 302 | Web 303 | Android 304 |
| :-: | :-: | :-: | :-: |
| <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-302.jpg" width="190" alt="TC 302"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/and-302.jpg" width="190" alt="TC 302"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-303.jpg" width="190" alt="TC 303"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/and-304.jpg" width="190" alt="TC 304"> |

## 4 · Thao tác bản đồ

| TC | Luồng | Web | Android |
| --- | --- | :-: | :-: |
| 401 | Phóng to | ✅ | ✅ |
| 402 | Kéo | ✅ | ✅ |
| 403 | Thu nhỏ → các cụm ảnh gom lại | ✅ | – |
| 404 | Kéo, phóng bắt đầu **từ cụm ảnh** | ✅ | ✅ |
| 405 | Bấm ghi công mở trang bản quyền OpenStreetMap | ✅ | – |

| Web 401 | Web 402 | Web 403 | Android 404 |
| :-: | :-: | :-: | :-: |
| <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-401.jpg" width="190" alt="TC 401"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-402.jpg" width="190" alt="TC 402"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-403.jpg" width="190" alt="TC 403"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/and-404.jpg" width="190" alt="TC 404"> |

## 5 · Tab Bản đồ

| TC | Luồng | Web | Android |
| --- | --- | :-: | :-: |
| 501 | Hiện mọi chuyến | ✅ | ✅ |
| 502 | Lọc một chuyến | ✅ | ✅ |
| 503 | Bấm cụm ảnh → mở đúng chuyến | ✅ | ✅ |
| 504 | Bật, tắt định vị (vị trí mô phỏng) | ✅ | – |
| 505 | Nút phát lại | ✅ | – |

| Web 501 | Android 501 | Web 502 | Android 502 |
| :-: | :-: | :-: | :-: |
| <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-501.jpg" width="190" alt="TC 501"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/and-501.jpg" width="190" alt="TC 501"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-502.jpg" width="190" alt="TC 502"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/and-502.jpg" width="190" alt="TC 502"> |

| Web 503 | Web 504 |
| :-: | :-: |
| <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-503.jpg" width="190" alt="TC 503"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-504.jpg" width="190" alt="TC 504"> |

## 6 · Ghi hành trình (vị trí mô phỏng)

| TC | Luồng | Web | Android |
| --- | --- | :-: | :-: |
| 601 | Bắt đầu ghi, bản đồ bám theo | ✅ | ✅ |
| 602 | Thêm ảnh → cụm ảnh trên tuyến | ✅ | – |
| 603 | Tạm dừng | ✅ | ✅ |
| 604 | Tiếp tục | ✅ | – |
| 605 | Kết thúc và lưu | ✅ | ✅ |
| 606 | App bị tắt khi đang ghi → mở lại còn nguyên tuyến | – | ✅ |
| 607 | Check-in thủ công → đóng dấu | ✅ | – |

| Web 601 | Android 601 | Web 602 | Web 603 |
| :-: | :-: | :-: | :-: |
| <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-601.jpg" width="190" alt="TC 601"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/and-601.jpg" width="190" alt="TC 601"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-602.jpg" width="190" alt="TC 602"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-603.jpg" width="190" alt="TC 603"> |

| Android 603 | Web 605 | Android 606 | Web 607 |
| :-: | :-: | :-: | :-: |
| <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/and-603.jpg" width="190" alt="TC 603"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-605.jpg" width="190" alt="TC 605"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/and-606.jpg" width="190" alt="TC 606"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-607.jpg" width="190" alt="TC 607"> |

## 7 · Chi tiết chuyến đi

| TC | Luồng | Web | Android |
| --- | --- | :-: | :-: |
| 701 | Thẻ bản đồ | ✅ | ✅ |
| 702 | Mở toàn màn hình | ✅ | ✅ |
| 703 | Đóng, về đúng chỗ | ✅ | ✅ |

| Web 701 | Android 701 | Web 702 | Android 702 |
| :-: | :-: | :-: | :-: |
| <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-701.jpg" width="190" alt="TC 701"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/and-701.jpg" width="190" alt="TC 701"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-702.jpg" width="190" alt="TC 702"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/and-702.jpg" width="190" alt="TC 702"> |

| Web 703 |
| :-: |
| <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-703.jpg" width="190" alt="TC 703"> |

## 8 · Phát lại

| TC | Luồng | Web | Android |
| --- | --- | :-: | :-: |
| 801 | Đang phát: tuyến, ảnh, số km chạy theo | ✅ | ✅ |
| 802 | Tua giữa chừng, đứng yên khi dừng | ✅ | – |
| 803 | Tốc độ 2× | ✅ | – |
| 804 | Khung vuông 1:1 | ✅ | – |
| 805 | Hết tuyến → thấy toàn tuyến | ✅ | – |
| 806 | Đóng | ✅ | ✅ |
| 807 | Bật giảm chuyển động → hiện ngay toàn tuyến | ✅ | – |

| Web 801 | Android 801 | Web 802 | Web 804 |
| :-: | :-: | :-: | :-: |
| <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-801.jpg" width="190" alt="TC 801"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/and-801.jpg" width="190" alt="TC 801"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-802.jpg" width="190" alt="TC 802"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-804.jpg" width="190" alt="TC 804"> |

| Web 805 | Web 807 |
| :-: | :-: |
| <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-805.jpg" width="190" alt="TC 805"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-807.jpg" width="190" alt="TC 807"> |

## 9 · Trang tỉnh

| TC | Luồng | Web | Android |
| --- | --- | :-: | :-: |
| 901 | Tỉnh có địa điểm (Lâm Đồng) | ✅ | ✅ |
| 902 | Bấm điểm trên bản đồ → mở địa điểm | ✅ | – |
| 903 | Tỉnh chưa có cẩm nang (Cà Mau): đúng vùng | ✅ | – |
| 904 | Vuốt một ngón trên bản đồ vẫn cuộn trang | ✅ | ❓ |

| Web 901 | Android 901 | Web 902 | Web 903 |
| :-: | :-: | :-: | :-: |
| <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-901.jpg" width="190" alt="TC 901"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/and-901.jpg" width="190" alt="TC 901"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-902.jpg" width="190" alt="TC 902"> | <img src="https://raw.githubusercontent.com/nhockool1002/stamppaapp/895693bbdd380b4a065549457ab6361502b5367c/issue-9/web-903.jpg" width="190" alt="TC 903"> |
