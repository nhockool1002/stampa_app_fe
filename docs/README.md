# Tài liệu dự án Stampa

| Thư mục | Nội dung |
| --- | --- |
| [`screens/`](screens/stampa_define_screens_document_ui_ux_component_spec.md) | Define Screens Document v1.0 — kiến trúc 4 tab, 20 màn hình SCR-01 → SCR-20, semantic tokens Dark (Night Atlas) / Light (Giấy Hộ chiếu), thư viện component |
| [`brand/`](brand/stampa_brand_identity_global_stamps_design_skill.html) | Bộ nhận diện thương hiệu: logo, app icon, bảng màu, con dấu mẫu, Stamp Design Skill (mở file HTML bằng trình duyệt) |
| [`api/`](api/stampaapp_api_orders_full.md) | 67 API Order cho `dev1002-api-center` (workspace `stampaapp`) + mẫu order trống |
| [`stamps/`](stamps/README.md) | Bộ con dấu toàn thế giới: `manifest.json` (238 quốc gia/vùng lãnh thổ, 3.697 điểm đến), script sinh SVG `tools/`, trang gallery |

Branding Guide & Kế hoạch phát triển (Claude Docs): https://claude.ai/artifact/GkDKfnCXG1tR418cY3M2jh
Gallery con dấu online: https://claude.ai/artifact/Lo5dcywqqjr4v5tc4k5j3m

## Sinh lại toàn bộ SVG con dấu

59.152 file SVG (~230 MB) không lưu trong git. Sinh lại bằng:

```bash
cd docs/stamps/tools && python3 build.py ../out
```

Kết quả: `../out/svg/<biến thể>/<ISO>/<slug>--<khuôn>.svg`, `../out/manifest.json`, `../out/gallery/stamps.json`.
Kiểm tra dữ liệu: `python3 check.py data <module>`, đối chiếu ISO: `python3 iso_check.py`.
