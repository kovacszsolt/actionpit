---
name: go-backend-migrations
description: Creates and runs PostgreSQL migrations in Go backends using golang-migrate — up/down files, migrate CLI, schema sync with sqlc. Use when adding tables/columns/indexes, writing rollbacks, running migrate up/down, or fixing dirty migration state in any Go + PostgreSQL project.
---

# Go Backend — Migrations

Project-agnostic PostgreSQL migrations via [golang-migrate](https://github.com/golang-migrate/migrate).

## When to use

* Add, alter, or drop tables, columns, indexes, constraints.
* Create numbered migration pairs.
* Run or debug `migrate up` / `down` / `status`.
* Sync sqlc after schema change.

## When not to use

* Non-PostgreSQL databases.
* One-off data scripts — consider a dedicated `cmd/` tool.

## Repository discovery (always first)

| What | Where to look |
|------|---------------|
| Migration files | `db/migrations/`, `migrations/`, `migration/` |
| Migrate CLI | `cmd/migrate/main.go`, `cmd/migrate.go` |
| Shell wrapper | `migrate.sh`, `Makefile` target |
| Dev startup | `run.sh` — often runs migrate before server |
| DB URL resolution | migrate CLI source — `DATABASE_URL` vs component vars |
| sqlc schema path | `sqlc.yaml` — must stay in sync |

Read `references/discovery-checklist.md`, `references/conventions.md`, and **`references/greenfield-layout.md`**.

## New app / greenfield (recommended)

For a **new** product or app in a monorepo:

- Create a **dedicated migration module** (`apps/<product>/migration/` or equivalent).
- Do **not** add `db/migrations/` under the HTTP server module.
- Point every consumer's `sqlc.yaml` `schema:` at that migration folder.
- Run migrate from the migration app (or root Task), then `sqlc generate` in each HTTP module.

Legacy repos with co-located migrations: keep mirroring that path for edits only.

## Migration file naming (golang-migrate)

Common pattern:

```
db/migrations/000001_initial.up.sql
db/migrations/000001_initial.down.sql
```

Variants exist: `YYYYMMDDHHMMSS_name.up.sql`. **Match the repo's existing numbering.**

- Increment from highest existing version.
- Descriptive snake_case name.
- Always provide `.down.sql` that reverses `.up.sql`.

## Workflow: schema change

1. List existing migrations; pick next version number.
2. Write `.up.sql` (CREATE/ALTER/INDEX).
3. Write `.down.sql` (reverse dependency order).
4. Run migration (discover command):

```bash
./migrate.sh up
# or: make migrate-up
# or: go run ./cmd/migrate/main.go up
```

5. Regenerate sqlc if used.
6. Add/update queries and service code.

## Migrate commands (typical)

```bash
./migrate.sh up
./migrate.sh down
./migrate.sh status
./migrate.sh force <version>   # dirty state — use with care
```

**Dev startup:** many repos run `migrate up` automatically in `run.sh` before the server. Discover and use that script for local dev.

## Connection resolution (discover)

Migrate CLI usually resolves DB URL in this priority:

1. Component env vars (`POSTGRES_*`, `DB_*`) → typed config loader
2. `DATABASE_URL` fallback
3. Error if neither set

Non-public schemas: migrate URL may set `search_path` differently than the runtime pool (libpq `options` vs pgx `AfterConnect`). See `go-backend-env`.

## DDL conventions

- `TIMESTAMPTZ` + `DEFAULT CURRENT_TIMESTAMP` for timestamps.
- Explicit `ON DELETE` on foreign keys.
- Indexes for new filter/sort columns in the same migration.
- Add indexes matching query `WHERE` column order.

## Completion gate

NOT done if:

- Schema changed but migration missing
- sqlc not regenerated (when sqlc is used)
- `.down.sql` missing or incomplete
- Index missing for new hot-path filter

## Validation

```bash
<discovered migrate command> status
sqlc generate    # if applicable
go build ./...
go test ./...
```

## Safety constraints

* Never `force` on production without understanding dirty state.
* Never edit applied migrations in place — create a new one.
* Confirm target database before `down`.
* Ask before destructive `DROP TABLE` on production data.

## Examples

* "Add column with index to events table."
* "Create projects table with org FK and cascade delete."
* "Migration dirty at version 48 — diagnose."
