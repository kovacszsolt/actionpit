# Dev Startup & Database Connection

Project-agnostic reference. **Discover** actual paths and variable names in the target repo.

## First-time local setup (typical)

```bash
cd <app-root>                    # discover: apps/backend, cmd/api, etc.
cp .env.example .env
# Fill required secrets (discover from .env.example comments)
./run.sh                         # or: make run, just dev, go run ./cmd/server
```

Verify: `curl http://localhost:<port>/health` (discover port from `.env` or default).

## What a `.env` usually contains

Discover the exact file (`/.env.example`). Typical sections:

```env
# HTTP
PORT=8080
API_BASE_URL=http://localhost:8080

# Auth
SESSION_SECRET=change-me
JWT_ISSUER=
JWT_AUDIENCE=

# PostgreSQL (component style — names vary by repo)
DATABASE_HOST=localhost          # or POSTGRES_DATABASE_HOST
DATABASE_PORT=5432
DATABASE_NAME=myapp
DATABASE_USER=myapp
DATABASE_PASSWORD=<secret>
DATABASE_SSLMODE=disable         # or require in cloud
DATABASE_SCHEMA=public

# Logging
LOG_OUTPUT=console
SERVICE_NAME=my-api
VERSION_NUMBER=dev
```

Or single-URL style:

```env
DATABASE_URL=postgres://user:pass@host:5432/dbname?sslmode=require
```

**Rule:** never commit `.env` — only `.env.example`.

## Dev startup script (run.sh pattern)

Discover: `run.sh`, `dev.sh`, `Makefile` target `run`, `just dev`.

Common flow:

| Step | Action |
|------|--------|
| 1 | `cd` to app root |
| 2 | Optional codegen (swagger, sqlc) |
| 3 | `source .env` (`set -a` / `set +a`) |
| 4 | Export defaults (e.g. `PORT`) |
| 5 | `migrate up` — **exit on failure** |
| 6 | `go run main.go` or `go run ./cmd/server` |

Shell scripts often `source .env` before Go binaries so both shell and `godotenv` see the same values.

### Commands to discover

```bash
./run.sh                  # full dev start
./migrate.sh up           # migrate only (if exists)
make migrate              # alternative
go run ./cmd/migrate up   # direct
go run ./cmd/dbcheck      # connectivity check (if exists)
```

## Database connection flow

```
.env
  │  DATABASE_* or POSTGRES_* or DATABASE_URL
  ▼
config.LoadPostgres() / LoadDatabase()     ← validation, defaults
  │  typed struct
  ▼
ConnString() + SearchPath()                ← may differ for pool vs migrate
  ▼
db.NewPool(connStr, searchPath)            ← pgx pool
  │  ParseConfig
  │  AfterConnect → set_config('search_path', ...)  [non-public schema]
  │  Ping()
  ▼
*pgxpool.Pool
  │
  ▼
db.New(pool).Query(ctx, ...)               ← sqlc or repository
```

### Pool vs migrate connection

| | Runtime pool | Migration CLI |
|--|-------------|---------------|
| Driver | pgx/v5 | lib/pq (golang-migrate) |
| Conn builder | often `PostgresConnString()` | often `PostgresMigrateConnString()` |
| search_path | `AfterConnect` hook | libpq `options` param |
| Called from | `main.go` | `cmd/migrate`, `run.sh` |

When `POSTGRES_*` component vars are set, some repos unset `DATABASE_URL` in migrate scripts to avoid ambiguity.

### Non-public schema

```
DATABASE_SCHEMA=my_schema
```

- Pool: set `search_path` per connection via `AfterConnect`
- Migrate: set via libpq `options=-c search_path=my_schema` (no commas in value)

## Common errors

| Symptom | Likely cause |
|---------|--------------|
| `USER is required` / `HOST is required` | Missing env; `.env` not sourced |
| `ping database` failed | Wrong password, firewall, SSL mode |
| Migration failed | Dirty state, schema conflict |
| Table not found after migrate OK | Wrong `search_path` / schema |
| App works, migrate fails | Different URL resolution (check migrate CLI) |

## Independence note

In monorepos each service may have its own `.env`, migrations, and database. Discover per-app — do not assume shared config with sibling apps.
