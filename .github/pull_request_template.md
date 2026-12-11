## Summary

- **Task ID:** `DV-XXX`
- **Phase / Epic:** Phase X — `EX.Y`
- **What changed:**
  -

## Type of Change

- [ ] `feat` — New feature
- [ ] `fix` — Bug fix (includes regression test)
- [ ] `refactor` — Code restructuring without behavior change
- [ ] `chore` — Tooling, infra, dependencies, config
- [ ] `docs` — Documentation or ADR

## Verification Checklist

### Quality & Tests
- [ ] Backend (`backend/`): `dotnet build`, `dotnet format --verify-no-changes`, `dotnet test` pass with 0 warnings
- [ ] Frontend (`frontend/`): `dart format --set-exit-if-changed .`, `flutter analyze`, `flutter test` pass
- [ ] Architecture rules (`NetArchTest`) and module schema boundaries respected
- [ ] Not applicable (docs/infra only)

### Database & Migration
- [ ] Migration tested cleanly (up/down or forward-safe) and follows `snake_case` + schema isolation
- [ ] Concurrency (`xmin` / atomic upsert / `If-Match`) handled where needed
- [ ] No database changes

### Security & Privacy
- [ ] Authorization enforced server-side (`AllowAnonymous` / `ReaderOrAbove` / `CreatorOnly` / `AdminOnly` + resource policy)
- [ ] No raw Entity exposed (explicit Request/Response DTOs); no `FromSqlRaw` string concatenation
- [ ] No secrets, tokens, or PII committed or logged (`gitleaks` pass)
- [ ] Draft / Scheduled / unauthorized resources return `404` (no existence leak)

### i18n & UI (if FE changed)
- [ ] Zero hardcoded user-facing strings; keys added to both `app_en.arb` and `app_vi.arb`
- [ ] Error codes (`UPPER_SNAKE_CASE`) mapped to `Failure` + ARB keys
- [ ] Responsive on Mobile Web / PWA

### Documentation
- [ ] `README.md`, OpenAPI, or `docs/adr/` updated if architecture/setup changed

