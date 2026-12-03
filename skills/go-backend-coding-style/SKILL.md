---
name: go-backend-coding-style
description: Enforces Go coding conventions for layered HTTP backends — naming, errors, context, tests, handlers, and DTOs. Use when writing or reviewing Go handler/service/config code in any Echo/Gin/chi + sqlc project.
---

# Go Backend — Coding Style

Project-agnostic Go conventions for layered HTTP backends. Complements `.cursor/rules/go-best-practices.mdc` and `clean-code.mdc`.

## When to use

* Write or review handler, service, config, or test code.
* Refactor to match repo conventions.
* Decide where parsing, mapping, or errors belong.

## When not to use

* Architecture decisions → `go-backend-architecture`
* SQL performance → `go-sqlc-performance.mdc`

Read `references/discovery-checklist.md` and `references/style-guide.md`.

## Repository discovery (always first)

Before writing code, read 1–2 existing files in each layer:

- A handler similar to the new endpoint
- Its service
- DTO mappers
- A `*_test.go` in the same package

**Mirror the repo** — naming, error helpers, response shapes, import order.

## Naming (typical conventions)

| Kind | Pattern | Example |
|------|---------|---------|
| Service struct | `Service` | `items.Service` |
| Handler struct | `<Domain>Handler` | `ItemHandler` |
| Constructor | `New<Name>` | `NewItemHandler` |
| Query parser | `parse<List>Query` | `parseListItemsQuery` |
| DTO mapper | `From<Domain>` | `FromItem` |
| Sentinel error | `Err<Case>` | `ErrNotFound` |
| HTTP operation | snake_case string | `"list_items"` |

Discover actual patterns — repos may use `Handler` suffix or `Controller`.

## Errors

```go
// Service
return fmt.Errorf("delete items: %w", err)
if errors.Is(err, pgx.ErrNoRows) { return ErrNotFound }

// Handler
if errors.Is(err, items.ErrNotFound) {
    return c.JSON(http.StatusNotFound, map[string]string{"message": "not found"})
}
return writeInternalError(c, "delete_items", err)  // discover helper name
```

- Never panic on expected paths
- Use `errors.Is` / `errors.As`
- Discover 4xx/5xx helpers from existing handlers

## Context

- `context.Context` first in service and DB calls
- `c.Request().Context()` in handlers

## Handlers

- Auth extraction first
- Parse route IDs via shared helpers (discover from handlers package)
- Keep under ~80 lines — extract query parsing to `*_query.go`
- Paginated lists: `{ items, page, limit, total }`

## Services

- Pool or repository via constructor
- Authorization before mutations
- Return domain types — not raw `db.*` rows to handlers
- Shared logic may live in a `packages/` module in monorepos

## DTOs

- Separate HTTP shapes from DB/service types
- Timestamps as ISO strings (discover formatter)
- Nullable → pointers in JSON

## Tests

```go
// Table-driven for parsers
// Integration: t.Skip when DB not configured
func testPool(t *testing.T) *pgxpool.Pool {
    t.Helper()
    if os.Getenv("DATABASE_URL") == "" && os.Getenv("POSTGRES_DATABASE_HOST") == "" {
        t.Skip("database not configured")
    }
    // discover pool setup from existing tests
}
```

- `t.Helper()` on test utilities
- Unique test data per case
- `go test ./internal/...`

## Comments

- Explain **why**, not what
- No commented-out code in delivered changes

## Anti-patterns

DO NOT:
- put SQL in handlers
- return generated DB structs as JSON
- use `log.Printf` for business events when structured logging exists
- duplicate error events middleware already covers
- use `any` without reason
- create god files

## Validation

```bash
go build ./...
go vet ./...
go test ./internal/...
```

Review against project `auto-code-review` rule if present.

**This workspace:** chi handlers, `httputil.WriteJSON` / `WriteError`, module `github.com/kovacszso/ai-monitor/apps/cloud/backend` — see `go-backend-architecture/references/this-repo-layout.md`.

## Examples

* "Review handler for style consistency."
* "Add table-driven tests for query parser."
* "Refactor handler to use shared error helper."
