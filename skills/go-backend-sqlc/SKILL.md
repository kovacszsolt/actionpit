---
name: go-backend-sqlc
description: Adds and maintains sqlc queries in Go backends — query files, code generation, pool wiring, and multi-module schema sync. Use when writing SQL, adding CRUD/list/analytics queries, regenerating sqlc output, or connecting queries to services in any sqlc-based Go project.
---

# Go Backend — sqlc

Project-agnostic sqlc workflow for Go + PostgreSQL.

## When to use

* Add or modify a database query.
* Regenerate sqlc output after SQL changes.
* Wire generated queries into services.
* Add indexes or params that affect sqlc types.
* Keep **multiple HTTP modules** in sync after one migration.

## When not to use

* Schema DDL — use `go-backend-migrations` first (usually in a **separate migration module**).
* GORM, sqlx-only, raw SQL in handlers.

## Repository discovery (always first)

| What | Where to look |
|------|---------------|
| sqlc config | `sqlc.yaml` at each Go module root |
| Query files | `db/queries/`, `queries/` |
| Schema source | Often **outside** the HTTP module: sibling `migration/db/migrations/`, or co-located `db/migrations/` (legacy) |
| Generated code | `internal/sqlc/`, `internal/db/` (per `out:`) |
| Driver | `sql_package` in yaml — `pgx/v5` or `database/sql` |
| Pool / DB handle | `internal/db/`, `packages/go/*` |

Read `references/discovery-checklist.md`, `references/query-patterns.md`.

**In this workspace:** schema path `../migration/db/migrations/postgres`; `sql_package: database/sql`; `out: internal/sqlc`.

## Schema source rule

1. Find the **migration module** (`go-backend-migrations` → `greenfield-layout.md`).
2. Every consumer's `sqlc.yaml` must reference that folder in `schema:`.
3. After migrate up, run `sqlc generate` **in each** consumer module (backend, proxy, …).

## Typical sqlc.yaml (discover and mirror)

```yaml
version: "2"
sql:
  - engine: "postgresql"
    schema: ["../migration/db/migrations/postgres"]  # or db/migrations/
    queries: "db/queries/"
    gen:
      go:
        package: "sqlc"
        out: "internal/sqlc"
        sql_package: "database/sql"   # or pgx/v5
        emit_json_tags: true
        emit_interface: true
        emit_empty_slices: true
```

## Workflow: add a query

1. Schema exists (migration applied in migration app).
2. Write SQL in the **owning** HTTP module's query directory.
3. Name by intent; annotate `:one`, `:many`, `:exec`.
4. Regenerate in that module (and any other module that duplicates queriers if shared).
5. Wire in routes: `queries := sqlc.New(db.StdDB())` or `sqlc.New(pool)` — discover pattern.

## Usage in services

```go
row, err := q.GetUserByEmail(ctx, email)
if err != nil {
    if errors.Is(err, sql.ErrNoRows) {
        return ErrNotFound
    }
    return fmt.Errorf("get user: %w", err)
}
```

- `context.Context` first.
- Map to domain/DTO at HTTP boundary — do not expose generated structs as public API contracts.

## Query design rules

See workspace rule `go-sqlc-performance.mdc` when present: filter in SQL, indexes in migrations, no `SELECT *` on hot paths.

## Regeneration checklist

- [ ] All consumer modules regenerated
- [ ] `Querier` interface updated if `emit_interface: true`
- [ ] No hand-edits in generated files

## Validation

```bash
sqlc generate
go build ./...
go test ./internal/services/...
```

## Sibling skills

| Task | Skill |
|------|-------|
| Migrations | `go-backend-migrations` |
| Handlers | `go-backend-architecture` |
| This workspace | `go-backend-architecture/references/this-repo-layout.md` |