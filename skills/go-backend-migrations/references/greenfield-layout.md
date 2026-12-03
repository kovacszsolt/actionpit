# Greenfield layout — separate migration module

Use this layout when scaffolding a **new** app in a monorepo (or any multi-module setup). Do **not** put `db/migrations/` inside the HTTP server module.

## Recommended tree

```
apps/<product>/
  migration/                    # schema source of truth
    cmd/migrate/
    db/migrations/postgres/     # or discover existing subpath
    .env.example
    go.mod
    run.sh                      # or Task target at repo root
  backend/                      # primary REST API (example name)
    cmd/server/
    db/queries/                 # sqlc queries only — no DDL here
    internal/sqlc/
    sqlc.yaml                   # schema → ../migration/db/migrations/postgres
  proxy/                        # optional second HTTP binary, same schema
    db/queries/
    sqlc.yaml                   # same schema path as backend
  frontend/                     # optional
```

## Rules

| Rule | Detail |
|------|--------|
| One migration app | All DDL lives under the migration module |
| HTTP modules | No `.up.sql` / `.down.sql` under `backend/` or `proxy/` |
| sqlc sync | Every consumer's `sqlc.yaml` `schema:` points at the migration folder |
| Env | Migration app often has its own `.env.example` with `POSTGRES_*` (same keys as HTTP apps) |
| Run order | Migrate up **before** relying on new columns; then `sqlc generate` in **each** Go module that queries the DB |

## Legacy repos

If migrations already live under `backend/db/migrations/`, **mirror that** for changes — do not move folders without an explicit refactor task.

For **new** apps in the same monorepo, still use a sibling `migration/` module.

## Workflow checklist

1. Add `NNNNNN_name.up.sql` + `.down.sql` in the migration app.
2. Run migrate up (discover: `./run.sh`, `task <product>-migration:up`, etc.).
3. `sqlc generate` from each HTTP module root that shares the schema.
4. Add queries, services, handlers (`go-backend-architecture`).

## Example (this workspace)

| Piece | Path |
|-------|------|
| Migrations | `apps/cloud/migration/db/migrations/postgres/` |
| Migrate CLI | `apps/cloud/migration/cmd/migrate/` |
| Root tasks | `task cloud-migration:up` |
| Backend sqlc schema | `apps/cloud/backend/sqlc.yaml` → `../migration/db/migrations/postgres` |
| Proxy sqlc schema | `apps/cloud/proxy/sqlc.yaml` → same relative path |

See also `go-backend-architecture/references/this-repo-layout.md`.