---
name: go-backend-env
description: Manages environment configuration for Go HTTP backends — typed config loaders, .env.example, PostgreSQL connection strings, logging env, and dev startup scripts. Use when adding env vars, wiring config in main, fixing DB connection issues, or documenting deployment settings in any Go API project.
---

# Go Backend — Environment Configuration

Project-agnostic env and config patterns for Go HTTP services (Echo/Gin/chi + PostgreSQL).

## When to use

* Add or change environment variables.
* Wire config into `main` or route setup.
* Fix PostgreSQL connection / schema / migrate URL issues.
* Document or validate deployment settings.
* Understand how the target repo loads `.env` and connects to the database.

## When not to use

* Non-Go services.
* Frontend env (Vite, Next.js, etc.).

## Repository discovery (always first)

Inspect the **target** repo before assuming paths or variable names:

| What to find | Where to look |
|--------------|---------------|
| Env contract | `.env.example`, `.env.sample`, `README` |
| App config loader | `internal/config/`, `pkg/config/`, `config/` |
| PostgreSQL loader | same package, often `postgres.go` or `database.go` |
| Logging env | `log_event.go`, `logging.go`, or similar |
| Dev startup script | `run.sh`, `Makefile`, `docker-compose.yml`, `justfile` |
| Module name | `go.mod` |
| Bootstrap order | `main.go`, `cmd/*/main.go` |

Read `references/discovery-checklist.md` and `references/run-and-database.md`.

## Typical config pattern

Most Go backends split config into focused loaders — do not merge into one god struct unless the repo already does:

1. **App config** — port, CORS, auth secrets, feature flags. Often `godotenv.Load()`; missing `.env` may be non-fatal.
2. **Database config** — connection params. **Fail-fast** on missing required vars at startup.
3. **Logging config** — output transports, service metadata. Validate when remote logging is enabled.

Discover actual function names (`Load()`, `LoadPostgres()`, etc.) from the repo.

Typical bootstrap order:

```
cfg := config.Load()
logEnv, err := config.LoadLogEventEnv()   // if present
pg, err := config.LoadPostgres()          // or equivalent
pool, err := db.NewPool(pg.ConnString(), pg.SearchPath())
```

## Adding a new env var

1. Find which config struct owns the concern (app / db / logging).
2. Read with `os.Getenv` or the repo's `envOr(key, fallback)` helper.
3. Parse types explicitly (`strconv`, bool as `true`/`1`/`yes`).
4. Document in `.env.example` with comment and default.
5. Add unit test when validation is non-trivial.
6. Wire via constructor or `*config.Config` — avoid `os.Getenv` in handlers.

## PostgreSQL env (common convention)

Many repos use component vars (discover exact names from `.env.example`):

```
POSTGRES_DATABASE_HOST
POSTGRES_DATABASE_PORT        # default 5432
POSTGRES_DATABASE_NAME
POSTGRES_DATABASE_USER
POSTGRES_DATABASE_PASSWORD
POSTGRES_SSLMODE              # e.g. require
POSTGRES_SCHEMA               # default public
```

Alternative: single `DATABASE_URL`. Check which the migrate CLI and pool use.

**Two connection builders** are common when schema ≠ `public`:

| Consumer | Driver | search_path handling |
|----------|--------|----------------------|
| Runtime pool (pgx) | `PostgresConnString()` | `AfterConnect` + `set_config` |
| Migrate CLI (lib/pq) | `PostgresMigrateConnString()` | libpq `options=-c search_path=...` |

Do not conflate them — libpq treats commas in options differently than pgx.

## Dev startup (run.sh pattern)

Many backends ship a shell entrypoint. Discover it — common names: `run.sh`, `dev.sh`, `scripts/run.sh`.

Typical steps:

```
1. cd to app root
2. optional: codegen (swagger, sqlc)
3. source .env (set -a; source .env; set +a)
4. migrate up
5. go run main.go  (or cmd/server)
```

If migration fails, the server should not start. See `references/run-and-database.md`.

```bash
cp .env.example .env   # fill secrets
./run.sh               # or make run / go run ./cmd/server
```

## Logging env (discover names)

Common patterns:

- `LOG_EVENT_OUTPUT` or `LOG_OUTPUT` — `console`, remote sink, or comma-separated
- `SERVICE_NAME`, `VERSION_NUMBER`, deploy metadata (`IMAGE_GIT_SHA`, …)
- Remote sink credentials only required when that output is enabled

Fail fast when a configured transport lacks credentials.

## Output requirements

* Updated config package with typed loading
* Updated `.env.example` (never commit real secrets)
* Unit test when validation is added
* Wiring in bootstrap if the var affects runtime

## Validation

```bash
go test ./internal/config/...   # or discovered config path
go build -o /dev/null .
```

## Safety constraints

* Never commit `.env` with real passwords or API keys.
* Never log secrets (`SESSION_SECRET`, DB password, auth tokens).
* Fail fast at startup for required DB config.

## Examples

* "Add `MAX_PAGE_SIZE` env var with default 100."
* "Fix migrate failing on non-public schema."
* "How does this repo connect to PostgreSQL?"

## Multiple modules

Migration app, REST backend, and edge proxy may each ship `.env.example`. Discover all three; `POSTGRES_*` names are often shared. Dev entry may be root Task targets instead of `run.sh` on the API module alone.

**In this workspace:** `go-backend-architecture/references/this-repo-layout.md`.
