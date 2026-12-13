# Order Format — Yêu Cầu Phát Triển API Mới

| Thông tin | Giá trị |
|---|---|
| Ứng dụng | Stampa — Your E-Passport Memories (`stampaapp`) |
| Base URL | `https://dev100-api-center.nhutnm.id.vn/api/v1/stampaapp` |
| Người yêu cầu | _____________________ |
| Ngày yêu cầu | _____________________ |

> **Hướng dẫn:** Điền đầy đủ các mục bên dưới rồi gửi file này cho đội ngũ dev1002-api-center. Đội dev sẽ dựa đúng theo thông tin đã điền để cài đặt (code) và kích hoạt API cho ứng dụng của bạn — không cần thao tác gì thêm trên Admin Dashboard.

## 1. Thông tin định danh API

- **Mã API đề xuất** (endpoint_code, chữ IN HOA, không dấu, VD: `GET_PROFILE`): _____________________
- **HTTP Method** (chọn 1): [ ] GET&nbsp;&nbsp;[ ] POST&nbsp;&nbsp;[ ] PUT&nbsp;&nbsp;[ ] DELETE&nbsp;&nbsp;[ ] PATCH
- **Đường dẫn đề xuất** (phần sau `/api/v1/stampaapp`, VD: `/profile`): _____________________
- **Mức xác thực cần dùng** (chọn 1):
  - [ ] Chỉ chữ ký ứng dụng (**App Sign**) — API không cần biết ai đang dùng, chỉ cần xác nhận đúng app.
  - [ ] Chữ ký ứng dụng **+** Đăng nhập người dùng (**App Sign + User JWT**) — API cần biết chính xác user nào đang gọi (bắt buộc user đã đăng nhập qua API Login trước đó).

## 2. Mô tả nghiệp vụ

_API này dùng để làm gì? Mô tả càng chi tiết càng tốt — tình huống sử dụng, luồng thao tác của người dùng, vì sao cần API này._

```



```

## 3. Tham số Đầu vào (Request Body)

_Liệt kê từng trường dữ liệu App cần gửi lên. Thêm/xóa dòng tùy số lượng tham số thực tế._

| Tên trường | Kiểu dữ liệu (string/number/boolean/object) | Bắt buộc? (Có/Không) | Ràng buộc (độ dài, giá trị cho phép...) | Mô tả |
|---|---|---|---|---|
| _VD: username_ | _string_ | _Có_ | _3-32 ký tự_ | _Tên đăng nhập của user_ |
|  |  |  |  |  |
|  |  |  |  |  |
|  |  |  |  |  |
|  |  |  |  |  |

_Nếu API không cần tham số đầu vào, ghi rõ: "Không có tham số"._

## 4. Dữ liệu Trả về khi Thành công (Response)

_Mô tả hoặc viết mẫu JSON cho phần `data` trong response. Càng cụ thể, đội dev càng dễ cài đặt đúng ý._

```json
{

}
```

## 5. Các Trường hợp Lỗi Nghiệp vụ Riêng (nếu có)

_Những lỗi đặc thù của API này mà hệ thống chưa có sẵn (VD: "Mã giảm giá đã hết hạn", "Tài khoản đã bị khóa"...). Bỏ trống nếu không có lỗi riêng — các lỗi hệ thống chung (sai chữ ký, thiếu tham số, vượt rate limit...) đã được xử lý sẵn, không cần khai báo lại._

| Tình huống lỗi | HTTP Status đề xuất | Thông báo hiển thị |
|---|---|---|
| _VD: Email đã tồn tại_ | _409_ | _"Email này đã được đăng ký."_ |
|  |  |  |
|  |  |  |
|  |  |  |

## 6. Ghi chú thêm

```


```

---
_Sau khi điền xong, gửi file này cho đội ngũ dev1002-api-center để được triển khai. API sau khi cài đặt xong sẽ tự xuất hiện trong danh sách API của Workspace này trên Admin Dashboard._
