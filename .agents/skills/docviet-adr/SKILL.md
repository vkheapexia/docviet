---
name: docviet-adr
description: >-
  Use this skill when documenting an Architecture Decision Record (ADR) in
  DocViet under docs/adr/NNNN-title.md. Kích hoạt khi cần ghi mới hoặc cập
  nhật tài liệu quyết định kiến trúc (ADR) cho dự án DocViet.
---

# DocViet Architecture Decision Record (ADR)

Quy trình ghi nhận các quyết định kiến trúc quan trọng vào `docs/adr/` (bao gồm danh sách backlog ADR 0001–0010 của DocViet).

## 1. Quy ước đặt tên file

Đặt tại `docs/adr/NNNN-kebab-case-title.md` (đánh số 4 chữ số tăng dần).

Danh sách ADR nền tảng đã lên kế hoạch trong Technical & Delivery Plan:
- `0001-modular-monolith-clean-architecture.md`
- `0002-postgresql-primary-database.md`
- `0003-minimal-api-repr-pattern.md`
- `0004-cqrs-dispatcher-choice.md`
- `0005-jwt-refresh-rotation-token-strategy.md`
- `0006-private-media-bucket-signed-urls.md`
- `0007-flutter-riverpod-state-management.md`
- `0008-rate-limiting-inmemory-to-redis.md`
- `0009-free-tier-hosting-strategy.md`
- `0010-guest-reading-policy-and-age-gate.md`

## 2. Các bước thực hiện

1. Kiểm tra các file hiện có trong `docs/adr/` để xác định số thứ tự `NNNN` tiếp theo (hoặc khớp đúng số trong backlog nếu nằm trong `0001`–`0010`).
2. Đọc mẫu tại [adr-template.md](./resources/adr-template.md).
3. Tạo file `docs/adr/NNNN-title.md` với đầy đủ các mục:
   - **Status** (`Proposed` / `Accepted` / `Superseded by ...`) và **Date**.
   - **Context**: Bối cảnh kỹ thuật, ràng buộc (solo dev, free tier, bảo mật, license...).
   - **Decision**: Quyết định cụ thể đã chốt và phạm vi áp dụng.
   - **Alternatives Considered**: Ít nhất 1-2 phương án khác đã cân nhắc và lý do loại bỏ.
   - **Consequences**: Hệ quả tích cực, đánh đổi (trade-off), rủi ro và cách kiểm chứng (architecture test, benchmark, checklist).
4. Kiểm tra lại tính nhất quán với `AGENTS.md` và `../DocViet — Technical & Delivery Plan.docx`.

