---
name: docviet-verify
description: >-
  Use this skill before committing, opening a PR, or finishing a task to run
  DocViet's full build, format, analyzer, architecture, and test checks across
  backend (.NET) and frontend (Flutter). Kích hoạt khi cần kiểm tra toàn bộ
  build, lint và test của dự án DocViet trước khi commit hoặc bàn giao.
---

# DocViet Full Verification

Chạy bộ kiểm tra cục bộ tương ứng với pipeline `CI-BE` và `CI-FE` trong *Technical & Delivery Plan* trước khi chốt task hoặc tạo PR.

## 1. Xác định phạm vi thay đổi

Kiểm tra `git status` / `git diff --name-only` để biết task có đụng `backend/`, `frontend/`, hoặc cả hai:
- Chỉ sửa tài liệu (`docs/`, `AGENTS.md`, `.agents/`): chỉ cần kiểm tra link và format markdown.
- Sửa `backend/`: chạy mục 2.
- Sửa `frontend/`: chạy mục 3.

## 2. Kiểm tra Backend (`backend/`)

Chỉ chạy khi `backend/` đã có `.sln` / `.csproj`:
1. Restore & Build (warnings as errors):
   `dotnet restore`
   `dotnet build --no-restore`
2. Kiểm tra format chuẩn `.editorconfig`:
   `dotnet format --verify-no-changes`
3. Chạy toàn bộ test (Unit, Architecture `NetArchTest`, Integration `Testcontainers`):
   `dotnet test --no-build`
4. Kiểm tra lỗ hổng package (khi có thay đổi dependency):
   `dotnet list package --vulnerable`

## 3. Kiểm tra Frontend (`frontend/`)

Chỉ chạy khi `frontend/` đã có `pubspec.yaml`:
1. Cập nhật dependency & kiểm tra code sinh ra không bị lệch:
   `flutter pub get`
   `dart run build_runner build --delete-conflicting-outputs`
   `flutter gen-l10n`
2. Kiểm tra format & lint (`very_good_analysis`):
   `dart format --set-exit-if-changed .`
   `flutter analyze`
3. Chạy test (Unit, Widget, Golden):
   `flutter test`

## 4. Tổng hợp kết quả

- Báo cáo rõ lệnh nào đã chạy, kết quả pass/fail, và cảnh báo nếu bước nào chưa chạy được (ví dụ: Docker chưa bật nên `Testcontainers` không chạy, hoặc repo đang ở giai đoạn skeleton chưa có `.sln`/`pubspec.yaml`).
- Tuyệt đối không kết luận task hoàn tất nếu còn test fail, lỗi format hoặc warning chưa xử lý.

