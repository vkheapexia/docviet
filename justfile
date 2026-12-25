# DocViet Task Runner (Windows PowerShell)
set shell := ["powershell.exe", "-NoProfile", "-Command"]

compose := "docker compose -f infra/docker/compose.yml --env-file .env"

# Show available recipes
default:
    @just --list

# Initialize local .env, frontend env config, and Git pre-commit hooks
init:
    if (-not (Test-Path .env)) { Copy-Item .env.example .env; Write-Host "Created .env from .env.example" } else { Write-Host ".env already exists" }
    if (-not (Test-Path frontend/env/local.json)) { Copy-Item frontend/env/local.example.json frontend/env/local.json; Write-Host "Created frontend/env/local.json" } else { Write-Host "frontend/env/local.json already exists" }
    lefthook install

# Start all local infrastructure services (Postgres, Redis, MinIO, Seq, Mailpit)
up:
    if (-not (Test-Path .env)) { throw "Missing .env file. Run 'just init' first." }
    {{compose}} up -d

# Stop local infrastructure services
down:
    {{compose}} down

# Show status of local infrastructure containers
ps:
    {{compose}} ps -a

# Follow logs for all services or a single service (e.g., `just logs postgres`)
logs service="":
    if ("{{service}}" -eq "") { {{compose}} logs -f --tail=100 } else { {{compose}} logs -f --tail=100 {{service}} }

# Run local seed skeleton against PostgreSQL
seed:
    if (-not (Test-Path .env)) { throw "Missing .env file. Run 'just init' first." }
    Get-Content infra/scripts/seed.sql -Raw | {{compose}} exec -T postgres sh -c 'psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"'

# Wipe local Docker volumes and recreate fresh Postgres, Redis, MinIO, Seq
db-reset:
    {{compose}} down -v
    {{compose}} up -d

# Scan repository for secrets with gitleaks
scan-secrets:
    gitleaks detect --source . --no-git --config .gitleaks.toml

# Run formatting and analyzer checks for BE and FE (when initialized)
lint:
    if (Test-Path backend/DocViet.sln) { dotnet format backend/DocViet.sln --verify-no-changes } else { Write-Host "Skipping BE format: backend/DocViet.sln not created yet." }
    if (Test-Path frontend/pubspec.yaml) { Push-Location frontend; dart format --output=none --set-exit-if-changed .; flutter analyze; Pop-Location } else { Write-Host "Skipping FE analyze: frontend/pubspec.yaml not created yet." }

# Backend shortcuts (available from DV-005)
be-build:
    dotnet build backend/DocViet.sln

be-test:
    dotnet test backend/DocViet.sln

be-migrate:
    if (Test-Path .env) { Get-Content .env | Where-Object { $_ -match '^[^#].+=' } | ForEach-Object { $k,$v = $_ -split '=',2; [Environment]::SetEnvironmentVariable($k.Trim(), $v.Trim()) } }
    dotnet tool restore
    dotnet ef database update --project backend/src/DocViet.Infrastructure --startup-project backend/src/DocViet.Api

be-watch:
    dotnet watch --project backend/src/DocViet.Api

# Frontend shortcuts (available from DV-008)
fe-web device="edge":
    Push-Location frontend; flutter run -d {{device}} --web-hostname localhost --web-port 3000 --dart-define-from-file=env/local.json; Pop-Location

fe-test:
    Push-Location frontend; flutter test; Pop-Location

# Full local verification before commit/PR
verify: scan-secrets lint
    if (Test-Path backend/DocViet.sln) { dotnet build backend/DocViet.sln; dotnet test backend/DocViet.sln --no-build }
    if (Test-Path frontend/pubspec.yaml) { Push-Location frontend; flutter test; Pop-Location }
