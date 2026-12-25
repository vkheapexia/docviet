# DocViet

Nền tảng đọc tác phẩm cá nhân (truyện dạng trang gồm ảnh, văn bản, speech bubble và nhạc nền). Xây dựng theo kiến trúc **Modular Monolith (.NET 10 + Clean Architecture + REPR Minimal API)** và **Flutter (Web/PWA ở Phase 1, Mobile ở Phase 3)**.

> Quy tắc kiến trúc, bảo mật và quy ước mã nguồn bắt buộc xem tại [AGENTS.md](./AGENTS.md).

---

## Cấu trúc Monorepo

```text
DocViet/
├── backend/              # .NET 10 Modular Monolith (Clean Architecture + Tests)
├── frontend/             # Flutter app (Feature-first Clean Architecture, Web/PWA)
├── infra/
│   ├── docker/           # Docker Compose local (Postgres, Redis, MinIO, Seq, Mailpit)
│   ├── scripts/          # Init DB, seed skeleton, backup/restore scripts
│   └── terraform/        # IaC (Phase 3)
├── docs/
│   ├── adr/              # Architecture Decision Records (docs/adr/0000-template.md)
│   ├── architecture/     # C4 diagrams, ERD
│   ├── security/         # Threat model, security checklist
│   ├── runbooks/         # Incident & operations runbooks
│   └── plan/             # Planning notes
├── .github/              # Workflows (CI/CD, security scan) & PR template
├── AGENTS.md             # Mandatory architecture & coding guidelines
├── .editorconfig         # Shared formatting & naming rules
├── .gitleaks.toml        # Secret scanning rules
├── global.json           # Pinned .NET 10 LTS SDK
├── lefthook.yml          # Pre-commit Git hooks (gitleaks, format)
└── justfile              # Task runner shortcuts (Windows PowerShell)
```

---

## Yêu cầu cài đặt (Local Development)

- **Git**
- **.NET 10 SDK (LTS)** (được pin qua `global.json`)
- **Flutter SDK (`stable`, Dart 3.x)** + trình duyệt Chromium (Chrome hoặc Edge)
- **Docker Desktop** (WSL2 enabled)
- **CLI Tooling:** `lefthook`, `gitleaks`, `just`

---

## Khởi chạy nhanh từ máy sạch

### 1. Khởi tạo biến môi trường & Git hooks
```powershell
just init
```
*(Lệnh này sao chép `.env.example` thành `.env` nếu chưa có và chạy `lefthook install`.)*

### 2. Bật toàn bộ hạ tầng local (Docker)
```powershell
just up
just ps
```

Các dịch vụ mặc định (chỉ lắng nghe trên `127.0.0.1`):
- **PostgreSQL 17:** `127.0.0.1:5432`
- **Redis 7:** `127.0.0.1:6379`
- **MinIO (S3 API / Console):** `http://127.0.0.1:9000` / `http://127.0.0.1:9001`
- **Seq (Structured Logs / OTLP):** `http://127.0.0.1:5341`
- **Mailpit (SMTP / Web UI):** `127.0.0.1:1025` / `http://127.0.0.1:8025`

### 3. Cấu hình Google OAuth local, chạy Migration, Backend & Frontend *(từ `DV-005` / `DV-008` / `DV-012`)*
```powershell
# Nạp Google OAuth local credentials qua User Secrets (lưu ngoài repo, không commit)
# Authorized redirect URI trên Google Cloud Console: http://localhost:5000/api/v1/auth/google/callback
dotnet user-secrets set "Auth:Google:ClientId" "<YOUR_GOOGLE_CLIENT_ID>" --project backend/src/DocViet.Api
dotnet user-secrets set "Auth:Google:ClientSecret" "<YOUR_GOOGLE_CLIENT_SECRET>" --project backend/src/DocViet.Api

# Chạy EF Core migrations (dùng docviet_migrator)
just be-migrate

# Backend (.NET 10, lắng nghe tại http://localhost:5000)
dotnet run --project backend/src/DocViet.Api

# Frontend (Flutter Web cố định http://localhost:3000 để khớp SameSite=Strict cookie)
just fe-web
```

Các endpoint Backend local (Development):
- **Health (Liveness / Readiness):** `http://localhost:5000/health/live` · `http://localhost:5000/health/ready`
- **OpenAPI / Scalar UI (chỉ Dev/Staging):** `http://localhost:5000/openapi/v1.json` · `http://localhost:5000/scalar/v1`
- **Auth (Google OAuth + JWT + Refresh Rotation):** `http://localhost:5000/api/v1/auth/google/start` · `/api/v1/auth/refresh` · `/api/v1/auth/logout` · `/api/v1/auth/me`

---

## Các lệnh `just` thường dùng

| Lệnh | Mô tả |
| :--- | :--- |
| `just init` | Tạo `.env` từ `.env.example` và cài Git hooks (`lefthook`) |
| `just up` / `just down` | Khởi động / dừng cụm Docker local |
| `just ps` / `just logs` | Xem trạng thái / log container |
| `just seed` | Chạy script seed skeleton vào PostgreSQL local |
| `just be-migrate` | Áp dụng EF Core migrations vào PostgreSQL bằng `docviet_migrator` |
| `just fe-web` | Chạy Flutter Web tại `http://localhost:3000` (khớp cookie `SameSite=Strict`) |
| `just db-reset` | Xóa volume và khởi tạo lại PostgreSQL + MinIO sạch từ đầu |
| `just scan-secrets` | Quét toàn bộ repo bằng `gitleaks` |
| `just lint` | Kiểm tra format & analyzer cho BE/FE |
| `just verify` | Chạy bộ kiểm tra tổng hợp trước khi commit/PR |

---

## CI/CD & Bảo mật tự động (GitHub Actions)

Mọi Pull Request vào `main` phải vượt qua 3 required checks:

| Workflow | File | Phạm vi kiểm tra |
| :--- | :--- | :--- |
| **CI-BE** | [.github/workflows/ci-backend.yml](./.github/workflows/ci-backend.yml) | Restore, Build (`TreatWarningsAsErrors`), `dotnet format`, Unit + `NetArchTest` + `Testcontainers` PostgreSQL tests & Cobertura coverage |
| **CI-FE** | [.github/workflows/ci-frontend.yml](./.github/workflows/ci-frontend.yml) | `flutter pub get`, kiểm tra đồng bộ `build_runner` + `gen-l10n`, `dart format`, `flutter analyze`, `flutter test` + LCOV coverage & `flutter build web` |
| **CI-Security** | [.github/workflows/security.yml](./.github/workflows/security.yml) | Chạy trên mỗi PR, push `main` và định kỳ hằng tuần (Thứ Hai 09:00 GMT+7): `gitleaks`, NuGet `--vulnerable`, `Trivy` (fs + IaC), `CodeQL` (C#) |
| **Dependabot** | [.github/dependabot.yml](./.github/dependabot.yml) | Kiểm tra cập nhật định kỳ hằng tuần (`nuget`, `pub`, `docker-compose`, `github-actions`) kèm cooldown 14 ngày (bản vá bảo mật vẫn mở ngay lập tức) |

---

## Quy ước Git & Bảo mật

- Branch: `feat/DV-XX-short-name`, `fix/...`, `chore/...`, `docs/...`
- Commit: **Conventional Commits** (ví dụ: `chore(repo): initialize tooling and pre-commit hooks`)
- **Tuyệt đối không commit** `.env`, `frontend/env/local.json`, key, hay token thật. `lefthook` + `gitleaks` tự động chặn trước khi commit.

