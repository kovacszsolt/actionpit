---
name: go-backend-architecture
description: Scaffolds and extends layered Go HTTP backends — handlers, routes, services, sqlc, DTOs, middleware, and API docs. Use when adding REST endpoints, new features, route groups, or wiring dependencies in chi/net/http (or Echo/Gin) + sqlc projects.
---

# Go Backend — Application Architecture

Project-agnostic layered architecture for Go HTTP APIs.

## When to use

* Add a REST endpoint or feature area.
* Scaffold handler + service + query.
* Wire services in route setup.
* Add middleware, route groups, auth boundaries.
* Add OpenAPI/Swagger annotations.
* Add a second HTTP binary sharing one database schema.

## When not to use

* Env/config only → `go-backend-env`
* DDL / migrate → `go-backend-migrations` (often a **separate module** — see `references/this-repo-layout.md`)
* Google GIS sign-in (E2E) → `google-sign-in`
* Frontend work

## Repository discovery (always first)

| What | Where to look |
|------|---------------|
| Web framework | `go.mod` — chi, Echo, Gin, net/http |
| Entrypoint | `cmd/server/main.go` |
| Dev startup | `run.sh`, Taskfile, `Makefile` |
| Migrations | **Separate app first** (`*/migration/`), then legacy `db/migrations/` under HTTP module |
| Route wiring | `internal/http/routes/` |
| Handlers | `internal/http/handlers/` |
| DTOs | `internal/http/dto/` |
| Services | `internal/services/<domain>/` |
| Generated DB | `internal/sqlc/`, `internal/db/` (per `sqlc.yaml`) |
| Middleware | `internal/http/middleware/` |
| API docs | `docs/`, swag annotations |

Read `references/discovery-checklist.md`, `references/layer-responsibilities.md`, `references/add-endpoint-checklist.md`.

**In this workspace:** read `references/this-repo-layout.md`.

## Typical layout (greenfield monorepo)

HTTP modules **do not** own migration files. Use a sibling migration app (`go-backend-migrations` → `references/greenfield-layout.md`).

```
apps/<product>/migration/     # DDL only
apps/<product>/backend/       # example REST API
  cmd/server/
  db/queries/
  internal/
    config/
    http/{handlers,dto,middleware,routes}
    services/<domain>/
    sqlc/
  sqlc.yaml                   # schema → ../migration/...
```

Legacy single-repo layout may still use `db/migrations/` next to queries — **discover**; for **new** apps prefer sibling `migration/`.

Often **no** `repositories/` — services call `sqlc.New(...)` directly.

## Multiple HTTP modules

Same layering per module (e.g. REST API + edge proxy):

- One migration app, multiple `sqlc.yaml` files pointing at the same `schema:` path.
- Each module has its own `routes.New`, middleware, and `db/queries/`.
- Shared logic may live in `packages/go/*` — discover `go.mod` `replace`.

## Dependency flow

```
handler → service → sqlc.Queries / repository → PostgreSQL
         ↓
       dto (HTTP boundary only)
```

Handlers MUST NOT contain business logic or raw SQL.

## Bootstrap order (discover)

1. Load config
2. DB pool / handle, ping
3. Middleware: RequestID → Recover → Access log → CORS
4. Build handler tree (`routes.New` or framework equivalent)
5. Swagger, graceful shutdown

## Route groups (discover)

| Group | Auth | Example prefix |
|-------|------|----------------|
| Health | none | `/health`, `/ready` |
| API | JWT / session | `/api` |
| Ingest / proxy | API key | `/v1/*`, `/ingest/v1` |

## Adding a feature: standard workflow

1. **Migration** — in the **migration module** if schema changes (`go-backend-migrations`).
2. **sqlc** — queries in the HTTP module that owns the use case; regenerate all consumers sharing the schema.
3. **Service** — `internal/services/<domain>/`, sentinel errors, `context.Context` first.
4. **DTO** + **Handler** — thin; map errors via repo helpers (`httputil`, etc.).
5. **Routes** — construct once, register on correct auth group.
6. **Tests** — service + handler where non-trivial.

## Handler pattern (chi + net/http)

```go
func (h *ProjectsHandler) List(w http.ResponseWriter, r *http.Request) {
    userID, ok := middleware.UserIDFromContext(r.Context())
    if !ok {
        httputil.WriteError(w, http.StatusUnauthorized, "not authenticated")
        return
    }
    result, err := h.Svc.List(r.Context(), userID)
    if err != nil {
        if errors.Is(err, projects.ErrNotFound) {
            httputil.WriteError(w, http.StatusNotFound, "not found")
            return
        }
        httputil.WriteInternalError(w, "list_projects", err)
        return
    }
    httputil.WriteJSON(w, http.StatusOK, dto.FromProjectList(result))
}
```

Discover framework-specific patterns (Echo `echo.Context`, Gin `*gin.Context`) if the target repo uses them.

## Analytics endpoints

- Aggregate in SQL; chart-friendly DTOs — no client-side totals.

## Output requirements

* Thin handler, logic in service
* DTOs at HTTP boundary
* Correct auth group
* API docs updated if repo uses them
* Tests for non-trivial logic

## Validation

```bash
go build ./...
go test ./internal/services/... ./internal/http/...
```

## Examples

* "Add DELETE endpoint to clear project items."
* "Add dashboard endpoint for usage by model."
* "Wire new list endpoint with pagination."