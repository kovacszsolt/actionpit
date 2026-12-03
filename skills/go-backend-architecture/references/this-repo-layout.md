# This workspace layout (example)

Factual map for the current monorepo. Skills stay **general**; use this file when working **here** without embedding paths in every SKILL.md.

## Go: migration (separate module)

| | |
|-|-|
| Path | `apps/cloud/migration/` |
| DDL | `apps/cloud/migration/db/migrations/postgres/` |
| CLI | `apps/cloud/migration/cmd/migrate/`, `apps/cloud/migration/run.sh` |
| Tasks | `task cloud-migration:up`, `task cloud-migration:status` |
| Skill | `go-backend-migrations`, `references/greenfield-layout.md` |

HTTP services do **not** own migration files.

## Go: HTTP modules (same architecture skills)

| Module | Role | Entry | Routes |
|--------|------|-------|--------|
| `apps/cloud/backend/` | REST API, JWT, admin CRUD | `cmd/server/main.go` | `internal/http/routes/routes.go` |
| `apps/cloud/proxy/` | OpenAI-compatible inference edge | `cmd/server/main.go` | chi `/v1/*`, API key + optional JWT |

Both use:

- **chi** + `net/http`
- `internal/sqlc/` generated from `db/queries/`
- `sqlc.yaml` schema: `../migration/db/migrations/postgres`
- Shared packages: `packages/go/sqldb`, `packages/go/cloud/postgres`, `packages/go/apikeys`, `packages/go/upstream` (discover `go.mod` `replace`)

Tasks: `task cloud-backend:run`, `task cloud-proxy:run`.

## Go: domain vocabulary

| Term | Meaning |
|------|---------|
| provider | Upstream API endpoint config (encrypted API key) |
| provider_model | Catalog model + pricing metadata |
| project | Tenant project |
| project_api_key | `aic_…` proxy auth key |
| proxy_request | Logged inference call |

## Frontend

| | |
|-|-|
| App root | `apps/cloud/frontend/` |
| Router | `src/app/router.tsx` |
| Auth feature | `src/features/auth/` |
| Authenticated shell | `src/features/dashboard/layout/DashboardShellLayout.tsx` (top header, left nav, right content) |
| Design wireframes | `design/cloud/login_page/code.html`, `design/cloud/dashboard/code.html` (content blocks only for dashboard) |
| Design rhythm | `design/cloud/DESIGN.md` — typography, spacing; **not** hex palette for implementation |
| UI skill | `astryx-ui-building` → `references/design-layout-handoff.md` |
| Google login | `google-sign-in` skill (GIS credential, backend + frontend) |

Tasks: `task cloud-frontend:dev`, `pnpm exec astryx …` in frontend root.

## Which skill when

| Task | Skill |
|------|-------|
| DDL, migrate up | `go-backend-migrations` |
| New REST endpoint | `go-backend-architecture`, `go-backend-sqlc` |
| Env / Task / pool | `go-backend-env` |
| Password + JWT (generic) | `go-backend-auth` |
| Google GIS sign-in (E2E) | `google-sign-in` |
| New screen / layout | `astryx-ui-building`, `astryx-theming` |
| Theme / tokens | `astryx-theming` |

## packages/go (shared code)

| Package | Typical use |
|---------|-------------|
| `packages/go/cloud` | postgres, middleware, logging, crypto helpers |
| `packages/go/sqldb` | DB handle wrapper |
| `packages/go/apikeys` | project key format/hash |
| `packages/go/upstream` | provider HTTP client, URL policy |
| `packages/go/proxyengine` | **desktop/local** proxy — do not confuse with `apps/cloud/proxy` HTTP edge |
| `packages/go/pricingpage` | model price import scrapers (backend providermodels) |

Lift code into `packages/go/` when a **second** consumer needs it; keep new features in app `internal/` first.