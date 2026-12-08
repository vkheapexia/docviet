---
name: docviet-security-review
description: >-
  Use this skill to perform a Security by Design review or implement security
  controls in DocViet (OWASP ASVS Level 2 / API Top 10, IDOR/BOLA, file upload
  hardening, race conditions, rate limiting, CSRF/XSS, session/JWT security).
  Kích hoạt khi review bảo mật hoặc triển khai các task Security trong DocViet.
---

# DocViet Security Review & Hardening

Checklist kiểm tra bảo mật theo mục 6 của *DocViet — Technical & Delivery Plan*.

## 1. Phân quyền & Chống IDOR/BOLA

- [ ] Mọi endpoint đều có `RequireAuthorization()` hoặc fallback policy yêu cầu đăng nhập; chỉ `AllowAnonymous` tường minh cho đúng danh sách public (`Home`, `Stories`, `Story detail`, `Chapter pages`, `Share`).
- [ ] `CreatorOnly` ở Phase 1 kiểm tra thêm `UserId == Creator:ConfiguredUserId`.
- [ ] Resource-based authorization (`IAuthorizationService.AuthorizeAsync`) được gọi trong handler sau khi load tài nguyên (`OwnsResource`, `CanReadChapter`, `CanModerate`).
- [ ] Endpoint cá nhân dùng `/me/...`, không dùng `/users/{id}/...`.
- [ ] Tài nguyên `Draft`, `Scheduled`, hoặc của người khác trả **`404`**, không trả `403`.
- [ ] `CanReadChapter` kiểm tra đủ: `Published`, Guest chỉ Chapter 1 khi `FreeChapterLimit >= 1`, Reader trong `FreeChapterLimit`, `Mature18Plus` bắt buộc đã đăng nhập + có `AgeConfirmedAt`. Tuyệt đối không lộ page hay signed URL khi bị từ chối.
- [ ] Trang Open Graph (`/share/stories/{slug}`) không lộ nội dung chương khóa và dùng mô tả trung tính cho `Mature18Plus`.

## 2. Dữ liệu đầu ra, DTO & Secrets

- [ ] Không trả Domain Entity ra API; dùng Response DTO riêng và có DTO snapshot test (không lộ `Email` người khác, `SecurityStamp`, `ExternalId`).
- [ ] Dùng Request DTO riêng để chống mass assignment (không nhận `role`, `status`, `creatorId` từ body).
- [ ] Problem Details ở production không chứa stack trace, SQL, đường dẫn file; luôn có `traceId`.
- [ ] Response cá nhân/có xác thực gắn `Cache-Control: private, no-store`.
- [ ] Serilog không log token, cookie, secret, nội dung chương hoặc PII thô.
- [ ] Không commit `.env` hay secret vào Git; chạy `gitleaks` sạch.

## 3. SQL Injection, XSS & CSRF

- [ ] 100% truy vấn dùng LINQ / `FromSql` interpolated / Dapper tham số hóa; **không** dùng `FromSqlRaw` / `ExecuteSqlRaw` nối chuỗi.
- [ ] Sort/Filter ánh xạ từ enum/allow-list; search escape `%` và `_`, giới hạn độ dài (`<= 100` ký tự).
- [ ] Nội dung chương lưu JSON có cấu trúc; Comment là plain text; Embed chỉ nhận `provider + videoId` theo allow-list (`youtube-nocookie.com`, `player.vimeo.com`).
- [ ] Refresh/Logout dùng cookie `HttpOnly; Secure; SameSite=Strict` + kiểm tra `Origin`/`Sec-Fetch-Site` + CORS allow-list chính xác (không `*` với credentials).
- [ ] Web client giữ access token trong bộ nhớ, **không** lưu ở `localStorage`.

## 4. Upload, Rate Limit & Race Condition

- [ ] **Upload:** Kiểm tra magic bytes + allow-list (`jpg/png/webp/gif`, `mp3/ogg/m4a`), giới hạn size + pixel (chống decompression bomb), re-encode ảnh xóa EXIF, lưu tên UUIDv7 vào bucket private (`media.` domain riêng, `X-Content-Type-Options: nosniff`), chỉ cấp signed URL TTL `<= 5 phút`.
- [ ] **Rate Limiting:** Kiểm tra đúng policy cho `global`, `auth`, `comment`, `rating`, `search`, `chapter-pages` (Reader vs Guest theo IP), `upload`, `view-event`; vượt ngưỡng trả `429 + Retry-After`.
- [ ] **Concurrency:** Thao tác nhạy cảm (rating upsert, publish chương, reorder page, vote poll) dùng `UNIQUE` constraint / atomic SQL / `xmin` + `ETag`/`If-Match` (`412 STALE_VERSION`) và có concurrency test (`Task.WhenAll`).

## 5. Xác nhận kiểm thử

- Chạy Authorization Matrix tests (`endpoint × role × owner/non-owner`).
- Chạy `dotnet list package --vulnerable` (BE) và kiểm tra analyzer/format ở cả BE & FE.

